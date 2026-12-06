//! What a title dispatch or draw reads and writes, as the memory its bound views name
//! (`crate::uavsync`): each stage's console program says what it does through which root
//! parameter, table entry or heap slot (`crate::uavaccess`), and the roots the title bound
//! say which views those are.

use std::sync::Arc;

use crate::uavaccess::Use;

use super::{HostPipeline, Root, State};
use crate::descriptor::View;
use crate::object::This;
use crate::uavsync::{Key, Mode, Uses};
use larp_shader::RootType;

impl State {
    /// Ahead of a title dispatch of `p` (bound): the barrier `crate::uavsync` asks for, if any.
    pub(super) fn uav_dispatch(&self, list: &crate::host::HostList, p: &HostPipeline) {
        match crate::uavsync::mode() {
            Mode::Off => {}
            Mode::Every => crate::barriers::before_dispatch(list),
            Mode::Narrow => {
                let mut uses = Uses::default();
                self.uav_uses(p, true, &mut uses);
                crate::uavsync::dispatch(list, program(p), &uses);
            }
        }
    }

    /// After a title draw of `p`: what it may have written, kept for the dispatches after it.
    pub(super) fn uav_drawn(&self, list: &crate::host::HostList, p: &HostPipeline) {
        if crate::uavsync::mode() != Mode::Narrow {
            return;
        }
        crate::uavsync::drew(list);
        if !p.stages.iter().any(|s| {
            let t = s.translated();
            t.stores || t.stores_images || t.stores_by_address
        }) {
            return;
        }
        let mut uses = Uses::default();
        self.uav_uses(p, false, &mut uses);
        crate::uavsync::drawn(list, program(p), &uses);
    }

    /// The memory the stages of `p` reach through the roots bound now (`compute`: the compute
    /// roots), and what they do there, into `uses`.
    fn uav_uses(&self, p: &HostPipeline, compute: bool, uses: &mut Uses) {
        let roots = self.roots_ref(compute);
        for stage in &p.stages {
            let t = stage.translated();
            let may_store = t.stores || t.stores_images || t.stores_by_address;
            // A replacement's code is not the console program's.
            let access = if t.replaced { None } else { crate::uavsync::access(&stage.shader) };
            let Some(access) = access else {
                uses.unknown_reads = true;
                uses.unknown_writes |= may_store || t.replaced;
                continue;
            };
            uses.unknown_reads |= access.other_reads;
            uses.unknown_writes |= access.other_writes;
            for &(slot, offset, u) in &access.table {
                match roots.get(usize::from(slot)) {
                    Some(Root::Table(table)) => self.uav_view(table.wrapping_add(u64::from(offset & !31)), u, uses),
                    _ => uses.unknown(u),
                }
            }
            for &(v, u) in &access.indexed {
                let Some(Root::Table(table)) = roots.get(usize::from(v.table_slot)) else {
                    uses.unknown(u);
                    continue;
                };
                let c = self.user_value(compute, v.constant_slot, RootType::Constants, v.constant_dword);
                let byte = v.byte_offset.wrapping_add(c.wrapping_shl(u32::from(v.shift)));
                self.uav_view(table.wrapping_add(u64::from(byte & !31)), u, uses);
            }
            for &(v, u) in &access.heap {
                let c = self.user_value(compute, v.constant_slot, RootType::Constants, v.constant_dword);
                let byte = v.byte_offset.wrapping_add(c.wrapping_shl(u32::from(v.shift)));
                let handle = (self.heaps[0] != 0)
                    .then(|| crate::descriptor::heap(self.heaps[0] as This).handle(byte / 32))
                    .flatten();
                match handle {
                    Some(handle) => self.uav_view(handle, u, uses),
                    None => uses.unknown(u),
                }
            }
            for &(slot, u) in &access.root {
                match roots.get(usize::from(slot)) {
                    Some(&Root::View(address, size)) => {
                        let end = if size > 0 {
                            address.saturating_add(size)
                        } else {
                            crate::shadow::extent(address).map_or(u64::MAX, |(start, len)| start.saturating_add(len))
                        };
                        uses.keys.push((Key::Range(address, end.max(address + 1)), u));
                    }
                    _ => uses.unknown(u),
                }
            }
        }
    }

    /// The view at descriptor `handle` (a title heap slot), used as `u`.
    fn uav_view(&self, handle: u64, u: Use, uses: &mut Uses) {
        if self.heap_of(handle).is_none() {
            uses.unknown(u);
            return;
        }
        match crate::descriptor::view(handle) {
            Some(view) => match key_of(&view) {
                Some(Some(key)) => uses.keys.push((key, u)),
                // No memory (null, a sampler).
                Some(None) => {}
                None => uses.unknown(u),
            },
            // A slot the title left zero: a null descriptor.
            None if crate::descriptor::read_record::<1>(handle)[0] == 0 => {}
            None => uses.unknown(u),
        }
    }
}

/// A number that tells the pipeline's programs apart: its first stage's shader.
fn program(p: &HostPipeline) -> usize {
    p.stages.first().map_or(p as *const HostPipeline as usize, |s| Arc::as_ptr(&s.shader) as usize)
}

/// The memory `view` names: `Some(None)` for none (null, a sampler), `None` when not known.
fn key_of(view: &View) -> Option<Option<Key>> {
    if let Some((at, len)) = crate::descriptor::host::buffer_range(view) {
        return Some(Some(Key::Range(at, at.saturating_add(len.max(1)))));
    }
    Some(match view {
        View::Constant(at, size) => Some(Key::Range(*at, at.saturating_add(u64::from((*size).max(1))))),
        View::Shader(0, _) | View::Unordered(0, _, _) => None,
        View::Shader(r, _) | View::Unordered(r, _, _) => match crate::resource::buffer_bytes(*r as This) {
            Some((base, len)) => Some(Key::Range(base as u64, (base as u64).saturating_add(len.max(1)))),
            None => Some(Key::Texture(*r)),
        },
        View::Placed(_, resource, desc) => {
            let at = u64::from(desc[10]) | u64::from(desc[11]) << 32;
            if resource[0] == 1 {
                match crate::descriptor::host::buffer_extent(view) {
                    Some((base, len)) => Some(Key::Range(base, base.saturating_add(len.max(1)))),
                    None => Some(Key::Range(at, u64::MAX)),
                }
            } else {
                Some(Key::Texture(at as usize))
            }
        }
        View::Sampler(_) | View::ConsoleSampler(_) => None,
    })
}
