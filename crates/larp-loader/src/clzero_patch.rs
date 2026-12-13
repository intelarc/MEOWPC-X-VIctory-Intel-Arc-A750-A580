//! In-place patching of Zen 2 `clzero` zeroing loops (`LARP_PATCH_CLZERO=1`) and
//! `monitorx`/`mwaitx` wait instructions (`LARP_PATCH_WAITS=1`) for non-AMD (Intel) CPUs.
//!
//! Ported from `dsvk/bandaid` (Darner's stub idea + DILIH wait replacement), kept in an
//! isolated module with minimal hooks in `console_insn.rs` for clean upstream merges.

#[cfg(windows)]
use std::sync::atomic::{AtomicBool, AtomicU32, AtomicU64, AtomicUsize, Ordering::Relaxed};

#[cfg(windows)]
use windows_sys::Win32::System::Diagnostics::Debug::FlushInstructionCache;
#[cfg(windows)]
use windows_sys::Win32::System::Memory::{
    MEM_COMMIT, MEM_RESERVE, PAGE_EXECUTE_READWRITE, VirtualAlloc, VirtualProtect,
};
#[cfg(windows)]
use windows_sys::Win32::System::Threading::GetCurrentProcess;

#[cfg(any(windows, test))]
pub(super) const BUSY: u64 = 0;
const LOOP_LEN: usize = 12;
const STUB_ROOM: u64 = 128;
const STUB_LEN: usize = 86;
#[cfg(windows)]
const STUB_REGION: u64 = 0x1_0000;
#[cfg(windows)]
const STUB_REGIONS: usize = 8;
const REACH: u64 = 0x7fff_0000;

#[cfg(windows)]
const LOOPS: usize = 512;
#[cfg(windows)]
static STUBS: [[AtomicU64; 2]; STUB_REGIONS] =
    [const { [const { AtomicU64::new(0) }; 2] }; STUB_REGIONS];
#[cfg(windows)]
static LOOP: [[AtomicU64; 2]; LOOPS] = [const { [const { AtomicU64::new(0) }; 2] }; LOOPS];
#[cfg(windows)]
static LOOP_COUNT: AtomicUsize = AtomicUsize::new(0);
#[cfg(windows)]
static REFUSED: [[AtomicU64; 2]; 64] = [const { [const { AtomicU64::new(0) }; 2] }; 64];
#[cfg(windows)]
static REFUSED_COUNT: AtomicUsize = AtomicUsize::new(0);

#[cfg(windows)]
pub(super) fn patches() -> bool {
    static ON: AtomicU32 = AtomicU32::new(0);
    match ON.load(Relaxed) {
        1 => false,
        2 => true,
        _ => {
            let is = std::env::var("LARP_PATCH_CLZERO").is_ok_and(|v| v.trim() == "1");
            ON.store(if is { 2 } else { 1 }, Relaxed);
            is
        }
    }
}

#[cfg(windows)]
pub(super) fn patches_waits() -> bool {
    static ON: AtomicU32 = AtomicU32::new(0);
    match ON.load(Relaxed) {
        1 => false,
        2 => true,
        _ => {
            let is = std::env::var("LARP_PATCH_WAITS").is_ok_and(|v| v.trim() == "1");
            ON.store(if is { 2 } else { 1 }, Relaxed);
            is
        }
    }
}

#[cfg(windows)]
pub(super) fn loop_is_replaced(at: u64) -> bool {
    let n = LOOP_COUNT.load(std::sync::atomic::Ordering::Acquire).min(LOOPS);
    LOOP.iter().take(n).any(|l| l[0].load(Relaxed) == at)
}

#[cfg(windows)]
fn loop_room() -> bool {
    LOOP_COUNT.load(Relaxed) < LOOPS
}

#[cfg(windows)]
fn loop_replaced(at: u64, stub: u64) -> bool {
    let n = LOOP_COUNT.load(Relaxed);
    let Some(slot) = LOOP.get(n) else { return false };
    slot[1].store(stub, Relaxed);
    slot[0].store(at, Relaxed);
    LOOP_COUNT.store(n + 1, std::sync::atomic::Ordering::Release);
    true
}

#[cfg(windows)]
pub(super) fn loop_is_refused(at: u64) -> bool {
    REFUSED.iter().all(|l| l[0].load(Relaxed) != 0)
        || REFUSED.iter().any(|l| l[0].load(Relaxed) == at)
}

#[cfg(windows)]
pub(super) fn loop_refused(at: u64, reason: u64) {
    for slot in &REFUSED {
        let now = slot[0].load(Relaxed);
        if now == at {
            return;
        }
        if now == 0
            && slot[0]
                .compare_exchange(0, at, Relaxed, Relaxed)
                .map_or_else(|n| n == at, |_| true)
        {
            slot[1].store(reason, Relaxed);
            REFUSED_COUNT.fetch_add(1, Relaxed);
            return;
        }
    }
}

/// Checks for the exact 12-byte Zen 2 zeroing loop:
/// `0f 01 fc` (`clzero`), `48 83 c0 40` (`add rax, 40h`), 3-byte `cmp rax, reg`, `72 f4` (`jb -12`).
fn loop_form(bytes: &[u8]) -> Option<[u8; 3]> {
    let bytes = bytes.get(..LOOP_LEN)?;
    if bytes.get(..7)? != [0x0f, 0x01, 0xfc, 0x48, 0x83, 0xc0, 0x40]
        || bytes.get(10..)? != [0x72, 0xf4]
    {
        return None;
    }
    let cmp: [u8; 3] = bytes.get(7..10)?.try_into().ok()?;
    let form = cmp[0] & 0xf8 == 0x48
        && cmp[0] & 0x02 == 0
        && matches!(cmp[1], 0x39 | 0x3b)
        && cmp[2] & 0xc0 == 0xc0;
    form.then_some(cmp)
}

fn stub_code(at: u64, stub: u64, cmp: [u8; 3], limit: usize) -> Option<[u8; STUB_LEN]> {
    if limit == 4 || limit > 15 || at.abs_diff(stub) > REACH {
        return None;
    }
    let s: u8 = if limit == 1 { 2 } else { 1 };
    let mut code = [0u8; STUB_LEN];
    let mut n = 0;
    let mut put = |bytes: &[u8]| {
        for &b in bytes {
            if let Some(slot) = code.get_mut(n) {
                *slot = b;
            }
            n += 1;
        }
    };
    put(&[0x50 + s]);
    put(&[0x48, 0x89, 0xc0 | s]);
    put(&[0x48, 0x83, 0xe0 | s, 0xc0]);
    put(&[0x48, 0xc7, s, 0, 0, 0, 0]);
    for k in 1..8u8 {
        put(&[0x48, 0xc7, 0x40 | s, 8 * k, 0, 0, 0, 0]);
    }
    put(&[0x48, 0x83, 0xc0, 0x40]);
    put(&cmp);
    let back = 1i64 - (3 + 4 + 7 + 7 * 8 + 4 + 3 + 2 + 1);
    put(&[0x72, back as i8 as u8]);
    put(&[0x58 + s]);
    let to = (at.wrapping_add(LOOP_LEN as u64)).wrapping_sub(stub.wrapping_add(STUB_LEN as u64))
        as i64;
    let to = i32::try_from(to).ok()?;
    put(&[0xe9]);
    put(&to.to_le_bytes());
    (n == STUB_LEN).then_some(code)
}

fn jump_to(at: u64, stub: u64) -> Option<[u8; 5]> {
    let to = i32::try_from(stub.wrapping_sub(at.wrapping_add(5)) as i64).ok()?;
    let d = to.to_le_bytes();
    Some([0xe9, d[0], d[1], d[2], d[3]])
}

#[cfg(windows)]
unsafe fn stub_room(at: u64) -> Option<u64> {
    let per = STUB_REGION / STUB_ROOM;
    let mut free = None;
    for (i, region) in STUBS.iter().enumerate() {
        let base = region[0].load(Relaxed);
        if base == 0 {
            free = free.or(Some(i));
            continue;
        }
        let used = region[1].load(Relaxed);
        if used < per && at.abs_diff(base) < REACH - STUB_REGION {
            region[1].store(used + 1, Relaxed);
            return Some(base + used * STUB_ROOM);
        }
    }
    let region = STUBS.get(free?)?;
    let near = at & !(STUB_REGION - 1);
    for k in 1..(REACH - STUB_REGION) >> 20 {
        for want in [near.checked_sub(k << 20), near.checked_add(k << 20)]
            .into_iter()
            .flatten()
        {
            // SAFETY: probes an unused address within +/-2 GiB for executable stub storage.
            let got = unsafe {
                VirtualAlloc(
                    want as *const _,
                    STUB_REGION as usize,
                    MEM_RESERVE | MEM_COMMIT,
                    PAGE_EXECUTE_READWRITE,
                )
            } as u64;
            if got != 0 {
                region[1].store(1, Relaxed);
                region[0].store(got, Relaxed);
                return Some(got);
            }
        }
    }
    None
}

#[cfg(windows)]
#[target_feature(enable = "cmpxchg16b")]
unsafe fn swap16(word: *mut u128, old: u128, new: u128) -> bool {
    use std::sync::atomic::Ordering::SeqCst;
    // SAFETY: caller guarantees 16-byte alignment, writability, and cmpxchg16b support.
    unsafe { std::arch::x86_64::cmpxchg16b(word, old, new, SeqCst, SeqCst) == old }
}

/// Atomically patches a 12-byte `clzero` zeroing loop at `at` with a 5-byte jump to a
/// plain-store stub. Shares `replacing` with `console_insn::jump_over`.
#[cfg(windows)]
pub(super) unsafe fn patch_loop(
    replacing: &AtomicBool,
    at: u64,
    bytes: &[u8],
    limit: usize,
    end: u64,
) -> Result<(), u64> {
    let Some(cmp) = loop_form(bytes).filter(|_| end == at.wrapping_add(LOOP_LEN as u64)) else {
        return Err(1);
    };
    if limit == 4 {
        return Err(2);
    }
    let narrow = (at & 7) + 5 <= 8;
    if !narrow && ((at & 15) + 5 > 16 || !std::is_x86_feature_detected!("cmpxchg16b")) {
        return Err(3);
    }
    if !loop_room() {
        return Err(5);
    }
    if replacing.swap(true, std::sync::atomic::Ordering::Acquire) {
        return Err(BUSY);
    }
    // SAFETY: `replacing` serializes code-page patching across threads.
    let done = unsafe { patch_loop_held(at, cmp, limit, narrow) };
    replacing.store(false, std::sync::atomic::Ordering::Release);
    done
}

#[cfg(windows)]
unsafe fn patch_loop_held(at: u64, cmp: [u8; 3], limit: usize, narrow: bool) -> Result<(), u64> {
    // SAFETY: caller holds `replacing`.
    let Some(stub) = (unsafe { stub_room(at) }) else {
        return Err(4);
    };
    let (Some(code), Some(jump)) = (stub_code(at, stub, cmp, limit), jump_to(at, stub)) else {
        return Err(4);
    };
    // SAFETY: newly allocated stub slot, unreachable until the jump below lands.
    unsafe { std::ptr::copy_nonoverlapping(code.as_ptr(), stub as *mut u8, STUB_LEN) };
    const OLD: [u8; 5] = [0x0f, 0x01, 0xfc, 0x48, 0x83];
    let word = if narrow { at & !7 } else { at & !15 };
    let len = if narrow { 8 } else { 16 };
    let shift = 8 * (at - word) as u32;
    let wide = |b: [u8; 5]| {
        u128::from(b[0])
            | u128::from(b[1]) << 8
            | u128::from(b[2]) << 16
            | u128::from(b[3]) << 24
            | u128::from(b[4]) << 32
    };
    let mask = 0xff_ffff_ffffu128 << shift;
    let mut protection = 0;
    // SAFETY: atomic 8- or 16-byte swap on aligned code word with original protection restored.
    unsafe {
        if VirtualProtect(word as *const _, len, PAGE_EXECUTE_READWRITE, &mut protection) == 0 {
            return Err(6);
        }
        let swapped = if narrow {
            let cell = AtomicU64::from_ptr(word as *mut u64);
            let old = cell.load(Relaxed);
            u128::from(old) & mask == wide(OLD) << shift
                && cell
                    .compare_exchange(
                        old,
                        ((u128::from(old) & !mask) | wide(jump) << shift) as u64,
                        Relaxed,
                        Relaxed,
                    )
                    .is_ok()
        } else {
            let old = (word as *const u128).read();
            old & mask == wide(OLD) << shift
                && swap16(
                    word as *mut u128,
                    old,
                    (old & !mask) | wide(jump) << shift,
                )
        };
        VirtualProtect(word as *const _, len, protection, &mut protection);
        if !swapped {
            return Err(7);
        }
        FlushInstructionCache(GetCurrentProcess(), at as *const _, 5);
    }
    loop_replaced(at, stub);
    Ok(())
}

#[cfg(any(windows, test))]
pub(super) fn is_wait_patch(bytes: &[u8]) -> bool {
    matches!(bytes, [0x0f, 0x1f, 0x00, ..] | [0xf3, 0x90, 0x90, ..])
}

#[cfg(windows)]
pub(super) unsafe fn patch_wait(
    replacing: &AtomicBool,
    at: u64,
    old: [u8; 3],
    new: [u8; 3],
) -> bool {
    let narrow = (at & 7) + 3 <= 8;
    if !narrow && ((at & 15) + 3 > 16 || !std::is_x86_feature_detected!("cmpxchg16b")) {
        return false;
    }
    if replacing.swap(true, std::sync::atomic::Ordering::Acquire) {
        return false;
    }
    let word = if narrow { at & !7 } else { at & !15 };
    let len = if narrow { 8 } else { 16 };
    let shift = 8 * (at - word) as u32;
    let wide = |b: [u8; 3]| {
        (u128::from(b[0]) | u128::from(b[1]) << 8 | u128::from(b[2]) << 16) << shift
    };
    let mask = 0xff_ffffu128 << shift;
    let mut protection = 0;
    // SAFETY: atomic 8- or 16-byte swap on aligned code word with original protection restored.
    let swapped = unsafe {
        if VirtualProtect(word as *const _, len, PAGE_EXECUTE_READWRITE, &mut protection) == 0 {
            false
        } else {
            let swapped = if narrow {
                let cell = AtomicU64::from_ptr(word as *mut u64);
                let was = cell.load(Relaxed);
                u128::from(was) & mask == wide(old)
                    && cell
                        .compare_exchange(
                            was,
                            ((u128::from(was) & !mask) | wide(new)) as u64,
                            Relaxed,
                            Relaxed,
                        )
                        .is_ok()
            } else {
                let was = (word as *const u128).read();
                was & mask == wide(old)
                    && swap16(word as *mut u128, was, (was & !mask) | wide(new))
            };
            VirtualProtect(word as *const _, len, protection, &mut protection);
            if swapped {
                FlushInstructionCache(GetCurrentProcess(), at as *const _, 3);
            }
            swapped
        }
    };
    replacing.store(false, std::sync::atomic::Ordering::Release);
    swapped
}

#[cfg(test)]
mod tests {
    use super::*;
    use iced_x86::{Code, Decoder, DecoderOptions, Register};

    const LOOP_R8: [u8; 12] = [0x0f, 0x01, 0xfc, 0x48, 0x83, 0xc0, 0x40, 0x4c, 0x39, 0xc0, 0x72, 0xf4];
    const LOOP_RCX: [u8; 12] = [0x0f, 0x01, 0xfc, 0x48, 0x83, 0xc0, 0x40, 0x48, 0x39, 0xc8, 0x72, 0xf4];

    #[test]
    fn loop_form_and_stub_decode() {
        assert_eq!(loop_form(&LOOP_R8), Some([0x4c, 0x39, 0xc0]));
        assert_eq!(loop_form(&LOOP_RCX), Some([0x48, 0x39, 0xc8]));
        assert_eq!(loop_form(&LOOP_RCX[..11]), None);
        for (bytes, limit, scratch) in [(LOOP_R8, 8usize, Register::RCX), (LOOP_RCX, 1, Register::RDX)] {
            let cmp = loop_form(&bytes).unwrap();
            let (at, stub) = (0x7ff6_1000_0010u64, 0x7ff6_0ff0_0000u64);
            let code = stub_code(at, stub, cmp, limit).unwrap();
            let mut decoder = Decoder::with_ip(64, &code, stub, DecoderOptions::NONE);
            let mut all = Vec::new();
            while decoder.can_decode() {
                all.push(decoder.decode());
            }
            assert_eq!(all.len(), 16);
            assert_eq!((all[0].code(), all[0].op0_register()), (Code::Push_r64, scratch));
            assert_eq!((all[15].code(), all[15].near_branch_target()), (Code::Jmp_rel32_64, at + 12));
            let jump = jump_to(at, stub).unwrap();
            let j = Decoder::with_ip(64, &jump, at, DecoderOptions::NONE).decode();
            assert_eq!((j.code(), j.near_branch_target()), (Code::Jmp_rel32_64, stub));
        }
        assert!(stub_code(0x1000_0000, 0x1001_0000, [0x48, 0x39, 0xe0], 4).is_none());
    }

    #[cfg(windows)]
    #[test]
    fn replaced_loop_runs_and_zeroes_lines() {
        static TEST_REPLACING: AtomicBool = AtomicBool::new(false);
        // SAFETY: allocates private RWX test buffer, patches loops, and executes stubs.
        unsafe {
            let code = VirtualAlloc(
                std::ptr::null(),
                0x1000,
                MEM_RESERVE | MEM_COMMIT,
                PAGE_EXECUTE_READWRITE,
            ) as *mut u8;
            assert!(!code.is_null());
            let head_r8 = [0x48, 0x89, 0xc8, 0x49, 0x89, 0xd0];
            let head_rcx = [0x48, 0x89, 0xc8, 0x48, 0x89, 0xd1];
            let place = |from: usize, head: [u8; 6], body: [u8; 12], tail: &[u8]| {
                std::ptr::copy_nonoverlapping(head.as_ptr(), code.add(from), 6);
                std::ptr::copy_nonoverlapping(body.as_ptr(), code.add(from + 6), 12);
                std::ptr::copy_nonoverlapping(tail.as_ptr(), code.add(from + 18), tail.len());
            };
            place(10, head_r8, LOOP_R8, &[0x49, 0x89, 0x09, 0xc3]);
            place(78, head_rcx, LOOP_RCX, &[0x49, 0x89, 0x11, 0xc3]);
            place(134, head_r8, LOOP_R8, &[0xc3]);
            let at = |offset: usize| code.add(offset) as u64;
            let bytes = |offset: usize| std::slice::from_raw_parts(code.add(offset), 12);
            assert_eq!(patch_loop(&TEST_REPLACING, at(16), bytes(16), 8, at(28)), Ok(()));
            assert_eq!(patch_loop(&TEST_REPLACING, at(84), bytes(84), 1, at(96)), Ok(()));
            assert_eq!(patch_loop(&TEST_REPLACING, at(140), bytes(140), 8, at(152)), Err(3));
            assert!(loop_is_replaced(at(16)) && loop_is_replaced(at(84)));
            assert!(!loop_is_replaced(at(140)));

            #[repr(align(64))]
            struct Lines([u8; 64 * 8]);
            let mut lines = Lines([0xff; 64 * 8]);
            for entry in [10usize, 78] {
                let run: extern "win64" fn(u64, u64, u64, *mut u64) -> u64 =
                    std::mem::transmute(code.add(entry));
                for (first, limit, zeroed) in [
                    (64u64, 64 * 5, 4u64),
                    (64 + 17, 64 * 3, 2),
                    (64 * 2, 64 * 2, 1),
                    (64 * 3 + 1, 64, 1),
                    (64, 64 * 4 + 1, 4),
                ] {
                    lines.0.fill(0xff);
                    let base = std::hint::black_box(lines.0.as_mut_ptr()) as u64;
                    let mut scratch = 0u64;
                    let rax = run(base + first, base + limit, 0, &mut scratch);
                    let line = first / 64;
                    assert_eq!(rax, base + first + 64 * zeroed);
                    for (i, b) in std::hint::black_box(&lines.0).iter().enumerate() {
                        let inside = (i as u64) / 64 >= line && (i as u64) / 64 < line + zeroed;
                        assert_eq!(*b, if inside { 0 } else { 0xff });
                    }
                    assert_eq!(scratch, if entry == 10 { base + first } else { base + limit });
                }
            }
        }
    }
}
