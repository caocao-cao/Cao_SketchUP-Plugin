import os
from PIL import Image, ImageDraw

OUTPUT_DIR = os.path.dirname(os.path.abspath(__file__))
RES_DIR = os.path.join(OUTPUT_DIR, "resources")
os.makedirs(RES_DIR, exist_ok=True)

SIZE = 512

def create_door_icon():
    im = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    # Base rounded background container
    # Brand blue gradient look / solid clean modern badge
    bg_pad = 20
    d.rounded_rectangle(
        [bg_pad, bg_pad, SIZE - bg_pad, SIZE - bg_pad],
        radius=88,
        fill=(248, 250, 252, 255),
        outline=(2, 132, 199, 255),
        width=16
    )

    # Outer wall opening / frame shadow
    d.rounded_rectangle(
        [80, 70, SIZE - 80, SIZE - 60],
        radius=30,
        fill=(226, 232, 240, 255)
    )

    # Aluminum Outer Frame (Khung bao Xingfa ghi xám sần)
    frame_color = (30, 41, 59, 255) # Deep slate #1E293B
    d.rounded_rectangle(
        [88, 76, SIZE - 88, SIZE - 60],
        radius=24,
        fill=frame_color
    )

    # Glass Area (inner cutout of frame)
    # 2 panels: Left swing door, Right window or 2-door opening
    # Let's do a 2-panel modern door & window system:
    # Outer frame inner bounds:
    in_l = 116
    in_t = 104
    in_r = SIZE - 116
    in_b = SIZE - 68

    # Translucent glass backing
    glass_bg = (224, 242, 254, 255) # Light sky blue
    d.rectangle([in_l, in_t, in_r, in_b], fill=glass_bg)

    # Middle Mullion / divider
    mid_x = SIZE // 2
    mullion_w = 14
    d.rectangle([mid_x - mullion_w // 2, in_t, mid_x + mullion_w // 2, in_b], fill=frame_color)

    # Panel 1 (Left): Door sash (Khung cánh cửa đi)
    sash_pad = 12
    sash_border = 18
    p1_l = in_l + sash_pad
    p1_t = in_t + sash_pad
    p1_r = mid_x - mullion_w // 2 - sash_pad
    p1_b = in_b - 6

    # Sash outer
    sash_color = (51, 65, 85, 255) # #334155
    d.rounded_rectangle([p1_l, p1_t, p1_r, p1_b], radius=12, fill=sash_color)
    # Glass inside sash
    g1_l = p1_l + sash_border
    g1_t = p1_t + sash_border
    g1_r = p1_r - sash_border
    g1_b = p1_b - sash_border
    d.rectangle([g1_l, g1_t, g1_r, g1_b], fill=(186, 230, 253, 255))
    # Glass light reflection streaks
    d.polygon([(g1_l + 10, g1_t), (g1_l + 35, g1_t), (g1_l + 5, g1_b), (g1_l - 20, g1_b)], fill=(255, 255, 255, 140))
    d.polygon([(g1_l + 55, g1_t), (g1_l + 80, g1_t), (g1_l + 45, g1_b), (g1_l + 20, g1_b)], fill=(255, 255, 255, 140))

    # Door Handle on Left Panel (Stainless steel lever handle)
    handle_x = p1_r - 28
    handle_y = (p1_t + p1_b) // 2
    # Escutcheon plate
    d.rounded_rectangle([handle_x - 6, handle_y - 28, handle_x + 6, handle_y + 28], radius=5, fill=(148, 163, 184, 255))
    # Lever
    d.rounded_rectangle([handle_x - 30, handle_y - 5, handle_x + 4, handle_y + 5], radius=4, fill=(241, 245, 249, 255), outline=(100, 116, 139, 255), width=2)

    # Panel 2 (Right): Window / Cánh cửa sổ có đố ngang & pano hoặc vách kính
    p2_l = mid_x + mullion_w // 2 + sash_pad
    p2_t = in_t + sash_pad
    p2_r = in_r - sash_pad
    p2_b = in_b - 6

    d.rounded_rectangle([p2_l, p2_t, p2_r, p2_b], radius=12, fill=sash_color)
    g2_l = p2_l + sash_border
    g2_t = p2_t + sash_border
    g2_r = p2_r - sash_border
    g2_b = p2_b - sash_border
    d.rectangle([g2_l, g2_t, g2_r, g2_b], fill=(186, 230, 253, 255))

    # Right panel horizontal mullions (2 horizontal divider bars)
    span_h = (g2_b - g2_t) // 3
    d.rectangle([g2_l, g2_t + span_h - 6, g2_r, g2_t + span_h + 6], fill=sash_color)
    d.rectangle([g2_l, g2_t + 2 * span_h - 6, g2_r, g2_t + 2 * span_h + 6], fill=sash_color)

    # Glass reflection on right panel
    d.polygon([(g2_l + 10, g2_t), (g2_l + 35, g2_t), (g2_l + 5, g2_b), (g2_l - 20, g2_b)], fill=(255, 255, 255, 130))

    # Badge in bottom corner: "CAO" or subtle brand tag
    tag_w = 120
    tag_h = 36
    tag_x = SIZE - 60 - tag_w
    tag_y = SIZE - 54
    d.rounded_rectangle([tag_x, tag_y, tag_x + tag_w, tag_y + tag_h], radius=10, fill=(2, 132, 199, 255))
    # Little sparkles / stars
    # Save in various sizes: 16, 24, 32, 48, 64, 128, 256
    sizes = [16, 24, 32, 48, 64, 128, 256]
    for sz in sizes:
        res = im.resize((sz, sz), Image.Resampling.LANCZOS)
        p = os.path.join(RES_DIR, f"cao_door_{sz}.png")
        res.save(p, "PNG")
        print(f"Saved: {p}")

    # Standard default
    im.resize((32, 32), Image.Resampling.LANCZOS).save(os.path.join(RES_DIR, "cao_door.png"), "PNG")

if __name__ == "__main__":
    create_door_icon()
