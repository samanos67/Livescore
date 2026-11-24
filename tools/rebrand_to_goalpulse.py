import os
import math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
FONT_BOLD = "C:/Windows/Fonts/segoeuib.ttf"
FONT_REG = "C:/Windows/Fonts/segoeui.ttf"

def create_app_icon(size=512):
    """
    Creates a premium, modern GoalPulse app icon.
    Deep dark stadium blue background + glowing neon emerald/cyan football pulse.
    """
    im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(im)

    # 1. Background Rounded Container
    # Radial dark background
    bg = Image.new("RGBA", (size, size), (6, 11, 20, 255))
    bg_draw = ImageDraw.Draw(bg)
    
    # Subtle radial glow from center
    for r in range(size // 2, 0, -5):
        alpha = int(45 * (1.0 - r / (size / 2)))
        bg_draw.ellipse(
            [size // 2 - r, size // 2 - r, size // 2 + r, size // 2 + r],
            fill=(0, 230, 118, alpha)
        )
    
    im.paste(bg, (0, 0))

    # 2. Football Circle Base
    cx, cy = size // 2, size // 2 - 15
    ball_radius = 150

    # Glow ring around the football
    for glow in range(25, 0, -3):
        alpha = int(35 * (1.0 - glow / 25))
        draw.ellipse(
            [cx - ball_radius - glow, cy - ball_radius - glow,
             cx + ball_radius + glow, cy - ball_radius + glow],
            outline=(0, 230, 118, alpha), width=3
        )

    # Ball sphere background
    draw.ellipse(
        [cx - ball_radius, cy - ball_radius, cx + ball_radius, cy + ball_radius],
        fill=(15, 25, 42, 255),
        outline=(0, 230, 118, 255),
        width=4
    )

    # 3. Geometric Football Seams
    # Central pentagon
    pent_r = 48
    pts = []
    for i in range(5):
        angle = math.radians(i * 72 - 90)
        px = cx + pent_r * math.cos(angle)
        py = cy + pent_r * math.sin(angle)
        pts.append((px, py))
    draw.polygon(pts, fill=(24, 40, 65, 255), outline=(0, 230, 118, 220))

    # Lines radiating outward from pentagon corners
    for i in range(5):
        angle = math.radians(i * 72 - 90)
        px = cx + pent_r * math.cos(angle)
        py = cy + pent_r * math.sin(angle)
        ex = cx + ball_radius * 0.95 * math.cos(angle)
        ey = cy + ball_radius * 0.95 * math.sin(angle)
        draw.line([px, py, ex, ey], fill=(0, 230, 118, 180), width=3)

    # 4. Dynamic "PULSE" Wave (Heartbeat / Electrocardiogram Wave) in Electric Cyan/Neon Green
    # Running across the center of the ball
    pulse_y = cy + 10
    pulse_pts = [
        (cx - ball_radius - 30, pulse_y),
        (cx - 90, pulse_y),
        (cx - 60, pulse_y - 25),
        (cx - 40, pulse_y + 35),
        (cx - 15, pulse_y - 75),  # Big Peak
        (cx + 10, pulse_y + 60),  # Big Dip
        (cx + 35, pulse_y - 30),
        (cx + 60, pulse_y + 15),
        (cx + 85, pulse_y),
        (cx + ball_radius + 30, pulse_y)
    ]

    # Pulse Glow (underlayer)
    for w in [12, 8, 4]:
        alpha = 90 if w == 12 else (160 if w == 8 else 255)
        col = (0, 230, 118, alpha) if w > 4 else (255, 255, 255, 255)
        for i in range(len(pulse_pts) - 1):
            draw.line([pulse_pts[i], pulse_pts[i+1]], fill=col, width=w)

    # Glowing node dots on peak and dip
    draw.ellipse([cx - 15 - 8, pulse_y - 75 - 8, cx - 15 + 8, pulse_y - 75 + 8], fill=(0, 230, 118, 255), outline=(255, 255, 255, 255), width=2)
    draw.ellipse([cx + 10 - 6, pulse_y + 60 - 6, cx + 10 + 6, pulse_y + 60 + 6], fill=(0, 229, 255, 255), outline=(255, 255, 255, 255), width=2)

    # 5. Brand text at bottom: "GOALPULSE"
    font_brand = ImageFont.truetype(FONT_BOLD, 36)
    brand_text = "GOALPULSE"
    bbox = draw.textbbox((0, 0), brand_text, font=font_brand)
    tw = bbox[2] - bbox[0]
    draw.text((cx - tw // 2, size - 75), brand_text, fill=(255, 255, 255, 255), font=font_brand)
    
    # Sub-dot in accent green
    draw.ellipse([cx + tw // 2 + 6, size - 60, cx + tw // 2 + 14, size - 52], fill=(0, 230, 118, 255))

    return im

def generate_feature_graphic():
    """
    Creates a strictly 1024 x 500 Google Play compliant Feature Graphic.
    """
    w, h = 1024, 500
    im = Image.new("RGB", (w, h), (8, 14, 24))
    draw = ImageDraw.Draw(im)

    # Stadium lighting background gradient
    for y in range(h):
        ratio = y / h
        r = int(6 + 10 * ratio)
        g = int(12 + 25 * ratio)
        b = int(22 + 20 * ratio)
        draw.line([(0, y), (w, y)], fill=(r, g, b))

    # Emerald spotlight beams
    spotlight = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sp_draw = ImageDraw.Draw(spotlight)
    sp_draw.ellipse([w // 2 - 200, -100, w // 2 + 200, 350], fill=(0, 230, 118, 28))
    sp_draw.ellipse([w - 300, 50, w + 200, 500], fill=(0, 230, 118, 35))
    im.paste(spotlight, (0, 0), spotlight)

    # Fonts
    font_badge = ImageFont.truetype(FONT_BOLD, 14)
    font_title = ImageFont.truetype(FONT_BOLD, 62)
    font_sub = ImageFont.truetype(FONT_REG, 20)
    font_pill = ImageFont.truetype(FONT_BOLD, 16)
    font_mini = ImageFont.truetype(FONT_REG, 13)

    # Left Section Content
    x_start = 60
    
    # Top AI Badge
    badge_rect = [x_start, 60, x_start + 260, 94]
    draw.rounded_rectangle(badge_rect, radius=17, fill=(0, 230, 118, 35), outline=(0, 230, 118), width=1)
    draw.text((x_start + 18, 68), "⚡ AI MATCH INTELLIGENCE", fill=(0, 230, 118), font=font_badge)

    # Title: Goal (White) + Pulse (Neon Green)
    draw.text((x_start, 110), "Goal", fill=(255, 255, 255), font=font_title)
    draw.text((x_start + 145, 110), "Pulse", fill=(0, 230, 118), font=font_title)

    # Subtitle
    draw.text((x_start, 190), "Live Football Scores • AI Forecasts • Deep Stats", fill=(200, 215, 230), font=font_sub)

    # 3 Benefit Pills
    pills = [
        ("🤖", "AI Expected Goals (xG) & Match Predictions"),
        ("⚡", "Real-Time 4-Second In-Play Goal Alerts"),
        ("📊", "Interactive 2D Pitch & Starting Lineups")
    ]
    pill_y = 245
    for icon, label in pills:
        draw.rounded_rectangle([x_start, pill_y, x_start + 450, pill_y + 44], radius=10, fill=(16, 26, 42), outline=(35, 50, 75), width=1)
        draw.text((x_start + 16, pill_y + 10), icon, fill=(0, 230, 118), font=font_pill)
        draw.text((x_start + 46, pill_y + 11), label, fill=(240, 245, 250), font=font_pill)
        pill_y += 56

    # Disclaimer at bottom left
    draw.text((x_start, 435), "Over 1,000+ global leagues • Fast, free, and accurate updates 24/7", fill=(120, 135, 155), font=font_mini)

    # Right Section: Large GoalPulse Logo Graphic
    icon_im = create_app_icon(size=360)
    # Paste right-aligned
    im.paste(icon_im, (620, 70), icon_im)

    return im

def main():
    playstore_dir = os.path.join(BASE_DIR, "playstore_assets")
    assets_img_dir = os.path.join(BASE_DIR, "assets", "images")
    res_dir = os.path.join(BASE_DIR, "android", "app", "src", "main", "res")

    # 1. Generate 512x512 Master App Icon
    print("Generating 512x512 App Icon...")
    icon = create_app_icon(512)
    
    # Save to playstore_assets/00_app_icon_512x512.png (solid background RGB for Play Store)
    icon_rgb = Image.new("RGB", (512, 512), (6, 11, 20))
    icon_rgb.paste(icon, (0, 0), icon)
    icon_playstore_path = os.path.join(playstore_dir, "00_app_icon_512x512.png")
    icon_rgb.save(icon_playstore_path, "PNG")
    print(f"Saved: {icon_playstore_path}")

    # Save to assets/images/app_logo.png
    logo_app_path = os.path.join(assets_img_dir, "app_logo.png")
    icon.save(logo_app_path, "PNG")
    print(f"Saved: {logo_app_path}")

    # 2. Generate Mipmap Launcher Icons
    mipmaps = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192
    }
    for folder, s in mipmaps.items():
        m_dir = os.path.join(res_dir, folder)
        if os.path.exists(m_dir):
            m_icon = icon.resize((s, s), Image.Resampling.LANCZOS)
            m_path = os.path.join(m_dir, "ic_launcher.png")
            m_icon.save(m_path, "PNG")
            print(f"Saved {folder}: {m_path} ({s}x{s})")

    # 3. Generate 1024x500 Feature Graphic
    print("Generating 1024x500 Feature Graphic...")
    fg = generate_feature_graphic()
    fg_path = os.path.join(playstore_dir, "01_feature_graphic_1024x500.jpg")
    fg.save(fg_path, "JPEG", quality=95)
    print(f"Saved Feature Graphic: {fg_path} (1024x500)")

if __name__ == "__main__":
    main()
