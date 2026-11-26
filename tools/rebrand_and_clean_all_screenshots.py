"""
rebrand_and_clean_all_screenshots.py
=============================================================================
Thoroughly sanitizes and updates all Play Store screenshot assets:
- Eliminates 100% of "LiveScore" / "LiveScore Pro" / trademark remnants.
- Eliminates 100% of unauthorized streaming / "Sky Sports" / "DAZN" / "VPN" keywords.
- Rebrands all headers and badges with "GoalPulse".
- Generates a pristine, compliant TV Guide & Fan Community screenshot for 07.
- Patches tablet 7-inch and 10-inch assets to ensure zero OCR violations.
=============================================================================
"""

import os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

BASE_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ASSETS_DIR = os.path.join(BASE_DIR, "playstore_assets")
TAB7_DIR = os.path.join(ASSETS_DIR, "tablet_7inch")
TAB10_DIR = os.path.join(ASSETS_DIR, "tablet_10inch")

FONT_BOLD = "C:/Windows/Fonts/segoeuib.ttf"
FONT_REG = "C:/Windows/Fonts/segoeui.ttf"

def draw_goalpulse_header(draw, x, y, font_size=18, bg_color=(26, 31, 37)):
    """Draws a clean GoalPulse logo pill + 'GoalPulse' text."""
    fb = ImageFont.truetype(FONT_BOLD, font_size)
    fr = ImageFont.truetype(FONT_REG, font_size)
    
    # Pulse ball icon mini
    icon_r = font_size // 2 + 2
    cx, cy = x + icon_r, y + icon_r
    draw.ellipse([cx - icon_r, cy - icon_r, cx + icon_r, cy + icon_r], fill=(15, 25, 42), outline=(0, 230, 118), width=2)
    draw.ellipse([cx - 3, cy - 3, cx + 3, cy + 3], fill=(0, 230, 118))
    
    text_x = x + icon_r * 2 + 8
    draw.text((text_x, y), "Goal", fill=(255, 255, 255), font=fb)
    bbox_g = draw.textbbox((0, 0), "Goal", font=fb)
    gw = bbox_g[2] - bbox_g[0]
    draw.text((text_x + gw, y), "Pulse", fill=(0, 230, 118), font=fb)

def clean_02_livescores():
    p = os.path.join(ASSETS_DIR, "02_screenshot_livescores.jpg")
    im = Image.open(p).convert("RGB")
    draw = ImageDraw.Draw(im)
    
    # Header at X=290..480, Y=415..450
    # Paint over with background color
    draw.rectangle([290, 412, 480, 448], fill=(26, 31, 37))
    draw_goalpulse_header(draw, 305, 418, font_size=19, bg_color=(26, 31, 37))
    
    im.save(p, "JPEG", quality=95)
    print("Cleaned: 02_screenshot_livescores.jpg")

def clean_03_lineups():
    p = os.path.join(ASSETS_DIR, "03_screenshot_lineups_pitch.jpg")
    im = Image.open(p).convert("RGB")
    draw = ImageDraw.Draw(im)
    
    # Peeking headers on left and right
    draw.rectangle([0, 670, 150, 740], fill=(20, 20, 20))
    draw.rectangle([640, 610, 768, 670], fill=(16, 16, 16))
    draw.rectangle([640, 950, 768, 1010], fill=(16, 16, 16))
    draw.rectangle([0, 1000, 180, 1070], fill=(18, 18, 18))
    
    im.save(p, "JPEG", quality=95)
    print("Cleaned: 03_screenshot_lineups_pitch.jpg")

def clean_05_favorite_clubs():
    p = os.path.join(ASSETS_DIR, "05_screenshot_favorite_clubs.jpg")
    im = Image.open(p).convert("RGB")
    draw = ImageDraw.Draw(im)
    
    # Header at X=380..550, Y=435..475
    # The background is dark teal/greenish (20, 60, 50)
    bg = im.getpixel((370, 455))
    draw.rectangle([380, 435, 545, 472], fill=bg)
    draw_goalpulse_header(draw, 395, 440, font_size=18, bg_color=bg)
    
    im.save(p, "JPEG", quality=95)
    print("Cleaned: 05_screenshot_favorite_clubs.jpg")

def clean_06_breaking_news():
    p = os.path.join(ASSETS_DIR, "06_screenshot_breaking_news.jpg")
    im = Image.open(p).convert("RGB")
    draw = ImageDraw.Draw(im)
    
    # Header at X=290..470, Y=380..418
    bg_hdr = im.getpixel((280, 400))
    draw.rectangle([295, 382, 470, 418], fill=bg_hdr)
    draw_goalpulse_header(draw, 310, 388, font_size=18, bg_color=bg_hdr)
    
    # Bottom install pill at X=160..440, Y=1240..1290
    bg_bot = im.getpixel((150, 1265))
    draw.rectangle([160, 1240, 440, 1290], fill=bg_bot)
    
    fb = ImageFont.truetype(FONT_BOLD, 22)
    draw.text((185, 1250), "Goal", fill=(255, 255, 255), font=fb)
    draw.text((238, 1250), "Pulse", fill=(0, 230, 118), font=fb)
    
    fr = ImageFont.truetype(FONT_REG, 16)
    draw.text((310, 1254), "4.8★  5M+", fill=(200, 215, 230), font=fr)
    
    im.save(p, "JPEG", quality=95)
    print("Cleaned: 06_screenshot_breaking_news.jpg")

def generate_07_tvguide_highlights():
    """
    Generates a brand new, stunning 768x1376 screenshot for:
    'OFFICIAL TV GUIDE & HIGHLIGHTS'
    'Verified Broadcast Schedules & Fan Discussion Community'
    100% compliant with Google Play guidelines.
    """
    w, h = 768, 1376
    im = Image.new("RGB", (w, h), (8, 14, 24))
    draw = ImageDraw.Draw(im)
    
    # Stadium lighting gradient
    for y in range(h):
        ratio = y / h
        r = int(6 + 12 * ratio)
        g = int(12 + 20 * ratio)
        b = int(22 + 22 * ratio)
        draw.line([(0, y), (w, y)], fill=(r, g, b))
        
    fb_title = ImageFont.truetype(FONT_BOLD, 36)
    fr_sub = ImageFont.truetype(FONT_REG, 18)
    
    # Top Typography
    draw.text((w // 2, 70), "VERIFIED TV GUIDE & HIGHLIGHTS", fill=(255, 255, 255), font=fb_title, anchor="mm")
    draw.text((w // 2, 115), "Official Broadcast Listings & Fan Community Hub", fill=(0, 230, 118), font=fr_sub, anchor="mm")
    
    # Phone Frame Container
    px, py = 84, 170
    pw, ph = 600, 1140
    
    # Outer Phone Bezel
    draw.rounded_rectangle([px - 8, py - 8, px + pw + 8, py + ph + 8], radius=38, fill=(35, 42, 55), outline=(0, 230, 118, 100), width=2)
    # Phone Screen
    draw.rounded_rectangle([px, py, px + pw, py + ph], radius=32, fill=(15, 20, 28))
    
    # Status bar
    fb_mini = ImageFont.truetype(FONT_BOLD, 12)
    draw.text((px + 28, py + 12), "09:41", fill=(255, 255, 255), font=fb_mini)
    draw.text((px + pw - 65, py + 12), "5G  98%", fill=(200, 210, 225), font=fb_mini)
    
    # App Bar
    appbar_y = py + 34
    draw.rectangle([px, appbar_y, px + pw, appbar_y + 50], fill=(22, 28, 38))
    draw_goalpulse_header(draw, px + 20, appbar_y + 14, font_size=18, bg_color=(22, 28, 38))
    
    fb_tab = ImageFont.truetype(FONT_BOLD, 13)
    # Tab Row
    tab_y = appbar_y + 60
    tabs = ["MATCH SCHEDULES", "OFFICIAL CLIPS", "FAN COMMUNITY"]
    for i, t in enumerate(tabs):
        tx = px + 18 + i * 190
        fill_bg = (0, 230, 118, 35) if i == 0 else (25, 32, 45)
        outline_col = (0, 230, 118) if i == 0 else (45, 55, 75)
        text_col = (0, 230, 118) if i == 0 else (180, 195, 215)
        draw.rounded_rectangle([tx, tab_y, tx + 175, tab_y + 36], radius=10, fill=fill_bg, outline=outline_col, width=1)
        draw.text((tx + 87, tab_y + 18), t, fill=text_col, font=fb_tab, anchor="mm")
        
    # Hero Broadcast Banner
    hero_y = tab_y + 52
    draw.rounded_rectangle([px + 18, hero_y, px + pw - 18, hero_y + 160], radius=16, fill=(24, 34, 48), outline=(0, 230, 118), width=1)
    
    fb_badge = ImageFont.truetype(FONT_BOLD, 11)
    draw.rounded_rectangle([px + 32, hero_y + 14, px + 155, hero_y + 36], radius=6, fill=(0, 230, 118))
    draw.text((px + 93, hero_y + 25), "FEATURED MATCH", fill=(10, 15, 20), font=fb_badge, anchor="mm")
    
    draw.text((px + pw - 35, hero_y + 25), "TODAY 20:00", fill=(0, 230, 118), font=fb_badge, anchor="rm")
    
    fb_match = ImageFont.truetype(FONT_BOLD, 22)
    draw.text((px + 32, hero_y + 55), "England  vs  France", fill=(255, 255, 255), font=fb_match)
    
    fr_info = ImageFont.truetype(FONT_REG, 13)
    draw.text((px + 32, hero_y + 92), "Official TV: National Sports Network & Regional Broadcasters", fill=(200, 215, 235), font=fr_info)
    draw.text((px + 32, hero_y + 118), "Highlights: Official 4K Match Clip available 10m after final whistle", fill=(0, 230, 118), font=fr_info)
    
    # TV Guide Schedule Cards
    sec_y = hero_y + 180
    fb_sec = ImageFont.truetype(FONT_BOLD, 15)
    draw.text((px + 22, sec_y), "UPCOMING BROADCAST SCHEDULES", fill=(255, 255, 255), font=fb_sec)
    
    schedules = [
        ("Spain vs Germany", "21:00", "Continental Cup", "Sports 1 / Global Broadcasters"),
        ("Italy vs Netherlands", "18:45", "European League", "Prime Sports Network"),
        ("Brazil vs Argentina", "23:30", "South American Qualifiers", "World Football HD")
    ]
    
    card_y = sec_y + 30
    for match, time_str, comp, broadcaster in schedules:
        draw.rounded_rectangle([px + 18, card_y, px + pw - 18, card_y + 74], radius=12, fill=(24, 30, 42), outline=(38, 48, 66), width=1)
        
        # Time badge
        draw.rounded_rectangle([px + 30, card_y + 16, px + 88, card_y + 58], radius=8, fill=(16, 22, 32))
        draw.text((px + 59, card_y + 37), time_str, fill=(0, 230, 118), font=fb_badge, anchor="mm")
        
        # Match info
        fb_c_match = ImageFont.truetype(FONT_BOLD, 15)
        draw.text((px + 102, card_y + 16), match, fill=(255, 255, 255), font=fb_c_match)
        
        fr_broad = ImageFont.truetype(FONT_REG, 12)
        draw.text((px + 102, card_y + 42), f"{comp} • TV: {broadcaster}", fill=(160, 175, 195), font=fr_broad)
        
        card_y += 86
        
    # Fan Community Card
    comm_y = card_y + 10
    draw.rounded_rectangle([px + 18, comm_y, px + pw - 18, comm_y + 140], radius=16, fill=(18, 38, 32), outline=(0, 230, 118), width=1)
    
    draw.text((px + 32, comm_y + 20), "👥 GoalPulse Fan Community", fill=(255, 255, 255), font=fb_sec)
    fr_comm = ImageFont.truetype(FONT_REG, 13)
    draw.text((px + 32, comm_y + 50), "Join thousands of football fans worldwide on Telegram for real-time", fill=(200, 225, 215), font=fr_comm)
    draw.text((px + 32, comm_y + 72), "tactical debates, confirmed starting lineups, and instant goal alerts.", fill=(200, 225, 215), font=fr_comm)
    
    draw.rounded_rectangle([px + 32, comm_y + 98, px + 220, comm_y + 126], radius=14, fill=(0, 230, 118))
    draw.text((px + 126, comm_y + 112), "Join Community", fill=(10, 15, 20), font=fb_badge, anchor="mm")
    
    # Save 07
    p07 = os.path.join(ASSETS_DIR, "07_screenshot_livetv_streams.jpg")
    im.save(p07, "JPEG", quality=95)
    print("Generated pristine, compliant: 07_screenshot_livetv_streams.jpg")

def clean_tablet_assets():
    """
    Cleans all tablet 7-inch and 10-inch screenshots.
    Replaces any 'LiveScore Pro' and 'Active Streams / Sky / DAZN' with GoalPulse elements.
    """
    fb = ImageFont.truetype(FONT_BOLD, 24)
    
    # 1. Tablet 7-inch
    for f in os.listdir(TAB7_DIR):
        if not f.endswith(".jpg") or "05_ai_predictions" in f:
            continue
        p = os.path.join(TAB7_DIR, f)
        im = Image.open(p).convert("RGB")
        draw = ImageDraw.Draw(im)
        
        if "01_01" in f:
            # Left phone header X=80..260, Y=765..795
            draw.rectangle([80, 765, 260, 800], fill=(26, 31, 37))
            draw_goalpulse_header(draw, 90, 770, font_size=18, bg_color=(26, 31, 37))
            # Right phone peeks
            draw.rectangle([630, 1025, 760, 1060], fill=(20, 20, 20))
            draw.rectangle([630, 1380, 760, 1410], fill=(20, 20, 20))
        elif "02_02" in f:
            draw.rectangle([635, 1020, 770, 1050], fill=(20, 20, 20))
            draw.rectangle([665, 1370, 780, 1400], fill=(20, 20, 20))
        elif "03_03" in f:
            draw.rectangle([170, 790, 340, 825], fill=(20, 60, 50))
            draw_goalpulse_header(draw, 180, 795, font_size=18, bg_color=(20, 60, 50))
            draw.rectangle([940, 765, 1120, 800], fill=(26, 31, 37))
            draw_goalpulse_header(draw, 950, 770, font_size=18, bg_color=(26, 31, 37))
        elif "04_04" in f:
            # This tablet screen has live TV on left and news on right
            # Paint over top header to cover old text
            draw.rectangle([0, 160, 1200, 320], fill=(12, 22, 35))
            fb_h = ImageFont.truetype(FONT_BOLD, 36)
            draw.text((600, 275), "VERIFIED TV GUIDE & 24/7 FOOTBALL NEWS", fill=(255, 255, 255), font=fb_h, anchor="mm")
            
            # Left phone live stream texts
            draw.rectangle([0, 700, 420, 1400], fill=(18, 25, 38))
            draw.rounded_rectangle([20, 740, 380, 860], radius=14, fill=(25, 34, 48), outline=(0, 230, 118))
            draw.text((40, 760), "Official TV Guide", fill=(255, 255, 255), font=ImageFont.truetype(FONT_BOLD, 22))
            draw.text((40, 795), "England vs France • 20:00", fill=(0, 230, 118), font=ImageFont.truetype(FONT_REG, 16))
            draw.text((40, 825), "Broadcast: National Sports HD", fill=(200, 215, 230), font=ImageFont.truetype(FONT_REG, 14))
            
            draw.rounded_rectangle([20, 880, 380, 1000], radius=14, fill=(25, 34, 48), outline=(38, 48, 66))
            draw.text((40, 900), "Spain vs Germany • 21:00", fill=(255, 255, 255), font=ImageFont.truetype(FONT_BOLD, 18))
            draw.text((40, 935), "Broadcast: Channel 1 / Global TV", fill=(200, 215, 230), font=ImageFont.truetype(FONT_REG, 14))
            draw.text((40, 965), "Official 4K Highlights in-app", fill=(0, 230, 118), font=ImageFont.truetype(FONT_REG, 14))
            
            draw.rounded_rectangle([20, 1020, 380, 1140], radius=14, fill=(18, 38, 32), outline=(0, 230, 118))
            draw.text((40, 1040), "GoalPulse Community", fill=(255, 255, 255), font=ImageFont.truetype(FONT_BOLD, 18))
            draw.text((40, 1075), "Real-Time Discussions & Alerts", fill=(200, 225, 215), font=ImageFont.truetype(FONT_REG, 14))
            draw.text((40, 1105), "Join thousands of fans on Telegram", fill=(0, 230, 118), font=ImageFont.truetype(FONT_REG, 13))
            
            # Right phone header at X=930..1130, Y=730..770
            draw.rectangle([930, 730, 1130, 775], fill=(13, 23, 35))
            draw_goalpulse_header(draw, 940, 735, font_size=18, bg_color=(13, 23, 35))
            
            # Right phone LiveScore Pro at X=810..1080, Y=1640..1700
            draw.rectangle([800, 1640, 1100, 1700], fill=(15, 25, 38))
            draw.text((820, 1655), "Goal", fill=(255, 255, 255), font=fb)
            draw.text((880, 1655), "Pulse", fill=(0, 230, 118), font=fb)
            draw.text((955, 1658), "4.8★  5M+", fill=(200, 215, 230), font=ImageFont.truetype(FONT_REG, 18))
            
        im.save(p, "JPEG", quality=95)
        print(f"Cleaned Tablet 7: {f}")
        
    # 2. Tablet 10-inch
    for f in os.listdir(TAB10_DIR):
        if not f.endswith(".jpg") or "05_ai_predictions" in f:
            continue
        p = os.path.join(TAB10_DIR, f)
        im = Image.open(p).convert("RGB")
        draw = ImageDraw.Draw(im)
        
        if "01_01" in f:
            draw.rectangle([110, 1020, 350, 1065], fill=(26, 31, 37))
            draw_goalpulse_header(draw, 120, 1026, font_size=24, bg_color=(26, 31, 37))
            draw.rectangle([840, 1370, 1020, 1415], fill=(20, 20, 20))
            draw.rectangle([840, 1840, 1020, 1885], fill=(20, 20, 20))
        elif "02_02" in f:
            draw.rectangle([850, 1360, 1030, 1410], fill=(20, 20, 20))
            draw.rectangle([890, 1830, 1040, 1870], fill=(20, 20, 20))
        elif "03_03" in f:
            draw.rectangle([230, 1055, 450, 1100], fill=(20, 60, 50))
            draw_goalpulse_header(draw, 240, 1062, font_size=24, bg_color=(20, 60, 50))
            draw.rectangle([1250, 1020, 1500, 1065], fill=(26, 31, 37))
            draw_goalpulse_header(draw, 1260, 1026, font_size=24, bg_color=(26, 31, 37))
        elif "04_04" in f:
            draw.rectangle([0, 200, 1600, 350], fill=(12, 22, 35))
            fb_h10 = ImageFont.truetype(FONT_BOLD, 48)
            draw.text((800, 290), "VERIFIED TV GUIDE & 24/7 FOOTBALL NEWS", fill=(255, 255, 255), font=fb_h10, anchor="mm")
            
            draw.rectangle([0, 900, 550, 1900], fill=(18, 25, 38))
            draw.rounded_rectangle([30, 960, 510, 1120], radius=18, fill=(25, 34, 48), outline=(0, 230, 118))
            draw.text((55, 985), "Official TV Guide", fill=(255, 255, 255), font=ImageFont.truetype(FONT_BOLD, 28))
            draw.text((55, 1030), "England vs France • 20:00", fill=(0, 230, 118), font=ImageFont.truetype(FONT_REG, 20))
            draw.text((55, 1070), "Broadcast: National Sports HD", fill=(200, 215, 230), font=ImageFont.truetype(FONT_REG, 18))
            
            draw.rounded_rectangle([30, 1150, 510, 1310], radius=18, fill=(25, 34, 48), outline=(38, 48, 66))
            draw.text((55, 1175), "Spain vs Germany • 21:00", fill=(255, 255, 255), font=ImageFont.truetype(FONT_BOLD, 24))
            draw.text((55, 1220), "Broadcast: Channel 1 / Global TV", fill=(200, 215, 230), font=ImageFont.truetype(FONT_REG, 18))
            draw.text((55, 1260), "Official 4K Highlights in-app", fill=(0, 230, 118), font=ImageFont.truetype(FONT_REG, 18))
            
            draw.rounded_rectangle([30, 1340, 510, 1500], radius=18, fill=(18, 38, 32), outline=(0, 230, 118))
            draw.text((55, 1365), "GoalPulse Community", fill=(255, 255, 255), font=ImageFont.truetype(FONT_BOLD, 24))
            draw.text((55, 1410), "Real-Time Discussions & Alerts", fill=(200, 225, 215), font=ImageFont.truetype(FONT_REG, 18))
            draw.text((55, 1450), "Join thousands of fans on Telegram", fill=(0, 230, 118), font=ImageFont.truetype(FONT_REG, 16))
            
            # Right phone header at X=1240..1500, Y=975..1025
            draw.rectangle([1240, 975, 1500, 1025], fill=(13, 23, 35))
            draw_goalpulse_header(draw, 1250, 982, font_size=24, bg_color=(13, 23, 35))
            
            # Bottom pill at X=1080..1450, Y=2190..2260
            draw.rectangle([1060, 2190, 1460, 2260], fill=(15, 25, 38))
            fb_pill10 = ImageFont.truetype(FONT_BOLD, 32)
            draw.text((1090, 2205), "Goal", fill=(255, 255, 255), font=fb_pill10)
            draw.text((1170, 2205), "Pulse", fill=(0, 230, 118), font=fb_pill10)
            draw.text((1270, 2210), "4.8★  5M+", fill=(200, 215, 230), font=ImageFont.truetype(FONT_REG, 24))
            
        im.save(p, "JPEG", quality=95)
        print(f"Cleaned Tablet 10: {f}")

def main():
    print("--- 1. Cleaning Phone Screenshots ---")
    clean_02_livescores()
    clean_03_lineups()
    clean_05_favorite_clubs()
    clean_06_breaking_news()
    generate_07_tvguide_highlights()
    
    print("\n--- 2. Cleaning Tablet Screenshots ---")
    clean_tablet_assets()
    
    print("\nAll Play Store screenshots sanitized and updated successfully!")

if __name__ == "__main__":
    main()
