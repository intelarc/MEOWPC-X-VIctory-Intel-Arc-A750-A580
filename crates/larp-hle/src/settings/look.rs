//! The settings menu's new look: the same options and input as the
//! classic panel (`super::menu`), laid out in tabs and sections over the
//! whole output and painted on the processor with GDI (Segoe UI and
//! Bahnschrift) into a picture `larp_gpu::overlay` shows in the middle.
//! Left and right change the option picked at once; the shoulders, Tab,
//! the page keys, Q and E turn the tabs; M goes back to the classic panel.
//! If the picture cannot be painted the classic panel is shown instead.

use std::collections::HashMap;
use std::ffi::c_void;
use std::sync::Arc;

use larp_game::settings::{Page, When};

use super::State;
use super::menu::{self, BACK, CONFIRM, DOWN, LEFT, NEXT_PAGE, PREV_PAGE, RIGHT, UP};

/// Where the cursor is in the new look.
#[derive(Default)]
pub(super) struct Place {
    tab: usize,
    /// Per tab: the row picked (an index into the tab's rows).
    row: Vec<usize>,
}

/// A row of a tab: an option (an index into the state's) or the menu's style.
#[derive(Clone, Copy, PartialEq, Eq, Debug)]
pub(super) enum Item {
    Opt(usize),
    Style,
}

struct Section {
    title: &'static str,
    items: Vec<Item>,
}

struct Tab {
    name: &'static str,
    sections: Vec<Section>,
}

/// The tested options' places: tab, then its sections and their keys. A
/// key that is not an option is passed over; `*style` is the menu's style.
const LAYOUT: &[(&str, &[(&str, &[&str])])] = &[
    (
        "look.tab.display",
        &[
            ("look.section.output", &["resolution", "scaling_mode", "frame_rate", "sync_interval"]),
            ("look.section.image", &["gamma", "exposure"]),
            ("look.section.language", &["language"]),
            ("look.section.menu", &["*style"]),
        ],
    ),
    (
        "look.tab.upscaling",
        &[
            ("look.section.upscaler", &["upscaler", "upscaler_mode", "upscaler_sharpening"]),
            ("look.section.detail", &["taa", "texture_detail"]),
        ],
    ),
    (
        "look.tab.frames",
        &[
            ("look.section.generation", &["frame_generation", "frame_generator"]),
            ("look.section.latency", &["reflex"]),
            ("look.section.blur", &["motion_blur", "motion_blur_limit", "motion_blur_scale"]),
        ],
    ),
];

/// The untested options' tabs, by their keys.
const UNTESTED_TABS: [&str; 4] = ["look.tab.quality", "look.tab.shadows", "look.tab.textures", "look.tab.water"];

fn untested_tab(key: &str) -> usize {
    if key.contains("shadow") || key.starts_with("rt_") {
        1
    } else if key.starts_with("water") || key.starts_with("volumetrics") {
        3
    } else if key.starts_with("tex_")
        || key.contains("lod")
        || key.contains("texture")
        || key.contains("mip")
        || key.contains("cull")
        || key.contains("decoration")
    {
        2
    } else {
        0
    }
}

/// The tabs with the options there are, every option in one of them.
fn tabs(s: &State) -> Vec<Tab> {
    let find = |key: &str| s.opts.iter().position(|o| o.def.key == key);
    let mut placed = vec![false; s.opts.len()];
    let mut tabs: Vec<Tab> = LAYOUT
        .iter()
        .map(|(name, sections)| Tab {
            name,
            sections: sections
                .iter()
                .map(|(title, keys)| Section {
                    title,
                    items: keys
                        .iter()
                        .filter_map(|&k| {
                            if k == "*style" {
                                return Some(Item::Style);
                            }
                            let o = find(k).filter(|&o| s.opts[o].def.page == Page::Picture)?;
                            placed[o] = true;
                            Some(Item::Opt(o))
                        })
                        .collect(),
                })
                .collect(),
        })
        .collect();
    // Tested options this layout does not name: under "Other" in the first tab.
    let other: Vec<Item> = (0..s.opts.len())
        .filter(|&o| !placed[o] && s.opts[o].def.page == Page::Picture)
        .map(Item::Opt)
        .collect();
    tabs[0].sections.push(Section { title: "look.section.other", items: other });
    let mut untested: Vec<Vec<Item>> = vec![Vec::new(); UNTESTED_TABS.len()];
    for (o, opt) in s.opts.iter().enumerate() {
        if opt.def.page == Page::Untested {
            untested[untested_tab(opt.def.key)].push(Item::Opt(o));
        }
    }
    for (name, items) in UNTESTED_TABS.iter().zip(untested) {
        tabs.push(Tab { name, sections: vec![Section { title: "look.section.untested", items }] });
    }
    for t in &mut tabs {
        t.sections.retain(|s| !s.items.is_empty());
    }
    tabs.retain(|t| !t.sections.is_empty());
    tabs
}

fn rows(tab: &Tab) -> Vec<Item> {
    tab.sections.iter().flat_map(|s| s.items.iter().copied()).collect()
}

fn t(key: &str) -> &str {
    larp_core::i18n::text(key)
}

/// The new look's share of a press: `act`, the actions pressed or repeating.
pub(super) fn act_on(s: &mut State, act: u32) {
    let tabs = tabs(s);
    let n = tabs.len();
    let place = &mut s.menu.look;
    place.row.resize(n, 0);
    place.tab = place.tab.min(n - 1);
    let tab = place.tab;
    let list = rows(&tabs[tab]);
    let at = place.row[tab].min(list.len().saturating_sub(1));
    s.menu.note = None;
    if act & UP != 0 {
        s.menu.look.row[tab] = (at + list.len() - 1) % list.len();
    } else if act & DOWN != 0 {
        s.menu.look.row[tab] = (at + 1) % list.len();
    } else if act & PREV_PAGE != 0 {
        s.menu.look.tab = (tab + n - 1) % n;
    } else if act & NEXT_PAGE != 0 {
        s.menu.look.tab = (tab + 1) % n;
    } else if act & (LEFT | RIGHT | CONFIRM) != 0 {
        let back = act & LEFT != 0;
        match list.get(at) {
            Some(Item::Style) => menu::switch_style(s),
            Some(&Item::Opt(o)) => match s.opts[o].def.env.filter(|_| s.opts[o].env.is_some()) {
                Some(var) => s.menu.note = Some(larp_core::i18n::format("menu.note.fixed_by_env", &[&var])),
                None => {
                    let count = s.opts[o].def.choices.len() + 1;
                    let now = menu::index(s.opts[o].wanted);
                    let next = if back { (now + count - 1) % count } else { (now + 1) % count };
                    menu::change(s, o, menu::pick(next));
                }
            },
            None => {}
        }
    } else if act & BACK != 0 {
        menu::close(s);
    }
}

/// A line of the list as it is shown.
#[derive(Clone)]
enum Line {
    Heading(String),
    Row { label: String, value: String, when: String, fixed: bool, now: bool },
}

/// What the picture shows, read from the state under its lock, so that the
/// painting (at the present) needs nothing of it.
#[derive(Clone)]
struct View {
    chinese: bool,
    title: String,
    tabs: Vec<String>,
    tab: usize,
    lines: Vec<Line>,
    picked: usize,
    counter: String,
    help_title: String,
    help_text: String,
    options: Vec<(String, bool)>,
    notes: Vec<(String, Rgb)>,
    foot: Vec<(String, String)>,
    note: String,
}

fn when_word(when: When) -> (&'static str, bool) {
    match when {
        When::Now => (t("menu.when.now"), true),
        When::Reset => (t("menu.when.reset"), true),
        When::Start(_) => (t("menu.when.start"), false),
    }
}

fn view(s: &State) -> View {
    let tabs = tabs(s);
    let tab = s.menu.look.tab.min(tabs.len() - 1);
    let list = rows(&tabs[tab]);
    let at = s.menu.look.row.get(tab).copied().unwrap_or(0).min(list.len().saturating_sub(1));
    let style = if menu::classic(s) { t("look.menu_style.classic") } else { t("look.menu_style.new") };
    let mut lines = Vec::new();
    let mut picked = 0;
    let mut n = 0;
    for section in &tabs[tab].sections {
        lines.push(Line::Heading(t(section.title).to_owned()));
        for item in &section.items {
            if n == at {
                picked = lines.len();
            }
            n += 1;
            lines.push(match *item {
                Item::Style => Line::Row {
                    label: t("look.menu_style.label").to_owned(),
                    value: style.to_owned(),
                    when: t("menu.when.now").to_owned(),
                    fixed: false,
                    now: true,
                },
                Item::Opt(o) => {
                    let opt = &s.opts[o];
                    match &opt.env {
                        Some((text, _)) => Line::Row {
                            label: menu::setting_label(opt.def).to_owned(),
                            value: text.clone(),
                            when: t("menu.when.env").to_owned(),
                            fixed: true,
                            now: false,
                        },
                        None => {
                            let (w, now) = when_word(opt.when(s.live));
                            Line::Row {
                                label: menu::setting_label(opt.def).to_owned(),
                                value: opt.display_text(opt.wanted),
                                when: w.to_owned(),
                                fixed: false,
                                now,
                            }
                        }
                    }
                }
            });
        }
    }
    let (help_title, help_text, options, mut notes) = match list.get(at) {
        Some(Item::Style) => (
            t("look.menu_style.label").to_owned(),
            t("look.menu_style.about").to_owned(),
            vec![
                (t("look.menu_style.new").to_owned(), !menu::classic(s)),
                (t("look.menu_style.classic").to_owned(), menu::classic(s)),
            ],
            Vec::new(),
        ),
        Some(&Item::Opt(o)) => {
            let opt = &s.opts[o];
            let mut options = vec![(opt.display_text(None), opt.wanted.is_none())];
            options.extend(
                (0..opt.def.choices.len()).map(|i| (opt.display_text(Some(i)), opt.wanted == Some(i))),
            );
            let mut notes = Vec::new();
            match (&opt.env, opt.def.env) {
                (Some((text, _)), Some(var)) => {
                    notes.push((larp_core::i18n::format("menu.effect.env", &[&var, text]), PINK));
                }
                _ => {
                    let when = opt.when(s.live);
                    let soon = matches!(when, When::Now | When::Reset);
                    notes.push((super::file::when_localized(when), if soon { LILAC } else { PINK }));
                    let running = if opt.wanted != opt.running && !soon {
                        larp_core::i18n::format("menu.status.this_run", &[&opt.display_text(opt.running)])
                    } else {
                        super::ours_status(opt.def.target)
                    };
                    if !running.is_empty() {
                        notes.push((running, WHITE));
                    }
                }
            }
            if s.manager.is_none() && opt.def.target.in_block() {
                notes.push((t("menu.status.no_hooks").to_owned(), PINK));
            }
            (menu::setting_label(opt.def).to_owned(), menu::setting_about(opt.def).to_owned(), options, notes)
        }
        None => (String::new(), String::new(), Vec::new(), Vec::new()),
    };
    if tabs[tab].sections.iter().any(|s| s.title == "look.section.untested") {
        notes.push((t("menu.page_about.untested").to_owned(), DIM));
    }
    View {
        chinese: larp_core::i18n::language().starts_with("zh"),
        title: t("look.title").to_owned(),
        tabs: tabs.iter().map(|t_| t(t_.name).to_owned()).collect(),
        tab,
        lines,
        picked,
        counter: format!("{} / {}", at + 1, list.len()),
        help_title,
        help_text,
        options,
        notes,
        foot: vec![
            ("Q / E".to_owned(), t("look.foot.tabs").to_owned()),
            ("\u{2191}\u{2193}".to_owned(), t("look.foot.move").to_owned()),
            ("\u{2190}\u{2192}".to_owned(), t("look.foot.change").to_owned()),
            ("Esc".to_owned(), t("look.foot.close").to_owned()),
            ("M".to_owned(), t("look.foot.classic").to_owned()),
        ],
        note: s.menu.note.clone().unwrap_or_default(),
    }
}

/// Shows the menu as it stands in the new look, from the next present on.
/// False if it cannot be (the caller shows the classic panel).
pub(super) fn show(s: &State) -> bool {
    if s.opts.is_empty() {
        return false;
    }
    let v = view(s);
    // A first painting here, small, tells whether GDI paints at all.
    if paint(&v, 320, 180).is_none() {
        return false;
    }
    larp_gpu::overlay::show_painted(Arc::new(move |w, h| paint(&v, w, h)));
    true
}

// ---------------------------------------------------------------- painting

type Rgb = (u8, u8, u8);

const PLUM_TL: Rgb = (0x5A, 0x2E, 0x63);
const PLUM_BL: Rgb = (0x45, 0x24, 0x56);
const PLUM_TR: Rgb = (0x92, 0x4D, 0x8A);
const PLUM_BR: Rgb = (0x5B, 0x25, 0x65);
const WHITE: Rgb = (0xFF, 0xFF, 0xFF);
const IVORY: Rgb = (0xFB, 0xF3, 0xED);
const LILAC: Rgb = (0xD5, 0xA2, 0xD4);
const INK: Rgb = (0x24, 0x00, 0x38);
const PINK: Rgb = (0xFD, 0x74, 0xAF);
const DIM: Rgb = (0xB8, 0x9C, 0xC0);

const TITLE_FACE: &str = "Bahnschrift SemiBold Condensed";
const BODY_FACE: &str = "Segoe UI";
const CHINESE_FACE: &str = "Microsoft YaHei UI";

#[repr(C)]
struct BitmapInfoHeader {
    size: u32,
    width: i32,
    height: i32,
    planes: u16,
    bit_count: u16,
    compression: u32,
    size_image: u32,
    x_pels_per_meter: i32,
    y_pels_per_meter: i32,
    clr_used: u32,
    clr_important: u32,
}

#[repr(C)]
struct BitmapInfo {
    header: BitmapInfoHeader,
    colors: [u32; 1],
}

#[repr(C)]
struct GdiSize {
    cx: i32,
    cy: i32,
}

#[link(name = "gdi32")]
unsafe extern "system" {
    fn CreateCompatibleDC(hdc: *mut c_void) -> *mut c_void;
    fn DeleteDC(hdc: *mut c_void) -> i32;
    fn CreateDIBSection(
        hdc: *mut c_void,
        info: *const BitmapInfo,
        usage: u32,
        bits: *mut *mut c_void,
        section: *mut c_void,
        offset: u32,
    ) -> *mut c_void;
    fn SelectObject(hdc: *mut c_void, object: *mut c_void) -> *mut c_void;
    fn DeleteObject(object: *mut c_void) -> i32;
    #[allow(clippy::too_many_arguments)]
    fn CreateFontW(
        height: i32,
        width: i32,
        escapement: i32,
        orientation: i32,
        weight: i32,
        italic: u32,
        underline: u32,
        strikeout: u32,
        charset: u32,
        out_precision: u32,
        clip_precision: u32,
        quality: u32,
        pitch_and_family: u32,
        face: *const u16,
    ) -> *mut c_void;
    fn SetBkMode(hdc: *mut c_void, mode: i32) -> i32;
    fn SetTextColor(hdc: *mut c_void, color: u32) -> u32;
    fn TextOutW(hdc: *mut c_void, x: i32, y: i32, text: *const u16, count: i32) -> i32;
    fn GetTextExtentPoint32W(hdc: *mut c_void, text: *const u16, count: i32, size: *mut GdiSize) -> i32;
    fn GdiFlush() -> i32;
}

const TRANSPARENT: i32 = 1;
const ANTIALIASED_QUALITY: u32 = 4;
const DEFAULT_CHARSET: u32 = 1;

/// A text to draw once the shapes are painted.
struct Text {
    x: f32,
    mid: f32,
    text: Vec<u16>,
    font: (&'static str, u32, i32),
    rgb: Rgb,
}

/// A DIB section to paint on: shapes into its pixels, then text with GDI.
struct Canvas {
    dc: *mut c_void,
    bitmap: *mut c_void,
    old: *mut c_void,
    bits: *mut u8,
    w: i32,
    h: i32,
    fonts: HashMap<(&'static str, u32, i32), *mut c_void>,
    texts: Vec<Text>,
    chinese: bool,
}

impl Canvas {
    fn new(w: u32, h: u32, chinese: bool) -> Option<Canvas> {
        let info = BitmapInfo {
            header: BitmapInfoHeader {
                size: size_of::<BitmapInfoHeader>() as u32,
                width: w as i32,
                height: -(h as i32),
                planes: 1,
                bit_count: 32,
                compression: 0,
                size_image: 0,
                x_pels_per_meter: 0,
                y_pels_per_meter: 0,
                clr_used: 0,
                clr_important: 0,
            },
            colors: [0],
        };
        // SAFETY: a DC and a DIB section of our own, released in `drop`.
        unsafe {
            let dc = CreateCompatibleDC(std::ptr::null_mut());
            if dc.is_null() {
                return None;
            }
            let mut bits: *mut c_void = std::ptr::null_mut();
            let bitmap = CreateDIBSection(dc, &info, 0, &mut bits, std::ptr::null_mut(), 0);
            if bitmap.is_null() || bits.is_null() {
                DeleteDC(dc);
                return None;
            }
            let old = SelectObject(dc, bitmap);
            SetBkMode(dc, TRANSPARENT);
            Some(Canvas {
                dc,
                bitmap,
                old,
                bits: bits.cast(),
                w: w as i32,
                h: h as i32,
                fonts: HashMap::new(),
                texts: Vec::new(),
                chinese,
            })
        }
    }

    fn px(&mut self) -> &mut [u8] {
        // SAFETY: the DIB section's pixels, 4 bytes each, ours while the canvas lives.
        unsafe { std::slice::from_raw_parts_mut(self.bits, (self.w * self.h * 4) as usize) }
    }

    fn font(&mut self, (face, px, weight): (&'static str, u32, i32)) -> *mut c_void {
        let face = if self.chinese { CHINESE_FACE } else { face };
        *self.fonts.entry((face, px, weight)).or_insert_with(|| {
            let name: Vec<u16> = face.encode_utf16().chain([0]).collect();
            // SAFETY: a font of our own, deleted in `drop`.
            unsafe { CreateFontW(-(px as i32), 0, 0, 0, weight, 0, 0, 0, DEFAULT_CHARSET, 0, 0, ANTIALIASED_QUALITY, 0, name.as_ptr()) }
        })
    }

    fn width(&mut self, text: &str, font: (&'static str, u32, i32)) -> f32 {
        let f = self.font(font);
        let wide: Vec<u16> = text.encode_utf16().collect();
        let mut size = GdiSize { cx: 0, cy: 0 };
        // SAFETY: our DC and font; the text and size are ours.
        unsafe {
            SelectObject(self.dc, f);
            GetTextExtentPoint32W(self.dc, wide.as_ptr(), wide.len() as i32, &mut size);
        }
        size.cx as f32
    }

    fn text(&mut self, x: f32, mid: f32, text: &str, font: (&'static str, u32, i32), rgb: Rgb) {
        self.texts.push(Text { x, mid, text: text.encode_utf16().collect(), font, rgb });
    }

    fn text_right(&mut self, right: f32, mid: f32, text: &str, font: (&'static str, u32, i32), rgb: Rgb) {
        let w = self.width(text, font);
        self.text(right - w, mid, text, font, rgb);
    }

    /// `text` in lines no wider than `room`.
    fn wrap(&mut self, text: &str, font: (&'static str, u32, i32), room: f32) -> Vec<String> {
        let mut lines = Vec::new();
        let mut line = String::new();
        let cjk = text.chars().any(|c| larp_core::i18n::char_width(c) > 1);
        let pieces: Vec<String> = if cjk {
            text.chars().map(String::from).collect()
        } else {
            text.split_whitespace().map(|w| format!("{w} ")).collect()
        };
        for p in pieces {
            let next = format!("{line}{p}");
            if !line.is_empty() && self.width(next.trim_end(), font) > room {
                lines.push(line.trim_end().to_owned());
                line = p;
            } else {
                line = next;
            }
        }
        if !line.trim().is_empty() {
            lines.push(line.trim_end().to_owned());
        }
        lines
    }

    fn put(&mut self, x: i32, y: i32, (r, g, b): Rgb, a: f32) {
        if x < 0 || y < 0 || x >= self.w || y >= self.h || a <= 0.0 {
            return;
        }
        let a = a.min(1.0);
        let i = (y * self.w + x) as usize * 4;
        let p = &mut self.px()[i..i + 4];
        p[0] = mix(p[0], b, a);
        p[1] = mix(p[1], g, a);
        p[2] = mix(p[2], r, a);
    }

    fn rect(&mut self, x0: f32, y0: f32, x1: f32, y1: f32, rgb: Rgb, a: f32) {
        for y in (y0.floor() as i32).max(0)..(y1.ceil() as i32).min(self.h) {
            let cy = (y1.min(y as f32 + 1.0) - y0.max(y as f32)).clamp(0.0, 1.0);
            for x in (x0.floor() as i32).max(0)..(x1.ceil() as i32).min(self.w) {
                let cx = (x1.min(x as f32 + 1.0) - x0.max(x as f32)).clamp(0.0, 1.0);
                self.put(x, y, rgb, a * cx * cy);
            }
        }
    }

    fn gradient(&mut self, x0: f32, y0: f32, x1: f32, y1: f32, left: Rgb, right: Rgb) {
        let span = (x1 - x0).max(1.0);
        for x in (x0.floor() as i32).max(0)..(x1.ceil() as i32).min(self.w) {
            let c = mix_rgb(left, right, ((x as f32 + 0.5 - x0) / span).clamp(0.0, 1.0));
            self.rect(x as f32, y0, x as f32 + 1.0, y1, c, 1.0);
        }
    }

    /// A shape by its signed distance (negative inside) over its box.
    fn shape(&mut self, (x0, y0, x1, y1): (f32, f32, f32, f32), rgb: Rgb, a: f32, d: impl Fn(f32, f32) -> f32) {
        for y in (y0.floor() as i32 - 1).max(0)..(y1.ceil() as i32 + 1).min(self.h) {
            for x in (x0.floor() as i32 - 1).max(0)..(x1.ceil() as i32 + 1).min(self.w) {
                let cover = (0.5 - d(x as f32 + 0.5, y as f32 + 0.5)).clamp(0.0, 1.0);
                if cover > 0.0 {
                    self.put(x, y, rgb, a * cover);
                }
            }
        }
    }

    fn line(&mut self, (ax, ay): (f32, f32), (bx, by): (f32, f32), t: f32, rgb: Rgb) {
        let (dx, dy) = (bx - ax, by - ay);
        let len2 = (dx * dx + dy * dy).max(1e-6);
        let r = t / 2.0;
        let b = (ax.min(bx) - r, ay.min(by) - r, ax.max(bx) + r, ay.max(by) + r);
        self.shape(b, rgb, 1.0, |px, py| {
            let s = (((px - ax) * dx + (py - ay) * dy) / len2).clamp(0.0, 1.0);
            ((px - ax - s * dx).powi(2) + (py - ay - s * dy).powi(2)).sqrt() - r
        });
    }

    fn chevron(&mut self, x: f32, y: f32, h: f32, right: bool, rgb: Rgb) {
        let w = h * 0.45 * if right { 1.0 } else { -1.0 };
        let t = (h * 0.13).max(1.4);
        self.line((x - w / 2.0, y - h / 2.0), (x + w / 2.0, y), t, rgb);
        self.line((x + w / 2.0, y), (x - w / 2.0, y + h / 2.0), t, rgb);
    }

    fn capsule(&mut self, x: f32, y: f32, w: f32, h: f32, rgb: Rgb, a: f32) {
        let r = h / 2.0;
        let (ax, bx, cy) = (x + r, x + w - r, y + r);
        self.shape((x, y, x + w, y + h), rgb, a, |px, py| {
            let qx = px.clamp(ax, bx);
            ((px - qx).powi(2) + (py - cy).powi(2)).sqrt() - r
        });
    }

    /// The texts drawn over the shapes, and the picture as RGB.
    fn finish(mut self) -> Vec<[u8; 3]> {
        let texts = std::mem::take(&mut self.texts);
        // SAFETY: our DC, fonts and texts; the pixels are only read after GDI is flushed.
        unsafe {
            GdiFlush();
            for t in &texts {
                let f = self.font(t.font);
                SelectObject(self.dc, f);
                SetTextColor(self.dc, u32::from(t.rgb.0) | u32::from(t.rgb.1) << 8 | u32::from(t.rgb.2) << 16);
                let top = t.mid - t.font.1 as f32 * 0.68;
                TextOutW(self.dc, t.x.round() as i32, top.round() as i32, t.text.as_ptr(), t.text.len() as i32);
            }
            GdiFlush();
        }
        self.px().chunks_exact(4).map(|p| [p[2], p[1], p[0]]).collect()
    }
}

impl Drop for Canvas {
    fn drop(&mut self) {
        // SAFETY: objects created by `new` and `font`, deselected before deletion.
        unsafe {
            SelectObject(self.dc, self.old);
            for &f in self.fonts.values() {
                DeleteObject(f);
            }
            DeleteObject(self.bitmap);
            DeleteDC(self.dc);
        }
    }
}

fn mix(a: u8, b: u8, t: f32) -> u8 {
    (f32::from(a) + (f32::from(b) - f32::from(a)) * t).round().clamp(0.0, 255.0) as u8
}

fn mix_rgb(a: Rgb, b: Rgb, t: f32) -> Rgb {
    (mix(a.0, b.0, t), mix(a.1, b.1, t), mix(a.2, b.2, t))
}

/// The layout's measures (a 1920 x 1080 area, centred and scaled to the output).
#[derive(Clone, Copy)]
struct Geo {
    k: f32,
    ox: f32,
    oy: f32,
}

impl Geo {
    fn x(&self, v: f32) -> f32 {
        self.ox + v * self.k
    }
    fn y(&self, v: f32) -> f32 {
        self.oy + v * self.k
    }
    fn s(&self, v: f32) -> f32 {
        v * self.k
    }
    fn px(&self, v: f32) -> u32 {
        (v * self.k).round().max(8.0) as u32
    }
}

/// The picture of `v` for an output `w` x `h`.
fn paint(v: &View, w: u32, h: u32) -> Option<(u32, u32, Vec<[u8; 3]>)> {
    if w < 64 || h < 36 {
        return None;
    }
    let mut c = Canvas::new(w, h, v.chinese)?;
    let k = (w as f32 / 1920.0).min(h as f32 / 1080.0);
    let g = Geo { k, ox: (w as f32 - 1920.0 * k) / 2.0, oy: (h as f32 - 1080.0 * k) / 2.0 };
    // The background: the plum gradient, darkest bottom left, lightest top right.
    {
        let (fw, fh) = ((w.max(2) - 1) as f32, (h.max(2) - 1) as f32);
        let px = c.px();
        for y in 0..h as usize {
            let t = y as f32 / fh;
            let (l, r) = (mix_rgb(PLUM_TL, PLUM_BL, t), mix_rgb(PLUM_TR, PLUM_BR, t));
            for x in 0..w as usize {
                let col = mix_rgb(l, r, x as f32 / fw);
                let i = (y * w as usize + x) * 4;
                px[i..i + 4].copy_from_slice(&[col.2, col.1, col.0, 255]);
            }
        }
    }
    let title_font = (TITLE_FACE, g.px(37.0), 400);
    let tab_font = (TITLE_FACE, g.px(27.0), 400);
    let head_font = (TITLE_FACE, g.px(35.0), 400);
    let label_font = (BODY_FACE, g.px(24.0), 400);
    let strong_font = (BODY_FACE, g.px(24.0), 600);
    let small_font = (BODY_FACE, g.px(21.0), 400);
    let help_font = (BODY_FACE, g.px(25.0), 400);
    let help_strong = (BODY_FACE, g.px(25.0), 600);
    let line_t = g.s(1.5).max(1.0);

    c.text(g.x(33.0), g.y(45.0), &v.title, title_font, WHITE);

    // The tabs: a strip of light blocks, the tab shown white with dark
    // letters; the strip slides so that it is in sight.
    let (ty0, ty1) = (g.y(77.0), g.y(112.0));
    let tmid = (ty0 + ty1) / 2.0;
    let (room0, room1) = (g.x(76.0), g.x(985.0));
    let (pad, gap) = (g.s(15.0), g.s(6.0));
    let widths: Vec<f32> = v.tabs.iter().map(|n| c.width(n, tab_font) + 2.0 * pad).collect();
    let start: f32 = widths[..v.tab].iter().map(|w| w + gap).sum();
    let end = start + widths[v.tab];
    let shift = (end - (room1 - room0)).max(0.0);
    c.text(g.x(33.0), tmid, "Q", (BODY_FACE, g.px(22.0), 600), DIM);
    c.text(g.x(997.0), tmid, "E", (BODY_FACE, g.px(22.0), 600), DIM);
    let mut x = room0 - shift;
    for (i, name) in v.tabs.iter().enumerate() {
        let (x0, x1) = (x, x + widths[i]);
        x = x1 + gap;
        if x1 <= room0 || x0 >= room1 {
            continue;
        }
        let (cx0, cx1) = (x0.max(room0), x1.min(room1));
        let shown = i == v.tab;
        if shown {
            c.rect(cx0, ty0, cx1, ty1, WHITE, 1.0);
        } else {
            c.rect(cx0, ty0, cx1, ty1, WHITE, 0.14);
        }
        if x0 >= room0 && x1 <= room1 {
            c.text(x0 + pad, tmid, name, tab_font, if shown { INK } else { WHITE });
        }
    }

    // The list: headings and rows, scrolled to keep the row picked in sight.
    let (top, bottom): (f32, f32) = (171.0, 850.0);
    let (lx0, lx1): (f32, f32) = (76.0, 985.0);
    let row_h: f32 = 62.0;
    let mut ys = Vec::with_capacity(v.lines.len());
    let mut y: f32 = 0.0;
    for (i, line) in v.lines.iter().enumerate() {
        if matches!(line, Line::Heading(_)) && i > 0 {
            y += 26.0;
        }
        ys.push(y);
        y += row_h;
    }
    let total = y;
    let room = bottom - top;
    let picked_y = ys.get(v.picked).copied().unwrap_or(0.0);
    // The heading over the row picked stays in sight with it.
    let head_y = (0..=v.picked)
        .rev()
        .find(|&i| matches!(v.lines.get(i), Some(Line::Heading(_))))
        .map_or(picked_y, |i| ys[i]);
    let scroll = if total <= room {
        0.0
    } else {
        let want = if picked_y + row_h - head_y <= room { head_y } else { picked_y + row_h - room };
        let center = (picked_y + row_h / 2.0 - room / 2.0).max(0.0);
        center.min(want).max(picked_y + row_h - room).min(total - room).max(0.0)
    };
    for (i, line) in v.lines.iter().enumerate() {
        let y0 = top + ys[i] - scroll;
        let y1 = y0 + row_h;
        if y0 < top - 1.0 || y1 > bottom + 1.0 {
            continue;
        }
        let mid = g.y((y0 + y1) / 2.0);
        match line {
            Line::Heading(text) => {
                let text = if v.chinese { text.clone() } else { text.to_uppercase() };
                c.text(g.x(lx0), mid, &text, head_font, WHITE);
            }
            Line::Row { label, value, when, fixed, now } => {
                let picked = i == v.picked;
                if picked {
                    c.gradient(g.x(lx0), g.y(y0 + 2.0), g.x(lx1), g.y(y1 - 2.0), IVORY, LILAC);
                } else {
                    c.rect(g.x(lx0), g.y(y1) - line_t, g.x(lx1), g.y(y1), WHITE, 0.14);
                }
                let ink = if picked { INK } else { WHITE };
                c.text(g.x(lx0 + 16.0), mid, label, label_font, ink);
                // The value at the right, between arrows when picked; when
                // a change takes effect under it, small.
                let right = g.x(lx1 - 16.0);
                let value_ink = match (picked, fixed) {
                    (true, _) => INK,
                    (false, true) => DIM,
                    (false, false) => PINK,
                };
                if picked && !fixed {
                    let ah = g.s(18.0);
                    c.chevron(right - ah * 0.3, mid, ah, true, INK);
                    let vw = c.width(value, strong_font);
                    let vx = right - ah - g.s(12.0) - vw;
                    c.text(vx, mid, value, strong_font, INK);
                    c.chevron(vx - g.s(12.0) - ah * 0.3, mid, ah, false, INK);
                } else {
                    c.text_right(right, mid, value, label_font, value_ink);
                }
                let when_x = g.x(lx0 + 470.0);
                let dot = if *now { LILAC } else { PINK };
                let dot = if picked { INK } else { dot };
                c.capsule(when_x, mid - g.s(4.0), g.s(8.0), g.s(8.0), dot, if picked { 0.6 } else { 1.0 });
                c.text(when_x + g.s(16.0), mid, when, small_font, if picked { INK } else { DIM });
            }
        }
    }
    // More above or below: a thin bar at the list's right.
    if total > room {
        let t0 = top + room * scroll / total;
        let t1 = top + room * (scroll + room) / total;
        c.rect(g.x(lx1 + 8.0), g.y(t0), g.x(lx1 + 13.0), g.y(t1), WHITE, 0.3);
    }
    c.text(g.x(lx0), g.y(879.0), &v.counter, (BODY_FACE, g.px(23.0), 400), WHITE);

    // The help on the right.
    let (hx0, hx1) = (1182.0, 1850.0);
    let mut hy = top + 31.0;
    let help_title = if v.chinese { v.help_title.clone() } else { v.help_title.to_uppercase() };
    for l in c.wrap(&help_title, head_font, g.s(hx1 - hx0)) {
        c.text(g.x(hx0), g.y(hy), &l, head_font, WHITE);
        hy += 40.0;
    }
    c.rect(g.x(hx0), g.y(hy - 8.0), g.x(hx1), g.y(hy - 8.0) + line_t, PINK, 0.9);
    hy += 30.0;
    for l in c.wrap(&v.help_text, help_font, g.s(hx1 - hx0)) {
        c.text(g.x(hx0), g.y(hy), &l, help_font, WHITE);
        hy += 37.0;
    }
    if !v.options.is_empty() && v.options.len() <= 12 {
        hy += 22.0;
        c.text(g.x(hx0), g.y(hy), t("look.options"), help_strong, WHITE);
        hy += 39.0;
        for (o, current) in &v.options {
            if *current {
                c.capsule(g.x(hx0 + 4.0), g.y(hy) - g.s(5.0), g.s(10.0), g.s(10.0), PINK, 1.0);
            }
            c.text(g.x(hx0 + 26.0), g.y(hy), o, if *current { help_strong } else { help_font }, if *current { IVORY } else { WHITE });
            hy += 35.0;
        }
    }
    hy += 18.0;
    for (n, rgb) in &v.notes {
        for l in c.wrap(n, small_font, g.s(hx1 - hx0)) {
            if hy > 990.0 {
                break;
            }
            c.text(g.x(hx0), g.y(hy), &l, small_font, *rgb);
            hy += 31.0;
        }
        hy += 8.0;
    }

    // The foot: the keys, from the right; the menu's note at the left.
    let foot_mid = g.y(1036.0);
    let key_font = (BODY_FACE, g.px(20.0), 600);
    let word_font = (BODY_FACE, g.px(22.0), 400);
    let mut right = g.x(1884.0);
    for (key, word) in v.foot.iter().rev() {
        let ww = c.width(word, word_font);
        c.text(right - ww, foot_mid, word, word_font, WHITE);
        right -= ww + g.s(10.0);
        let kw = c.width(key, key_font) + g.s(18.0);
        let kh = g.s(30.0);
        c.capsule(right - kw, foot_mid - kh / 2.0, kw, kh, WHITE, 0.9);
        c.text(right - kw + g.s(9.0), foot_mid, key, key_font, INK);
        right -= kw + g.s(30.0);
    }
    if !v.note.is_empty() {
        c.text(g.x(33.0), g.y(990.0), &v.note, label_font, PINK);
    }
    Some((w, h, c.finish()))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn untested_tabs() {
        assert_eq!(untested_tab("shadow_soft_shadows"), 1);
        assert_eq!(untested_tab("rt_local_shadows"), 1);
        assert_eq!(untested_tab("water_quality"), 3);
        assert_eq!(untested_tab("tex_lod_scale_hd"), 2);
        assert_eq!(untested_tab("lighting_quality"), 0);
    }

    #[test]
    fn paints() {
        let v = View {
            chinese: false,
            title: "LARP".into(),
            tabs: vec!["A".into(), "B".into()],
            tab: 1,
            lines: vec![
                Line::Heading("H".into()),
                Line::Row { label: "l".into(), value: "v".into(), when: "now".into(), fixed: false, now: true },
            ],
            picked: 1,
            counter: "1 / 1".into(),
            help_title: "t".into(),
            help_text: "some help text that wraps".into(),
            options: vec![("a".into(), true), ("b".into(), false)],
            notes: vec![("n".into(), PINK)],
            foot: vec![("Esc".into(), "Close".into())],
            note: String::new(),
        };
        let (w, h, px) = paint(&v, 1280, 720).expect("painted");
        assert_eq!(px.len(), (w * h) as usize);
    }
}
