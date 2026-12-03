#!/usr/bin/env python3
"""Generate canvas_studio README images using PIL."""

from PIL import Image, ImageDraw, ImageFont, ImageOps

# Colors matching the example app theme
PURPLE = (103, 80, 164)      # #6750A4
DARK_PURPLE = (78, 58, 130)
DARK_BG = (18, 18, 30)       # #12121e
CANVAS_BG = (26, 26, 46)     # #1A1A2E
WHITE = (255, 255, 255)
LIGHT_GRAY = (176, 190, 197) # #B0BEC5
AMBER = (255, 193, 7)
PINK = (233, 30, 99)
TEAL = (3, 169, 144)
GREEN = (76, 175, 80)

def get_font(size, bold=True):
    """Try to load a decent font, fallback to default."""
    font_paths = [
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf" if bold else "/usr/share/fonts/truetype/liberation/LiberationSans-Regular.ttf",
        "/c/Windows/Fonts/arialbd.ttf" if bold else "/c/Windows/Fonts/arial.ttf",
        "/c/Windows/Fonts/segoeuib.ttf" if bold else "/c/Windows/Fonts/segoeui.ttf",
        "/c/Windows/Fonts/calibrib.ttf" if bold else "/c/Windows/Fonts/calibri.ttf",
    ]
    for path in font_paths:
        try:
            return ImageFont.truetype(path, size)
        except Exception:
            continue
    return ImageFont.load_default()


def draw_rounded_rect(draw, xy, radius, fill, outline=None, outline_width=0):
    x1, y1, x2, y2 = xy
    draw.rounded_rectangle([x1, y1, x2, y2], radius=radius, fill=fill, outline=outline, width=outline_width)


def generate_hero_canvas():
    """Main hero image showing the canvas editor UI."""
    W, H = 1200, 800
    img = Image.new("RGB", (W, H), DARK_BG)
    d = ImageDraw.Draw(img)

    # Top bar
    draw_rounded_rect(d, (0, 0, W, 64), 0, DARK_PURPLE)
    d.text((24, 16), "Canvas Studio", font=get_font(24, bold=True), fill=WHITE)
    d.text((W - 200, 18), "Undo   Redo   Brand Fill   Export", font=get_font(16), fill=LIGHT_GRAY)

    # Canvas area
    cx, cy = 100, 100
    cw, ch = 1000, 560
    draw_rounded_rect(d, (cx, cy, cx + cw, cy + ch), 16, CANVAS_BG)

    # Checkerboard pattern behind canvas
    tile = 40
    for ty in range(cy, cy + ch, tile):
        for tx in range(cx, cx + cw, tile):
            if ((tx // tile + ty // tile) % 2) == 0:
                d.rectangle([tx, ty, min(tx + tile, cx + cw), min(ty + tile, cy + ch)], fill=(34, 34, 54))

    # Background shape layer
    draw_rounded_rect(d, (cx + 20, cy + 20, cx + cw - 20, cy + ch - 20), 12, DARK_PURPLE)

    # Accent shape
    d.rectangle([cx + 440, cy + 300, cx + 640, cy + 314], fill=PURPLE)

    # Title text layer
    d.text((cx + 80, cy + 400), "Happy", font=get_font(64, bold=True), fill=WHITE)
    d.text((cx + 80, cy + 470), "Diwali", font=get_font(64, bold=True), fill=AMBER)

    # Subtitle
    d.text((cx + 80, cy + 540), "Flutter SDK for design creation", font=get_font(24), fill=LIGHT_GRAY)

    # Sticker layer (small circle)
    d.ellipse([cx + 850, cy + 420, cx + 930, cy + 500], fill=PINK, outline=WHITE, width=3)
    d.text((cx + 870, cy + 450), "✨", font=get_font(40), fill=WHITE)

    # Selection handles on title layer
    d.rectangle([cx + 76, cy + 396, cx + 80, cy + 404], fill=AMBER)
    d.rectangle([cx + 996, cy + 536, cx + 1000, cy + 544], fill=AMBER)

    # Bottom toolbar
    ty = 700
    draw_rounded_rect(d, (0, ty, W, H), 0, DARK_PURPLE)
    tools = [
        ("📝", "Text"), ("🖼️", "Image"), ("🔲", "Shape"), ("✨", "Sticker"),
        ("🖌️", "Paint"), ("🎵", "Audio"), ("🎬", "Video"), ("🧹", "Remove BG"),
    ]
    tx = 24
    for icon, label in tools:
        d.text((tx, ty + 14), icon, font=get_font(28))
        d.text((tx + 40, ty + 20), label, font=get_font(14), fill=LIGHT_GRAY)
        tx += 110

    # Export button
    draw_rounded_rect(d, (W - 220, ty + 10, W - 30, ty + 44), 8, AMBER)
    d.text((W - 190, ty + 18), "Export MP4", font=get_font(16, bold=True), fill=DARK_BG)

    img.save("example/assets/screenshots/hero-canvas.png")
    print("Saved hero-canvas.png")


def generate_feature_text():
    """Text editing feature image."""
    W, H = 600, 400
    img = Image.new("RGB", (W, H), DARK_BG)
    d = ImageDraw.Draw(img)

    d.text((24, 24), "Text Editing with Indic Support", font=get_font(24, bold=True), fill=WHITE)
    d.text((24, 60), "Devanagari • Bengali • Tamil • Telugu • Gujarati", font=get_font(16), fill=LIGHT_GRAY)

    # Text layer preview
    draw_rounded_rect(d, (24, 100, 576, 320), 16, CANVAS_BG)
    d.text((60, 140), "नमस्ते", font=get_font(48, bold=True), fill=WHITE)
    d.text((60, 200), "নমস্কার", font=get_font(48, bold=True), fill=AMBER)
    d.text((60, 260), "வணக்கம்", font=get_font(48, bold=True), fill=TEAL)

    # Toolbar
    draw_rounded_rect(d, (24, 330, 576, 370), 8, DARK_PURPLE)
    d.text((40, 342), "🅰 Font: Noto Sans Devanagari   🎨 Color: #FFFFFF   📏 Size: 48", font=get_font(16), fill=LIGHT_GRAY)

    img.save("example/assets/screenshots/feature-text.png")
    print("Saved feature-text.png")


def generate_feature_image():
    """Image editing feature image."""
    W, H = 600, 400
    img = Image.new("RGB", (W, H), DARK_BG)
    d = ImageDraw.Draw(img)

    d.text((24, 24), "Image Editing + BG Removal", font=get_font(24, bold=True), fill=WHITE)
    d.text((24, 60), "On-device ONNX U2Net — no API cost", font=get_font(16), fill=LIGHT_GRAY)

    # Image layer preview
    draw_rounded_rect(d, (24, 100, 576, 280), 16, CANVAS_BG)
    # Product image mockup
    d.rectangle([60, 120, 260, 260], fill=(70, 70, 90))
    d.text((100, 180), "Product", font=get_font(20), fill=LIGHT_GRAY)
    d.text((100, 210), "Image", font=get_font(20), fill=LIGHT_GRAY)

    # Effects panel
    effects = [("Brightness", 0.6), ("Contrast", 0.3), ("Saturation", 0.1), ("Blur", 2.0)]
    ey = 310
    for label, val in effects:
        d.text((40, ey), label, font=get_font(14), fill=LIGHT_GRAY)
        d.rectangle([120, ey, 300, ey + 10], fill=(60, 60, 80))
        d.rectangle([120, ey, 120 + int(val * 60), ey + 10], fill=PURPLE)
        ey += 30

    # BG removal badge
    draw_rounded_rect(d, (400, 310, 576, 360), 8, TEAL)
    d.text((416, 326), "✓ BG Removed", font=get_font(16, bold=True), fill=WHITE)
    d.text((416, 346), "On-device", font=get_font(12), fill=LIGHT_GRAY)

    img.save("example/assets/screenshots/feature-image.png")
    print("Saved feature-image.png")


def generate_feature_video():
    """Video export feature image."""
    W, H = 600, 400
    img = Image.new("RGB", (W, H), DARK_BG)
    d = ImageDraw.Draw(img)

    d.text((24, 24), "Image + Audio → MP4", font=get_font(24, bold=True), fill=WHITE)
    d.text((24, 60), "On-device FFmpeg — no backend needed", font=get_font(16), fill=LIGHT_GRAY)

    # Video timeline
    draw_rounded_rect(d, (24, 100, 576, 220), 16, CANVAS_BG)
    d.rectangle([60, 130, 540, 190], fill=(70, 70, 90))
    d.text((80, 150), "📹 Video Track", font=get_font(16), fill=LIGHT_GRAY)
    d.rectangle([60, 200, 540, 220], fill=(70, 70, 90))
    d.text((80, 210), "🎵 Audio Track", font=get_font(16), fill=LIGHT_GRAY)

    # Trim handles
    d.rectangle([60, 126, 80, 194], fill=AMBER)
    d.rectangle([520, 126, 540, 194], fill=AMBER)

    # Export settings
    draw_rounded_rect(d, (24, 250, 576, 330), 16, DARK_PURPLE)
    d.text((40, 266), "Export Settings:", font=get_font(16, bold=True), fill=WHITE)
    settings = ["Format: MP4 (H.264)", "Resolution: 1080×1080", "Watermark: Enabled", "Watermark: Enabled"]
    for i, s in enumerate(settings):
        d.text((60, 290 + i * 22), f"✓ {s}", font=get_font(14), fill=LIGHT_GRAY)

    # Result badge
    draw_rounded_rect(d, (24, 340, 576, 380), 8, GREEN)
    d.text((40, 354), "✓ Export complete — saved to gallery", font=get_font(16, bold=True), fill=WHITE)

    img.save("example/assets/screenshots/feature-video.png")
    print("Saved feature-video.png")


def generate_architecture():
    """Architecture diagram image — professional light-theme version.

    Light background (reads cleanly in the GitHub README), real fonts
    (DejaVu on Linux — the old version used Windows-only font paths and
    fell back to PIL's tiny default font, which clipped every label),
    and the real architecture from canvas_studio_context.md.
    Every label is measured before drawing; text that cannot fit raises
    instead of silently clipping.
    """
    W, H = 1600, 1312
    img = Image.new("RGB", (W, H), (255, 255, 255))
    d = ImageDraw.Draw(img)

    INK = (26, 26, 46)
    MUTED = (107, 114, 128)
    VIOLET = (103, 80, 164)
    VIOLET_DARK = (78, 58, 130)
    VIOLET_TINT = (243, 240, 250)
    TEAL = (13, 148, 128)
    TEAL_TINT = (233, 247, 245)
    AMBER = (245, 158, 11)
    AMBER_TINT = (254, 246, 226)
    GREEN = (56, 142, 60)
    GREEN_TINT = (236, 247, 236)
    CARD_LINE = (222, 216, 235)
    BAND_LINE = (211, 203, 228)

    def font(size, bold=False):
        name = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
        return ImageFont.truetype(f"/usr/share/fonts/truetype/dejavu/{name}", size)

    def tw(text, f):
        b = d.textbbox((0, 0), text, font=f)
        return b[2] - b[0]

    def th(text, f):
        b = d.textbbox((0, 0), text, font=f)
        return b[3] - b[1]

    def fit(text, f, max_w, min_size=14):
        """Shrink the font until the text fits; fail loudly if it cannot."""
        size = f.size
        while tw(text, f) > max_w and size > min_size:
            size -= 1
            f = ImageFont.truetype(f.path, size)
        if tw(text, f) > max_w:
            raise ValueError(f"text does not fit: {text!r} ({tw(text, f)}px > {max_w}px)")
        return f

    def wrap(text, f, max_w, max_lines=2):
        words = text.split()
        lines, cur = [], ""
        for w in words:
            trial = f"{cur} {w}".strip()
            if tw(trial, f) <= max_w:
                cur = trial
            else:
                lines.append(cur)
                cur = w
        if cur:
            lines.append(cur)
        if len(lines) > max_lines:
            raise ValueError(f"text needs {len(lines)} lines (max {max_lines}): {text!r}")
        return lines

    def center(y, text, f, cx, fill):
        d.text((cx - tw(text, f) / 2, y), text, font=f, fill=fill)

    def card(x, y, w, h, title, sub, accent):
        d.rounded_rectangle([x, y, x + w, y + h], radius=18,
                            fill=(255, 255, 255), outline=CARD_LINE, width=2)
        d.rounded_rectangle([x, y, x + 10, y + h], radius=5, fill=accent)
        tf = fit(title, font(27, bold=True), w - 48)
        center(y + 16, title, tf, x + w / 2 + 5, INK)
        lines = wrap(sub, font(19), w - 48)
        if 16 + th(title, tf) + 14 + len(lines) * 26 > h - 6:
            raise ValueError(f"card content overflows: {title!r}")
        ly = y + 16 + th(title, tf) + 14
        for ln in lines:
            center(ly, ln, font(19), x + w / 2 + 5, MUTED)
            ly += 26

    def band(x, y, w, h, label, tint):
        d.rounded_rectangle([x, y, x + w, y + h], radius=22, fill=tint,
                            outline=BAND_LINE, width=1)
        lf = font(17, bold=True)
        pad = 16
        lw = tw(label, lf) + pad * 2
        d.rounded_rectangle([x + 22, y - 15, x + 22 + lw, y + 15], radius=15,
                            fill=VIOLET_DARK)
        d.text((x + 22 + pad, y - 12), label, font=lf, fill=(255, 255, 255))

    def arrow(cx, y0, y1):
        d.line([cx, y0, cx, y1 - 12], fill=AMBER, width=5)
        d.polygon([(cx - 11, y1 - 14), (cx + 11, y1 - 14), (cx, y1)],
                  fill=AMBER)

    MX = 70
    CW = W - 2 * MX
    y = 48

    # Header
    center(y, "canvas_studio  —  SDK Architecture", font(42, bold=True), W / 2, INK)
    y += 62
    center(y, "Offline-first  ·  On-device  ·  One canvas for image and video",
           font(22), W / 2, MUTED)
    y += 66

    # Band 1 — Host app
    band(MX, y, CW, 150, "HOST APP", VIOLET_TINT)
    card(MX + 24, y + 26, CW - 48, 98,
         "Host App  (Flutter)",
         "Embeds the SDK  ·  implements  TemplateProvider,  AudioProvider,  StickerProvider",
         VIOLET)
    y += 150
    arrow(W / 2, y + 4, y + 34)
    y += 34

    # Band 2 — Interface & state
    band(MX, y, CW, 168, "INTERFACE  &  STATE", VIOLET_TINT)
    bw = (CW - 48 - 70) / 2
    card(MX + 24, y + 30, bw, 108,
         "CanvasEditorWidget",
         "Main entry widget  ·  theme, icons, fonts, toolbar",
         VIOLET)
    card(MX + 24 + bw + 70, y + 30, bw, 108,
         "CanvasController",
         "Single source of truth  ·  undo / redo ×50  ·  selection",
         VIOLET)
    # two-way arrow between the two cards
    ax = MX + 24 + bw + 12
    ay = y + 30 + 54
    d.line([ax, ay, ax + 46, ay], fill=AMBER, width=5)
    d.polygon([(ax + 46, ay - 8), (ax + 46, ay + 8), (ax + 58, ay)], fill=AMBER)
    d.polygon([(ax, ay - 8), (ax, ay + 8), (ax - 12, ay)], fill=AMBER)
    y += 168
    arrow(W / 2, y + 4, y + 34)
    y += 34

    # Band 3 — Core
    band(MX, y, CW, 168, "CORE", TEAL_TINT)
    bw3 = (CW - 48 - 2 * 36) / 3
    x3 = MX + 24
    card(x3, y + 30, bw3, 108,
         "CanvasDocument",
         "Text · Image · Shape · Sticker · Paint",
         TEAL)
    card(x3 + bw3 + 36, y + 30, bw3, 108,
         "CanvasPainter",
         "CustomPainter  ·  paints layers in z-order",
         TEAL)
    card(x3 + 2 * (bw3 + 36), y + 30, bw3, 108,
         "ExportRenderer",
         "Offscreen high-res render  ·  PNG / JPG",
         TEAL)
    y += 168
    arrow(W / 2, y + 4, y + 34)
    y += 34

    # Band 4 — Feature modules
    band(MX, y, CW, 168, "FEATURE MODULES", AMBER_TINT)
    mods = ["Text", "Image", "Audio", "Video",
            "Effects", "BG Removal", "Brand Auto-Fill", "Animation"]
    pw = (CW - 48 - 3 * 24) / 4
    ph = 44
    for i, m in enumerate(mods):
        col, row = i % 4, i // 4
        px = MX + 24 + col * (pw + 24)
        py = y + 32 + row * (ph + 18)
        d.rounded_rectangle([px, py, px + pw, py + ph], radius=22,
                            fill=(255, 255, 255), outline=AMBER, width=2)
        mf = fit(m, font(21, bold=True), pw - 24)
        center(py + (ph - th(m, mf)) / 2 - 2, m, mf, px + pw / 2, INK)
    y += 168
    arrow(W / 2, y + 4, y + 34)
    y += 34

    # Band 5 — On-device services
    band(MX, y, CW, 168, "ON-DEVICE SERVICES", TEAL_TINT)
    bw = (CW - 48 - 70) / 2
    card(MX + 24, y + 30, bw, 108,
         "Host Providers",
         "TemplateProvider  ·  AudioProvider  ·  StickerProvider",
         TEAL)
    card(MX + 24 + bw + 70, y + 30, bw, 108,
         "On-Device Engines",
         "FFmpeg (MP4)  ·  ONNX U2Net (BG removal)  ·  just_audio",
         TEAL)
    y += 168
    arrow(W / 2, y + 4, y + 34)
    y += 34

    # Output bar
    d.rounded_rectangle([MX, y, MX + CW, y + 92], radius=20, fill=GREEN)
    of = fit("PNG   ·   JPG   ·   MP4      →      saved to device gallery",
             font(30, bold=True), CW - 360)
    d.text((MX + 36, y + 28), "PNG   ·   JPG   ·   MP4      →      saved to device gallery",
           font=of, fill=(255, 255, 255))
    note = "91% works offline"
    nf = font(22, bold=True)
    d.text((MX + CW - 36 - tw(note, nf), y + 31), note, font=nf, fill=(255, 255, 255))

    img.save("docs/assets/architecture.png")
    print("Saved docs/assets/architecture.png")


def generate_platform_support():
    """Platform support image."""
    W, H = 800, 400
    img = Image.new("RGB", (W, H), DARK_BG)
    d = ImageDraw.Draw(img)

    d.text((40, 30), "Platform Support", font=get_font(24, bold=True), fill=WHITE)

    platforms = [
        ("Android", "API 21+", PURPLE),
        ("iOS", "13+", TEAL),
        ("Web", "Chrome", AMBER),
        ("Windows", "10/11", PINK),
        ("macOS", "10.14+", GREEN),
        ("Linux", "Ubuntu", LIGHT_GRAY),
    ]

    y = 100
    for name, ver, color in platforms:
        draw_rounded_rect(d, (40, y, 760, y + 50), 10, DARK_PURPLE)
        d.text((70, y + 12), name, font=get_font(20, bold=True), fill=WHITE)
        d.text((700, y + 16), ver, font=get_font(16), fill=LIGHT_GRAY)
        d.ellipse([50, y + 15, 70, y + 35], fill=color)
        y += 60

    img.save("docs/assets/platform-support.png")
    print("Saved docs/assets/platform-support.png")


if __name__ == "__main__":
    generate_hero_canvas()
    generate_feature_text()
    generate_feature_image()
    generate_feature_video()
    generate_architecture()
    generate_platform_support()
    print("All images generated!")
