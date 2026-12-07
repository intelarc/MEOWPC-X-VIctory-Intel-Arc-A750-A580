//! Clean-up of a finished module before it is written: the lowering emits
//! one instruction after another as the console code names them, and
//! nothing stands between it and the driver's compiler. Every pass here is
//! exact: the module computes the same values and has the same effects for
//! every input.
//!
//! - [`DEAD`]: instructions without an effect whose result nothing reads
//!   are left out (the lowering computes every dword of every register a
//!   console instruction writes; a guarded write reads the register's old
//!   value whether anything reads the new one or not).
//! - [`FOLD`]: integer arithmetic on constants is done here, and identities
//!   (`x + 0`, `x & -1`, a select between a value and itself, a cast there
//!   and back, a join of one value) give their operand. Float arithmetic is
//!   left alone: `x + 0.0` and `x * 1.0` are not `x` for every `x`.
//! - [`REUSE`]: an instruction without an effect whose operands are those
//!   of an earlier one that every path to it has run gives that one's
//!   result (a descriptor handle made again in each block, an index clamped
//!   again, a register read as a float again).
//! - [`FACTS`]: in the blocks only one side of a branch leads to, the
//!   branch's condition is that side's constant, and so is what the
//!   condition was made of (both terms of an `and` that held, the opposite
//!   comparison). The lowering branches on a lane's condition and then
//!   guards each instruction behind the branch with the same condition.
//! - [`LOADS`]: within a block, a read of the same place as an earlier read
//!   gives that one's result while no store, atomic, barrier or other call
//!   with an effect stands between them (another thread's unsynchronised
//!   store may fall between any two reads or before both: the title's code
//!   cannot tell which).
//! - [`FIXED`]: a read of a buffer the program cannot change gives the
//!   result of the same read in a block above it (one every path to it has
//!   run), as a value without an effect does: in a program that stores to
//!   no buffer, every buffer read; in any program, the reads of the host's
//!   own tables (the lists of view slots, the views' shifts and strides).
//!   The handles and bounds made from a slot so read are then one value
//!   for [`REUSE`]. A read whose first place is inside a branch or a loop
//!   stays there. Not by the view's kind alone: a program can hold a
//!   writable view of memory its read-only views lie in (one of the whole
//!   graphics heap, where its constants are).
//!
//! Which passes run is `emit::shader_opt()` (`LARP_SHADER_OPT`), part of
//! the translation and so of the shader cache's key.

use std::collections::{HashMap, HashSet};

use super::{
    Attr, Bin, Cast, Const, Func, MdDef, Module, Op, Term, Ty, TypeDef, V, for_each_operand, pred,
    successors,
};
use crate::emit::shader::{ROOT_CBV_SPACE, SLOT_SHIFTS, SLOT_STRIDES, SLOT_TABLES};

/// Dead-code elimination.
pub const DEAD: u32 = 1;
/// Constants folded, identities removed.
pub const FOLD: u32 = 2;
/// One instruction for one value.
pub const REUSE: u32 = 4;
/// What a branch taken says about its condition.
pub const FACTS: u32 = 8;
/// One read for one place within a block, while nothing is stored.
pub const LOADS: u32 = 16;
/// One read for one place of a buffer the program cannot change, over the
/// blocks above it.
pub const FIXED: u32 = 64;
/// Not a pass over the module: the lowering of a first-lane read in a
/// wave64 program run as two host waves skips the exchange that asks which
/// half has a lane where every lane is in EXEC (`lower.rs`,
/// `v_readfirstlane_b32`).
pub const FIRST: u32 = 32;
/// The passes over the module.
pub const MODULE: u32 = DEAD | FOLD | REUSE | FACTS | LOADS | FIXED;
/// Every pass.
pub const ALL: u32 = MODULE | FIRST;

#[derive(Debug, Clone, Copy)]
pub(crate) struct ExchangeSite {
    pub bank_add: u32,
    pub read_block: usize,
    pub sync_barrier: u32,
    pub release_barrier: u32,
    pub slots: u32,
}

/// What the instructions a module writes use, of the features a shader
/// declares by flag (the validator's "flags must match usage").
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub(crate) struct Usage {
    /// A wave or quad operation.
    pub wave_ops: bool,
    /// A 64-bit integer, as a result or an operand.
    pub int64: bool,
    /// A typed load of several components from a UAV.
    pub typed_uav_loads: bool,
    /// A handle from the view heap.
    pub heap_views: bool,
    /// A handle from the sampler heap.
    pub heap_samplers: bool,
    /// A 64-bit atomic.
    pub atomic64: bool,
}

/// What makes two instructions without an effect the same value.
#[derive(Debug, Clone, PartialEq, Eq, Hash)]
enum Key {
    Bin(u8, V, V),
    Cast(u8, Ty, V),
    Cmp(u8, V, V),
    Select(V, V, V),
    Extract(V, u32),
    Call(u32, Vec<V>),
    Gep(Ty, V, Vec<V>),
    Load(V),
}

/// The blocks reached from the entry, each after the blocks that dominate
/// it, and each block's children in the dominator tree.
struct Tree {
    order: Vec<usize>,
    children: Vec<Vec<usize>>,
    /// Per block: the reached blocks that branch to it, once per edge.
    preds: Vec<Vec<usize>>,
}

/// The comparison that holds exactly when `p` does not (floats 0-15,
/// integers 32-41).
fn opposite(p: u8) -> u8 {
    match p {
        0..=15 => 15 - p,
        pred::EQ => pred::NE,
        pred::NE => pred::EQ,
        pred::IUGT => pred::IULE,
        pred::IULE => pred::IUGT,
        pred::IUGE => pred::IULT,
        pred::IULT => pred::IUGE,
        pred::SGT => pred::SLE,
        pred::SLE => pred::SGT,
        pred::SGE => pred::SLT,
        _ => pred::SGE,
    }
}

/// What holds in the block being walked: values that are a known bit there,
/// and comparisons (by their operands) with a known outcome.
#[derive(Default)]
struct Facts {
    bits: HashMap<V, bool>,
    compares: HashMap<(u8, V, V), bool>,
}

/// The facts a block added, to forget when its part of the tree is done.
#[derive(Default)]
struct Learned {
    bits: Vec<V>,
    compares: Vec<(u8, V, V)>,
}

fn mask(bits: u32) -> u64 {
    if bits >= 64 { !0 } else { (1 << bits) - 1 }
}

/// `x` of `bits` bits as a signed number.
fn signed(bits: u32, x: u64) -> i64 {
    if bits < 64 && x >> (bits - 1) & 1 != 0 {
        (x | !mask(bits)) as i64
    } else {
        x as i64
    }
}

/// What `v` stands for after the replacements so far.
fn resolve(repl: &[Option<V>], mut v: V) -> V {
    while let V::Inst(i) = v {
        match repl[i as usize] {
            Some(r) => v = r,
            None => break,
        }
    }
    v
}

/// Replaces every value `op` reads by `f` of it.
fn map_operands(op: &mut Op, mut f: impl FnMut(V) -> V) {
    match op {
        Op::Bin(_, a, b) | Op::Cmp(_, a, b) | Op::Store(a, b) | Op::AtomicRmw(_, a, b) => {
            *a = f(*a);
            *b = f(*b);
        }
        Op::Cast(_, v) | Op::Extract(v, _) | Op::Load(v) => *v = f(*v),
        Op::Select(a, b, c) | Op::CmpXchg(a, b, c) => {
            *a = f(*a);
            *b = f(*b);
            *c = f(*c);
        }
        Op::Call(_, args) => args.iter_mut().for_each(|a| *a = f(*a)),
        Op::Phi(inc) => inc.iter_mut().for_each(|x| x.0 = f(x.0)),
        Op::Gep(_, p, idx) => {
            *p = f(*p);
            idx.iter_mut().for_each(|i| *i = f(*i));
        }
    }
}

/// What a call does besides returning its result.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum Effect {
    /// Nothing, and the result depends on the arguments alone for the whole
    /// run of the shader (arithmetic, handles, inputs, constant buffers,
    /// resource sizes).
    Pure,
    /// Nothing, but the result depends on memory a store may change
    /// (buffer and texture reads).
    Reads,
    /// Nothing, but the result depends on which lanes run the instruction
    /// (wave and quad operations).
    Lanes,
    /// Stores, atomics, barriers, outputs, discards: always kept.
    Writes,
}

pub(super) fn effect(f: &Func) -> Effect {
    let name = f.name.strip_prefix("dx.op.").unwrap_or(&f.name);
    match f.attr {
        Some(Attr::ReadNone) => Effect::Pure,
        // A shader cannot write a constant buffer, resize a resource, or change a lane's index.
        Some(Attr::ReadOnly)
            if name.starts_with("cbufferLoadLegacy")
                || name.starts_with("getDimensions")
                || name == "waveGetLaneIndex" =>
        {
            Effect::Pure
        }
        Some(Attr::ReadOnly) if name.starts_with("wave") => Effect::Lanes,
        Some(Attr::ReadOnly) => Effect::Reads,
        // Declared with the attribute of calls that have effects, and have
        // none: they read the other lanes' values.
        _ if name.starts_with("wave") || name.starts_with("quad") => Effect::Lanes,
        _ => Effect::Writes,
    }
}

impl Module {
    /// Runs the clean-up passes named in `passes` ([`ALL`]: every one).
    #[allow(dead_code)]
    pub(crate) fn optimise(&mut self, passes: u32) {
        self.optimise_for_compute(passes, true);
    }

    /// Runs `passes` with compute-only LICM and 4-dword raw SRV load coalescing gated on `is_compute`.
    pub(crate) fn optimise_for_compute(&mut self, passes: u32, is_compute: bool) {
        if passes & (FOLD | REUSE | FACTS | LOADS | FIXED) != 0 {
            for _ in 0..4 {
                let mut changed = self.merge(passes);
                if passes & FOLD != 0 {
                    changed |= self.simplify_guarded_selects();
                    changed |= self.prune();
                    changed |= self.merge_fallthrough_blocks();
                }
                if !changed {
                    break;
                }
            }
        }
        if is_compute
            && passes & REUSE != 0
            && self.hoist_cs_loop_invariants() > 0
        {
            let _ = self.merge(passes);
        }
        if passes & DEAD != 0 {
            self.drop_dead();
        }
        if is_compute
            && passes & LOADS != 0
            && self.coalesce_raw_loads_x4()
            && passes & DEAD != 0
        {
            self.drop_dead();
        }
    }

    pub(crate) fn hoist_cs_loop_invariants(&mut self) -> usize {
        if self.blocks.is_empty() {
            return 0;
        }
        let tree = self.dominator_tree();
        let mut parent = vec![None; self.blocks.len()];
        for (p, children) in tree.children.iter().enumerate() {
            for &child in children {
                parent[child] = Some(p);
            }
        }
        let mut loops: Vec<(usize, usize, Vec<usize>)> = Vec::new();
        for &header in &tree.order {
            let Some(pre) = parent[header] else { continue };
            if !matches!(self.blocks[pre].term, Some(Term::Br(to)) if to == header)
                || tree.preds[header].len() < 2
            {
                continue;
            }
            let mut work: Vec<_> = tree.preds[header]
                .iter()
                .copied()
                .filter(|&p| p != pre)
                .collect();
            if work.is_empty()
                || !work.iter().all(|&pred| {
                    let mut p = pred;
                    while p != header {
                        let Some(up) = parent[p] else { return false };
                        p = up;
                    }
                    true
                })
            {
                continue;
            }
            let mut members = HashSet::from([header]);
            while let Some(block) = work.pop() {
                if members.insert(block) {
                    work.extend(&tree.preds[block]);
                }
            }
            let blocks: Vec<_> = tree
                .order
                .iter()
                .copied()
                .filter(|b| members.contains(b))
                .collect();
            loops.push((header, pre, blocks));
        }
        loops.sort_by_key(|(_, _, blks)| blks.len());
        let mut moved = 0;
        for (header, pre, blocks) in loops {
            let mut local: HashSet<u32> = blocks
                .iter()
                .flat_map(|&b| self.blocks[b].phis.iter().chain(&self.blocks[b].body).copied())
                .collect();
            let mut candidates = HashSet::new();
            let mut handle_roots = Vec::new();
            let mut store_roots = Vec::new();
            let mut sequence = Vec::new();
            let small_loop = blocks.len() <= 12;
            let is_binding_handle = |m: &Module, mut v: V| -> bool {
                for _ in 0..2 {
                    let V::Inst(id) = v else { return false };
                    match &m.insts[id as usize].op {
                        Op::Call(f, args) if m.funcs[*f as usize].name == "dx.op.annotateHandle" => {
                            let Some(&inner) = args.get(1) else { return false };
                            v = inner;
                        }
                        Op::Call(f, _) if m.funcs[*f as usize].name == "dx.op.createHandleFromBinding" => {
                            return true;
                        }
                        _ => return false,
                    }
                }
                false
            };
            let is_clamped_index = |m: &Module, v: V, local: &HashSet<u32>| -> bool {
                match v {
                    V::Const(_) => true,
                    V::Inst(id) if !local.contains(&id) => true,
                    V::Inst(id) => matches!(
                        &m.insts[id as usize].op,
                        Op::Call(f, args)
                            if m.funcs[*f as usize].name == "dx.op.binary.i32"
                                && args.first().and_then(|&a| m.int_value(a)) == Some(40)
                    ),
                    _ => false,
                }
            };
            for &block in &blocks {
                for &id in &self.blocks[block].body {
                    let op = &self.insts[id as usize].op;
                    if small_loop
                        && let Op::Call(f, args) = op
                        && self.funcs[*f as usize].name.starts_with("dx.op.textureStore.")
                    {
                        for &arg in args.iter().skip(2) {
                            if let V::Inst(i) = arg {
                                store_roots.push(i);
                            }
                        }
                        continue;
                    }
                    let (is_handle, allow) = match op {
                        Op::Call(f, args) => {
                            let name = self.funcs[*f as usize].name.as_str();
                            let handle = name == "dx.op.annotateHandle"
                                || name == "dx.op.createHandleFromBinding"
                                || (name == "dx.op.createHandleFromHeap"
                                    && args.len() == 4
                                    && self.int_value(args[3]) == Some(0)
                                    && (block == header || is_clamped_index(self, args[1], &local)));
                            let pure_call = (name == "dx.op.binary.i32"
                                && args.first().and_then(|&a| self.int_value(a)) == Some(40))
                                || (name.starts_with("dx.op.cbufferLoadLegacy.")
                                    && args.get(1).is_some_and(|&h| is_binding_handle(self, h)));
                            (handle, handle || pure_call)
                        }
                        Op::Bin(
                            Bin::Add
                            | Bin::Sub
                            | Bin::Mul
                            | Bin::Shl
                            | Bin::LShr
                            | Bin::AShr
                            | Bin::And
                            | Bin::Or
                            | Bin::Xor,
                            ..,
                        )
                        | Op::Cmp(..)
                        | Op::Select(..)
                        | Op::Cast(Cast::Bitcast | Cast::ZExt | Cast::SExt | Cast::Trunc, ..)
                        | Op::Extract(..) => (false, true),
                        _ => (false, false),
                    };
                    if !allow {
                        continue;
                    }
                    let mut invariant = true;
                    for_each_operand(op, |v| {
                        if let V::Inst(i) = v {
                            invariant &= !local.contains(&i);
                        }
                    });
                    if invariant {
                        candidates.insert(id);
                        sequence.push(id);
                        local.remove(&id);
                        if is_handle {
                            handle_roots.push(id);
                        }
                    }
                }
            }
            const MAX_HANDLES_PER_LOOP: usize = 24;
            const MAX_STORE_VALS_PER_LOOP: usize = 16;
            let mut needed = HashSet::new();
            for id in handle_roots.into_iter().take(MAX_HANDLES_PER_LOOP) {
                needed.insert(id);
            }
            if small_loop {
                let mut added_store = 0usize;
                for id in store_roots {
                    if candidates.contains(&id) && needed.insert(id) {
                        added_store += 1;
                        if added_store >= MAX_STORE_VALS_PER_LOOP {
                            break;
                        }
                    }
                }
            }
            for &id in sequence.iter().rev() {
                if needed.contains(&id) {
                    for_each_operand(&self.insts[id as usize].op, |v| {
                        if let V::Inst(i) = v {
                            needed.insert(i);
                        }
                    });
                }
            }
            needed.retain(|id| candidates.contains(id));
            if needed.is_empty() {
                continue;
            }
            let ordered: Vec<u32> = sequence.into_iter().filter(|id| needed.contains(id)).collect();
            moved += ordered.len();
            for block in blocks {
                self.blocks[block].body.retain(|id| !needed.contains(id));
            }
            self.blocks[pre].body.extend(ordered);
        }
        moved
    }

    fn merge_fallthrough_blocks(&mut self) -> bool {
        if self.blocks.is_empty() {
            return false;
        }
        let mut any_changed = false;
        let reached = self.reached();
        let mut pred_count = vec![0usize; self.blocks.len()];
        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            for &s in successors(blk.term).iter() {
                pred_count[s] += 1;
            }
        }
        let mut merged = vec![false; self.blocks.len()];
        for b in 0..self.blocks.len() {
            if !reached[b] || merged[b] {
                continue;
            }
            while let Some(Term::Br(s)) = self.blocks[b].term {
                if s == 0 || s == b || merged[s] || pred_count[s] != 1 || !self.blocks[s].phis.is_empty() {
                    break;
                }
                let s_body = std::mem::take(&mut self.blocks[s].body);
                let s_term = self.blocks[s].term.take();
                self.blocks[b].body.extend(s_body);
                self.blocks[b].term = s_term;
                for &succ in successors(s_term).iter() {
                    for &p in &self.blocks[succ].phis {
                        if let Op::Phi(incoming) = &mut self.insts[p as usize].op {
                            for (_, from) in incoming.iter_mut() {
                                if *from == s {
                                    *from = b;
                                }
                            }
                        }
                    }
                }
                pred_count[s] = 0;
                merged[s] = true;
                any_changed = true;
            }
        }
        any_changed
    }

    /// Per function: what a call of it does.
    pub(super) fn effects(&self) -> Vec<Effect> {
        self.funcs.iter().map(effect).collect()
    }

    /// The blocks reached from the entry.
    pub(super) fn reached(&self) -> Vec<bool> {
        let mut seen = vec![false; self.blocks.len()];
        if self.blocks.is_empty() {
            return seen;
        }
        let mut stack = vec![0usize];
        seen[0] = true;
        while let Some(b) = stack.pop() {
            for &s in successors(self.blocks[b].term).iter() {
                if !seen[s] {
                    seen[s] = true;
                    stack.push(s);
                }
            }
        }
        seen
    }

    fn dominator_tree(&self) -> Tree {
        let n = self.blocks.len();
        let succs = |b: usize| successors(self.blocks[b].term);
        // Reverse postorder, as `write` lays the blocks out.
        let mut seen = vec![false; n];
        let mut post = Vec::new();
        let mut stack = vec![(0usize, 0usize)];
        seen[0] = true;
        while let Some(top) = stack.last_mut() {
            let (b, k) = *top;
            top.1 += 1;
            match succs(b).get(k) {
                Some(&s) if !seen[s] => {
                    seen[s] = true;
                    stack.push((s, 0));
                }
                Some(_) => {}
                None => {
                    post.push(b);
                    stack.pop();
                }
            }
        }
        post.reverse();
        let order = post;
        let mut number = vec![usize::MAX; n];
        for (k, &b) in order.iter().enumerate() {
            number[b] = k;
        }
        let mut preds = vec![Vec::new(); n];
        for &b in &order {
            for &s in succs(b).iter() {
                preds[s].push(b);
            }
        }
        // Immediate dominators (Cooper, Harvey and Kennedy's iteration).
        let mut idom = vec![usize::MAX; n];
        idom[0] = 0;
        let mut changed = true;
        while changed {
            changed = false;
            for &b in &order[1..] {
                let mut new = usize::MAX;
                for &p in &preds[b] {
                    if idom[p] == usize::MAX {
                        continue;
                    }
                    if new == usize::MAX {
                        new = p;
                        continue;
                    }
                    let (mut x, mut y) = (p, new);
                    while x != y {
                        while number[x] > number[y] {
                            x = idom[x];
                        }
                        while number[y] > number[x] {
                            y = idom[y];
                        }
                    }
                    new = x;
                }
                if idom[b] != new {
                    idom[b] = new;
                    changed = true;
                }
            }
        }
        let mut children = vec![Vec::new(); n];
        for &b in &order[1..] {
            children[idom[b]].push(b);
        }
        Tree {
            order,
            children,
            preds,
        }
    }

    /// Notes that `v` (an i1) is `holds` in the block being walked, and what
    /// follows from it for the values `v` was made of.
    fn learn(&self, v: V, holds: bool, facts: &mut Facts, learned: &mut Learned, depth: u32) {
        let V::Inst(i) = v else { return };
        if facts.bits.contains_key(&v) {
            return;
        }
        facts.bits.insert(v, holds);
        learned.bits.push(v);
        if depth == 0 {
            return;
        }
        match self.insts[i as usize].op {
            // Both terms of an `and` that holds hold; neither of an `or`
            // that does not.
            Op::Bin(Bin::And, a, b) if holds => {
                self.learn(a, true, facts, learned, depth - 1);
                self.learn(b, true, facts, learned, depth - 1);
            }
            Op::Bin(Bin::Or, a, b) if !holds => {
                self.learn(a, false, facts, learned, depth - 1);
                self.learn(b, false, facts, learned, depth - 1);
            }
            Op::Bin(Bin::Xor, a, b) => {
                let (x, k) = match (self.int_k(a), self.int_k(b)) {
                    (None, Some((1, k))) => (a, k),
                    (Some((1, k)), None) => (b, k),
                    _ => return,
                };
                self.learn(x, holds != (k != 0), facts, learned, depth - 1);
            }
            // The opposite comparison of the same operands.
            Op::Cmp(p, a, b) => {
                let key = (opposite(p), a, b);
                if let std::collections::hash_map::Entry::Vacant(e) = facts.compares.entry(key) {
                    e.insert(!holds);
                    learned.compares.push(key);
                }
            }
            _ => {}
        }
    }

    fn int_bits(&self, ty: Ty) -> Option<u32> {
        match self.types[ty.0 as usize] {
            TypeDef::Int(bits) => Some(bits),
            _ => None,
        }
    }

    /// An integer constant's width and value (the bits of that width).
    fn int_k(&self, v: V) -> Option<(u32, u64)> {
        let V::Const(i) = v else { return None };
        let (ty, Const::Int(x)) = &self.consts[i as usize] else {
            return None;
        };
        let bits = self.int_bits(*ty)?;
        Some((bits, *x as u64 & mask(bits)))
    }

    pub(crate) fn float_k(&self, v: V) -> Option<f32> {
        let (v, cast) = match v {
            V::Inst(i) => match self.insts[i as usize].op {
                Op::Cast(Cast::Bitcast, x) => (x, true),
                _ => return None,
            },
            _ => (v, false),
        };
        let V::Const(i) = v else { return None };
        match &self.consts[i as usize].1 {
            Const::Float(bits) if !cast => Some(f32::from_bits(*bits)),
            Const::Int(_) if cast => {
                let (bits, x) = self.int_k(v)?;
                (bits == 32).then_some(f32::from_bits(x as u32))
            }
            _ => None,
        }
    }

    pub(crate) fn bounded(&self, v: V, depth: u32) -> Option<f32> {
        self.bounded_inner(v, depth, &[])
    }

    fn bounded_inner(&self, v: V, depth: u32, seen_phis: &[u32]) -> Option<f32> {
        if let Some(k) = self.float_k(v) {
            return k.is_finite().then(|| k.abs().max(1e-30).log2().ceil());
        }
        let V::Inst(i) = v else { return None };
        let depth = depth.checked_sub(1)?;
        let of_ne = |v: V| self.bounded_inner(v, depth, seen_phis);
        let of = |v: V| self.bounded_inner(v, depth, &[]);
        let held = |b: f32| (b < 126.0).then_some(b);
        let ty = self.insts[i as usize].ty;
        if self.types[ty.0 as usize] != TypeDef::Float {
            return None;
        }
        match &self.insts[i as usize].op {
            Op::Cast(Cast::UiToFp | Cast::SiToFp, src) => {
                let bits = self.int_bits(self.type_of(*src))?;
                (bits < 126).then_some(bits as f32)
            }
            Op::Cast(Cast::Bitcast, x) => self.bounded_i32_bits_inner(*x, depth, seen_phis),
            Op::Bin(Bin::Mul, a, b) => held(of(*a)? + of(*b)?),
            Op::Bin(Bin::Sub, a, b) if self.float_k(*a) == Some(0.0) => of_ne(*b),
            Op::Bin(Bin::Add | Bin::Sub, a, b) => held(of(*a)?.max(of(*b)?) + 1.0),
            Op::Bin(Bin::SDiv, a, b) => {
                let ba = of(*a)?;
                if let Some(k) = self.float_k(*b).filter(|k| k.is_normal()) {
                    return held(ba - k.abs().log2().floor());
                }
                if let Some(lb) = self.pos_normal_lower_bound(*b, depth) {
                    return held(ba - lb.log2().floor());
                }
                None
            }
            Op::Select(_, a, b) => Some(of_ne(*a)?.max(of_ne(*b)?)),
            Op::Phi(inc) => {
                if seen_phis.contains(&i) {
                    return Some(-126.0);
                }
                if inc.is_empty() || seen_phis.len() >= 8 {
                    return None;
                }
                let mut next_seen = [0u32; 8];
                next_seen[..seen_phis.len()].copy_from_slice(seen_phis);
                next_seen[seen_phis.len()] = i;
                let next_slice = &next_seen[..=seen_phis.len()];
                let mut best: Option<f32> = None;
                let mut saw_non_self = false;
                for &(arg, _) in inc {
                    if arg == v || matches!(arg, V::Inst(id) if seen_phis.contains(&id)) {
                        continue;
                    }
                    saw_non_self = true;
                    let ba = self.bounded_inner(arg, depth, next_slice)?;
                    best = Some(best.map_or(ba, |cur| cur.max(ba)));
                }
                saw_non_self.then_some(best?)
            }
            Op::Extract(agg, lane) if *lane < 4 => {
                if let V::Inst(j) = *agg
                    && let Op::Call(f, _) = &self.insts[j as usize].op
                {
                    let name = self.funcs[*f as usize].name.as_str();
                    if name.starts_with("dx.op.sampleCmp") {
                        return Some(0.0);
                    }
                }
                None
            }
            Op::Call(func, args) => {
                let name = self.funcs[*func as usize].name.as_str();
                let (_, code) = self.int_k(*args.first()?)?;
                match (name, code, &args[1..]) {
                    ("dx.op.unary.f32", 7, [_]) => Some(0.0),
                    ("dx.op.unary.f32", 6, [x]) => of_ne(*x),
                    ("dx.op.unary.f32", 22 | 12 | 13, [x]) => of(*x).map(|_| 0.0),
                    ("dx.op.unary.f32", 21, [x]) => {
                        if self.is_negated_non_neg_bounded(*x, depth) {
                            Some(0.0)
                        } else {
                            of(*x).filter(|&b| b <= 6.0).map(|_| 64.0)
                        }
                    }
                    ("dx.op.unary.f32", 23, [x]) => {
                        (self.pos_normal_lower_bound(*x, depth).is_some() && of(*x).is_some())
                            .then_some(7.0)
                    }
                    ("dx.op.unary.f32", 24, [x]) => {
                        self.non_neg_bounded(*x, depth).map(|b| (b * 0.5).ceil().max(0.0))
                    }
                    ("dx.op.unary.f32", 25, [x]) => {
                        let lb = self.pos_normal_lower_bound(*x, depth)?;
                        held((-0.5 * lb.log2().floor()).ceil().max(0.0))
                    }
                    ("dx.op.unary.f32", 26..=29, [x]) => held(of(*x)? + 1.0),
                    ("dx.op.binary.f32", 35 | 36, [a, b]) => match (of_ne(*a), of_ne(*b)) {
                        (Some(x), Some(y)) => Some(x.max(y)),
                        _ => {
                            let other = if code == 35 { 36 } else { 35 };
                            let (inner, k) = if self.float_k(*b).is_some() {
                                (*a, *b)
                            } else {
                                (*b, *a)
                            };
                            let kb = of_ne(k)?;
                            if code == 36 && self.is_fabs_or_non_neg_unbounded(inner) {
                                return Some(kb);
                            }
                            let inner = self.peel_f32_bitcast(inner);
                            let V::Inst(j) = inner else { return None };
                            let Op::Call(inner_f, inner_args) = &self.insts[j as usize].op else {
                                return None;
                            };
                            if self.funcs[*inner_f as usize].name != "dx.op.binary.f32"
                                || inner_args.len() != 3
                            {
                                return None;
                            }
                            let (_, inner_code) = self.int_k(inner_args[0])?;
                            if inner_code != other {
                                return None;
                            }
                            let low = inner_args[1..]
                                .iter()
                                .find(|x| self.float_k(**x).is_some())?;
                            Some(kb.max(of_ne(*low)?))
                        }
                    },
                    ("dx.op.tertiary.f32", 46, [a, b, c]) => {
                        held((of(*a)? + of(*b)?).max(of(*c)?) + 1.0)
                    }
                    ("dx.op.waveReadLaneFirst.f32", 118, [x])
                    | ("dx.op.waveReadLaneAt.f32", 117, [x, _])
                    | ("dx.op.quadReadAcrossX.f32", 123, [x])
                    | ("dx.op.quadReadAcrossY.f32", 124, [x])
                    | ("dx.op.quadReadAcrossDiagonal.f32", 125, [x])
                    | ("dx.op.quadReadLaneAt.f32", 122, [x, _]) => of_ne(*x),
                    ("dx.op.waveActiveOp.f32", 119, [x, op_k, _])
                        if matches!(self.int_k(*op_k).map(|k| k.1), Some(2 | 3)) =>
                    {
                        of_ne(*x)
                    }
                    _ => None,
                }
            }
            _ => None,
        }
    }

    fn non_neg_not_nan(&self, v: V, depth: u32) -> bool {
        if let Some(k) = self.float_k(v) {
            return !k.is_nan() && k >= 0.0;
        }
        if self.non_neg_bounded(v, depth).is_some()
            || self.pos_normal_lower_bound(v, depth).is_some()
        {
            return true;
        }
        let V::Inst(i) = self.peel_f32_bitcast(v) else {
            return false;
        };
        match &self.insts[i as usize].op {
            Op::Call(f, args) if args.len() == 2 && self.funcs[*f as usize].name == "dx.op.unary.f32" => {
                self.int_k(args[0]).map(|k| k.1) == Some(7)
            }
            Op::Call(f, args) if args.len() == 3 && self.funcs[*f as usize].name == "dx.op.binary.f32" => {
                self.int_k(args[0]).map(|k| k.1) == Some(35)
                    && args[1..].iter().any(|&a| self.float_k(a).is_some_and(|k| !k.is_nan() && k >= 0.0))
            }
            _ => false,
        }
    }

    fn pos_normal_lower_bound(&self, v: V, depth: u32) -> Option<f32> {
        if let Some(k) = self.float_k(v) {
            return (k.is_normal() && k > 0.0).then_some(k);
        }
        let V::Inst(i) = v else { return None };
        let depth = depth.checked_sub(1)?;
        if self.types[self.insts[i as usize].ty.0 as usize] != TypeDef::Float {
            return None;
        }
        match &self.insts[i as usize].op {
            Op::Cast(Cast::Bitcast, x) => self.pos_normal_lower_bound_i32(*x, depth),
            Op::Select(_, a, b) => {
                Some(self.pos_normal_lower_bound(*a, depth)?.min(self.pos_normal_lower_bound(*b, depth)?))
            }
            Op::Bin(Bin::Add, a, b) => {
                if let Some(la) = self.pos_normal_lower_bound(*a, depth)
                    && self.non_neg_not_nan(*b, depth)
                {
                    return Some(la);
                }
                if let Some(lb) = self.pos_normal_lower_bound(*b, depth)
                    && self.non_neg_not_nan(*a, depth)
                {
                    return Some(lb);
                }
                None
            }
            Op::Bin(Bin::Mul, a, b) => {
                let prod = self.pos_normal_lower_bound(*a, depth)? * self.pos_normal_lower_bound(*b, depth)?;
                (prod.is_normal() && prod > 0.0).then_some(prod)
            }
            Op::Bin(Bin::SDiv, a, b) => {
                let la = self.pos_normal_lower_bound(*a, depth)?;
                let _lb = self.pos_normal_lower_bound(*b, depth)?;
                let bb = self.bounded(*b, depth)?;
                let q = la * 2.0f32.powf(-bb);
                (q.is_normal() && q > 0.0).then_some(q)
            }
            Op::Call(func, args) => {
                let name = self.funcs[*func as usize].name.as_str();
                let (_, code) = self.int_k(*args.first()?)?;
                match (name, code, &args[1..]) {
                    ("dx.op.binary.f32", 35, [a, b]) => {
                        match (
                            self.pos_normal_lower_bound(*a, depth),
                            self.pos_normal_lower_bound(*b, depth),
                        ) {
                            (Some(la), Some(lb)) => Some(la.max(lb)),
                            (Some(la), None) => Some(la),
                            (None, Some(lb)) => Some(lb),
                            (None, None) => None,
                        }
                    }
                    ("dx.op.binary.f32", 36, [a, b]) => Some(
                        self.pos_normal_lower_bound(*a, depth)?
                            .min(self.pos_normal_lower_bound(*b, depth)?),
                    ),
                    ("dx.op.tertiary.f32", 46, [a, b, c]) => {
                        let lc = self.pos_normal_lower_bound(*c, depth)?;
                        let prod_non_neg = (a == b && self.bounded(*a, depth).is_some())
                            || (self.non_neg_bounded(*a, depth).is_some()
                                && self.non_neg_bounded(*b, depth).is_some());
                        prod_non_neg.then_some(lc)
                    }
                    ("dx.op.unary.f32", 21, [x]) => {
                        let bx = self.bounded(*x, depth)?;
                        (bx <= 6.0).then(|| 2.0f32.powf(-(2.0f32.powf(bx).min(64.0))))
                    }
                    ("dx.op.unary.f32", 24, [x]) => {
                        let s = self.pos_normal_lower_bound(*x, depth)?.sqrt();
                        (s.is_normal() && s > 0.0).then_some(s)
                    }
                    ("dx.op.unary.f32", 25, [x]) => {
                        let _ = self.pos_normal_lower_bound(*x, depth)?;
                        let bx = self.bounded(*x, depth)?;
                        let lb = 2.0f32.powf(-0.5 * bx);
                        (lb.is_normal() && lb > 0.0).then_some(lb)
                    }
                    ("dx.op.waveReadLaneFirst.f32", 118, [x])
                    | ("dx.op.waveReadLaneAt.f32", 117, [x, _])
                    | ("dx.op.quadReadAcrossX.f32", 123, [x])
                    | ("dx.op.quadReadAcrossY.f32", 124, [x])
                    | ("dx.op.quadReadAcrossDiagonal.f32", 125, [x])
                    | ("dx.op.quadReadLaneAt.f32", 122, [x, _]) => {
                        self.pos_normal_lower_bound(*x, depth)
                    }
                    ("dx.op.waveActiveOp.f32", 119, [x, op_k, _])
                        if matches!(self.int_k(*op_k).map(|k| k.1), Some(2 | 3)) =>
                    {
                        self.pos_normal_lower_bound(*x, depth)
                    }
                    _ => None,
                }
            }
            _ => None,
        }
    }

    fn pos_normal_lower_bound_i32(&self, v: V, depth: u32) -> Option<f32> {
        if let Some((32, bits)) = self.int_k(v) {
            let k = f32::from_bits(bits as u32);
            return (k.is_normal() && k > 0.0).then_some(k);
        }
        let V::Inst(j) = v else { return None };
        let depth = depth.checked_sub(1)?;
        match &self.insts[j as usize].op {
            Op::Cast(Cast::Bitcast, y)
                if self.types[self.type_of(*y).0 as usize] == TypeDef::Float =>
            {
                self.pos_normal_lower_bound(*y, depth)
            }
            Op::Select(_, a, b) => Some(
                self.pos_normal_lower_bound_i32(*a, depth)?
                    .min(self.pos_normal_lower_bound_i32(*b, depth)?),
            ),
            Op::Call(func, args) => {
                let name = self.funcs[*func as usize].name.as_str();
                let (_, code) = self.int_k(*args.first()?)?;
                match (name, code, &args[1..]) {
                    ("dx.op.waveReadLaneFirst.i32", 118, [x])
                    | ("dx.op.waveReadLaneAt.i32", 117, [x, _])
                    | ("dx.op.quadReadAcrossX.i32", 123, [x])
                    | ("dx.op.quadReadAcrossY.i32", 124, [x])
                    | ("dx.op.quadReadAcrossDiagonal.i32", 125, [x])
                    | ("dx.op.quadReadLaneAt.i32", 122, [x, _]) => {
                        self.pos_normal_lower_bound_i32(*x, depth)
                    }
                    _ => None,
                }
            }
            _ => None,
        }
    }

    pub(crate) fn finite_normal_nonzero(&self, v: V, depth: u32) -> bool {
        self.finite_normal_nonzero_inner(v, depth, &[])
    }

    fn finite_normal_nonzero_inner(&self, v: V, depth: u32, seen_phis: &[u32]) -> bool {
        if let Some(k) = self.float_k(v) {
            return k.is_normal();
        }
        let V::Inst(i) = v else { return false };
        let Some(depth) = depth.checked_sub(1) else {
            return false;
        };
        if self.types[self.insts[i as usize].ty.0 as usize] != TypeDef::Float {
            return false;
        }
        match &self.insts[i as usize].op {
            Op::Cast(Cast::Bitcast, x) => self.finite_normal_nonzero_i32(*x, depth, seen_phis),
            Op::Select(_, a, b) => {
                self.finite_normal_nonzero_inner(*a, depth, seen_phis)
                    && self.finite_normal_nonzero_inner(*b, depth, seen_phis)
            }
            Op::Phi(inc) => {
                if seen_phis.contains(&i) {
                    return true;
                }
                if inc.is_empty() || seen_phis.len() >= 8 {
                    return false;
                }
                let mut next_seen = [0u32; 8];
                next_seen[..seen_phis.len()].copy_from_slice(seen_phis);
                next_seen[seen_phis.len()] = i;
                let next_slice = &next_seen[..=seen_phis.len()];
                let mut saw_non_self = false;
                for &(arg, _) in inc {
                    if arg == v || matches!(arg, V::Inst(id) if seen_phis.contains(&id)) {
                        continue;
                    }
                    saw_non_self = true;
                    if !self.finite_normal_nonzero_inner(arg, depth, next_slice) {
                        return false;
                    }
                }
                saw_non_self
            }
            Op::Bin(Bin::Sub, a, b) if self.float_k(*a) == Some(0.0) => {
                self.finite_normal_nonzero_inner(*b, depth, seen_phis)
            }
            Op::Call(func, args) => {
                let name = self.funcs[*func as usize].name.as_str();
                let Some((_, code)) = args.first().and_then(|&a| self.int_k(a)) else {
                    return false;
                };
                match (name, code, &args[1..]) {
                    ("dx.op.unary.f32", 6, [x]) => {
                        self.finite_normal_nonzero_inner(*x, depth, seen_phis)
                    }
                    ("dx.op.waveReadLaneFirst.f32", 118, [x])
                    | ("dx.op.waveReadLaneAt.f32", 117, [x, _])
                    | ("dx.op.quadReadAcrossX.f32", 123, [x])
                    | ("dx.op.quadReadAcrossY.f32", 124, [x])
                    | ("dx.op.quadReadAcrossDiagonal.f32", 125, [x])
                    | ("dx.op.quadReadLaneAt.f32", 122, [x, _]) => {
                        self.finite_normal_nonzero_inner(*x, depth, seen_phis)
                    }
                    _ => {
                        self.pos_normal_lower_bound(v, depth).is_some()
                            && self.bounded(v, depth).is_some()
                    }
                }
            }
            _ => {
                self.pos_normal_lower_bound(v, depth).is_some()
                    && self.bounded(v, depth).is_some()
            }
        }
    }

    fn finite_normal_nonzero_i32(&self, v: V, depth: u32, seen_phis: &[u32]) -> bool {
        if let Some((32, bits)) = self.int_k(v) {
            return f32::from_bits(bits as u32).is_normal();
        }
        let V::Inst(j) = v else { return false };
        let Some(depth) = depth.checked_sub(1) else {
            return false;
        };
        match &self.insts[j as usize].op {
            Op::Cast(Cast::Bitcast, y)
                if self.types[self.type_of(*y).0 as usize] == TypeDef::Float =>
            {
                self.finite_normal_nonzero_inner(*y, depth, seen_phis)
            }
            Op::Select(_, a, b) => {
                self.finite_normal_nonzero_i32(*a, depth, seen_phis)
                    && self.finite_normal_nonzero_i32(*b, depth, seen_phis)
            }
            Op::Phi(inc) => {
                if seen_phis.contains(&j) {
                    return true;
                }
                if inc.is_empty() || seen_phis.len() >= 8 {
                    return false;
                }
                let mut next_seen = [0u32; 8];
                next_seen[..seen_phis.len()].copy_from_slice(seen_phis);
                next_seen[seen_phis.len()] = j;
                let next_slice = &next_seen[..=seen_phis.len()];
                let mut saw_non_self = false;
                for &(arg, _) in inc {
                    if arg == v || matches!(arg, V::Inst(id) if seen_phis.contains(&id)) {
                        continue;
                    }
                    saw_non_self = true;
                    if !self.finite_normal_nonzero_i32(arg, depth, next_slice) {
                        return false;
                    }
                }
                saw_non_self
            }
            Op::Bin(Bin::And, a, b) => {
                let other = match (self.int_k(*a), self.int_k(*b)) {
                    (Some((32, m)), None) if (m as u32) == 0x7fff_ffff => Some(*b),
                    (None, Some((32, m))) if (m as u32) == 0x7fff_ffff => Some(*a),
                    _ => None,
                };
                other.is_some_and(|x| self.finite_normal_nonzero_i32(x, depth, seen_phis))
            }
            Op::Bin(Bin::Xor, a, b) => {
                let other = match (self.int_k(*a), self.int_k(*b)) {
                    (Some((32, m)), None) if matches!(m as u32, 0 | 0x8000_0000) => Some(*b),
                    (None, Some((32, m))) if matches!(m as u32, 0 | 0x8000_0000) => Some(*a),
                    _ => None,
                };
                other.is_some_and(|x| self.finite_normal_nonzero_i32(x, depth, seen_phis))
            }
            Op::Call(func, args) => {
                let name = self.funcs[*func as usize].name.as_str();
                let Some((_, code)) = args.first().and_then(|&a| self.int_k(a)) else {
                    return false;
                };
                match (name, code, &args[1..]) {
                    ("dx.op.waveReadLaneFirst.i32", 118, [x])
                    | ("dx.op.waveReadLaneAt.i32", 117, [x, _])
                    | ("dx.op.quadReadAcrossX.i32", 123, [x])
                    | ("dx.op.quadReadAcrossY.i32", 124, [x])
                    | ("dx.op.quadReadAcrossDiagonal.i32", 125, [x])
                    | ("dx.op.quadReadLaneAt.i32", 122, [x, _]) => {
                        self.finite_normal_nonzero_i32(*x, depth, seen_phis)
                    }
                    _ => false,
                }
            }
            _ => false,
        }
    }

    fn is_saturate(&self, v: V) -> bool {
        let V::Inst(i) = self.peel_f32_bitcast(v) else {
            return false;
        };
        matches!(
            &self.insts[i as usize].op,
            Op::Call(f, args)
                if args.len() == 2
                    && self.funcs[*f as usize].name == "dx.op.unary.f32"
                    && self.int_k(args[0]).map(|k| k.1) == Some(7)
        )
    }

    fn peel_f32_bitcast(&self, mut v: V) -> V {
        for _ in 0..4 {
            let V::Inst(i) = v else { break };
            if let Op::Cast(Cast::Bitcast, V::Inst(j)) = self.insts[i as usize].op
                && let Op::Cast(Cast::Bitcast, y) = self.insts[j as usize].op
                && self.types[self.type_of(y).0 as usize] == TypeDef::Float
            {
                v = y;
            } else {
                break;
            }
        }
        v
    }

    fn is_fabs_or_non_neg_unbounded(&self, v: V) -> bool {
        let V::Inst(i) = self.peel_f32_bitcast(v) else {
            return false;
        };
        match &self.insts[i as usize].op {
            Op::Call(f, args) if args.len() == 2 && self.funcs[*f as usize].name == "dx.op.unary.f32" => {
                matches!(self.int_k(args[0]).map(|k| k.1), Some(6 | 7))
            }
            Op::Call(f, args) if args.len() == 3 && self.funcs[*f as usize].name == "dx.op.binary.f32" => {
                self.int_k(args[0]).map(|k| k.1) == Some(35)
                    && args[1..].iter().any(|&a| self.float_k(a).is_some_and(|k| k.is_finite() && k >= 0.0))
            }
            _ => false,
        }
    }

    fn is_negated_non_neg_bounded(&self, v: V, depth: u32) -> bool {
        let V::Inst(i) = self.peel_f32_bitcast(v) else {
            return false;
        };
        match self.insts[i as usize].op {
            Op::Bin(Bin::Sub, a, b) if self.float_k(a) == Some(0.0) => {
                self.non_neg_bounded(b, depth).is_some()
            }
            _ => false,
        }
    }

    fn non_neg_bounded(&self, v: V, depth: u32) -> Option<f32> {
        self.non_neg_bounded_inner(v, depth, &[])
    }

    fn non_neg_bounded_inner(&self, v: V, depth: u32, seen_phis: &[u32]) -> Option<f32> {
        if let Some(k) = self.float_k(v) {
            return (k.is_finite() && k >= 0.0).then(|| k.max(1e-30).log2().ceil());
        }
        let V::Inst(i) = v else { return None };
        let depth = depth.checked_sub(1)?;
        let held = |b: f32| (b < 126.0).then_some(b);
        if self.types[self.insts[i as usize].ty.0 as usize] != TypeDef::Float {
            return None;
        }
        match &self.insts[i as usize].op {
            Op::Cast(Cast::UiToFp, src) => {
                let bits = self.int_bits(self.type_of(*src))?;
                (bits < 126).then_some(bits as f32)
            }
            Op::Cast(Cast::Bitcast, x) => self.non_neg_bounded_i32_bits(*x, depth, seen_phis),
            Op::Bin(Bin::Mul, a, b) if a == b => held(self.bounded(*a, depth)? * 2.0),
            Op::Bin(Bin::Mul, a, b) => {
                held(self.non_neg_bounded(*a, depth)? + self.non_neg_bounded(*b, depth)?)
            }
            Op::Bin(Bin::Add, a, b) => {
                held(self.non_neg_bounded(*a, depth)?.max(self.non_neg_bounded(*b, depth)?) + 1.0)
            }
            Op::Bin(Bin::SDiv, a, b) => {
                let ba = self.non_neg_bounded(*a, depth)?;
                let lb = self.pos_normal_lower_bound(*b, depth)?;
                held(ba - lb.log2().floor())
            }
            Op::Select(_, a, b) => Some(
                self.non_neg_bounded_inner(*a, depth, seen_phis)?
                    .max(self.non_neg_bounded_inner(*b, depth, seen_phis)?),
            ),
            Op::Phi(inc) => {
                if seen_phis.contains(&i) {
                    return Some(-126.0);
                }
                if inc.is_empty() || seen_phis.len() >= 8 {
                    return None;
                }
                let mut next_seen = [0u32; 8];
                next_seen[..seen_phis.len()].copy_from_slice(seen_phis);
                next_seen[seen_phis.len()] = i;
                let next_slice = &next_seen[..=seen_phis.len()];
                let mut best: Option<f32> = None;
                let mut saw_non_self = false;
                for &(arg, _) in inc {
                    if arg == v || matches!(arg, V::Inst(id) if seen_phis.contains(&id)) {
                        continue;
                    }
                    saw_non_self = true;
                    let ba = self.non_neg_bounded_inner(arg, depth, next_slice)?;
                    best = Some(best.map_or(ba, |cur| cur.max(ba)));
                }
                saw_non_self.then_some(best?)
            }
            Op::Extract(agg, lane) if *lane < 4 => {
                if let V::Inst(j) = *agg
                    && let Op::Call(f, _) = &self.insts[j as usize].op
                    && self.funcs[*f as usize].name.starts_with("dx.op.sampleCmp")
                {
                    return Some(0.0);
                }
                None
            }
            Op::Call(func, args) => {
                let name = self.funcs[*func as usize].name.as_str();
                let (_, code) = self.int_k(*args.first()?)?;
                match (name, code, &args[1..]) {
                    ("dx.op.unary.f32", 7, [_]) => Some(0.0),
                    ("dx.op.unary.f32", 6, [x]) => self.bounded_inner(*x, depth, seen_phis),
                    ("dx.op.unary.f32", 21, [x]) => {
                        if self.is_negated_non_neg_bounded(*x, depth) {
                            Some(0.0)
                        } else {
                            self.bounded(*x, depth).filter(|&b| b <= 6.0).map(|_| 64.0)
                        }
                    }
                    ("dx.op.unary.f32", 24, [x]) => {
                        self.non_neg_bounded(*x, depth).map(|b| (b * 0.5).ceil().max(0.0))
                    }
                    ("dx.op.unary.f32", 25, [x]) => {
                        let lb = self.pos_normal_lower_bound(*x, depth)?;
                        held((-0.5 * lb.log2().floor()).ceil().max(0.0))
                    }
                    ("dx.op.binary.f32", 35, [a, b]) => {
                        let (ba, bb) = (
                            self.bounded_inner(*a, depth, seen_phis)?,
                            self.bounded_inner(*b, depth, seen_phis)?,
                        );
                        (self.non_neg_bounded_inner(*a, depth, seen_phis).is_some()
                            || self.non_neg_bounded_inner(*b, depth, seen_phis).is_some())
                        .then_some(ba.max(bb))
                    }
                    ("dx.op.binary.f32", 36, [a, b]) => {
                        if let (Some(ba), Some(bb)) = (
                            self.non_neg_bounded_inner(*a, depth, seen_phis),
                            self.non_neg_bounded_inner(*b, depth, seen_phis),
                        ) {
                            Some(ba.min(bb))
                        } else if let Some(k) =
                            self.float_k(*b).filter(|k| k.is_finite() && *k >= 0.0)
                            && self.is_fabs_or_non_neg_unbounded(*a)
                        {
                            Some(k.max(1e-30).log2().ceil())
                        } else if let Some(k) =
                            self.float_k(*a).filter(|k| k.is_finite() && *k >= 0.0)
                            && self.is_fabs_or_non_neg_unbounded(*b)
                        {
                            Some(k.max(1e-30).log2().ceil())
                        } else {
                            None
                        }
                    }
                    ("dx.op.tertiary.f32", 46, [a, b, c]) => {
                        let bc = self.non_neg_bounded(*c, depth)?;
                        let bp = if a == b {
                            self.bounded(*a, depth)? * 2.0
                        } else {
                            self.non_neg_bounded(*a, depth)? + self.non_neg_bounded(*b, depth)?
                        };
                        held(bp.max(bc) + 1.0)
                    }
                    ("dx.op.waveReadLaneFirst.f32", 118, [x])
                    | ("dx.op.waveReadLaneAt.f32", 117, [x, _])
                    | ("dx.op.quadReadAcrossX.f32", 123, [x])
                    | ("dx.op.quadReadAcrossY.f32", 124, [x])
                    | ("dx.op.quadReadAcrossDiagonal.f32", 125, [x])
                    | ("dx.op.quadReadLaneAt.f32", 122, [x, _]) => {
                        self.non_neg_bounded_inner(*x, depth, seen_phis)
                    }
                    ("dx.op.waveActiveOp.f32", 119, [x, op_k, _])
                        if matches!(self.int_k(*op_k).map(|k| k.1), Some(2 | 3)) =>
                    {
                        self.non_neg_bounded_inner(*x, depth, seen_phis)
                    }
                    _ => None,
                }
            }
            _ => None,
        }
    }

    fn non_neg_bounded_i32_bits(&self, v: V, depth: u32, seen_phis: &[u32]) -> Option<f32> {
        if let Some((32, bits)) = self.int_k(v) {
            let k = f32::from_bits(bits as u32);
            return (k.is_finite() && k >= 0.0).then(|| k.max(1e-30).log2().ceil());
        }
        let V::Inst(j) = v else { return None };
        let depth = depth.checked_sub(1)?;
        match &self.insts[j as usize].op {
            Op::Cast(Cast::Bitcast, y)
                if self.types[self.type_of(*y).0 as usize] == TypeDef::Float =>
            {
                self.non_neg_bounded_inner(*y, depth, seen_phis)
            }
            Op::Select(_, a, b) => Some(
                self.non_neg_bounded_i32_bits(*a, depth, seen_phis)?
                    .max(self.non_neg_bounded_i32_bits(*b, depth, seen_phis)?),
            ),
            Op::Phi(inc) => {
                if seen_phis.contains(&j) {
                    return Some(-126.0);
                }
                if inc.is_empty() || seen_phis.len() >= 8 {
                    return None;
                }
                let mut next_seen = [0u32; 8];
                next_seen[..seen_phis.len()].copy_from_slice(seen_phis);
                next_seen[seen_phis.len()] = j;
                let next_slice = &next_seen[..=seen_phis.len()];
                let mut best: Option<f32> = None;
                let mut saw_non_self = false;
                for &(arg, _) in inc {
                    if arg == v || matches!(arg, V::Inst(id) if seen_phis.contains(&id)) {
                        continue;
                    }
                    saw_non_self = true;
                    let ba = self.non_neg_bounded_i32_bits(arg, depth, next_slice)?;
                    best = Some(best.map_or(ba, |cur| cur.max(ba)));
                }
                saw_non_self.then_some(best?)
            }
            Op::Bin(Bin::And, a, b) => {
                let (other, m) = match (self.int_k(*a), self.int_k(*b)) {
                    (Some((32, m)), None) => (*b, m as u32),
                    (None, Some((32, m))) => (*a, m as u32),
                    _ => return None,
                };
                if m & 0x8000_0000 != 0 {
                    return None;
                }
                let exp_bits = (m & 0x7f80_0000) >> 23;
                let mask_bound = (exp_bits < 255).then(|| ((exp_bits as i32) - 126) as f32);
                let inner_bound = self.bounded_i32_bits_inner(other, depth, seen_phis);
                match (mask_bound, inner_bound) {
                    (Some(mb), Some(ib)) => Some(mb.min(ib)),
                    (Some(mb), None) => Some(mb),
                    (None, Some(ib)) => Some(ib),
                    (None, None) => None,
                }
            }
            _ => None,
        }
    }

    fn bounded_i32_bits_inner(&self, v: V, depth: u32, seen_phis: &[u32]) -> Option<f32> {
        if let Some((32, bits)) = self.int_k(v) {
            let k = f32::from_bits(bits as u32);
            return k.is_finite().then(|| k.abs().max(1e-30).log2().ceil());
        }
        let V::Inst(j) = v else { return None };
        let depth = depth.checked_sub(1)?;
        match &self.insts[j as usize].op {
            Op::Cast(Cast::Bitcast, y)
                if self.types[self.type_of(*y).0 as usize] == TypeDef::Float =>
            {
                self.bounded_inner(*y, depth, seen_phis)
            }
            Op::Select(_, a, b) => Some(
                self.bounded_i32_bits_inner(*a, depth, seen_phis)?
                    .max(self.bounded_i32_bits_inner(*b, depth, seen_phis)?),
            ),
            Op::Phi(inc) => {
                if seen_phis.contains(&j) {
                    return Some(-126.0);
                }
                if inc.is_empty() || seen_phis.len() >= 8 {
                    return None;
                }
                let mut next_seen = [0u32; 8];
                next_seen[..seen_phis.len()].copy_from_slice(seen_phis);
                next_seen[seen_phis.len()] = j;
                let next_slice = &next_seen[..=seen_phis.len()];
                let mut best: Option<f32> = None;
                let mut saw_non_self = false;
                for &(arg, _) in inc {
                    if arg == v || matches!(arg, V::Inst(id) if seen_phis.contains(&id)) {
                        continue;
                    }
                    saw_non_self = true;
                    let ba = self.bounded_i32_bits_inner(arg, depth, next_slice)?;
                    best = Some(best.map_or(ba, |cur| cur.max(ba)));
                }
                saw_non_self.then_some(best?)
            }
            Op::Bin(Bin::And, a, b) => {
                let (other, m) = match (self.int_k(*a), self.int_k(*b)) {
                    (Some((32, m)), None) => (*b, m as u32),
                    (None, Some((32, m))) => (*a, m as u32),
                    _ => return None,
                };
                let exp_bits = (m & 0x7f80_0000) >> 23;
                let mask_bound = (exp_bits < 255).then(|| ((exp_bits as i32) - 126) as f32);
                let inner_bound = self.bounded_i32_bits_inner(other, depth, seen_phis);
                match (mask_bound, inner_bound) {
                    (Some(mb), Some(ib)) => Some(mb.min(ib)),
                    (Some(mb), None) => Some(mb),
                    (None, Some(ib)) => Some(ib),
                    (None, None) => None,
                }
            }
            Op::Bin(Bin::Xor, a, b) => {
                let other = match (self.int_k(*a), self.int_k(*b)) {
                    (Some((32, m)), None) if matches!(m as u32, 0 | 0x8000_0000) => Some(*b),
                    (None, Some((32, m))) if matches!(m as u32, 0 | 0x8000_0000) => Some(*a),
                    _ => None,
                }?;
                self.bounded_i32_bits_inner(other, depth, seen_phis)
            }
            Op::Call(func, args) => {
                let name = self.funcs[*func as usize].name.as_str();
                let (_, code) = self.int_k(*args.first()?)?;
                match (name, code, &args[1..]) {
                    ("dx.op.waveReadLaneFirst.i32", 118, [x])
                    | ("dx.op.waveReadLaneAt.i32", 117, [x, _])
                    | ("dx.op.quadReadAcrossX.i32", 123, [x])
                    | ("dx.op.quadReadAcrossY.i32", 124, [x])
                    | ("dx.op.quadReadAcrossDiagonal.i32", 125, [x])
                    | ("dx.op.quadReadLaneAt.i32", 122, [x, _]) => {
                        self.bounded_i32_bits_inner(*x, depth, seen_phis)
                    }
                    _ => None,
                }
            }
            _ => None,
        }
    }

    /// The constant `x` of the integer type `ty`, kept sign-extended as
    /// [`Module::i32`] and [`Module::bool`] keep theirs.
    fn k(&mut self, ty: Ty, bits: u32, x: u64) -> V {
        self.int_const(ty, signed(bits, x & mask(bits)))
    }

    /// The value instruction `i` is known to have without it, if any: a
    /// constant or an earlier value. May instead give `i` simpler operands
    /// (`changed` says so).
    fn simplify(&mut self, i: u32, changed: &mut bool) -> Option<V> {
        let ty = self.insts[i as usize].ty;
        match self.insts[i as usize].op {
            Op::Bin(op, a, b) => {
                // Floats: `x + 0.0`, `x * 1.0` and the like are not `x` for
                // every `x` (a negative zero, a signalling NaN).
                let bits = self.int_bits(ty)?;
                let (ka, kb) = (self.int_k(a).map(|k| k.1), self.int_k(b).map(|k| k.1));
                let all = mask(bits);
                if let (Some(x), Some(y)) = (ka, kb) {
                    // A shift by the width or more and a division by zero
                    // have no defined result: left as they are.
                    let amount = u32::try_from(y).ok().filter(|&y| y < bits);
                    let r = match op {
                        Bin::Add => x.wrapping_add(y),
                        Bin::Sub => x.wrapping_sub(y),
                        Bin::Mul => x.wrapping_mul(y),
                        Bin::And => x & y,
                        Bin::Or => x | y,
                        Bin::Xor => x ^ y,
                        Bin::Shl => x << amount?,
                        Bin::LShr => x >> amount?,
                        Bin::AShr => (signed(bits, x) >> amount?) as u64,
                        Bin::UDiv if y != 0 => x / y,
                        Bin::URem if y != 0 => x % y,
                        _ => return None,
                    };
                    return Some(self.k(ty, bits, r));
                }
                match (op, ka, kb) {
                    (
                        Bin::Add | Bin::Sub | Bin::Or | Bin::Xor | Bin::Shl | Bin::LShr | Bin::AShr,
                        _,
                        Some(0),
                    ) => Some(a),
                    (Bin::Add | Bin::Or | Bin::Xor, Some(0), _) => Some(b),
                    (Bin::Mul | Bin::UDiv, _, Some(1)) => Some(a),
                    (Bin::Mul, Some(1), _) => Some(b),
                    (Bin::Mul | Bin::And, _, Some(0)) => Some(b),
                    (Bin::Mul | Bin::And, Some(0), _) => Some(a),
                    (Bin::And, _, Some(m)) if m == all => Some(a),
                    (Bin::And, Some(m), _) if m == all => Some(b),
                    (Bin::Or, _, Some(m)) if m == all => Some(b),
                    (Bin::Or, Some(m), _) if m == all => Some(a),
                    (Bin::And | Bin::Or, _, _) if a == b => Some(a),
                    (Bin::Xor, _, _) if a == b => Some(self.k(ty, bits, 0)),
                    (Bin::And | Bin::Or | Bin::Xor, None, Some(c2))
                    | (Bin::And | Bin::Or | Bin::Xor, Some(c2), None) => {
                        let (inner_v, c2) = if kb.is_some() { (a, c2) } else { (b, c2) };
                        let V::Inst(j) = inner_v else { return None };
                        let Op::Bin(op2, x, y) = self.insts[j as usize].op else {
                            return None;
                        };
                        if op2 != op {
                            return None;
                        }
                        let (base, c1) = match (self.int_k(x), self.int_k(y)) {
                            (None, Some((_, c1))) => (x, c1),
                            (Some((_, c1)), None) => (y, c1),
                            _ => return None,
                        };
                        let combined = match op {
                            Bin::And => c1 & c2,
                            Bin::Or => c1 | c2,
                            Bin::Xor => c1 ^ c2,
                            _ => unreachable!(),
                        };
                        if op == Bin::And && combined == 0 {
                            return Some(self.k(ty, bits, 0));
                        }
                        if op == Bin::Or && combined == all {
                            return Some(self.k(ty, bits, all));
                        }
                        if op == Bin::Xor && combined == 0 {
                            return Some(base);
                        }
                        if combined == c1 {
                            return Some(inner_v);
                        }
                        let kc = self.k(ty, bits, combined);
                        self.insts[i as usize].op = Op::Bin(op, base, kc);
                        *changed = true;
                        None
                    }
                    (Bin::And | Bin::Or, None, None) => {
                        let is_not = |u: V, target: V| -> bool {
                            let V::Inst(j) = u else { return false };
                            match self.insts[j as usize].op {
                                Op::Bin(Bin::Xor, x, y) => {
                                    (x == target && self.int_k(y).is_some_and(|k| k.1 == all))
                                        || (y == target && self.int_k(x).is_some_and(|k| k.1 == all))
                                }
                                _ => false,
                            }
                        };
                        if is_not(a, b) || is_not(b, a) {
                            return Some(self.k(ty, bits, if op == Bin::And { 0 } else { all }));
                        }
                        let contains_term = |u: V, target: V| -> bool {
                            let V::Inst(j) = u else { return false };
                            match self.insts[j as usize].op {
                                Op::Bin(op2, x, y) if op2 == op => x == target || y == target,
                                _ => false,
                            }
                        };
                        if contains_term(a, b) {
                            return Some(a);
                        }
                        if contains_term(b, a) {
                            return Some(b);
                        }
                        None
                    }
                    _ => None,
                }
            }
            Op::Cmp(p, a, b) if p <= pred::TRUE => {
                if let (Some(x), Some(y)) = (self.float_k(a), self.float_k(b)) {
                    let unordered = x.is_nan() || y.is_nan();
                    let holds = if unordered {
                        p & 8 != 0
                    } else {
                        (p & 1 != 0 && x == y) || (p & 2 != 0 && x > y) || (p & 4 != 0 && x < y)
                    };
                    return Some(self.bool(holds));
                }
                if self.is_saturate(a)
                    && let Some(k) = self.float_k(b).filter(|k| k.is_finite())
                {
                    if k < 0.0 {
                        return Some(self.bool(p & 2 != 0));
                    }
                    if k > 1.0 {
                        return Some(self.bool(p & 4 != 0));
                    }
                }
                if self.is_saturate(b)
                    && let Some(k) = self.float_k(a).filter(|k| k.is_finite())
                {
                    if k < 0.0 {
                        return Some(self.bool(p & 4 != 0));
                    }
                    if k > 1.0 {
                        return Some(self.bool(p & 2 != 0));
                    }
                }
                if self.pos_normal_lower_bound(a, 8).is_some()
                    && self.float_k(b).is_some_and(|k| k.is_finite() && k <= 0.0)
                {
                    return Some(self.bool(p & 2 != 0));
                }
                if self.pos_normal_lower_bound(b, 8).is_some()
                    && self.float_k(a).is_some_and(|k| k.is_finite() && k <= 0.0)
                {
                    return Some(self.bool(p & 4 != 0));
                }
                if (p == pred::OEQ || p == pred::UNE)
                    && ((self.float_k(b) == Some(0.0) && self.finite_normal_nonzero(a, 8))
                        || (self.float_k(a) == Some(0.0) && self.finite_normal_nonzero(b, 8)))
                {
                    return Some(self.bool(p == pred::UNE));
                }
                None
            }
            Op::Cmp(p, a, b) => {
                if !(pred::EQ..=pred::SLE).contains(&p) {
                    return None;
                }
                let holds = |x: u64, y: u64, bits: u32| {
                    let (sx, sy) = (signed(bits, x), signed(bits, y));
                    match p {
                        pred::EQ => x == y,
                        pred::NE => x != y,
                        pred::IUGT => x > y,
                        pred::IUGE => x >= y,
                        pred::IULT => x < y,
                        pred::IULE => x <= y,
                        pred::SGT => sx > sy,
                        pred::SGE => sx >= sy,
                        pred::SLT => sx < sy,
                        _ => sx <= sy,
                    }
                };
                if let (Some((bits, x)), Some((_, y))) = (self.int_k(a), self.int_k(b)) {
                    return Some(self.bool(holds(x, y, bits)));
                }
                if a == b {
                    return Some(self.bool(holds(0, 0, 32)));
                }
                // A bit widened and tested again is the bit.
                if p == pred::NE
                    && self.int_k(b).is_some_and(|k| k.1 == 0)
                    && let V::Inst(z) = a
                    && let Op::Cast(Cast::ZExt, x) = self.insts[z as usize].op
                    && self.type_of(x) == ty
                {
                    return Some(x);
                }
                None
            }
            Op::Select(c, mut t, mut f) => {
                if let Some((_, c)) = self.int_k(c) {
                    return Some(if c != 0 { t } else { f });
                }
                // Under the same condition an inner select is one of its
                // operands (two guarded writes of one register in a row).
                let mut inner = false;
                while let V::Inst(x) = t
                    && let Op::Select(c2, t2, _) = self.insts[x as usize].op
                    && c2 == c
                {
                    (t, inner) = (t2, true);
                }
                while let V::Inst(x) = f
                    && let Op::Select(c2, _, f2) = self.insts[x as usize].op
                    && c2 == c
                {
                    (f, inner) = (f2, true);
                }
                if t == f {
                    return Some(t);
                }
                if self.int_bits(ty) == Some(1) {
                    match (self.int_k(t).map(|k| k.1), self.int_k(f).map(|k| k.1)) {
                        (Some(1), Some(0)) => return Some(c),
                        (Some(0), Some(1)) => {
                            let yes = self.bool(true);
                            self.insts[i as usize].op = Op::Bin(Bin::Xor, c, yes);
                            *changed = true;
                            return None;
                        }
                        (None, Some(0)) => {
                            if t == c {
                                return Some(c);
                            }
                            self.insts[i as usize].op = Op::Bin(Bin::And, c, t);
                            *changed = true;
                            return None;
                        }
                        (Some(1), None) => {
                            if f == c {
                                return Some(c);
                            }
                            self.insts[i as usize].op = Op::Bin(Bin::Or, c, f);
                            *changed = true;
                            return None;
                        }
                        _ => {}
                    }
                }
                if self.types[ty.0 as usize] == TypeDef::Float
                    && self.float_k(t).is_some_and(|k| k.to_bits() == 0)
                    && let V::Inst(m_id) = f
                    && let Op::Bin(Bin::Mul, a, b) = self.insts[m_id as usize].op
                    && let V::Inst(cmp_id) = c
                    && let Op::Cmp(pred::OEQ, lhs, rhs) = self.insts[cmp_id as usize].op
                {
                    let asked = if self.float_k(rhs) == Some(0.0) {
                        Some(lhs)
                    } else if self.float_k(lhs) == Some(0.0) {
                        Some(rhs)
                    } else {
                        None
                    };
                    if let Some(asked) = asked {
                        let tested = self.legacy_mul_zero_test_mask(asked, a, b);
                        if tested != 0 {
                            if (self.float_k(a) == Some(0.0) && (tested & 1 != 0))
                                || (self.float_k(b) == Some(0.0) && (tested & 2 != 0))
                            {
                                return Some(t);
                            }
                            if a == b
                                || self.finite_normal_nonzero(a, 12)
                                || self.finite_normal_nonzero(b, 12)
                                || (self.bounded(a, 12).is_some() && self.bounded(b, 12).is_some())
                            {
                                return Some(f);
                            }
                        }
                    }
                }
                if inner {
                    self.insts[i as usize].op = Op::Select(c, t, f);
                    *changed = true;
                }
                None
            }
            Op::Cast(op, x) => {
                let from = self.type_of(x);
                let through = match x {
                    V::Inst(y) => match self.insts[y as usize].op {
                        Op::Cast(op2, z) => Some((op2, z)),
                        _ => None,
                    },
                    _ => None,
                };
                match op {
                    Cast::Bitcast => {
                        if from == ty {
                            return Some(x);
                        }
                        // There and back: the bits are the same.
                        if let Some((Cast::Bitcast, z)) = through
                            && self.type_of(z) == ty
                        {
                            return Some(z);
                        }
                        let V::Const(c) = x else { return None };
                        let to_float = matches!(self.types[ty.0 as usize], TypeDef::Float);
                        match self.consts[c as usize].1 {
                            Const::Int(bits) if to_float && self.int_bits(from) == Some(32) => {
                                Some(self.f32(bits as u32))
                            }
                            Const::Float(bits) if self.int_bits(ty) == Some(32) => {
                                Some(self.int_const(ty, i64::from(bits as i32)))
                            }
                            _ => None,
                        }
                    }
                    Cast::ZExt | Cast::SExt | Cast::Trunc => {
                        let to = self.int_bits(ty)?;
                        if let Some((bits, k)) = self.int_k(x) {
                            let k = if op == Cast::SExt {
                                signed(bits, k) as u64
                            } else {
                                k
                            };
                            return Some(self.k(ty, to, k));
                        }
                        // Widened and narrowed again.
                        if op == Cast::Trunc
                            && let Some((Cast::ZExt | Cast::SExt, z)) = through
                            && self.type_of(z) == ty
                        {
                            return Some(z);
                        }
                        None
                    }
                    _ => None,
                }
            }
            Op::Call(func, ref args) => {
                let name = self.funcs[func as usize].name.as_str();
                let (_, code) = self.int_k(*args.first()?)?;
                match (name, code, &args[1..]) {
                    ("dx.op.unary.f32", 6, &[x]) => {
                        if let V::Inst(j) = x
                            && let Op::Call(f2, a2) = &self.insts[j as usize].op
                            && self.funcs[*f2 as usize].name == "dx.op.unary.f32"
                            && a2.len() == 2
                            && matches!(self.int_k(a2[0]).map(|k| k.1), Some(6 | 7))
                        {
                            Some(x)
                        } else {
                            None
                        }
                    }
                    ("dx.op.unary.f32", 7, &[x]) => {
                        if let V::Inst(j) = x
                            && let Op::Call(f2, a2) = &self.insts[j as usize].op
                            && self.funcs[*f2 as usize].name == "dx.op.unary.f32"
                            && a2.len() == 2
                            && self.int_k(a2[0]).map(|k| k.1) == Some(7)
                        {
                            Some(x)
                        } else {
                            None
                        }
                    }
                    ("dx.op.binary.f32", 35 | 36, &[a, b]) if a == b => Some(a),
                    _ => None,
                }
            }
            _ => None,
        }
    }

    fn strip_fabs(&self, v: V) -> V {
        if let V::Inst(i) = v
            && let Op::Call(f, args) = &self.insts[i as usize].op
            && self.funcs[*f as usize].name == "dx.op.unary.f32"
            && args.len() == 2
            && self.int_k(args[0]).map(|k| k.1) == Some(6)
        {
            return args[1];
        }
        v
    }

    fn legacy_mul_zero_test_mask(&self, asked: V, a: V, b: V) -> u8 {
        let base = self.strip_fabs(asked);
        let mut mask = 0u8;
        if base == a {
            mask |= 1;
        }
        if base == b {
            mask |= 2;
        }
        if mask != 0 {
            return mask;
        }
        if let V::Inst(i) = asked
            && let Op::Call(f, args) = &self.insts[i as usize].op
            && self.funcs[*f as usize].name == "dx.op.binary.f32"
            && args.len() == 3
            && self.int_k(args[0]).map(|k| k.1) == Some(36)
        {
            let non_neg = |u: V| {
                self.is_fabs_or_non_neg_unbounded(u)
                    || self.float_k(u).is_some_and(|k| k >= 0.0)
            };
            if non_neg(args[1]) && non_neg(args[2]) {
                let x = self.strip_fabs(args[1]);
                let y = self.strip_fabs(args[2]);
                if (x == a && y == b) || (x == b && y == a) {
                    return 3;
                }
            }
        }
        0
    }

    /// What kind of instruction `i` is for merging.
    fn class(&self, effects: &[Effect], i: u32) -> Effect {
        match &self.insts[i as usize].op {
            Op::Bin(..)
            | Op::Cast(..)
            | Op::Cmp(..)
            | Op::Select(..)
            | Op::Extract(..)
            | Op::Gep(..) => Effect::Pure,
            Op::Load(p) => {
                // A constant table reads the same whatever is stored.
                let base = match *p {
                    V::Inst(g) => match &self.insts[g as usize].op {
                        Op::Gep(_, base, _) => *base,
                        _ => *p,
                    },
                    _ => *p,
                };
                match base {
                    V::Global(g) if self.globals[g as usize].init.is_some() => Effect::Pure,
                    _ => Effect::Reads,
                }
            }
            Op::Store(..) | Op::AtomicRmw(..) | Op::CmpXchg(..) => Effect::Writes,
            Op::Phi(_) => Effect::Lanes,
            Op::Call(f, _) => effects[*f as usize],
        }
    }

    /// Whether the program holds a store to a buffer or an atomic (texture
    /// stores change no buffer).
    fn stores_to_buffers(&self) -> bool {
        self.blocks.iter().flat_map(|blk| &blk.body).any(|&i| {
            let Op::Call(f, _) = &self.insts[i as usize].op else {
                return false;
            };
            let name = self.funcs[*f as usize].name.as_str();
            let name = name.strip_prefix("dx.op.").unwrap_or(name);
            name.starts_with("bufferStore") || name.starts_with("rawBufferStore") || name.starts_with("atomic")
        })
    }

    /// [`FIXED`]: whether `i` reads a buffer the program cannot change:
    /// any buffer read where the program stores to none (`every`), else a
    /// read of one of the host's own tables, which no view of the title's
    /// lies in.
    fn fixed_read(&self, i: u32, every: bool) -> bool {
        let call = |v: V, name: &str| -> Option<&[V]> {
            let V::Inst(a) = v else { return None };
            let Op::Call(f, args) = &self.insts[a as usize].op else {
                return None;
            };
            (self.funcs[*f as usize].name == name).then_some(&args[..])
        };
        let Op::Call(f, args) = &self.insts[i as usize].op else {
            return false;
        };
        let name = self.funcs[*f as usize].name.as_str();
        let name = name.strip_prefix("dx.op.").unwrap_or(name);
        if !(name.starts_with("rawBufferLoad") || name.starts_with("bufferLoad")) {
            return false;
        }
        if every {
            return true;
        }
        // The handle's binding: (first, last, space, class), class 0 an SRV.
        let binding = || -> Option<bool> {
            let annotated = call(*args.get(1)?, "dx.op.annotateHandle")?;
            let made = call(*annotated.get(1)?, "dx.op.createHandleFromBinding")?;
            let V::Const(bind) = *made.get(1)? else {
                return None;
            };
            let Const::Aggregate(fields) = &self.consts[bind as usize].1 else {
                return None;
            };
            let field = |n: usize| match self.consts[*fields.get(n)? as usize].1 {
                Const::Int(x) => Some(x as u64 & 0xffff_ffff),
                _ => None,
            };
            let tables = [SLOT_TABLES, SLOT_SHIFTS, SLOT_STRIDES].map(u64::from);
            Some(tables.contains(&field(0)?) && field(2)? == u64::from(ROOT_CBV_SPACE) && field(3)? == 0)
        };
        binding().unwrap_or(false)
    }

    fn key(&self, i: u32) -> Option<Key> {
        let inst = &self.insts[i as usize];
        Some(match &inst.op {
            Op::Bin(op, a, b) => {
                // Integer sums, products and bit operations whichever way
                // round; float ones as written (which NaN an operation of
                // two NaNs gives is the hardware's choice by operand).
                let commutes = matches!(op, Bin::Add | Bin::Mul | Bin::And | Bin::Or | Bin::Xor)
                    && self.int_bits(inst.ty).is_some();
                let (a, b) = if commutes && b < a {
                    (*b, *a)
                } else {
                    (*a, *b)
                };
                Key::Bin(*op as u8, a, b)
            }
            Op::Cast(op, v) => Key::Cast(*op as u8, inst.ty, *v),
            Op::Cmp(p, a, b) => Key::Cmp(*p, *a, *b),
            Op::Select(c, t, f) => Key::Select(*c, *t, *f),
            Op::Extract(a, n) => Key::Extract(*a, *n),
            Op::Call(f, args) => Key::Call(*f, args.clone()),
            Op::Gep(ty, p, idx) => Key::Gep(*ty, *p, idx.clone()),
            Op::Load(p) => Key::Load(*p),
            _ => return None,
        })
    }

    /// [`FOLD`], [`REUSE`], [`FACTS`], [`LOADS`] and [`FIXED`]: one walk over the
    /// dominator tree. Returns whether anything changed.
    fn merge(&mut self, passes: u32) -> bool {
        if self.blocks.is_empty() {
            return false;
        }
        let effects = self.effects();
        let tree = self.dominator_tree();
        let fixed = (passes & FIXED != 0).then(|| !self.stores_to_buffers());
        let mut repl: Vec<Option<V>> = vec![None; self.insts.len()];
        let mut changed = false;
        // Joins of one value: until none is left (one gone can leave
        // another with one value).
        if passes & FOLD != 0 {
            let mut again = true;
            while again {
                again = false;
                for &b in &tree.order {
                    for &p in &self.blocks[b].phis {
                        if repl[p as usize].is_some() {
                            continue;
                        }
                        let Op::Phi(incoming) = &self.insts[p as usize].op else {
                            continue;
                        };
                        let mut one = None;
                        let mut same = true;
                        for &(v, _) in incoming {
                            let v = resolve(&repl, v);
                            if v == V::Inst(p) {
                                continue;
                            }
                            match one {
                                None => one = Some(v),
                                Some(o) if o == v => {}
                                Some(_) => same = false,
                            }
                        }
                        if let (true, Some(v)) = (same, one) {
                            repl[p as usize] = Some(v);
                            again = true;
                            changed = true;
                        }
                    }
                }
            }
        }
        // The values every path to the block being walked has computed
        // (those of the blocks above it in the tree, and its own so far).
        let mut known: HashMap<Key, V> = HashMap::new();
        // The reads of the block being walked since its last store.
        let mut read: HashMap<Key, V> = HashMap::new();
        let mut facts = Facts::default();
        let (yes, no) = (self.bool(true), self.bool(false));
        enum Step {
            Enter(usize),
            Leave(Vec<Key>, Learned),
        }
        let mut steps = vec![Step::Enter(0)];
        while let Some(step) = steps.pop() {
            let b = match step {
                Step::Enter(b) => b,
                Step::Leave(keys, learned) => {
                    for k in keys {
                        known.remove(&k);
                    }
                    for v in learned.bits {
                        facts.bits.remove(&v);
                    }
                    for k in learned.compares {
                        facts.compares.remove(&k);
                    }
                    continue;
                }
            };
            let mut added = Vec::new();
            // Reached from one block alone, by one side of its branch: the
            // condition is that side's, here and in every block below.
            let mut learned = Learned::default();
            if passes & FACTS != 0
                && let [p] = tree.preds[b][..]
                && let Some(Term::CondBr(c, t, f)) = self.blocks[p].term
                && t != f
            {
                self.learn(resolve(&repl, c), b == t, &mut facts, &mut learned, 8);
            }
            let known_bit = |facts: &Facts, v: V| match facts.bits.get(&v) {
                Some(true) => yes,
                Some(false) => no,
                None => v,
            };
            read.clear();
            // Two joins of the same values from the same blocks are one.
            if passes & REUSE != 0 && self.blocks[b].phis.len() > 1 {
                let mut joins: HashMap<Vec<(usize, V)>, V> = HashMap::new();
                for &p in &self.blocks[b].phis {
                    if repl[p as usize].is_some() {
                        continue;
                    }
                    let ty = self.insts[p as usize].ty;
                    let Op::Phi(incoming) = &self.insts[p as usize].op else {
                        continue;
                    };
                    let mut key: Vec<(usize, V)> = incoming
                        .iter()
                        .map(|&(v, from)| (from, resolve(&repl, v)))
                        .collect();
                    key.sort();
                    // The type too: an undefined value of one type is not
                    // that of another.
                    key.push((ty.0 as usize, V::Global(u32::MAX)));
                    match joins.get(&key) {
                        Some(&first) => {
                            repl[p as usize] = Some(first);
                            changed = true;
                        }
                        None => {
                            joins.insert(key, V::Inst(p));
                        }
                    }
                }
            }
            let body = std::mem::take(&mut self.blocks[b].body);
            let mut kept = Vec::with_capacity(body.len());
            for i in body {
                map_operands(&mut self.insts[i as usize].op, |v| {
                    let v = resolve(&repl, v);
                    let bit = known_bit(&facts, v);
                    changed |= bit != v;
                    bit
                });
                if let Op::Cmp(p, x, y) = self.insts[i as usize].op
                    && let Some(&holds) = facts.compares.get(&(p, x, y))
                {
                    repl[i as usize] = Some(if holds { yes } else { no });
                    changed = true;
                    continue;
                }
                if passes & FOLD != 0
                    && let Some(v) = self.simplify(i, &mut changed)
                {
                    repl[i as usize] = Some(v);
                    changed = true;
                    continue;
                }
                let class = self.class(&effects, i);
                let unchanging = match class {
                    Effect::Pure => passes & REUSE != 0,
                    Effect::Reads => fixed.is_some_and(|every| self.fixed_read(i, every)),
                    _ => false,
                };
                if unchanging && let Some(key) = self.key(i) {
                    if let Some(&first) = known.get(&key) {
                        repl[i as usize] = Some(first);
                        changed = true;
                        continue;
                    }
                    known.insert(key.clone(), V::Inst(i));
                    added.push(key);
                }
                // Reads of memory, and wave operations (the same lanes run
                // the whole block): the block's own earlier one.
                if passes & LOADS != 0
                    && matches!(class, Effect::Reads | Effect::Lanes)
                    && let Some(key) = self.key(i)
                {
                    if let Some(&first) = read.get(&key) {
                        repl[i as usize] = Some(first);
                        changed = true;
                        continue;
                    }
                    read.insert(key, V::Inst(i));
                }
                if class == Effect::Writes {
                    read.clear();
                }
                kept.push(i);
            }
            self.blocks[b].body = kept;
            if let Some(Term::CondBr(c, t, f)) = self.blocks[b].term {
                let c = known_bit(&facts, resolve(&repl, c));
                self.blocks[b].term = Some(Term::CondBr(c, t, f));
            }
            steps.push(Step::Leave(added, learned));
            for &c in tree.children[b].iter().rev() {
                steps.push(Step::Enter(c));
            }
        }
        if !changed {
            return false;
        }
        // Everything that read a replaced value reads its replacement
        // (joins read values from blocks walked after them).
        for blk in &mut self.blocks {
            blk.phis.retain(|&p| repl[p as usize].is_none());
            if let Some(Term::CondBr(c, t, f)) = blk.term {
                blk.term = Some(Term::CondBr(resolve(&repl, c), t, f));
            }
        }
        let (blocks, insts) = (&self.blocks, &mut self.insts);
        for blk in blocks {
            for &i in blk.phis.iter().chain(&blk.body) {
                map_operands(&mut insts[i as usize].op, |v| resolve(&repl, v));
            }
        }
        true
    }

    fn simplify_guarded_selects(&mut self) -> bool {
        if self.blocks.is_empty() {
            return false;
        }
        let effects = self.effects();
        let reached = self.reached();
        let n_insts = self.insts.len();
        let mut inst_block: Vec<Option<(usize, usize)>> = vec![None; n_insts];
        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            for (pos, &i) in blk.body.iter().enumerate() {
                inst_block[i as usize] = Some((b, pos));
            }
        }
        let is_pure_rewritable = |m: &Module, id: u32| -> bool {
            match &m.insts[id as usize].op {
                Op::Bin(op, ..) => !matches!(op, Bin::UDiv | Bin::SDiv | Bin::URem),
                Op::Cast(..) | Op::Cmp(..) | Op::Select(..) | Op::Extract(..) => true,
                Op::Call(f, _) => effects[*f as usize] == Effect::Pure,
                _ => false,
            }
        };
        let mut ext_observed = vec![false; n_insts];
        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            for &p in &blk.phis {
                for_each_operand(&self.insts[p as usize].op, |v| {
                    if let V::Inst(id) = v {
                        ext_observed[id as usize] = true;
                    }
                });
            }
            for &i in &blk.body {
                let pure = is_pure_rewritable(self, i);
                for_each_operand(&self.insts[i as usize].op, |v| {
                    if let V::Inst(id) = v
                        && (!pure || inst_block[id as usize].is_none_or(|(bb, _)| bb != b))
                    {
                        ext_observed[id as usize] = true;
                    }
                });
            }
            if let Some(Term::CondBr(c, ..)) = blk.term
                && let V::Inst(id) = c
            {
                ext_observed[id as usize] = true;
            }
        }

        const MAX_FACTS: usize = 24;
        fn expand_facts(m: &Module, g: V, want: bool, trues: &mut Vec<V>, falses: &mut Vec<V>) {
            let mut stack = vec![(g, want)];
            while let Some((v, w)) = stack.pop() {
                if trues.len() + falses.len() >= MAX_FACTS {
                    break;
                }
                let list = if w { &mut *trues } else { &mut *falses };
                if list.contains(&v) {
                    continue;
                }
                list.push(v);
                let V::Inst(id) = v else { continue };
                let ty = m.insts[id as usize].ty;
                match m.insts[id as usize].op {
                    Op::Bin(Bin::And, a, b) if w => {
                        stack.push((a, true));
                        stack.push((b, true));
                    }
                    Op::Bin(Bin::Or, a, b) if !w => {
                        stack.push((a, false));
                        stack.push((b, false));
                    }
                    Op::Bin(Bin::Xor, a, b) if m.int_bits(ty) == Some(1) => {
                        if m.int_k(a).is_some_and(|k| k.1 == 1) {
                            stack.push((b, !w));
                        } else if m.int_k(b).is_some_and(|k| k.1 == 1) {
                            stack.push((a, !w));
                        }
                    }
                    Op::Select(c, t, f) if m.int_bits(ty) == Some(1) => {
                        match (m.int_k(t).map(|k| k.1), m.int_k(f).map(|k| k.1)) {
                            (Some(0), None) if w => {
                                stack.push((c, false));
                                stack.push((f, true));
                            }
                            (None, Some(0)) if w => {
                                stack.push((c, true));
                                stack.push((t, true));
                            }
                            (Some(1), None) if !w => {
                                stack.push((c, false));
                                stack.push((f, false));
                            }
                            (None, Some(1)) if !w => {
                                stack.push((c, true));
                                stack.push((t, false));
                            }
                            _ => {}
                        }
                    }
                    _ => {}
                }
            }
        }

        fn eval_guard(m: &Module, v: V, trues: &[V], falses: &[V], depth: u32) -> Option<bool> {
            if trues.contains(&v) {
                return Some(true);
            }
            if falses.contains(&v) {
                return Some(false);
            }
            if let Some((1, k)) = m.int_k(v) {
                return Some(k != 0);
            }
            let depth = depth.checked_sub(1)?;
            let V::Inst(id) = v else { return None };
            let ty = m.insts[id as usize].ty;
            if m.int_bits(ty) != Some(1) {
                return None;
            }
            match m.insts[id as usize].op {
                Op::Bin(Bin::And, a, b) => {
                    let ea = eval_guard(m, a, trues, falses, depth);
                    if ea == Some(false) {
                        return Some(false);
                    }
                    let eb = eval_guard(m, b, trues, falses, depth);
                    match (ea, eb) {
                        (_, Some(false)) => Some(false),
                        (Some(true), Some(true)) => Some(true),
                        _ => None,
                    }
                }
                Op::Bin(Bin::Or, a, b) => {
                    let ea = eval_guard(m, a, trues, falses, depth);
                    if ea == Some(true) {
                        return Some(true);
                    }
                    let eb = eval_guard(m, b, trues, falses, depth);
                    match (ea, eb) {
                        (_, Some(true)) => Some(true),
                        (Some(false), Some(false)) => Some(false),
                        _ => None,
                    }
                }
                Op::Bin(Bin::Xor, a, b) => {
                    if m.int_k(a).is_some_and(|k| k.1 == 1) {
                        eval_guard(m, b, trues, falses, depth).map(|x| !x)
                    } else if m.int_k(b).is_some_and(|k| k.1 == 1) {
                        eval_guard(m, a, trues, falses, depth).map(|x| !x)
                    } else {
                        None
                    }
                }
                Op::Select(c, t, f) => {
                    if let Some(ec) = eval_guard(m, c, trues, falses, depth) {
                        return eval_guard(m, if ec { t } else { f }, trues, falses, depth);
                    }
                    match (m.int_k(t).map(|k| k.1), m.int_k(f).map(|k| k.1)) {
                        (Some(0), None) => {
                            if eval_guard(m, f, trues, falses, depth) == Some(false) {
                                Some(false)
                            } else {
                                None
                            }
                        }
                        (None, Some(0)) => {
                            if eval_guard(m, t, trues, falses, depth) == Some(false) {
                                Some(false)
                            } else {
                                None
                            }
                        }
                        (Some(1), None) => {
                            if eval_guard(m, f, trues, falses, depth) == Some(true) {
                                Some(true)
                            } else {
                                None
                            }
                        }
                        (None, Some(1)) => {
                            if eval_guard(m, t, trues, falses, depth) == Some(true) {
                                Some(true)
                            } else {
                                None
                            }
                        }
                        _ => None,
                    }
                }
                _ => None,
            }
        }

        #[derive(Clone, Default)]
        struct GuardSet {
            active: bool,
            trues: Vec<V>,
            falses: Vec<V>,
        }
        impl GuardSet {
            fn merge(&mut self, trues: &[V], falses: &[V]) {
                if !self.active {
                    self.active = true;
                    self.trues.extend_from_slice(trues);
                    self.falses.extend_from_slice(falses);
                } else {
                    if !self.trues.is_empty() {
                        self.trues.retain(|v| trues.contains(v));
                    }
                    if !self.falses.is_empty() {
                        self.falses.retain(|v| falses.contains(v));
                    }
                }
            }
        }

        let (yes, no) = (self.bool(true), self.bool(false));
        let mut changed = false;
        let mut obs: Vec<GuardSet> = Vec::new();
        let mut tmp_t: Vec<V> = Vec::with_capacity(MAX_FACTS);
        let mut tmp_f: Vec<V> = Vec::with_capacity(MAX_FACTS);
        let mut cond_rewrites: Vec<(u32, V)> = Vec::new();
        let mut arm_rewrites: Vec<(u32, usize, V)> = Vec::new();
        let mut op_rewrites: Vec<(u32, Vec<(V, V)>)> = Vec::new();

        for b in 0..self.blocks.len() {
            if !reached[b] {
                continue;
            }
            let body_len = self.blocks[b].body.len();
            if body_len == 0 {
                continue;
            }
            obs.clear();
            obs.resize_with(body_len, GuardSet::default);
            for (pos, &id) in self.blocks[b].body.iter().enumerate() {
                if ext_observed[id as usize] {
                    obs[pos].active = true;
                }
            }
            for pos in (0..body_len).rev() {
                if !obs[pos].active {
                    continue;
                }
                let u = self.blocks[b].body[pos];
                if !is_pure_rewritable(self, u) {
                    continue;
                }
                match self.insts[u as usize].op {
                    Op::Select(g, t, f) => {
                        let (base_t, base_f) = (obs[pos].trues.clone(), obs[pos].falses.clone());
                        if let V::Inst(gid) = g
                            && let Some((bb, gp)) = inst_block[gid as usize]
                            && bb == b
                        {
                            obs[gp].merge(&base_t, &base_f);
                        }
                        for (arm, want) in [(t, true), (f, false)] {
                            if let V::Inst(aid) = arm
                                && let Some((bb, ap)) = inst_block[aid as usize]
                                && bb == b
                            {
                                tmp_t.clear();
                                tmp_f.clear();
                                tmp_t.extend_from_slice(&base_t);
                                tmp_f.extend_from_slice(&base_f);
                                expand_facts(self, g, want, &mut tmp_t, &mut tmp_f);
                                obs[ap].merge(&tmp_t, &tmp_f);
                            }
                        }
                    }
                    _ => {
                        let (base_t, base_f) = (obs[pos].trues.clone(), obs[pos].falses.clone());
                        for_each_operand(&self.insts[u as usize].op, |v| {
                            if let V::Inst(id) = v
                                && let Some((bb, ip)) = inst_block[id as usize]
                                && bb == b
                            {
                                obs[ip].merge(&base_t, &base_f);
                            }
                        });
                    }
                }
            }

            cond_rewrites.clear();
            arm_rewrites.clear();
            op_rewrites.clear();
            for pos in 0..body_len {
                if !obs[pos].active {
                    continue;
                }
                let u = self.blocks[b].body[pos];
                if !is_pure_rewritable(self, u) {
                    continue;
                }
                let (trues, falses) = (&obs[pos].trues, &obs[pos].falses);
                if let Op::Select(g, t, f) = self.insts[u as usize].op {
                    if (!trues.is_empty() || !falses.is_empty())
                        && let Some(val) = eval_guard(self, g, trues, falses, 6)
                    {
                        let kv = if val { yes } else { no };
                        if g != kv {
                            cond_rewrites.push((u, kv));
                        }
                        continue;
                    }
                    for (arm_idx, (arm, want)) in [(t, true), (f, false)].into_iter().enumerate() {
                        let V::Inst(sid) = arm else { continue };
                        let Op::Select(g2, a, b2) = self.insts[sid as usize].op else {
                            continue;
                        };
                        tmp_t.clear();
                        tmp_f.clear();
                        tmp_t.extend_from_slice(trues);
                        tmp_f.extend_from_slice(falses);
                        expand_facts(self, g, want, &mut tmp_t, &mut tmp_f);
                        if let Some(val) = eval_guard(self, g2, &tmp_t, &tmp_f, 6) {
                            let repl = if val { a } else { b2 };
                            if repl != arm {
                                arm_rewrites.push((u, arm_idx, repl));
                            }
                        }
                    }
                } else if !trues.is_empty() || !falses.is_empty() {
                    let is_i1_bin = matches!(
                        self.insts[u as usize].op,
                        Op::Bin(Bin::And | Bin::Or | Bin::Xor, ..)
                    ) && self.int_bits(self.insts[u as usize].ty) == Some(1);
                    let mut pairs: Vec<(V, V)> = Vec::new();
                    for_each_operand(&self.insts[u as usize].op, |v| {
                        let V::Inst(sid) = v else { return };
                        if let Op::Select(g2, a, b2) = self.insts[sid as usize].op {
                            if let Some(val) = eval_guard(self, g2, trues, falses, 6) {
                                let repl = if val { a } else { b2 };
                                if repl != v && !pairs.iter().any(|&(o, _)| o == v) {
                                    pairs.push((v, repl));
                                }
                            }
                        } else if is_i1_bin
                            && let Some(val) = eval_guard(self, v, trues, falses, 4)
                        {
                            let repl = if val { yes } else { no };
                            if repl != v && !pairs.iter().any(|&(o, _)| o == v) {
                                pairs.push((v, repl));
                            }
                        }
                    });
                    if !pairs.is_empty() {
                        op_rewrites.push((u, pairs));
                    }
                }
            }

            for &(u, kv) in &cond_rewrites {
                if let Op::Select(ref mut gc, _, _) = self.insts[u as usize].op
                    && *gc != kv
                {
                    *gc = kv;
                    changed = true;
                }
            }
            for &(u, arm_idx, repl) in &arm_rewrites {
                if let Op::Select(_, ref mut rt, ref mut rf) = self.insts[u as usize].op {
                    let slot = if arm_idx == 0 { rt } else { rf };
                    if *slot != repl {
                        *slot = repl;
                        changed = true;
                    }
                }
            }
            for (u, pairs) in &op_rewrites {
                map_operands(&mut self.insts[*u as usize].op, |v| {
                    if let Some(&(_, repl)) = pairs.iter().find(|&&(old, _)| old == v) {
                        changed = true;
                        repl
                    } else {
                        v
                    }
                });
            }
        }
        changed
    }

    /// [`FOLD`]: a branch on a constant goes one way. The side not taken
    /// loses the branching block's values at its joins, and so do the joins
    /// of blocks that nothing reaches any more. Returns whether a branch
    /// changed.
    fn prune(&mut self) -> bool {
        let mut changed = false;
        for b in 0..self.blocks.len() {
            let Some(Term::CondBr(c, t, f)) = self.blocks[b].term else {
                continue;
            };
            // Both sides one block: two edges into it, left as they are.
            if t == f {
                continue;
            }
            let Some((_, k)) = self.int_k(c) else {
                continue;
            };
            let (taken, not) = if k != 0 { (t, f) } else { (f, t) };
            self.blocks[b].term = Some(Term::Br(taken));
            changed = true;
            for n in 0..self.blocks[not].phis.len() {
                let p = self.blocks[not].phis[n];
                if let Op::Phi(incoming) = &mut self.insts[p as usize].op {
                    incoming.retain(|&(_, from)| from != b);
                }
            }
        }
        if !changed {
            return false;
        }
        let reached = self.reached();
        let (blocks, insts) = (&self.blocks, &mut self.insts);
        for (_, blk) in blocks.iter().enumerate().filter(|(b, _)| reached[*b]) {
            for &p in &blk.phis {
                if let Op::Phi(incoming) = &mut insts[p as usize].op {
                    incoming.retain(|&(_, from)| reached[from]);
                }
            }
        }
        true
    }

    /// Whether instruction `i` must stay whatever reads it.
    fn has_effect(&self, effects: &[Effect], i: u32) -> bool {
        match &self.insts[i as usize].op {
            Op::Store(..) | Op::AtomicRmw(..) | Op::CmpXchg(..) => true,
            Op::Call(f, _) => effects[*f as usize] == Effect::Writes,
            _ => false,
        }
    }

    /// [`DEAD`]: keeps the instructions with an effect, the branch
    /// conditions, and what they read, transitively; the rest leave their
    /// blocks. Blocks no branch reaches are emptied (they are not written).
    fn drop_dead(&mut self) {
        let effects = self.effects();
        let reached = self.reached();
        let mut live = vec![false; self.insts.len()];
        let mut work: Vec<u32> = Vec::new();
        let mark = |live: &mut [bool], work: &mut Vec<u32>, v: V| {
            if let V::Inst(i) = v
                && !live[i as usize]
            {
                live[i as usize] = true;
                work.push(i);
            }
        };
        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            for &i in &blk.body {
                if self.has_effect(&effects, i) {
                    mark(&mut live, &mut work, V::Inst(i));
                }
            }
            if let Some(Term::CondBr(c, ..)) = blk.term {
                mark(&mut live, &mut work, c);
            }
        }
        while let Some(i) = work.pop() {
            for_each_operand(&self.insts[i as usize].op, |v| {
                mark(&mut live, &mut work, v)
            });
        }
        for (b, blk) in self.blocks.iter_mut().enumerate() {
            if reached[b] {
                blk.body.retain(|&i| live[i as usize]);
                blk.phis.retain(|&i| live[i as usize]);
            } else {
                blk.body.clear();
                blk.phis.clear();
            }
        }
        self.drop_unused_functions();
        self.drop_unused_tables();
    }

    fn known_trailing_zeros(&self, v: V, depth: u32) -> u32 {
        if let Some((32, k)) = self.int_k(v) {
            return (k as u32).trailing_zeros();
        }
        let V::Inst(i) = v else { return 0 };
        let Some(depth) = depth.checked_sub(1) else {
            return 0;
        };
        match self.insts[i as usize].op {
            Op::Bin(Bin::Shl, x, s) => {
                if let Some((_, sh)) = self.int_k(s)
                    && sh < 32
                {
                    (self.known_trailing_zeros(x, depth) + sh as u32).min(32)
                } else {
                    0
                }
            }
            Op::Bin(Bin::Mul, a, b) => {
                (self.known_trailing_zeros(a, depth) + self.known_trailing_zeros(b, depth)).min(32)
            }
            Op::Bin(Bin::Add | Bin::Sub | Bin::Or | Bin::Xor, a, b) => {
                self.known_trailing_zeros(a, depth)
                    .min(self.known_trailing_zeros(b, depth))
            }
            Op::Bin(Bin::And, a, b) => self
                .known_trailing_zeros(a, depth)
                .max(self.known_trailing_zeros(b, depth)),
            Op::Select(_, a, b) => self
                .known_trailing_zeros(a, depth)
                .min(self.known_trailing_zeros(b, depth)),
            _ => 0,
        }
    }

    fn decompose_byte_offset(&self, v: V) -> (Vec<V>, u32) {
        let mut terms: Vec<V> = Vec::new();
        let mut const_off = 0u32;
        let mut stack = vec![(v, 0u32)];
        while let Some((cur, depth)) = stack.pop() {
            if let Some((32, k)) = self.int_k(cur) {
                const_off = const_off.wrapping_add(k as u32);
                continue;
            }
            if depth < 8
                && let V::Inst(i) = cur
            {
                match self.insts[i as usize].op {
                    Op::Bin(Bin::Add, a, b) => {
                        stack.push((a, depth + 1));
                        stack.push((b, depth + 1));
                        continue;
                    }
                    Op::Bin(Bin::Or, a, b) => {
                        if let Some((32, k)) = self.int_k(b)
                            && (k as u32) < 16
                            && self.known_trailing_zeros(a, 6) >= 4
                        {
                            const_off = const_off.wrapping_add(k as u32);
                            stack.push((a, depth + 1));
                            continue;
                        }
                        if let Some((32, k)) = self.int_k(a)
                            && (k as u32) < 16
                            && self.known_trailing_zeros(b, 6) >= 4
                        {
                            const_off = const_off.wrapping_add(k as u32);
                            stack.push((b, depth + 1));
                            continue;
                        }
                    }
                    _ => {}
                }
            }
            terms.push(cur);
        }
        terms.sort_unstable();
        (terms, const_off)
    }

    fn is_readonly_uniform_raw_srv(&self, h: V) -> bool {
        let V::Inst(ann_id) = h else { return false };
        let Op::Call(f, args) = &self.insts[ann_id as usize].op else {
            return false;
        };
        if self.funcs[*f as usize].name != "dx.op.annotateHandle" || args.len() < 3 {
            return false;
        }
        let V::Const(props) = args[2] else {
            return false;
        };
        let Const::Aggregate(fields) = &self.consts[props as usize].1 else {
            return false;
        };
        let Some(Const::Int(kind)) = fields.first().map(|&c| &self.consts[c as usize].1) else {
            return false;
        };
        if (kind & 0xFF) != 11 || (kind & 0x1000) != 0 {
            return false;
        }
        let V::Inst(ch_id) = args[1] else {
            return false;
        };
        let Op::Call(cf, cargs) = &self.insts[ch_id as usize].op else {
            return false;
        };
        let cname = self.funcs[*cf as usize].name.as_str();
        if cname != "dx.op.createHandleFromHeap" && cname != "dx.op.createHandleFromBinding" {
            return false;
        }
        cargs
            .get(3)
            .and_then(|&nu| self.int_k(nu))
            .is_some_and(|(_, v)| v == 0)
    }

    pub(crate) fn coalesce_raw_loads_x4(&mut self) -> bool {
        if self.blocks.is_empty() {
            return false;
        }
        let effects = self.effects();
        let reached = self.reached();
        let mut only_ext0 = vec![true; self.insts.len()];
        let mut ext_users: HashMap<u32, Vec<u32>> = HashMap::new();
        for (b, blk) in self.blocks.iter().enumerate() {
            if !reached[b] {
                continue;
            }
            for &p in &blk.phis {
                for_each_operand(&self.insts[p as usize].op, |v| {
                    if let V::Inst(id) = v {
                        only_ext0[id as usize] = false;
                    }
                });
            }
            for &i in &blk.body {
                match self.insts[i as usize].op {
                    Op::Extract(V::Inst(src), 0) => {
                        ext_users.entry(src).or_default().push(i);
                    }
                    _ => {
                        for_each_operand(&self.insts[i as usize].op, |v| {
                            if let V::Inst(id) = v {
                                only_ext0[id as usize] = false;
                            }
                        });
                    }
                }
            }
            if let Some(Term::CondBr(V::Inst(id), ..)) = blk.term {
                only_ext0[id as usize] = false;
            }
        }
        let mask15 = self.i8(15);
        let align16 = self.i32(16);
        let mut changed = false;
        for b in 0..self.blocks.len() {
            if !reached[b] || self.blocks[b].body.len() < 4 {
                continue;
            }
            let pos_in_b: HashMap<u32, usize> = self.blocks[b]
                .body
                .iter()
                .enumerate()
                .map(|(p, &id)| (id, p))
                .collect();
            type GroupKey = (u32, V, Vec<V>, u32);
            let mut groups: HashMap<GroupKey, [Option<(usize, u32, V)>; 4]> = HashMap::new();
            let mut epoch = 0u32;
            for (pos, &id) in self.blocks[b].body.iter().enumerate() {
                if self.class(&effects, id) == Effect::Writes {
                    epoch += 1;
                    continue;
                }
                if !only_ext0[id as usize] || !ext_users.contains_key(&id) {
                    continue;
                }
                let Op::Call(f, args) = &self.insts[id as usize].op else {
                    continue;
                };
                if self.funcs[*f as usize].name != "dx.op.rawBufferLoad.f32" || args.len() != 6 {
                    continue;
                }
                if self.int_k(args[0]).map(|k| k.1) != Some(139)
                    || self.int_k(args[4]).map(|k| k.1) != Some(1)
                    || self.int_k(args[5]).map(|k| k.1) != Some(4)
                {
                    continue;
                }
                let (h, off) = (args[1], args[2]);
                if !self.is_readonly_uniform_raw_srv(h) {
                    continue;
                }
                let (terms, c_off) = self.decompose_byte_offset(off);
                let rem = c_off & 15;
                if rem & 3 != 0 {
                    continue;
                }
                let lane = (rem >> 2) as usize;
                let base_off = c_off & !15;
                if !terms.iter().all(|&t| self.known_trailing_zeros(t, 8) >= 4) {
                    continue;
                }
                let slot = groups.entry((epoch, h, terms, base_off)).or_insert([None; 4]);
                if slot[lane].is_none() {
                    slot[lane] = Some((pos, id, off));
                }
            }
            let mut to_remove: HashSet<u32> = HashSet::new();
            let mut move_before: Vec<(usize, u32)> = Vec::new();
            let mut groups_sorted: Vec<[Option<(usize, u32, V)>; 4]> = groups.into_values().collect();
            groups_sorted.sort_unstable_by_key(|g| {
                g.iter().flatten().map(|x| x.0).min().unwrap_or(usize::MAX)
            });
            for g in groups_sorted {
                let [Some((p0, id0, off0)), Some((p1, id1, _)), Some((p2, id2, _)), Some((p3, id3, _))] =
                    g
                else {
                    continue;
                };
                let min_pos = p0.min(p1).min(p2).min(p3);
                let max_pos = p0.max(p1).max(p2).max(p3);
                if max_pos - min_pos > 32 {
                    continue;
                }
                if p0 > min_pos {
                    let off0_ready = match off0 {
                        V::Inst(oi) => pos_in_b.get(&oi).is_none_or(|&op| op < min_pos),
                        _ => true,
                    };
                    if !off0_ready {
                        continue;
                    }
                    move_before.push((min_pos, id0));
                }
                if let Op::Call(_, ref mut args) = self.insts[id0 as usize].op {
                    args[4] = mask15;
                    args[5] = align16;
                }
                for (lane, old_id) in [(1u32, id1), (2u32, id2), (3u32, id3)] {
                    if let Some(users) = ext_users.get(&old_id) {
                        for &u in users {
                            self.insts[u as usize].op = Op::Extract(V::Inst(id0), lane);
                        }
                    }
                    to_remove.insert(old_id);
                }
                changed = true;
            }
            if !to_remove.is_empty() || !move_before.is_empty() {
                let mut moved: HashMap<usize, Vec<u32>> = HashMap::new();
                let mut moved_ids: HashSet<u32> = HashSet::new();
                for (target_pos, id0) in move_before {
                    moved.entry(target_pos).or_default().push(id0);
                    moved_ids.insert(id0);
                }
                let old_body = std::mem::take(&mut self.blocks[b].body);
                let mut new_body = Vec::with_capacity(old_body.len());
                for (pos, id) in old_body.into_iter().enumerate() {
                    if let Some(ms) = moved.get(&pos) {
                        new_body.extend_from_slice(ms);
                    }
                    if !to_remove.contains(&id) && !moved_ids.contains(&id) {
                        new_body.push(id);
                    }
                }
                self.blocks[b].body = new_body;
            }
        }
        changed
    }

    /// See [`Usage`]: over the blocks reached from the entry.
    pub(crate) fn usage(&self) -> Usage {
        let mut u = Usage::default();
        let reached = self.reached();
        let wide = |ty: Ty| self.types[ty.0 as usize] == TypeDef::Int(64);
        // The first field of a handle's annotation: its kind, with the UAV
        // bit; the second: the component type and count.
        let annotation = |h: V| -> Option<(i64, i64)> {
            let V::Inst(a) = h else { return None };
            let Op::Call(f, args) = &self.insts[a as usize].op else {
                return None;
            };
            if self.funcs[*f as usize].name != "dx.op.annotateHandle" {
                return None;
            }
            let V::Const(props) = *args.get(2)? else {
                return None;
            };
            let Const::Aggregate(fields) = &self.consts[props as usize].1 else {
                return None;
            };
            match (
                &self.consts[fields[0] as usize].1,
                &self.consts[fields[1] as usize].1,
            ) {
                (Const::Int(kind), Const::Int(components)) => Some((*kind, *components)),
                _ => None,
            }
        };
        for (_, blk) in self.blocks.iter().enumerate().filter(|(b, _)| reached[*b]) {
            for &i in blk.phis.iter().chain(&blk.body) {
                let inst = &self.insts[i as usize];
                u.int64 |= wide(inst.ty);
                for_each_operand(&inst.op, |v| u.int64 |= wide(self.type_of(v)));
                let Op::Call(f, args) = &inst.op else {
                    continue;
                };
                let name = self.funcs[*f as usize].name.as_str();
                let name = name.strip_prefix("dx.op.").unwrap_or(name);
                if name.starts_with("wave") || name.starts_with("quad") {
                    u.wave_ops = true;
                } else if name == "createHandleFromHeap" {
                    match args.get(2).and_then(|&s| self.int_k(s)) {
                        Some((_, 0)) => u.heap_views = true,
                        _ => u.heap_samplers = true,
                    }
                } else if name.starts_with("atomic") && name.ends_with(".i64") {
                    u.atomic64 = true;
                } else if name.starts_with("textureLoad") || name.starts_with("bufferLoad") {
                    u.typed_uav_loads |= args.get(1).and_then(|&h| annotation(h)).is_none_or(
                        |(kind, components)| kind & 0x1000 != 0 && components >> 8 & 0xff > 1,
                    );
                }
            }
        }
        u
    }

    /// A constant table no remaining load reads leaves the module (the
    /// validator refuses an internal declaration nothing uses). Shared
    /// memory stays declared whether it is read or not.
    fn drop_unused_tables(&mut self) {
        let mut used: Vec<bool> = self.globals.iter().map(|g| g.init.is_none()).collect();
        if used.iter().all(|&u| u) {
            return;
        }
        for blk in &self.blocks {
            for &i in blk.phis.iter().chain(&blk.body) {
                for_each_operand(&self.insts[i as usize].op, |v| {
                    if let V::Global(g) = v {
                        used[g as usize] = true;
                    }
                });
            }
        }
        for md in &self.mds {
            if let MdDef::Value(_, V::Global(g)) = md {
                used[*g as usize] = true;
            }
        }
        if used.iter().all(|&u| u) {
            return;
        }
        let mut new = vec![u32::MAX; used.len()];
        for (next, (old, _)) in used.iter().enumerate().filter(|u| *u.1).enumerate() {
            new[old] = next as u32;
        }
        let mut old = 0;
        self.globals.retain(|_| {
            old += 1;
            used[old - 1]
        });
        let renumber = |v: V| match v {
            V::Global(g) if used[g as usize] => V::Global(new[g as usize]),
            v => v,
        };
        for inst in &mut self.insts {
            map_operands(&mut inst.op, renumber);
        }
        for md in &mut self.mds {
            if let MdDef::Value(_, v) = md {
                *v = renumber(*v);
            }
        }
    }

    /// Declarations no remaining call names leave the module (the validator
    /// refuses an external function nothing uses); the others keep their
    /// order, so `main` stays function 0.
    fn drop_unused_functions(&mut self) {
        let mut used: Vec<bool> = self.funcs.iter().map(|f| f.body).collect();
        for blk in &self.blocks {
            for &i in blk.phis.iter().chain(&blk.body) {
                if let Op::Call(f, _) = self.insts[i as usize].op {
                    used[f as usize] = true;
                }
            }
        }
        for md in &self.mds {
            if let MdDef::Value(_, V::Func(f)) = md {
                used[*f as usize] = true;
            }
        }
        if used.iter().all(|&u| u) {
            return;
        }
        let mut new = vec![u32::MAX; used.len()];
        for (next, (old, _)) in used.iter().enumerate().filter(|u| *u.1).enumerate() {
            new[old] = next as u32;
        }
        let mut old = 0;
        self.funcs.retain(|_| {
            old += 1;
            used[old - 1]
        });
        self.func_ids = self
            .funcs
            .iter()
            .enumerate()
            .map(|(i, f)| (f.name.clone(), i as u32))
            .collect();
        // Instructions that left their block keep a stale number: nothing
        // reads them again.
        for inst in &mut self.insts {
            if let Op::Call(f, _) = &mut inst.op
                && used[*f as usize]
            {
                *f = new[*f as usize];
            }
        }
        for md in &mut self.mds {
            if let MdDef::Value(_, V::Func(f)) = md {
                *f = new[*f as usize];
            }
        }
    }

    pub(crate) fn fuse_exchanges(
        &mut self,
        sites: &mut Vec<ExchangeSite>,
        bank_slots: u32,
        slot_stride: u32,
    ) {
        if sites.len() < 2 || bank_slots < 2 || self.blocks.is_empty() {
            return;
        }
        let is_waiting_barrier = |m: &Module, inst_id: u32| -> bool {
            let Op::Call(f, args) = &m.insts[inst_id as usize].op else {
                return false;
            };
            if m.funcs[*f as usize].name != "dx.op.barrier" {
                return false;
            }
            args.get(1)
                .and_then(|&mode| m.int_k(mode))
                .is_some_and(|(_, mode)| mode & 1 != 0)
        };
        let effects = self.effects();
        let is_write = |m: &Module, id: u32| -> bool {
            match &m.insts[id as usize].op {
                Op::Store(..) | Op::AtomicRmw(..) | Op::CmpXchg(..) => true,
                Op::Call(f, _) => effects[*f as usize] == Effect::Writes,
                _ => false,
            }
        };
        let is_hoistable = |m: &Module, id: u32| -> bool {
            match &m.insts[id as usize].op {
                Op::Bin(..)
                | Op::Cast(..)
                | Op::Cmp(..)
                | Op::Select(..)
                | Op::Extract(..)
                | Op::Gep(..) => true,
                Op::Call(f, _) => matches!(effects[*f as usize], Effect::Pure | Effect::Lanes),
                _ => false,
            }
        };
        let is_speculative_hoistable = |m: &Module, id: u32| -> bool {
            match &m.insts[id as usize].op {
                Op::Bin(op, ..) => !matches!(op, Bin::UDiv | Bin::SDiv | Bin::URem),
                Op::Cast(..)
                | Op::Cmp(..)
                | Op::Select(..)
                | Op::Extract(..)
                | Op::Gep(..) => true,
                Op::Call(f, _) => matches!(effects[*f as usize], Effect::Pure | Effect::Lanes),
                _ => false,
            }
        };
        let exchange_post_ok = |m: &Module, post: &[u32], forbidden: &[&HashSet<u32>]| -> bool {
            post.iter().all(|&id| {
                let ok_op = match &m.insts[id as usize].op {
                    Op::Bin(..)
                    | Op::Gep(..)
                    | Op::Load(..)
                    | Op::Cast(..)
                    | Op::Cmp(..)
                    | Op::Select(..)
                    | Op::Extract(..) => true,
                    Op::Call(f, _) => matches!(effects[*f as usize], Effect::Pure | Effect::Lanes),
                    _ => false,
                };
                if !ok_op {
                    return false;
                }
                let mut ok = true;
                for_each_operand(&m.insts[id as usize].op, |v| {
                    if let V::Inst(x) = v && forbidden.iter().any(|s| s.contains(&x)) {
                        ok = false;
                    }
                });
                ok
            })
        };
        let mut dedup_repl: Vec<Option<V>> = vec![None; self.insts.len()];
        let mut dedup_any = false;
        let collect_slot_io = |m: &Module, pre: &[u32], post: &[u32]| -> Option<Vec<(u32, V, u32, u32)>> {
            if slot_stride != 2 {
                return None;
            }
            let stores: Vec<(u32, V)> = pre
                .iter()
                .filter_map(|&id| match m.insts[id as usize].op {
                    Op::Store(_, val) => Some((id, val)),
                    _ => None,
                })
                .collect();
            let loads: Vec<u32> = post
                .iter()
                .copied()
                .filter(|&id| matches!(m.insts[id as usize].op, Op::Load(_)))
                .collect();
            if stores.is_empty() || stores.len() * 2 != loads.len() {
                return None;
            }
            Some(
                stores
                    .into_iter()
                    .enumerate()
                    .map(|(k, (st_id, val))| (st_id, val, loads[2 * k], loads[2 * k + 1]))
                    .collect(),
            )
        };
        let mut by_block: HashMap<usize, Vec<usize>> = HashMap::new();
        for (idx, s) in sites.iter().enumerate() {
            if s.slots > 0 && is_waiting_barrier(self, s.sync_barrier) {
                by_block.entry(s.read_block).or_default().push(idx);
            }
        }
        let mut removed = vec![false; sites.len()];
        for (b, mut block_sites) in by_block {
            if block_sites.len() < 2 {
                continue;
            }
            let pos_map: HashMap<u32, usize> = self.blocks[b]
                .body
                .iter()
                .enumerate()
                .map(|(p, &id)| (id, p))
                .collect();
            block_sites.retain(|&idx| {
                let s = sites[idx];
                matches!(
                    (
                        pos_map.get(&s.bank_add),
                        pos_map.get(&s.sync_barrier),
                        pos_map.get(&s.release_barrier),
                    ),
                    (Some(&p0), Some(&p1), Some(&p2)) if p0 < p1 && p1 < p2
                )
            });
            block_sites.sort_by_key(|&idx| pos_map[&sites[idx].bank_add]);
            if block_sites.len() < 2 {
                continue;
            }
            let mut cur_idx = block_sites[0];
            for &nxt_idx in &block_sites[1..] {
                let a = sites[cur_idx];
                let bn = sites[nxt_idx];
                if a.slots + bn.slots > bank_slots {
                    cur_idx = nxt_idx;
                    continue;
                }
                let a_base = match self.insts[a.bank_add as usize].op {
                    Op::Bin(Bin::Add, base, _) => Some(base),
                    _ => None,
                };
                let b_base = match self.insts[bn.bank_add as usize].op {
                    Op::Bin(Bin::Add, base, _) => Some(base),
                    _ => None,
                };
                if a_base.is_none() || a_base != b_base {
                    cur_idx = nxt_idx;
                    continue;
                }
                let body = &self.blocks[b].body;
                let (
                    Some(a_start),
                    Some(a_sync),
                    Some(a_rel),
                    Some(b_start),
                    Some(b_sync),
                    Some(b_rel),
                ) = (
                    body.iter().position(|&id| id == a.bank_add),
                    body.iter().position(|&id| id == a.sync_barrier),
                    body.iter().position(|&id| id == a.release_barrier),
                    body.iter().position(|&id| id == bn.bank_add),
                    body.iter().position(|&id| id == bn.sync_barrier),
                    body.iter().position(|&id| id == bn.release_barrier),
                )
                else {
                    cur_idx = nxt_idx;
                    continue;
                };
                if !(a_start < a_sync
                    && a_sync < a_rel
                    && a_rel < b_start
                    && b_start < b_sync
                    && b_sync < b_rel)
                {
                    cur_idx = nxt_idx;
                    continue;
                }
                let mid = &body[a_rel + 1..b_start];
                let b_pre = &body[b_start + 1..b_sync];
                let b_post = &body[b_sync + 1..b_rel];
                if mid.iter().any(|&id| is_write(self, id)) {
                    cur_idx = nxt_idx;
                    continue;
                }
                let a_after_sync: HashSet<u32> = body[a_sync..=a_rel].iter().copied().collect();
                let mid_set: HashSet<u32> = mid.iter().copied().collect();
                if !exchange_post_ok(self, b_post, &[&a_after_sync, &mid_set]) {
                    cur_idx = nxt_idx;
                    continue;
                }
                let mut deps: HashSet<u32> = HashSet::new();
                let mut work: Vec<u32> = Vec::new();
                let mut can_fuse = true;
                for &id in b_pre {
                    if !matches!(
                        self.insts[id as usize].op,
                        Op::Bin(..) | Op::Gep(..) | Op::Store(..)
                    ) {
                        can_fuse = false;
                        break;
                    }
                    for_each_operand(&self.insts[id as usize].op, |v| {
                        if let V::Inst(x) = v {
                            if a_after_sync.contains(&x) {
                                can_fuse = false;
                            } else if mid_set.contains(&x) && deps.insert(x) {
                                work.push(x);
                            }
                        }
                    });
                }
                while can_fuse && let Some(id) = work.pop() {
                    if !is_hoistable(self, id) {
                        can_fuse = false;
                        break;
                    }
                    for_each_operand(&self.insts[id as usize].op, |v| {
                        if let V::Inst(x) = v {
                            if a_after_sync.contains(&x) {
                                can_fuse = false;
                            } else if mid_set.contains(&x) && deps.insert(x) {
                                work.push(x);
                            }
                        }
                    });
                }
                if !can_fuse {
                    cur_idx = nxt_idx;
                    continue;
                }
                let mut skip_insts: HashSet<u32> = HashSet::new();
                if let (Some(a_io), Some(b_io)) = (
                    collect_slot_io(self, &body[a_start + 1..a_sync], &body[a_sync + 1..a_rel]),
                    collect_slot_io(self, b_pre, b_post),
                ) {
                    for (b_st, b_val, b_lo, b_hi) in b_io {
                        if let Some(&(_, _, a_lo, a_hi)) =
                            a_io.iter().find(|&&(_, a_val, _, _)| a_val == b_val)
                        {
                            skip_insts.insert(b_st);
                            skip_insts.insert(b_lo);
                            skip_insts.insert(b_hi);
                            dedup_repl[b_lo as usize] = Some(V::Inst(a_lo));
                            dedup_repl[b_hi as usize] = Some(V::Inst(a_hi));
                            dedup_any = true;
                        }
                    }
                }
                let slot_off = self.i32(slot_stride * a.slots);
                self.insts[bn.bank_add as usize].op =
                    Op::Bin(Bin::Add, V::Inst(a.bank_add), slot_off);
                let mut fused = Vec::with_capacity(b_rel - a_start + 1);
                fused.extend_from_slice(&self.blocks[b].body[a_start..a_sync]);
                for &id in &self.blocks[b].body[a_rel + 1..b_start] {
                    if deps.contains(&id) {
                        fused.push(id);
                    }
                }
                fused.push(bn.bank_add);
                for &id in &self.blocks[b].body[b_start + 1..b_sync] {
                    if !skip_insts.contains(&id) {
                        fused.push(id);
                    }
                }
                fused.push(a.sync_barrier);
                fused.extend_from_slice(&self.blocks[b].body[a_sync + 1..a_rel]);
                for &id in &self.blocks[b].body[b_sync + 1..b_rel] {
                    if !skip_insts.contains(&id) {
                        fused.push(id);
                    }
                }
                fused.push(a.release_barrier);
                for &id in &self.blocks[b].body[a_rel + 1..b_start] {
                    if !deps.contains(&id) {
                        fused.push(id);
                    }
                }
                self.blocks[b].body.splice(a_start..=b_rel, fused);
                sites[cur_idx].slots += bn.slots;
                removed[nxt_idx] = true;
            }
        }
        let n_blocks = self.blocks.len();
        let mut pred_counts = vec![0usize; n_blocks];
        let mut sole_pred = vec![usize::MAX; n_blocks];
        for (b, blk) in self.blocks.iter().enumerate() {
            let mut seen_s = [usize::MAX; 2];
            for (k, &s) in successors(blk.term).iter().enumerate() {
                if k < 2 && !seen_s[..k].contains(&s) {
                    seen_s[k] = s;
                    pred_counts[s] += 1;
                    sole_pred[s] = b;
                }
            }
        }
        loop {
            let mut fused_cross = false;
            let mut first_in_block: HashMap<usize, (usize, usize)> = HashMap::new();
            let mut last_in_block: HashMap<usize, (usize, usize)> = HashMap::new();
            for (idx, s) in sites.iter().enumerate() {
                if removed[idx] || s.slots == 0 || !is_waiting_barrier(self, s.sync_barrier) {
                    continue;
                }
                let body = &self.blocks[s.read_block].body;
                let (Some(p0), Some(p1), Some(p2)) = (
                    body.iter().position(|&id| id == s.bank_add),
                    body.iter().position(|&id| id == s.sync_barrier),
                    body.iter().position(|&id| id == s.release_barrier),
                ) else {
                    continue;
                };
                if !(p0 < p1 && p1 < p2) {
                    continue;
                }
                first_in_block
                    .entry(s.read_block)
                    .and_modify(|e| {
                        if p0 < e.0 {
                            *e = (p0, idx);
                        }
                    })
                    .or_insert((p0, idx));
                last_in_block
                    .entry(s.read_block)
                    .and_modify(|e| {
                        if p0 > e.0 {
                            *e = (p0, idx);
                        }
                    })
                    .or_insert((p0, idx));
            }
            for succ in 0..n_blocks {
                if pred_counts[succ] != 1 || !self.blocks[succ].phis.is_empty() {
                    continue;
                }
                let b = sole_pred[succ];
                if b == succ {
                    continue;
                }
                let (Some(&(_, a_idx)), Some(&(_, b_idx))) =
                    (last_in_block.get(&b), first_in_block.get(&succ))
                else {
                    continue;
                };
                let a = sites[a_idx];
                let bn = sites[b_idx];
                if a.slots + bn.slots > bank_slots {
                    continue;
                }
                let a_base = match self.insts[a.bank_add as usize].op {
                    Op::Bin(Bin::Add, base, _) => Some(base),
                    _ => None,
                };
                let b_base = match self.insts[bn.bank_add as usize].op {
                    Op::Bin(Bin::Add, base, _) => Some(base),
                    _ => None,
                };
                if a_base.is_none() || a_base != b_base {
                    continue;
                }
                let b_body = &self.blocks[b].body;
                let s_body = &self.blocks[succ].body;
                let (
                    Some(a_start),
                    Some(a_sync),
                    Some(a_rel),
                    Some(b_start),
                    Some(b_sync),
                    Some(b_rel),
                ) = (
                    b_body.iter().position(|&id| id == a.bank_add),
                    b_body.iter().position(|&id| id == a.sync_barrier),
                    b_body.iter().position(|&id| id == a.release_barrier),
                    s_body.iter().position(|&id| id == bn.bank_add),
                    s_body.iter().position(|&id| id == bn.sync_barrier),
                    s_body.iter().position(|&id| id == bn.release_barrier),
                )
                else {
                    continue;
                };
                let b_tail = &b_body[a_rel + 1..];
                let s_pre = &s_body[..b_start];
                let b_pre = &s_body[b_start + 1..b_sync];
                let b_post = &s_body[b_sync + 1..b_rel];
                if b_tail.iter().any(|&id| is_write(self, id))
                    || s_pre.iter().any(|&id| is_write(self, id))
                {
                    continue;
                }
                let a_after_sync: HashSet<u32> = b_body[a_sync..=a_rel].iter().copied().collect();
                let b_tail_set: HashSet<u32> = b_tail.iter().copied().collect();
                let s_pre_set: HashSet<u32> = s_pre.iter().copied().collect();
                if !exchange_post_ok(self, b_post, &[&a_after_sync, &b_tail_set, &s_pre_set]) {
                    continue;
                }
                let mut deps_tail: HashSet<u32> = HashSet::new();
                let mut deps_succ: HashSet<u32> = HashSet::new();
                let mut work: Vec<u32> = Vec::new();
                let mut can_fuse = true;
                for &id in b_pre {
                    if !matches!(
                        self.insts[id as usize].op,
                        Op::Bin(..) | Op::Gep(..) | Op::Store(..)
                    ) {
                        can_fuse = false;
                        break;
                    }
                    for_each_operand(&self.insts[id as usize].op, |v| {
                        if let V::Inst(x) = v {
                            if a_after_sync.contains(&x) {
                                can_fuse = false;
                            } else if (b_tail_set.contains(&x) && deps_tail.insert(x))
                                || (s_pre_set.contains(&x) && deps_succ.insert(x))
                            {
                                work.push(x);
                            }
                        }
                    });
                }
                while can_fuse && let Some(id) = work.pop() {
                    if !is_speculative_hoistable(self, id) {
                        can_fuse = false;
                        break;
                    }
                    for_each_operand(&self.insts[id as usize].op, |v| {
                        if let V::Inst(x) = v {
                            if a_after_sync.contains(&x) {
                                can_fuse = false;
                            } else if (b_tail_set.contains(&x) && deps_tail.insert(x))
                                || (s_pre_set.contains(&x) && deps_succ.insert(x))
                            {
                                work.push(x);
                            }
                        }
                    });
                }
                if !can_fuse {
                    continue;
                }
                let mut skip_insts: HashSet<u32> = HashSet::new();
                if let (Some(a_io), Some(b_io)) = (
                    collect_slot_io(self, &b_body[a_start + 1..a_sync], &b_body[a_sync + 1..a_rel]),
                    collect_slot_io(self, b_pre, b_post),
                ) {
                    for (b_st, b_val, b_lo, b_hi) in b_io {
                        if let Some(&(_, _, a_lo, a_hi)) =
                            a_io.iter().find(|&&(_, a_val, _, _)| a_val == b_val)
                        {
                            skip_insts.insert(b_st);
                            skip_insts.insert(b_lo);
                            skip_insts.insert(b_hi);
                            dedup_repl[b_lo as usize] = Some(V::Inst(a_lo));
                            dedup_repl[b_hi as usize] = Some(V::Inst(a_hi));
                            dedup_any = true;
                        }
                    }
                }
                let slot_off = self.i32(slot_stride * a.slots);
                self.insts[bn.bank_add as usize].op =
                    Op::Bin(Bin::Add, V::Inst(a.bank_add), slot_off);
                let hoisted_tail: Vec<u32> = self.blocks[b].body[a_rel + 1..]
                    .iter()
                    .copied()
                    .filter(|id| deps_tail.contains(id))
                    .collect();
                let remain_tail: Vec<u32> = self.blocks[b].body[a_rel + 1..]
                    .iter()
                    .copied()
                    .filter(|id| !deps_tail.contains(id))
                    .collect();
                let hoisted_succ: Vec<u32> = self.blocks[succ].body[..b_start]
                    .iter()
                    .copied()
                    .filter(|id| deps_succ.contains(id))
                    .collect();
                let b_pre_kept: Vec<u32> = self.blocks[succ].body[b_start + 1..b_sync]
                    .iter()
                    .copied()
                    .filter(|id| !skip_insts.contains(id))
                    .collect();
                let b_post_kept: Vec<u32> = self.blocks[succ].body[b_sync + 1..b_rel]
                    .iter()
                    .copied()
                    .filter(|id| !skip_insts.contains(id))
                    .collect();
                let mut new_b = Vec::with_capacity(
                    self.blocks[b].body.len() + hoisted_succ.len() + b_pre_kept.len() + b_post_kept.len() + 1,
                );
                new_b.extend_from_slice(&self.blocks[b].body[..a_sync]);
                new_b.extend_from_slice(&hoisted_tail);
                new_b.extend_from_slice(&hoisted_succ);
                new_b.push(bn.bank_add);
                new_b.extend_from_slice(&b_pre_kept);
                new_b.push(a.sync_barrier);
                new_b.extend_from_slice(&self.blocks[b].body[a_sync + 1..a_rel]);
                new_b.extend_from_slice(&b_post_kept);
                new_b.push(a.release_barrier);
                new_b.extend_from_slice(&remain_tail);
                self.blocks[b].body = new_b;
                let mut new_succ = Vec::with_capacity(self.blocks[succ].body.len());
                for &id in &self.blocks[succ].body[..b_start] {
                    if !deps_succ.contains(&id) {
                        new_succ.push(id);
                    }
                }
                new_succ.extend_from_slice(&self.blocks[succ].body[b_rel + 1..]);
                self.blocks[succ].body = new_succ;
                sites[a_idx].slots += bn.slots;
                removed[b_idx] = true;
                fused_cross = true;
                break;
            }
            if !fused_cross {
                break;
            }
        }
        if dedup_any {
            for blk in &mut self.blocks {
                if let Some(Term::CondBr(c, t, f)) = blk.term {
                    blk.term = Some(Term::CondBr(resolve(&dedup_repl, c), t, f));
                }
            }
            let (blocks, insts) = (&self.blocks, &mut self.insts);
            for blk in blocks {
                for &i in blk.phis.iter().chain(&blk.body) {
                    map_operands(&mut insts[i as usize].op, |v| resolve(&dedup_repl, v));
                }
            }
        }
        if removed.iter().any(|&r| r) {
            let mut idx = 0;
            sites.retain(|_| {
                let keep = !removed[idx];
                idx += 1;
                keep
            });
        }
    }

    pub(crate) fn optimize_exchanges(
        &mut self,
        sites: &[ExchangeSite],
        num_banks: u32,
        bank_stride: u32,
        transient_barriers: &HashSet<u32>,
    ) {
        if sites.is_empty() || num_banks < 2 || self.blocks.is_empty() {
            return;
        }
        let is_waiting_barrier = |m: &Module, inst_id: u32| -> bool {
            let Op::Call(f, args) = &m.insts[inst_id as usize].op else {
                return false;
            };
            if m.funcs[*f as usize].name != "dx.op.barrier" {
                return false;
            }
            args.get(1)
                .and_then(|&mode| m.int_k(mode))
                .is_some_and(|(_, mode)| mode & 1 != 0)
        };
        if !sites.iter().all(|s| is_waiting_barrier(self, s.sync_barrier)) {
            return;
        }
        let mut site_by_add: HashMap<u32, usize> = HashMap::with_capacity(sites.len());
        let mut release_set: HashSet<u32> = HashSet::with_capacity(sites.len());
        for (idx, s) in sites.iter().enumerate() {
            site_by_add.insert(s.bank_add, idx);
            release_set.insert(s.release_barrier);
        }
        let mut adj: Vec<Vec<usize>> = vec![Vec::new(); sites.len()];
        let mut self_conflict = vec![false; sites.len()];
        let mut seen = vec![false; self.blocks.len()];
        let mut stack: Vec<usize> = Vec::new();
        for (idx, s) in sites.iter().enumerate() {
            let b0 = s.read_block;
            let Some(pos) = self.blocks[b0]
                .body
                .iter()
                .position(|&id| id == s.release_barrier)
            else {
                continue;
            };
            let mut add_edge = |other: usize| {
                if other == idx {
                    self_conflict[idx] = true;
                } else {
                    if !adj[idx].contains(&other) {
                        adj[idx].push(other);
                    }
                    if !adj[other].contains(&idx) {
                        adj[other].push(idx);
                    }
                }
            };
            let mut stopped = false;
            for &inst_id in &self.blocks[b0].body[pos + 1..] {
                if let Some(&s2) = site_by_add.get(&inst_id) {
                    add_edge(s2);
                }
                if !release_set.contains(&inst_id)
                    && !transient_barriers.contains(&inst_id)
                    && is_waiting_barrier(self, inst_id)
                {
                    stopped = true;
                    break;
                }
            }
            if !stopped {
                seen.fill(false);
                stack.clear();
                for &succ in successors(self.blocks[b0].term).iter() {
                    if !seen[succ] {
                        seen[succ] = true;
                        stack.push(succ);
                    }
                }
                while let Some(u) = stack.pop() {
                    let mut u_stopped = false;
                    for &inst_id in &self.blocks[u].body {
                        if let Some(&s2) = site_by_add.get(&inst_id) {
                            add_edge(s2);
                        }
                        if !release_set.contains(&inst_id)
                            && !transient_barriers.contains(&inst_id)
                            && is_waiting_barrier(self, inst_id)
                        {
                            u_stopped = true;
                            break;
                        }
                    }
                    if !u_stopped {
                        for &succ in successors(self.blocks[u].term).iter() {
                            if !seen[succ] {
                                seen[succ] = true;
                                stack.push(succ);
                            }
                        }
                    }
                }
            }
        }
        let mut order: Vec<usize> = (0..sites.len()).collect();
        order.sort_by_key(|&idx| (self_conflict[idx], std::cmp::Reverse(adj[idx].len()), idx));
        let mut bank_of: Vec<Option<u32>> = vec![None; sites.len()];
        for &idx in &order {
            let mut best_bank = 0u32;
            let mut best_conflicts = usize::MAX;
            for bk in 0..num_banks {
                let conflicts = adj[idx]
                    .iter()
                    .filter(|&&n| bank_of[n] == Some(bk))
                    .count();
                if conflicts < best_conflicts {
                    best_conflicts = conflicts;
                    best_bank = bk;
                    if conflicts == 0 {
                        break;
                    }
                }
            }
            bank_of[idx] = Some(best_bank);
        }
        let bank_of: Vec<u32> = bank_of.into_iter().map(|b| b.unwrap_or(0)).collect();
        for (idx, s) in sites.iter().enumerate() {
            let off = self.i32(bank_of[idx] * bank_stride);
            if let Op::Bin(Bin::Add, _, ref mut rhs) = self.insts[s.bank_add as usize].op {
                *rhs = off;
            }
        }
        let mut drop_barriers: HashSet<u32> = HashSet::new();
        for (idx, s) in sites.iter().enumerate() {
            let target_bank = bank_of[idx];
            let b0 = s.read_block;
            let Some(pos) = self.blocks[b0]
                .body
                .iter()
                .position(|&id| id == s.release_barrier)
            else {
                continue;
            };
            let mut conflict = false;
            let mut stopped = false;
            for &inst_id in &self.blocks[b0].body[pos + 1..] {
                if let Some(&s2) = site_by_add.get(&inst_id)
                    && bank_of[s2] == target_bank
                {
                    conflict = true;
                    break;
                }
                if !release_set.contains(&inst_id)
                    && !transient_barriers.contains(&inst_id)
                    && is_waiting_barrier(self, inst_id)
                {
                    stopped = true;
                    break;
                }
            }
            if conflict {
                continue;
            }
            if !stopped {
                seen.fill(false);
                stack.clear();
                for &succ in successors(self.blocks[b0].term).iter() {
                    if !seen[succ] {
                        seen[succ] = true;
                        stack.push(succ);
                    }
                }
                while let Some(u) = stack.pop() {
                    let mut u_stopped = false;
                    for &inst_id in &self.blocks[u].body {
                        if let Some(&s2) = site_by_add.get(&inst_id)
                            && bank_of[s2] == target_bank
                        {
                            conflict = true;
                            break;
                        }
                        if !release_set.contains(&inst_id)
                            && !transient_barriers.contains(&inst_id)
                            && is_waiting_barrier(self, inst_id)
                        {
                            u_stopped = true;
                            break;
                        }
                    }
                    if conflict {
                        break;
                    }
                    if !u_stopped {
                        for &succ in successors(self.blocks[u].term).iter() {
                            if !seen[succ] {
                                seen[succ] = true;
                                stack.push(succ);
                            }
                        }
                    }
                }
            }
            if !conflict {
                drop_barriers.insert(s.release_barrier);
            }
        }
        if !drop_barriers.is_empty() {
            for s in sites {
                if drop_barriers.contains(&s.release_barrier) {
                    self.blocks[s.read_block]
                        .body
                        .retain(|id| *id != s.release_barrier);
                }
            }
        }
    }

    pub(crate) fn prune_redundant_split_lds_barriers(
        &mut self,
        barriers: &[(usize, u32)],
        non_program_lds: &HashSet<u32>,
        program_lds_dwords: u32,
        all_dxil: &HashSet<usize>,
    ) {
        if barriers.is_empty() || self.blocks.is_empty() {
            return;
        }
        let n = self.blocks.len();
        let tree = self.dominator_tree();
        let mut idom = vec![usize::MAX; n];
        idom[0] = 0;
        for (p, ch) in tree.children.iter().enumerate() {
            for &c in ch {
                idom[c] = p;
            }
        }
        let dominates = |a: usize, mut b: usize| -> bool {
            if a >= n || b >= n {
                return false;
            }
            loop {
                if b == a {
                    return true;
                }
                let p = idom[b];
                if p == b || p == usize::MAX {
                    return false;
                }
                b = p;
            }
        };
        let mut preds: Vec<Vec<usize>> = vec![Vec::new(); n];
        for (b, blk) in self.blocks.iter().enumerate() {
            for &s in successors(blk.term).iter() {
                if s < n && !preds[s].contains(&b) {
                    preds[s].push(b);
                }
            }
        }
        let is_waiting_barrier = |m: &Module, inst_id: u32| -> bool {
            let Op::Call(f, args) = &m.insts[inst_id as usize].op else {
                return false;
            };
            m.funcs[*f as usize].name == "dx.op.barrier"
                && args
                    .get(1)
                    .and_then(|&mode| m.int_k(mode))
                    .is_some_and(|(_, mode)| mode & 1 != 0)
        };
        let is_lds_ptr = |m: &Module, ptr: V| -> bool {
            match ptr {
                V::Global(g) => m.globals[g as usize].init.is_none(),
                V::Inst(gi) => match &m.insts[gi as usize].op {
                    Op::Gep(_, V::Global(g), idx) => {
                        if m.globals[*g as usize].init.is_some() {
                            return false;
                        }
                        if let Some(&last) = idx.last()
                            && let Some((_, k)) = m.int_k(last)
                            && k >= u64::from(program_lds_dwords)
                        {
                            return false;
                        }
                        true
                    }
                    _ => false,
                },
                _ => false,
            }
        };
        let program_lds_mask = |m: &Module, inst_id: u32| -> u8 {
            if non_program_lds.contains(&inst_id) {
                return 0;
            }
            match m.insts[inst_id as usize].op {
                Op::Load(ptr) if is_lds_ptr(m, ptr) => 1,
                Op::Store(ptr, _) if is_lds_ptr(m, ptr) => 2,
                Op::AtomicRmw(_, ptr, _) | Op::CmpXchg(ptr, _, _) if is_lds_ptr(m, ptr) => 3,
                _ => 0,
            }
        };
        let mut seen = vec![false; n];
        let mut stack: Vec<usize> = Vec::new();
        for &(b0, bar_id) in barriers {
            if b0 >= n || !is_waiting_barrier(self, bar_id) {
                continue;
            }
            let Some(pos) = self.blocks[b0].body.iter().position(|&id| id == bar_id) else {
                continue;
            };
            let mut before = 0u8;
            let mut stopped = false;
            for &id in self.blocks[b0].body[..pos].iter().rev() {
                if is_waiting_barrier(self, id) {
                    stopped = true;
                    break;
                }
                before |= program_lds_mask(self, id);
            }
            if !stopped && before != 3 {
                seen.fill(false);
                stack.clear();
                for &p in &preds[b0] {
                    if !seen[p] {
                        seen[p] = true;
                        stack.push(p);
                    }
                }
                while let Some(u) = stack.pop() {
                    let mut u_stopped = false;
                    for &id in self.blocks[u].body.iter().rev() {
                        if id == bar_id {
                            continue;
                        }
                        if is_waiting_barrier(self, id) {
                            u_stopped = true;
                            break;
                        }
                        before |= program_lds_mask(self, id);
                    }
                    if before == 3 {
                        break;
                    }
                    if !u_stopped {
                        for &p in &preds[u] {
                            if !seen[p] {
                                seen[p] = true;
                                stack.push(p);
                            }
                        }
                    }
                }
            }
            if before == 0 {
                self.blocks[b0].body.remove(pos);
                continue;
            }
            let mut after = 0u8;
            let mut f_stopped = false;
            for &id in &self.blocks[b0].body[pos + 1..] {
                if is_waiting_barrier(self, id) {
                    f_stopped = true;
                    break;
                }
                after |= program_lds_mask(self, id);
            }
            if !f_stopped && after != 3 {
                seen.fill(false);
                stack.clear();
                for &s in successors(self.blocks[b0].term).iter() {
                    if s < n && !seen[s] {
                        seen[s] = true;
                        stack.push(s);
                    }
                }
                while let Some(u) = stack.pop() {
                    let mut u_stopped = false;
                    for &id in &self.blocks[u].body {
                        if id == bar_id {
                            continue;
                        }
                        if is_waiting_barrier(self, id) {
                            u_stopped = true;
                            break;
                        }
                        after |= program_lds_mask(self, id);
                    }
                    if after == 3 {
                        break;
                    }
                    if !u_stopped {
                        for &s in successors(self.blocks[u].term).iter() {
                            if s < n && !seen[s] {
                                seen[s] = true;
                                stack.push(s);
                            }
                        }
                    }
                }
            }
            let conflicts = (before & 2 != 0 && after != 0) || (before != 0 && after & 2 != 0);
            if !conflicts {
                self.blocks[b0].body.remove(pos);
                continue;
            }
            let before_in_b0 = self.blocks[b0].body[..pos]
                .iter()
                .fold(0u8, |acc, &id| acc | program_lds_mask(self, id));
            if stopped || before_in_b0 != 0 {
                continue;
            }
            let mut h = b0;
            loop {
                let backedges: Vec<usize> = preds[h]
                    .iter()
                    .copied()
                    .filter(|&p| dominates(h, p))
                    .collect();
                let preheaders: Vec<usize> = preds[h]
                    .iter()
                    .copied()
                    .filter(|&p| !dominates(h, p))
                    .collect();
                if !backedges.is_empty() && !preheaders.is_empty() {
                    let mut in_loop = vec![false; n];
                    in_loop[h] = true;
                    let mut lstack = backedges.clone();
                    while let Some(u) = lstack.pop() {
                        if in_loop[u] {
                            continue;
                        }
                        in_loop[u] = true;
                        for &p in &preds[u] {
                            if !in_loop[p] {
                                lstack.push(p);
                            }
                        }
                    }
                    if in_loop[b0] {
                        let mut loop_pre_lds = 0u8;
                        if b0 != h {
                            seen.fill(false);
                            stack.clear();
                            for &p in &preds[b0] {
                                if in_loop[p] && !seen[p] {
                                    seen[p] = true;
                                    stack.push(p);
                                }
                            }
                            while let Some(u) = stack.pop() {
                                let mut u_stop = false;
                                for &id in self.blocks[u].body.iter().rev() {
                                    if id == bar_id {
                                        continue;
                                    }
                                    if is_waiting_barrier(self, id) {
                                        u_stop = true;
                                        break;
                                    }
                                    loop_pre_lds |= program_lds_mask(self, id);
                                }
                                if loop_pre_lds != 0 {
                                    break;
                                }
                                if !u_stop && u != h {
                                    for &p in &preds[u] {
                                        if in_loop[p] && !seen[p] {
                                            seen[p] = true;
                                            stack.push(p);
                                        }
                                    }
                                }
                            }
                        }
                        let mut back_ok = loop_pre_lds == 0;
                        if back_ok {
                            seen.fill(false);
                            stack.clear();
                            for &bk in &backedges {
                                if !seen[bk] {
                                    seen[bk] = true;
                                    stack.push(bk);
                                }
                            }
                            while let Some(u) = stack.pop() {
                                let mut u_stop = false;
                                for &id in self.blocks[u].body.iter().rev() {
                                    if id == bar_id {
                                        continue;
                                    }
                                    if is_waiting_barrier(self, id) {
                                        u_stop = true;
                                        break;
                                    }
                                    if program_lds_mask(self, id) != 0 {
                                        back_ok = false;
                                        break;
                                    }
                                }
                                if !back_ok {
                                    break;
                                }
                                if !u_stop {
                                    if u == h {
                                        back_ok = false;
                                        break;
                                    }
                                    for &p in &preds[u] {
                                        if !seen[p] {
                                            seen[p] = true;
                                            stack.push(p);
                                        }
                                    }
                                }
                            }
                        }
                        if back_ok {
                            let mut conflict_pre: Vec<usize> = Vec::new();
                            for &pre in &preheaders {
                                let mut bp = 0u8;
                                seen.fill(false);
                                stack.clear();
                                seen[pre] = true;
                                stack.push(pre);
                                while let Some(u) = stack.pop() {
                                    let mut u_stop = false;
                                    for &id in self.blocks[u].body.iter().rev() {
                                        if id == bar_id {
                                            continue;
                                        }
                                        if is_waiting_barrier(self, id) {
                                            u_stop = true;
                                            break;
                                        }
                                        bp |= program_lds_mask(self, id);
                                    }
                                    if bp == 3 {
                                        break;
                                    }
                                    if !u_stop {
                                        for &p in &preds[u] {
                                            if !seen[p] {
                                                seen[p] = true;
                                                stack.push(p);
                                            }
                                        }
                                    }
                                }
                                if (bp & 2 != 0 && after != 0) || (bp != 0 && after & 2 != 0) {
                                    conflict_pre.push(pre);
                                }
                            }
                            if conflict_pre.len() == 1 {
                                let pre = conflict_pre[0];
                                if all_dxil.contains(&pre)
                                    && matches!(self.blocks[pre].term, Some(Term::Br(t)) if t == h)
                                {
                                    self.blocks[b0].body.remove(pos);
                                    self.blocks[pre].body.push(bar_id);
                                    break;
                                }
                            }
                        }
                    }
                }
                let next = idom[h];
                if next == h || next == usize::MAX {
                    break;
                }
                h = next;
            }
        }
    }
}
