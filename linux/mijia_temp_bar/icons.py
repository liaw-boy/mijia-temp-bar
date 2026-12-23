"""狀態列影像 (雙行微型膠囊等樣式) 與 App 圖示的 Cairo / Pango 繪製。"""

import itertools
import math
import os
from pathlib import Path
from typing import List, Optional, Tuple

import cairo
import gi

gi.require_version("Pango", "1.0")
gi.require_version("PangoCairo", "1.0")
from gi.repository import Pango, PangoCairo  # noqa: E402

PANEL_HEIGHT = 24
PANEL_TEXT_COLOR = (1.0, 1.0, 1.0)  # GNOME 頂部面板為深色底

TEMP_BADGE_COLOR = (0.71, 0.28, 0.06)  # 磚橙，白字對比 5.4:1
HUM_BADGE_COLOR = (0.17, 0.42, 0.61)   # 灰藍，白字對比 5.7:1


# MARK: - 文字工具 (儀表板圖表也共用)

_ui_font_family: Optional[str] = None


def ui_font_family() -> str:
    """桌面環境的介面字型 (例如 Ubuntu Sans)，取不到時使用 Sans。"""
    global _ui_font_family
    if _ui_font_family is None:
        _ui_font_family = "Sans"
        try:
            gi.require_version("Gtk", "3.0")
            from gi.repository import Gtk
            settings = Gtk.Settings.get_default()
            if settings is not None:
                family = Pango.FontDescription.from_string(settings.props.gtk_font_name).get_family()
                if family:
                    _ui_font_family = family
        except (ImportError, ValueError):
            pass
    return _ui_font_family


_font_options = cairo.FontOptions()
_font_options.set_antialias(cairo.ANTIALIAS_GRAY)  # 透明底影像不能用次像素反鋸齒，否則字緣會出現彩邊
_font_options.set_hint_style(cairo.HINT_STYLE_SLIGHT)


def make_layout(cr: cairo.Context, text: str, size: float, weight: Pango.Weight = Pango.Weight.NORMAL,
                tabular: bool = False, family: Optional[str] = None) -> Pango.Layout:
    layout = PangoCairo.create_layout(cr)
    PangoCairo.context_set_font_options(layout.get_context(), _font_options)
    layout.context_changed()
    desc = Pango.FontDescription()
    desc.set_family(family or ui_font_family())
    desc.set_weight(weight)
    desc.set_absolute_size(size * Pango.SCALE)
    layout.set_font_description(desc)
    if tabular:
        attrs = Pango.AttrList()
        attrs.insert(Pango.attr_font_features_new("tnum"))
        layout.set_attributes(attrs)
    layout.set_text(text, -1)
    return layout


def layout_size(layout: Pango.Layout) -> Tuple[int, int]:
    _, logical = layout.get_pixel_extents()
    return logical.width, logical.height


def digit_center(layout: Pango.Layout) -> float:
    """數字字形的垂直中心 (相對於 layout 頂端)，用來把數字精準置中。"""
    probe = layout.copy()
    probe.set_attributes(None)
    probe.set_text("0", -1)
    ink, _ = probe.get_pixel_extents()
    return ink.y + ink.height / 2.0


def show_layout(cr: cairo.Context, layout: Pango.Layout, x: float, y: float, rgba) -> None:
    cr.save()
    cr.set_source_rgba(*rgba)
    cr.move_to(x, y)
    PangoCairo.show_layout(cr, layout)
    cr.restore()


def rounded_rect(cr: cairo.Context, x: float, y: float, w: float, h: float, r: float) -> None:
    r = min(r, w / 2.0, h / 2.0)
    cr.new_sub_path()
    cr.arc(x + w - r, y + r, r, -math.pi / 2, 0)
    cr.arc(x + w - r, y + h - r, r, 0, math.pi / 2)
    cr.arc(x + r, y + h - r, r, math.pi / 2, math.pi)
    cr.arc(x + r, y + r, r, math.pi, 3 * math.pi / 2)
    cr.close_path()


def _measure_context() -> cairo.Context:
    return cairo.Context(cairo.ImageSurface(cairo.FORMAT_ARGB32, 1, 1))


def _panel_surface(width: float) -> Tuple[cairo.ImageSurface, cairo.Context]:
    # 寬度至少為高度 1.5 倍，AppIndicator 擴充套件才會以原尺寸顯示 (不會被縮成正方形小圖示)
    w = max(int(math.ceil(width)), int(math.ceil(PANEL_HEIGHT * 1.5)) + 1)
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, w, PANEL_HEIGHT)
    return surface, cairo.Context(surface)


# MARK: - 狀態列樣式

def format_temp(temp: Optional[float]) -> str:
    """溫度數字 (一位小數)；沒有數值 (裝置連不到) 時為 --。"""
    return "--" if temp is None else f"{temp:.1f}"


def format_hum(hum: Optional[float]) -> str:
    return "--" if hum is None else f"{hum:.0f}"


def render_stats_badge(temp: Optional[float], hum: Optional[float]) -> cairo.ImageSurface:
    """[TMP] / [HUM] 雙行微型膠囊樣式 (上下貼滿 24px)。"""
    top_val = f"{format_temp(temp)}°"
    bottom_val = f"{format_hum(hum)}%"

    badge_w, badge_h, badge_r, gap = 25.0, 10.5, 2.5, 4.5
    top_badge_y = 1.0
    bottom_badge_y = PANEL_HEIGHT - 1.0 - badge_h

    m = _measure_context()
    val_widths = [layout_size(make_layout(m, t, 11.2, Pango.Weight.BOLD, tabular=True))[0] for t in (top_val, bottom_val)]
    surface, cr = _panel_surface(1.0 + badge_w + gap + max(val_widths) + 1.5)

    for label, value, badge_y, color in (
        ("TMP", top_val, top_badge_y, TEMP_BADGE_COLOR),
        ("HUM", bottom_val, bottom_badge_y, HUM_BADGE_COLOR),
    ):
        center_y = badge_y + badge_h / 2.0

        rounded_rect(cr, 1.0, badge_y, badge_w, badge_h, badge_r)
        cr.set_source_rgb(*color)
        cr.fill()

        label_layout = make_layout(cr, label, 8.2, Pango.Weight.HEAVY)
        label_w, _ = layout_size(label_layout)
        show_layout(cr, label_layout, 1.0 + (badge_w - label_w) / 2.0, center_y - digit_center(label_layout), (1, 1, 1))

        val_layout = make_layout(cr, value, 11.2, Pango.Weight.BOLD, tabular=True)
        show_layout(cr, val_layout, 1.0 + badge_w + gap, center_y - digit_center(val_layout), PANEL_TEXT_COLOR)

    return surface


def render_stacked(temp: Optional[float], hum: Optional[float]) -> cairo.ImageSurface:
    """純數字雙行堆疊 (上下吃滿版)。"""
    lines = (f"{format_temp(temp)}°", f"{format_hum(hum)}%")
    m = _measure_context()
    widths = [layout_size(make_layout(m, t, 11.0, Pango.Weight.BOLD, tabular=True))[0] for t in lines]
    surface, cr = _panel_surface(max(widths) + 6.0)
    total_w = surface.get_width()

    for text, center_y in zip(lines, (PANEL_HEIGHT * 0.25 + 0.5, PANEL_HEIGHT * 0.75 - 0.5)):
        layout = make_layout(cr, text, 11.0, Pango.Weight.BOLD, tabular=True)
        w, _ = layout_size(layout)
        show_layout(cr, layout, (total_w - w) / 2.0, center_y - digit_center(layout), PANEL_TEXT_COLOR)
    return surface


def render_text(text: str) -> cairo.ImageSurface:
    """單行文字樣式 (橫向完整 / 僅溫度 / 緊湊單行 / 狀態訊息)。"""
    m = _measure_context()
    w, _ = layout_size(make_layout(m, text, 13.5, Pango.Weight.BOLD, tabular=True))
    surface, cr = _panel_surface(w + 4.0)
    layout = make_layout(cr, text, 13.5, Pango.Weight.BOLD, tabular=True)
    lw, _ = layout_size(layout)
    show_layout(cr, layout, (surface.get_width() - lw) / 2.0, PANEL_HEIGHT / 2.0 - digit_center(layout), PANEL_TEXT_COLOR)
    return surface


class TrayIconWriter:
    """把影像寫成 PNG 給 AppIndicator 使用。

    AppIndicator 會依檔名快取圖示，因此每次更新都使用新檔名，並清掉較舊的檔案。
    """

    def __init__(self, directory: Path, keep: int = 3):
        self._dir = directory
        self._keep = keep
        self._counter = itertools.count()
        self._files: List[Path] = []
        directory.mkdir(parents=True, exist_ok=True)
        for old in directory.glob("tray-*.png"):
            old.unlink(missing_ok=True)

    def write(self, surface: cairo.ImageSurface) -> str:
        path = self._dir / f"tray-{os.getpid()}-{next(self._counter)}.png"
        surface.write_to_png(str(path))
        self._files.append(path)
        while len(self._files) > self._keep:
            self._files.pop(0).unlink(missing_ok=True)
        return str(path)


# MARK: - App 圖示 (與 generate_icon.swift 同一張圖：房子裡一支溫度計，單色平塗，1024 格線)

def render_app_icon(px: int) -> cairo.ImageSurface:
    surface = cairo.ImageSurface(cairo.FORMAT_ARGB32, px, px)
    cr = cairo.Context(surface)
    cr.scale(px / 1024.0, px / 1024.0)

    def fill(color: int) -> None:
        cr.set_source_rgb((color >> 16 & 0xFF) / 255.0, (color >> 8 & 0xFF) / 255.0, (color & 0xFF) / 255.0)
        cr.fill()

    def quad_to(cx: float, cy: float, x: float, y: float) -> None:  # Cairo 只有三次曲線
        x0, y0 = cr.get_current_point()
        cr.curve_to(x0 + (cx - x0) * 2 / 3, y0 + (cy - y0) * 2 / 3, x + (cx - x) * 2 / 3, y + (cy - y) * 2 / 3, x, y)

    # 1. 底板
    rounded_rect(cr, 100, 100, 824, 824, 186)
    fill(0xBFDCE3)

    # 2. 房子
    cr.move_to(512, 226)
    cr.line_to(812, 480)
    quad_to(826, 494, 806, 500)
    cr.line_to(752, 500)
    cr.line_to(752, 760)
    quad_to(752, 796, 716, 796)
    cr.line_to(308, 796)
    quad_to(272, 796, 272, 760)
    cr.line_to(272, 500)
    cr.line_to(218, 500)
    quad_to(198, 494, 212, 480)
    cr.close_path()
    fill(0xFFFFFF)

    # 3. 溫度計：外殼、紅色球部與液柱
    rounded_rect(cr, 456, 364, 112, 320, 56)
    fill(0x2E4750)
    rounded_rect(cr, 408, 570, 208, 208, 104)
    fill(0x2E4750)
    rounded_rect(cr, 444, 604, 136, 136, 68)
    fill(0xD9503F)
    rounded_rect(cr, 488, 470, 48, 190, 24)
    fill(0xD9503F)
    return surface


def save_app_icon(path: str, size: int = 256) -> None:
    Path(path).parent.mkdir(parents=True, exist_ok=True)
    render_app_icon(size).write_to_png(path)
