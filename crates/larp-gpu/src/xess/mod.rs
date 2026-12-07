//! Intel XeSS-SR (XMX) upscaler and Intel XeLL low-latency integration (`libxess.dll`, `libxell.dll`).
//! Vendor DLLs are loaded dynamically from `LARP_XESS_PATH` / `LARP_XESS_DIR` / `<exe_dir>\xess\`
//! and are never bundled or redistributed.

pub(crate) mod abi;
pub(crate) mod fg;
mod fg_abi;
mod sanitize;
pub(crate) mod sr;
pub(crate) mod xell;

use std::sync::OnceLock;

use abi::XessQualitySetting;

pub use sr::{prepare, ready, version};

pub(crate) fn xell_enabled() -> bool {
    static ON: OnceLock<bool> = OnceLock::new();
    *ON.get_or_init(|| {
        !matches!(
            std::env::var("LARP_XELL")
                .ok()
                .map(|v| v.trim().to_ascii_lowercase())
                .as_deref(),
            Some("0" | "off" | "false")
        )
    })
}

pub(crate) fn configured_quality() -> Option<XessQualitySetting> {
    static Q: OnceLock<Option<XessQualitySetting>> = OnceLock::new();
    *Q.get_or_init(|| {
        let raw = std::env::var("LARP_XESS_QUALITY").ok()?;
        match raw.trim().to_ascii_lowercase().as_str() {
            "ultra_performance" | "up" => Some(XessQualitySetting::UltraPerformance),
            "performance" | "perf" | "p" => Some(XessQualitySetting::Performance),
            "balanced" | "bal" | "b" => Some(XessQualitySetting::Balanced),
            "quality" | "qual" | "q" => Some(XessQualitySetting::Quality),
            "ultra_quality" | "uq" => Some(XessQualitySetting::UltraQuality),
            "ultra_quality_plus" | "uqp" => Some(XessQualitySetting::UltraQualityPlus),
            "aa" | "native" | "native_aa" => Some(XessQualitySetting::Aa),
            other => {
                tracing::warn!(value = other, "unknown LARP_XESS_QUALITY; inferring from render ratio");
                None
            }
        }
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn xess_flag_mapping_and_quality_inference() {
        let flags = sr::map_ffx_flags_to_xess((1 << 0) | (1 << 2) | (1 << 3), false, true);
        assert_ne!(flags & abi::XESS_INIT_FLAG_INVERTED_DEPTH, 0);
        assert_ne!(flags & abi::XESS_INIT_FLAG_JITTERED_MV, 0);
        assert_ne!(flags & abi::XESS_INIT_FLAG_RESPONSIVE_PIXEL_MASK, 0);
        assert_eq!(flags & abi::XESS_INIT_FLAG_LDR_INPUT_COLOR, 0);
        assert_eq!(sr::pick_quality([1920, 1072], [1920, 1080]), XessQualitySetting::Aa);
        assert_eq!(sr::pick_quality([1472, 832], [1920, 1080]), XessQualitySetting::UltraQualityPlus);
        assert_eq!(sr::pick_quality([1280, 720], [1920, 1080]), XessQualitySetting::UltraQuality);
        assert_eq!(sr::pick_quality([1120, 624], [1920, 1080]), XessQualitySetting::Quality);
        assert_eq!(sr::pick_quality([960, 544], [1920, 1080]), XessQualitySetting::Balanced);
        assert_eq!(sr::pick_quality([832, 464], [1920, 1080]), XessQualitySetting::Performance);
        assert_eq!(sr::pick_quality([640, 368], [1920, 1080]), XessQualitySetting::UltraPerformance);
    }
}
