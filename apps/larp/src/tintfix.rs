//! `LARP_TINT_FIX=1` (off by default; larpcity/larp #553 by dot-mike): the
//! title's per-object lookup in the frame's instance map (`title+0x50EB750`,
//! the view finish job's fill of one item) gives up on a key the map does not
//! hold, instead of probing for it for ever.
//!
//! Uses `vpabsb` so only empty control byte `0x80` terminates the probe (stepping
//! past `0xFE` deleted marks). Both writes verify stock bytes first; retail build only.

const KNOWN_BLAKE3: &str = "b99f876b74d4a77f03af5f878223b27bd647b5c35a79d5decd9f716504239e93";
const STEP: usize = 0x050E_B9D1;
const STOCK_STEP: [u8; 7] = [0xFF, 0xC0, 0xE9, 0x37, 0xFE, 0xFF, 0xFF];
const CAVE: usize = 0x055E_824D;
const EXIT: usize = 0x050E_B910;
const LOOP: usize = 0x050E_B80F;

fn rel(from_end: usize, to: usize) -> [u8; 4] {
    ((to as i64 - from_end as i64) as i32).to_le_bytes()
}

fn cave_code() -> Vec<u8> {
    let mut cave = vec![
        0x4C, 0x8D, 0x1C, 0xC0, // lea r11, [rax + rax*8]
        0x49, 0xC1, 0xE3, 0x04, // shl r11, 4
        0xC4, 0xA2, 0x79, 0x1C, 0x0C, 0x1A, // vpabsb xmm1, [rdx + r11]
        0xC5, 0x79, 0xD7, 0xD9, // vpmovmskb r11d, xmm1
        0x45, 0x85, 0xDB, // test r11d, r11d
        0x0F, 0x85, // jne EXIT
    ];
    cave.extend(rel(CAVE + cave.len() + 4, EXIT));
    cave.extend([0xFF, 0xC0, 0xE9]); // inc eax; jmp LOOP
    cave.extend(rel(CAVE + cave.len() + 4, LOOP));
    cave
}

fn step_code() -> Vec<u8> {
    let mut step = vec![0xE9];
    step.extend(rel(STEP + 5, CAVE));
    step.extend([0x90, 0x90]);
    step
}

pub fn install(blake3_hex: &str, base: usize) {
    if !std::env::var("LARP_TINT_FIX").is_ok_and(|v| matches!(v.trim(), "1" | "on" | "true")) {
        return;
    }
    if blake3_hex != KNOWN_BLAKE3 {
        tracing::warn!("LARP_TINT_FIX: not for this build, not placed");
        return;
    }
    let cave = cave_code();
    let padding = vec![0xCC; cave.len()];
    // SAFETY: known build before any title code runs; stock bytes verified first.
    let placed = unsafe {
        larp_loader::patch(base + CAVE, &padding, &cave)
            .and_then(|()| larp_loader::patch(base + STEP, &STOCK_STEP, &step_code()))
    };
    match placed {
        Ok(()) => tracing::info!("hook: the instance map lookup returns on a key it does not hold (LARP_TINT_FIX)"),
        Err(e) => tracing::warn!("hook: LARP_TINT_FIX not placed: {e}"),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn empty_bit(c: u8) -> bool {
        (c as i8).wrapping_abs() as u8 & 0x80 != 0
    }

    fn probe(groups: &[([u8; 16], [u32; 16])], tag: u8, key: u32, first: usize, limit: usize) -> Result<Option<(usize, usize)>, ()> {
        for g in (first..).take(limit) {
            let (ctrl, keys) = &groups[g % groups.len()];
            if let Some(i) = (0..16).find(|&i| ctrl[i] == tag && keys[i] == key) {
                return Ok(Some((g % groups.len(), i)));
            }
            if ctrl.iter().any(|&c| empty_bit(c)) {
                return Ok(None);
            }
        }
        Err(())
    }

    #[test]
    fn only_0x80_reads_as_empty() {
        for c in 0..=255u8 {
            assert_eq!(empty_bit(c), c == 0x80, "{c:#x}");
        }
    }

    #[test]
    fn a_held_key_past_a_deleted_mark_is_found_and_a_missing_one_ends() {
        let full = |tag: u8, key: u32| ([tag; 16], [key; 16]);
        let mut deleted = full(0x11, 1);
        deleted.0[3] = 0xFE;
        let mut target = full(0x22, 7);
        target.1[5] = 42;
        target.0[5] = 0x33;
        let mut with_empty = full(0x11, 1);
        with_empty.0[9] = 0x80;
        let groups = [deleted, target, with_empty];
        assert_eq!(probe(&groups, 0x33, 42, 0, 64), Ok(Some((1, 5))));
        assert_eq!(probe(&groups, 0x33, 43, 0, 64), Ok(None));
        assert_eq!(probe(&groups[..2], 0x33, 43, 0, 64), Err(()));
    }

    #[test]
    fn the_jumps_land_where_they_should() {
        let cave = cave_code();
        assert_eq!(cave.len(), 34, "fits the padding #553 measured");
        let at = |i: usize| i32::from_le_bytes(cave[i..i + 4].try_into().unwrap()) as i64;
        assert_eq!(CAVE as i64 + 27 + at(23), EXIT as i64);
        assert_eq!(CAVE as i64 + 34 + at(30), LOOP as i64);
        let step = step_code();
        assert_eq!(step.len(), STOCK_STEP.len());
        let to = i32::from_le_bytes(step[1..5].try_into().unwrap()) as i64;
        assert_eq!(STEP as i64 + 5 + to, CAVE as i64);
        let stock = i32::from_le_bytes(STOCK_STEP[3..7].try_into().unwrap()) as i64;
        assert_eq!(STEP as i64 + 7 + stock, LOOP as i64);
    }
}
