//! What a console program does to the views it reaches: which it reads, which it stores to, and
//! which it changes with atomics (for the barriers between dispatches, [`crate::uavsync`]).
//!
//! It lives here, not in `larp-shader`: the translator's sources are part of the shader cache's
//! key (`crate::shader_cache`), and this reads the translator's results without changing them.
//!
//! The title records no barrier between dispatches that write a buffer and dispatches that read
//! it back; an Intel card needs one. A barrier ahead of every dispatch costs about 0.4 ms each
//! where dispatches chain. With what each program does to each view, the host places one only
//! where a dispatch reads what an earlier one wrote since the last barrier, or writes what an
//! earlier one read.
//!
//! The answer comes from the console code itself, by the resource tracking the translation
//! runs ([`crate::resource::track`]): each descriptor operand of a memory instruction is traced
//! to a table entry at a fixed place, to an entry a root constant picks, or to a root view.
//! What cannot be traced so (a descriptor from memory, one picked per lane, an address the code
//! computes) is counted as reads or writes of anything ([`Access::other_reads`],
//! [`Access::other_writes`]): the host then keeps the barrier.

use std::collections::HashMap;

use larp_shader::gfx10::{Fields, NULL, Operand};
use larp_shader::ir::{Inst, Program, Reg, Value};
use larp_shader::native::{HwStage, NativeProgram, RootParam, RootType};
use larp_shader::resource::{self, CODE, MEMORY, Role, RootIndexedView, Source};
use larp_shader::ShaderError;

/// What one instruction does through a view.
#[derive(Debug, Clone, Copy, Default, PartialEq, Eq)]
pub struct Use {
    /// Plain loads, samples, size queries.
    pub reads: bool,
    /// Plain stores.
    pub stores: bool,
    /// Atomics (they read and write).
    pub atomics: bool,
}

impl Use {
    fn join(&mut self, other: Use) {
        self.reads |= other.reads;
        self.stores |= other.stores;
        self.atomics |= other.atomics;
    }

    /// Whether the instruction can change memory.
    pub fn writes(&self) -> bool {
        self.stores || self.atomics
    }

    /// Whether it can see memory.
    pub fn sees(&self) -> bool {
        self.reads || self.atomics
    }
}

/// What a program does to the views it reaches.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Access {
    /// Table entries at a place the code fixes: the title root parameter of the table (its
    /// slot in the root signature), the byte offset of the descriptor in the table, and what
    /// the program does through it.
    pub table: Vec<(u8, u32, Use)>,
    /// Table entries a root constant picks (the host evaluates the place at bind time, as
    /// `larp_shader::resource::RootIndexedView` says).
    pub indexed: Vec<(RootIndexedView, Use)>,
    /// Views of the view heap itself (SM 6.6 dynamic resources) at a slot a root constant
    /// gives (the host reads the constant and the bound heap at bind time).
    pub heap: Vec<(HeapPick, Use)>,
    /// Root views (raw buffers at a root parameter's address): the title root parameter.
    pub root: Vec<(u8, Use)>,
    /// It reads memory the host cannot name from the above: by an address the code computes,
    /// through a descriptor it loads from memory or picks per lane, or at a table place the
    /// code computes.
    pub other_reads: bool,
    /// It writes memory the host cannot name.
    pub other_writes: bool,
}

/// A descriptor the code loads from the view heap itself (root type `ResourceHeap`, SM 6.6
/// dynamic resources) at `(constant << shift) + byte_offset` bytes from the heap's start, the
/// constant a root constant's dword.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub struct HeapPick {
    pub constant_slot: u8,
    pub constant_dword: u32,
    pub byte_offset: u32,
    pub shift: u8,
}

/// An inline constant operand's value (GFX10's encoding; `larp_shader::resource`'s own).
fn inline(code: u8) -> Option<u32> {
    match code {
        128..=192 => Some(u32::from(code) - 128),
        193..=208 => Some((192 - i32::from(code)) as u32),
        _ => None,
    }
}

/// Where a computed heap offset comes from: a root constant's dword, shifted left (an index
/// times 32), through copies; none for anything else.
struct Picks<'a> {
    layout: &'a [RootParam],
    stage: HwStage,
    defs: HashMap<Value, &'a Inst>,
    inputs: HashMap<Value, Reg>,
}

impl<'a> Picks<'a> {
    fn new(p: &'a Program, native: &'a NativeProgram) -> Picks<'a> {
        let mut defs = HashMap::new();
        for block in &p.blocks {
            for inst in &block.insts {
                for &(_, v) in &inst.writes {
                    defs.insert(v, inst);
                }
            }
        }
        let inputs = p.inputs.iter().map(|&(r, v)| (v, r)).collect();
        Picks { layout: &native.layout, stage: native.stage, defs, inputs }
    }

    /// `v` through scalar moves.
    fn origin(&self, mut v: Value) -> Value {
        for _ in 0..16 {
            let Some(inst) = self.defs.get(&v) else { break };
            if inst.name() != "s_mov_b32" {
                break;
            }
            let Fields::Sop { src, .. } = &inst.fields else { break };
            let Some(&Operand::Scalar { code, .. }) = src.first() else { break };
            if code == NULL {
                break;
            }
            let Some(from) = inst.read(Reg::S(code)) else { break };
            v = from;
        }
        v
    }

    /// The constant a one-dword operand holds, if fixed.
    fn constant(op: &Operand) -> Option<u32> {
        match *op {
            Operand::Const(c) => inline(c),
            Operand::Literal(x) => Some(x),
            _ => None,
        }
    }

    fn pick(&self, dynamic: Value, byte_offset: u32) -> Option<HeapPick> {
        let (input, shift) = match self.defs.get(&dynamic) {
            Some(inst) if inst.name() == "s_lshl_b32" && inst.writes.first().map(|w| w.1) == Some(dynamic) => {
                let Fields::Sop { src, .. } = &inst.fields else { return None };
                let Some(&Operand::Scalar { code, .. }) = src.first() else { return None };
                let input = self.origin(inst.read(Reg::S(code))?);
                let shift = Self::constant(src.get(1)?)?;
                (input, (shift & 31) as u8)
            }
            _ => (self.origin(dynamic), 0),
        };
        let Reg::S(code) = *self.inputs.get(&input)? else { return None };
        let (rp, dword) = self.layout.iter().find_map(|rp| {
            let first = self.stage.user_sgpr(rp.user_data);
            let dword = u32::from(code).checked_sub(first.into())?;
            (dword < rp.sgprs).then_some((rp, dword))
        })?;
        (rp.root == RootType::Constants).then_some(HeapPick { constant_slot: rp.slot, constant_dword: dword, byte_offset, shift })
    }
}

/// What a memory instruction named `name` does through its descriptor or address.
fn use_of(name: &str) -> Use {
    if name.is_empty() {
        // Not decoded: anything.
        return Use { reads: true, stores: true, atomics: true };
    }
    if name.contains("atomic") {
        return Use { atomics: true, ..Use::default() };
    }
    if name.contains("store") {
        return Use { stores: true, ..Use::default() };
    }
    // Loads, samples, gathers, ray-box tests, size queries.
    Use { reads: true, ..Use::default() }
}

/// [`of_program`] of the vertex, pixel, compute or mesh program of a container's `DXIL` part's
/// console programs (as the translation picks it).
pub fn of_programs(programs: &[NativeProgram]) -> Result<Access, ShaderError> {
    let native = programs
        .iter()
        .find(|p| matches!(p.stage, HwStage::Vs | HwStage::Ps | HwStage::Cs | HwStage::Ms))
        .ok_or(ShaderError::Unsupported { offset: 0, what: "a container without a vertex, pixel, compute or mesh program" })?;
    of_program(native)
}

/// What `native` does to the views it reaches. An error when its code does not build or its
/// descriptors do not trace: the caller takes it as reading and writing anything.
pub fn of_program(native: &NativeProgram) -> Result<Access, ShaderError> {
    let p = larp_shader::spill::build(native)?;
    let st = larp_shader::structure::structure(&p);
    let res = resource::track(&p, &native.layout, native.stage, st.as_ref().ok())?;
    let layout = &native.layout;
    let inst = |(b, i): resource::Site| p.blocks.get(b).and_then(|block| block.insts.get(i));
    let address_at = |site: resource::Site| match res.scalar.binary_search_by_key(&site, |(s, _)| *s) {
        Ok(k) => Some(res.scalar[k].1),
        Err(_) => res.scalar.iter().find(|(s, _)| *s == site).map(|(_, a)| *a),
    };

    let picks = Picks::new(&p, native);
    let mut out = Access::default();
    let table = |slot: u8, offset: u32, u: Use, out: &mut Access| {
        match out.table.iter_mut().find(|(s, o, _)| *s == slot && *o == offset) {
            Some((_, _, had)) => had.join(u),
            None => out.table.push((slot, offset, u)),
        }
    };
    let root = |slot: u8, u: Use, out: &mut Access| match out.root.iter_mut().find(|(s, _)| *s == slot) {
        Some((_, had)) => had.join(u),
        None => out.root.push((slot, u)),
    };
    let other = |u: Use, out: &mut Access| {
        out.other_reads |= u.sees();
        out.other_writes |= u.writes();
    };

    // The dynamic table places of descriptors loaded straight from a table, by (table slot,
    // byte offset): the computed values seen. A root-indexed view stands for its place only
    // where every descriptor loaded there takes the same computed value (the one the view was
    // traced from).
    let mut dynamic_at: Vec<((u8, u32), Vec<Value>)> = Vec::new();
    for d in res.descriptors.iter().filter(|d| d.role == Role::Resource) {
        if let Source::Loaded { load, first } = d.source
            && let Some(a) = address_at(load)
            && let Some(dynamic) = a.dynamic
            && let Some(rp) = layout.get(a.param)
            && rp.root == RootType::Table
        {
            let key = (rp.slot, a.offset.wrapping_add(u32::from(first) * 4));
            match dynamic_at.iter_mut().find(|(k, _)| *k == key) {
                Some((_, values)) => {
                    if !values.contains(&dynamic) {
                        values.push(dynamic);
                    }
                }
                None => dynamic_at.push((key, vec![dynamic])),
            }
        }
    }
    let indexed_view = |slot: u8, offset: u32| -> Option<RootIndexedView> {
        let (_, values) = dynamic_at.iter().find(|(k, _)| *k == (slot, offset))?;
        if values.len() != 1 {
            return None;
        }
        res.root_indexed_views.iter().copied().find(|v| v.table_slot == slot && v.byte_offset == offset)
    };

    // Descriptor operands of image, buffer and scalar-buffer instructions.
    for d in res.descriptors.iter().filter(|d| d.role == Role::Resource) {
        let u = inst(d.site).map_or_else(|| use_of(""), |i| use_of(i.name()));
        if !u.sees() && !u.writes() {
            continue;
        }
        for leaf in d.source.leaves() {
            match *leaf {
                Source::Loaded { load, first } => {
                    let Some(a) = address_at(load) else {
                        other(u, &mut out);
                        continue;
                    };
                    let Some(rp) = layout.get(a.param).filter(|_| a.param != CODE && a.param != MEMORY) else {
                        other(u, &mut out);
                        continue;
                    };
                    let offset = a.offset.wrapping_add(u32::from(first) * 4);
                    if rp.root == RootType::ResourceHeap {
                        match a.dynamic.and_then(|d| picks.pick(d, offset)) {
                            Some(v) => match out.heap.iter_mut().find(|(had, _)| *had == v) {
                                Some((_, had)) => had.join(u),
                                None => out.heap.push((v, u)),
                            },
                            // An index the code computes otherwise.
                            None => other(u, &mut out),
                        }
                        continue;
                    }
                    if rp.root != RootType::Table {
                        // A descriptor kept in a buffer.
                        other(u, &mut out);
                        continue;
                    }
                    if a.dynamic.is_none() {
                        table(rp.slot, offset, u, &mut out);
                    } else if let Some(v) = indexed_view(rp.slot, offset) {
                        match out.indexed.iter_mut().find(|(had, _)| *had == v) {
                            Some((_, had)) => had.join(u),
                            None => out.indexed.push((v, u)),
                        }
                    } else {
                        other(u, &mut out);
                    }
                }
                Source::Built { address, .. } => {
                    match layout.get(address.param).filter(|_| address.param != CODE && address.param != MEMORY) {
                        Some(rp) if rp.root == RootType::Descriptor => root(rp.slot, u, &mut out),
                        _ => other(u, &mut out),
                    }
                }
                // Fixed in the code, loaded per lane, picked per lane.
                _ => other(u, &mut out),
            }
        }
    }

    // Scalar and global memory accesses by address.
    for &(site, a) in &res.scalar {
        let Some(i) = inst(site) else {
            out.other_reads = true;
            out.other_writes = true;
            continue;
        };
        let name = i.name();
        let u = use_of(name);
        if a.param == CODE {
            continue;
        }
        if a.param == MEMORY {
            other(u, &mut out);
            continue;
        }
        match layout.get(a.param).map(|rp| (rp.root, rp.slot)) {
            // The program's own constants, and descriptors read out of a table (the heap is the
            // title's to write, not the card's).
            Some((
                RootType::Constants
                | RootType::ImmediateSampler
                | RootType::Table
                | RootType::ResourceHeap
                | RootType::SamplerHeap,
                _,
            ))
                if !u.writes() => {}
            Some((RootType::Descriptor, slot)) => root(slot, u, &mut out),
            _ => other(u, &mut out),
        }
    }

    // Ray-box tests on nodes at an address the code makes.
    if res.bvh.iter().any(|(_, nodes)| matches!(nodes, resource::BvhNodes::Memory { .. })) {
        out.other_reads = true;
    }
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn uses() {
        assert_eq!(use_of("buffer_load_dword"), Use { reads: true, ..Use::default() });
        assert_eq!(use_of("tbuffer_store_format_x"), Use { stores: true, ..Use::default() });
        assert_eq!(use_of("buffer_atomic_add"), Use { atomics: true, ..Use::default() });
        assert_eq!(use_of("image_atomic_umax"), Use { atomics: true, ..Use::default() });
        assert_eq!(use_of("image_store_mip"), Use { stores: true, ..Use::default() });
        assert_eq!(use_of("image_sample_lz"), Use { reads: true, ..Use::default() });
        assert!(use_of("").writes() && use_of("").sees());
    }
}
