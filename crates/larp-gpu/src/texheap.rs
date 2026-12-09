//! Host textures for the textures the title places, cut from heaps that
//! stay.
//!
//! A committed texture is an allocation of the graphics kernel's on
//! Microsoft's runtime, and the title places textures by the thousand a
//! second while it streams: a capture of a drive had 171,774 of them in
//! 150 s at 0.31 ms each on the title's render thread, 72% of the time of
//! its long frames. A texture placed in a heap that
//! is there already asks the kernel for nothing.
//!
//! The heaps and their pieces are D3D12 Memory Allocator's (`d3d12ma/`,
//! built by `build.rs`), behind the functions here: heaps of [`BLOCK`]
//! bytes in two pools of the layer's, by what they may hold
//! (`d3d12ma/shim.cpp` has why the pools are the layer's and their heaps of
//! one size), and a piece taken back when the host destroys the texture
//! placed in it (the piece is the texture's private data).
//!
//! Whether a heap may be made for a texture is the budget's word
//! (`crate::cardmem::may_grow`): while the card's use with one more heap is
//! at or under the target, it may; from there a texture takes free space of
//! the heaps there are, which `crate::mips` holds free by dropping kept
//! textures. A texture that finds no room there has a heap made all the
//! same, counted: it is one the title shows. A texture larger than a heap
//! has a heap of its own, counted.
//!
//! A texture that takes 128 KiB or less at the default 64 KiB is placed
//! on 4 KiB instead where the host allows it and it then takes less
//! (`d3d12ma/shim.cpp` `on_4k`): the title streams tens of thousands of
//! textures smaller than 64 KiB, and at the default each takes that. They
//! have heaps of their own, so that their coming and going leaves the
//! larger textures' heaps whole spaces.
//! Counted with the budget's line (`crate::cardmem`).
//!
//! The layer lets a texture go only once the submissions that name
//! it have finished, so a piece is not taken again while the card may use
//! it. A piece holds what the texture before it held: the levels a
//! placement shows are uploaded before they are read
//! (`crate::texevents`).

use std::ffi::c_void;
use std::sync::OnceLock;

use windows::Win32::Graphics::Direct3D12::{D3D12_RESOURCE_DESC, D3D12_RESOURCE_STATES, ID3D12Resource};
use windows::Win32::Graphics::Dxgi::{CreateDXGIFactory2, DXGI_CREATE_FACTORY_FLAGS, IDXGIAdapter, IDXGIFactory4};
use windows::core::{HRESULT, Interface};

unsafe extern "C" {
    fn larp_d3d12ma_create(device: *mut c_void, adapter: *mut c_void, block: u64, heaps: *mut *mut c_void) -> HRESULT;
    fn larp_d3d12ma_texture(
        heaps: *mut c_void,
        device: *mut c_void,
        desc: *const D3D12_RESOURCE_DESC,
        state: i32,
        grow: i32,
        texture: *mut *mut c_void,
        bytes: *mut u64,
        how: *mut u32,
        saved: *mut u64,
    ) -> HRESULT;
    fn larp_d3d12ma_bytes(heaps: *mut c_void, all: *mut u64, taken: *mut u64);
    fn larp_d3d12ma_blocks(heaps: *mut c_void, count: *mut u64, bytes: *mut u64);
}

/// The size of a heap of the pools': textures of up to this are cut from
/// such heaps (the allocator's own default size for its heaps).
pub(crate) const BLOCK: u64 = 64 << 20;
const BLOCK_SMALL_CARD: u64 = 4 << 20;
const BLOCK_LOW_VRAM: u64 = 32 << 20;

/// `LARP_TEX_BLOCK_MB` (#2073): pool heap size in MB (`8..=256`), or `auto`
/// (`32 MiB` when the card's budget is `<= 8 GiB`, else `64 MiB`).
fn block_for(asked: Option<&str>, budget: Option<u64>) -> u64 {
    match asked.map(str::trim) {
        Some(a) if a.eq_ignore_ascii_case("auto") => {
            if budget.is_some_and(|b| b != 0 && b <= 8 << 30) { BLOCK_LOW_VRAM } else { BLOCK }
        }
        Some(a) => match a.parse::<u64>() {
            Ok(mb) if (8..=256).contains(&mb) => mb << 20,
            _ => BLOCK,
        },
        None => BLOCK,
    }
}

#[cfg(test)]
mod block_tests {
    use super::{BLOCK, BLOCK_LOW_VRAM, block_for};

    #[test]
    fn the_heap_size_is_the_default_unless_asked() {
        assert_eq!(block_for(None, Some(6 << 30)), BLOCK);
        assert_eq!(block_for(Some("auto"), Some(8 << 30)), BLOCK_LOW_VRAM);
        assert_eq!(block_for(Some(" AUTO "), Some(6 << 30)), BLOCK_LOW_VRAM);
        assert_eq!(block_for(Some("auto"), Some((8 << 30) + 1)), BLOCK);
        assert_eq!(block_for(Some("auto"), Some(0)), BLOCK);
        assert_eq!(block_for(Some("auto"), None), BLOCK);
        assert_eq!(block_for(Some("16"), Some(16 << 30)), 16 << 20);
        assert_eq!(block_for(Some("8"), None), 8 << 20);
        assert_eq!(block_for(Some("256"), None), 256 << 20);
        for bad in ["4", "257", "0", "", "lots", "-32"] {
            assert_eq!(block_for(Some(bad), Some(6 << 30)), BLOCK, "{bad:?}");
        }
    }

    #[test]
    #[ignore = "requires native Windows D3D12 hardware adapter (verifies 64 KiB heap alignment on Intel Arc)"]
    fn d3d12ma_pools_avoid_4mb_msaa_heap_rounding_on_non_msaa_textures() {
        use super::{larp_d3d12ma_bytes, larp_d3d12ma_create, larp_d3d12ma_texture};
        use windows::Win32::Graphics::Direct3D::D3D_FEATURE_LEVEL_12_0;
        use windows::Win32::Graphics::Direct3D12::{
            D3D12CreateDevice, D3D12_RESOURCE_DESC, D3D12_RESOURCE_DIMENSION_TEXTURE2D, D3D12_RESOURCE_FLAG_NONE,
            D3D12_RESOURCE_STATE_COPY_DEST, D3D12_TEXTURE_LAYOUT_UNKNOWN, ID3D12Device, ID3D12Resource,
        };
        use windows::Win32::Graphics::Dxgi::Common::{DXGI_FORMAT, DXGI_SAMPLE_DESC};
        use windows::Win32::Graphics::Dxgi::{
            CreateDXGIFactory2, DXGI_CREATE_FACTORY_FLAGS, DXGI_MEMORY_SEGMENT_GROUP_LOCAL,
            DXGI_QUERY_VIDEO_MEMORY_INFO, IDXGIAdapter, IDXGIAdapter3, IDXGIFactory4,
        };
        use windows::core::Interface;

        let qvram = |adp: &IDXGIAdapter3| -> u64 {
            let mut info = DXGI_QUERY_VIDEO_MEMORY_INFO::default();
            unsafe { adp.QueryVideoMemoryInfo(0, DXGI_MEMORY_SEGMENT_GROUP_LOCAL, &mut info).unwrap() };
            info.CurrentUsage
        };

        unsafe {
            let mut dev: Option<ID3D12Device> = None;
            D3D12CreateDevice(None, D3D_FEATURE_LEVEL_12_0, &mut dev).unwrap();
            let dev = dev.unwrap();
            let fac: IDXGIFactory4 = CreateDXGIFactory2(DXGI_CREATE_FACTORY_FLAGS(0)).unwrap();
            let adp: IDXGIAdapter3 = fac.EnumAdapterByLuid(dev.GetAdapterLuid()).unwrap();
            let adp0: IDXGIAdapter = adp.cast().unwrap();

            let b0 = qvram(&adp);
            let mut heaps = std::ptr::null_mut();
            larp_d3d12ma_create(dev.as_raw(), adp0.as_raw(), 4 << 20, &mut heaps).ok().unwrap();
            let mut ts: Vec<ID3D12Resource> = Vec::new();
            let mut own_bytes = 0u64;
            for &(w, h, mips, n) in &[(1024u64, 1024u32, 11u16, 100usize), (2048, 2048, 12, 30), (64, 64, 1, 1000)] {
                let td = D3D12_RESOURCE_DESC {
                    Dimension: D3D12_RESOURCE_DIMENSION_TEXTURE2D,
                    Alignment: 0,
                    Width: w,
                    Height: h,
                    DepthOrArraySize: 1,
                    MipLevels: mips,
                    Format: DXGI_FORMAT(98), // BC7_UNORM
                    SampleDesc: DXGI_SAMPLE_DESC { Count: 1, Quality: 0 },
                    Layout: D3D12_TEXTURE_LAYOUT_UNKNOWN,
                    Flags: D3D12_RESOURCE_FLAG_NONE,
                };
                for _ in 0..n {
                    let mut t = std::ptr::null_mut();
                    let (mut by, mut hw, mut sv) = (0u64, 0u32, 0u64);
                    larp_d3d12ma_texture(
                        heaps,
                        dev.as_raw(),
                        &td,
                        D3D12_RESOURCE_STATE_COPY_DEST.0,
                        1,
                        &mut t,
                        &mut by,
                        &mut hw,
                        &mut sv,
                    )
                    .ok()
                    .unwrap();
                    if hw & 3 == 2 {
                        own_bytes += by;
                    }
                    ts.push(ID3D12Resource::from_raw(t));
                }
            }
            let (mut all, mut taken) = (0u64, 0u64);
            larp_d3d12ma_bytes(heaps, &mut all, &mut taken);
            let tracked = all + own_bytes;
            let dx = qvram(&adp).saturating_sub(b0);
            let uncounted_mib = (dx as i64 - tracked as i64) as f64 / 1048576.0;
            eprintln!(
                "[TEXHEAP FIX] {} texs | d3d12ma_all={:.2} MiB + committed={:.2} MiB = {:.2} MiB | dxgi=+{:.2} MiB | UNCOUNTED={:+.2} MiB",
                ts.len(),
                all as f64 / 1048576.0,
                own_bytes as f64 / 1048576.0,
                tracked as f64 / 1048576.0,
                dx as f64 / 1048576.0,
                uncounted_mib
            );
            assert!(
                uncounted_mib.abs() <= 2.0,
                "expected <=2 MiB uncounted VRAM overhead, got {uncounted_mib:+.2} MiB"
            );
            drop(ts);
            let (mut all2, mut taken2) = (0u64, 0u64);
            larp_d3d12ma_bytes(heaps, &mut all2, &mut taken2);
            let dx2 = qvram(&adp).saturating_sub(b0);
            eprintln!(
                "[TEXHEAP FIX after drop] d3d12ma_all={:.2} MiB | dxgi=+{:.2} MiB (extra={:+.2} MiB)",
                all2 as f64 / 1048576.0,
                dx2 as f64 / 1048576.0,
                (dx2 as i64 - all2 as i64) as f64 / 1048576.0
            );
            assert!(
                ((dx2 as i64 - all2 as i64).abs() as f64) <= 2.0 * 1048576.0,
                "expected 2 MiB 4K spare block not rounded up to 4 MiB"
            );
        }
    }
}

static BLOCK_USED: OnceLock<u64> = OnceLock::new();

pub(crate) fn block_bytes() -> u64 {
    *BLOCK_USED.get().unwrap_or(&BLOCK)
}

/// The allocator and its pools (the shim's `Heaps`), kept for the run.
struct Allocator(*mut c_void);
// SAFETY: D3D12 Memory Allocator's allocator is made for use from any
// thread (its own locks).
unsafe impl Send for Allocator {}
// SAFETY: as above.
unsafe impl Sync for Allocator {}

static ALLOCATOR: OnceLock<Option<Allocator>> = OnceLock::new();

fn allocator(host: &crate::host::Host) -> Option<&'static Allocator> {
    ALLOCATOR
        .get_or_init(|| {
            let block = *BLOCK_USED.get_or_init(|| match std::env::var("LARP_TEX_BLOCK_MB") {
                Ok(asked) => block_for(Some(&asked), crate::cardmem::figures().map(|f| f.budget)),
                Err(_) if crate::cardmem::small_card() => BLOCK_SMALL_CARD,
                Err(_) => BLOCK,
            });
            // SAFETY: plain queries and object creation; the allocator
            // holds the device and the adapter it is given.
            let made = unsafe {
                (|| -> windows::core::Result<Allocator> {
                    let adapter: IDXGIAdapter = CreateDXGIFactory2::<IDXGIFactory4>(DXGI_CREATE_FACTORY_FLAGS(0))?
                        .EnumAdapterByLuid(host.device.GetAdapterLuid())?;
                    let mut allocator = std::ptr::null_mut();
                    larp_d3d12ma_create(host.device.as_raw(), adapter.as_raw(), block, &mut allocator).ok()?;
                    Ok(Allocator(allocator))
                })()
            };
            match made {
                Ok(allocator) => {
                    tracing::info!(
                        "placed textures: host textures cut from D3D12 Memory Allocator's heaps of {} MB in the \
                         layer's pools, a heap made while the card's budget allows",
                        block >> 20
                    );
                    Some(allocator)
                }
                Err(e) => {
                    tracing::error!(error = %e, "placed textures: no allocator for their host textures: none is made");
                    None
                }
            }
        })
        .as_ref()
}

/// A host texture of `desc` (the host's layout) in `state`, placed in a
/// piece of a heap of the allocator's (module comment: whether one may be
/// made for it). `None`, said once, if the allocator or the host refuses
/// it.
#[track_caller]
pub(crate) fn texture(
    host: &crate::host::Host,
    desc: *const D3D12_RESOURCE_DESC,
    state: D3D12_RESOURCE_STATES,
) -> Option<ID3D12Resource> {
    let allocator = allocator(host)?;
    let mut texture = std::ptr::null_mut();
    let (mut bytes, mut how, mut saved) = (0u64, 0u32, 0u64);
    let grow = crate::cardmem::may_grow(block_bytes());
    // SAFETY: the allocator and the device are live; `desc` is a whole
    // description the caller holds; the out pointers are ours.
    let made = unsafe {
        larp_d3d12ma_texture(
            allocator.0,
            host.device.as_raw(),
            desc,
            state.0,
            grow.into(),
            &mut texture,
            &mut bytes,
            &mut how,
            &mut saved,
        )
    };
    if made.is_err() || texture.is_null() {
        static SAID: std::sync::Once = std::sync::Once::new();
        SAID.call_once(|| {
            tracing::error!(
                error = %windows::core::Error::from(made),
                bytes,
                "placed textures: a host texture could not be placed in a heap: none is made (said once)"
            );
        });
        return None;
    }
    match how & 3 {
        1 => crate::cardmem::add(crate::cardmem::PAST_TARGET, 1),
        2 => crate::cardmem::add(crate::cardmem::OWN_HEAP, 1),
        _ => {}
    }
    crate::cardmem::add(crate::cardmem::PLACED, 1);
    if how & 4 != 0 {
        crate::cardmem::add(crate::cardmem::PLACED_SMALL, 1);
        crate::cardmem::add(crate::cardmem::PLACED_SMALL_SAVED, saved);
    }
    crate::made::at("texture placed in a heap", bytes);
    // SAFETY: a reference the call gave us.
    let res = unsafe { ID3D12Resource::from_raw(texture) };
    if how & 3 == 2 {
        crate::hostmem::committed_sized(crate::hostmem::Pool::Streamed, crate::hostmem::Place::Card, &res, bytes);
    }
    Some(res)
}

/// The bytes of the heaps on the card and, of them, those in pieces taken
/// (the allocator's own counts); `None` before the first texture. A piece
/// given back is free space of its heap, for the next texture: the heap
/// itself goes back to the system only when it is empty, so letting
/// textures go lowers the second figure and, as a rule, not the card's
/// memory in use.
pub(crate) fn bytes() -> Option<[u64; 2]> {
    let allocator = ALLOCATOR.get()?.as_ref()?;
    let (mut heaps, mut taken) = (0u64, 0u64);
    // SAFETY: the allocator is live for the run; the out pointers are ours.
    unsafe { larp_d3d12ma_bytes(allocator.0, &mut heaps, &mut taken) };
    Some([heaps, taken])
}

/// The pools' heaps, their count and bytes, and the bytes of all the
/// allocator's heaps (the rest are heaps of one texture); `None` before
/// the first texture. A pass over the heaps: for a line, not a frame.
pub(crate) fn blocks() -> Option<[u64; 3]> {
    let allocator = ALLOCATOR.get()?.as_ref()?;
    let (mut count, mut pooled, mut all, mut taken) = (0u64, 0u64, 0u64, 0u64);
    // SAFETY: the allocator is live for the run; the out pointers are ours.
    unsafe {
        larp_d3d12ma_blocks(allocator.0, &mut count, &mut pooled);
        larp_d3d12ma_bytes(allocator.0, &mut all, &mut taken);
    }
    let own = crate::hostmem::pool_bytes(crate::hostmem::Pool::Streamed, crate::hostmem::Place::Card);
    Some([count, pooled, all.saturating_add(own)])
}
