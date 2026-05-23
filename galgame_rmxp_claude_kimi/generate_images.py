#!/usr/bin/env python3
"""
Placeholder Image Generator for RMXP Visual Novel Template
Generates simple colored placeholder images for all VN assets.
"""

from PIL import Image, ImageDraw, ImageFont
import os

BASE_DIR = os.path.dirname(os.path.abspath(__file__))

def ensure_dir(path):
    os.makedirs(path, exist_ok=True)

def draw_gradient(draw, size, color1, color2, vertical=True):
    for i in range(size[1] if vertical else size[0]):
        ratio = i / (size[1] if vertical else size[0])
        r = int(color1[0] * (1 - ratio) + color2[0] * ratio)
        g = int(color1[1] * (1 - ratio) + color2[1] * ratio)
        b = int(color1[2] * (1 - ratio) + color2[2] * ratio)
        if vertical:
            draw.line([(0, i), (size[0], i)], fill=(r, g, b))
        else:
            draw.line([(i, 0), (i, size[1])], fill=(r, g, b))

def add_label(draw, size, text, color=(255,255,255), subtext=None):
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", size[1] // 12)
        subfont = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", size[1] // 20)
    except:
        font = ImageFont.load_default()
        subfont = font

    bbox = draw.textbbox((0, 0), text, font=font)
    tw, th = bbox[2] - bbox[0], bbox[3] - bbox[1]
    draw.text(((size[0]-tw)//2, (size[1]-th)//2 - (size[1]//15 if subtext else 0)), text, fill=color, font=font)

    if subtext:
        bbox2 = draw.textbbox((0, 0), subtext, font=subfont)
        tw2, th2 = bbox2[2] - bbox2[0], bbox2[3] - bbox2[1]
        draw.text(((size[0]-tw2)//2, (size[1]-th2)//2 + size[1]//12), subtext, fill=color, font=subfont)

def make_title_screen():
    path = os.path.join(BASE_DIR, "Graphics", "Titles", "title.png")
    img = Image.new("RGB", (640, 480), (20, 20, 40))
    draw = ImageDraw.Draw(img)
    draw_gradient(draw, (640, 480), (30, 30, 70), (10, 10, 30), vertical=True)

    # Decorative border
    draw.rectangle([20, 20, 620, 460], outline=(180, 160, 100), width=3)
    draw.rectangle([30, 30, 610, 450], outline=(140, 120, 70), width=1)

    add_label(draw, (640, 480), "VISUAL NOVEL", color=(220, 210, 180), subtext="RMXP Template Project")

    # Instructions at bottom
    try:
        smallfont = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 14)
    except:
        smallfont = ImageFont.load_default()
    msg = "Press ENTER to Start"
    bbox = draw.textbbox((0, 0), msg, font=smallfont)
    tw = bbox[2] - bbox[0]
    draw.text(((640-tw)//2, 420), msg, fill=(200, 200, 200), font=smallfont)

    img.save(path)
    print(f"Created: {path}")

def make_background(name, size=(640, 480), color1=(40,40,60), color2=(20,20,40), label=None):
    path = os.path.join(BASE_DIR, "Graphics", "Pictures", f"bg_{name}.png")
    img = Image.new("RGB", size, color1)
    draw = ImageDraw.Draw(img)
    draw_gradient(draw, size, color1, color2, vertical=True)

    # Simple geometric scenery hint
    if "room" in name:
        draw.rectangle([0, 350, 640, 480], fill=(50, 45, 40))  # floor
        draw.rectangle([0, 0, 640, 350], fill=(60, 55, 50))     # wall
    elif "school" in name:
        draw.rectangle([0, 360, 640, 480], fill=(80, 80, 90))
        draw.rectangle([0, 0, 640, 360], fill=(100, 100, 115))
    elif "street" in name:
        draw.rectangle([0, 380, 640, 480], fill=(50, 50, 55))
        draw.rectangle([0, 0, 640, 200], fill=(70, 80, 110))    # sky
    elif "park" in name:
        draw.ellipse([400, 80, 580, 260], fill=(40, 80, 40))    # tree hint
        draw.rectangle([0, 360, 640, 480], fill=(30, 70, 30))   # grass
    elif "sky" in name:
        draw_gradient(draw, size, (80, 120, 180), (180, 100, 120), vertical=True)

    display = label or name.replace("_", " ").title()
    add_label(draw, size, display, color=(255, 255, 255), subtext="[Background Placeholder]")
    img.save(path)
    print(f"Created: {path}")

def make_portrait(name, emotion, colors, size=(400, 480)):
    path = os.path.join(BASE_DIR, "Graphics", "Pictures", f"portrait_{name}_{emotion}.png")
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Body placeholder
    body_color = colors["body"]
    hair_color = colors["hair"]

    # Head
    draw.ellipse([120, 40, 280, 200], fill=body_color, outline=(0,0,0,100), width=2)

    # Hair (simple shape)
    draw.polygon([(120, 120), (80, 40), (160, 20), (240, 20), (320, 40), (280, 120)], fill=hair_color)

    # Eyes
    eye_color = colors.get("eyes", (60, 60, 120))
    draw.ellipse([150, 110, 180, 140], fill=(255,255,255))
    draw.ellipse([155, 115, 175, 135], fill=eye_color)
    draw.ellipse([220, 110, 250, 140], fill=(255,255,255))
    draw.ellipse([225, 115, 245, 135], fill=eye_color)

    # Mouth based on emotion
    if emotion == "happy":
        draw.arc([170, 150, 230, 180], 0, 180, fill=(120, 60, 60), width=3)
    elif emotion == "sad":
        draw.arc([170, 160, 230, 190], 180, 360, fill=(120, 60, 60), width=3)
    elif emotion == "angry":
        draw.line([(180, 170), (220, 170)], fill=(120, 60, 60), width=3)
    elif emotion == "surprised":
        draw.ellipse([190, 160, 210, 180], fill=(120, 60, 60))
    else:  # neutral
        draw.line([(180, 170), (220, 170)], fill=(120, 60, 60), width=2)

    # Body/clothes
    draw.polygon([(100, 200), (300, 200), (340, 480), (60, 480)], fill=colors.get("clothes", (80, 80, 120)))

    # Label
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 20)
    except:
        font = ImageFont.load_default()
    label = f"{name.title()} - {emotion.title()}"
    bbox = draw.textbbox((0, 0), label, font=font)
    tw = bbox[2] - bbox[0]
    draw.text(((size[0]-tw)//2, 440), label, fill=(255, 255, 255), font=font, stroke_width=2, stroke_fill=(0,0,0))

    img.save(path)
    print(f"Created: {path}")

def make_windowskin(name, size=(192, 128)):
    path = os.path.join(BASE_DIR, "Graphics", "Windowskins", f"{name}.png")
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # RMXP windowskin format: 192x128
    # Background pattern (0,0 to 128,128)
    for y in range(0, 128, 16):
        for x in range(0, 128, 16):
            c = (20, 20, 40, 200) if (x//16 + y//16) % 2 == 0 else (25, 25, 50, 200)
            draw.rectangle([x, y, x+16, y+16], fill=c)

    # Border (128,0 to 192,128) - stretched vertically
    # Top-left corner at 128,0 (16x16)
    draw.rectangle([128, 0, 144, 16], fill=(180, 160, 100, 255))
    # Top edge at 144,0 (16x16)
    draw.rectangle([144, 0, 160, 16], fill=(180, 160, 100, 255))
    # Top-right corner at 160,0 (16x16)
    draw.rectangle([160, 0, 176, 16], fill=(180, 160, 100, 255))

    # Left edge at 128,16 (16x16)
    draw.rectangle([128, 16, 144, 32], fill=(180, 160, 100, 255))
    # Center at 144,16 (16x16) - not used for border
    draw.rectangle([144, 16, 160, 32], fill=(140, 120, 70, 255))
    # Right edge at 160,16 (16x16)
    draw.rectangle([160, 16, 176, 32], fill=(180, 160, 100, 255))

    # Bottom-left at 128,32 (16x16)
    draw.rectangle([128, 32, 144, 48], fill=(180, 160, 100, 255))
    # Bottom edge at 144,32 (16x16)
    draw.rectangle([144, 32, 160, 48], fill=(180, 160, 100, 255))
    # Bottom-right at 160,32 (16x16)
    draw.rectangle([160, 32, 176, 48], fill=(180, 160, 100, 255))

    # Arrow/cursor at 128,64 area
    draw.polygon([(136, 72), (152, 80), (136, 88)], fill=(255, 255, 255, 255))

    img.save(path)
    print(f"Created: {path}")

def make_textbox_bg(name, size=(640, 160)):
    path = os.path.join(BASE_DIR, "Graphics", "Pictures", f"{name}.png")
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # Semi-transparent dark box
    draw.rectangle([0, 0, size[0], size[1]], fill=(10, 10, 25, 220))
    draw.rectangle([4, 4, size[0]-4, size[1]-4], outline=(180, 160, 100, 255), width=2)

    img.save(path)
    print(f"Created: {path}")

def make_choice_box(name, size=(400, 60)):
    path = os.path.join(BASE_DIR, "Graphics", "Pictures", f"{name}.png")
    img = Image.new("RGBA", size, (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    draw.rectangle([0, 0, size[0], size[1]], fill=(20, 20, 40, 230))
    draw.rectangle([3, 3, size[0]-3, size[1]-3], outline=(200, 180, 120, 255), width=2)

    img.save(path)
    print(f"Created: {path}")

def make_transition(name, size=(640, 480)):
    path = os.path.join(BASE_DIR, "Graphics", "Transitions", f"{name}.png")
    img = Image.new("L", size, 0)
    draw = ImageDraw.Draw(img)

    if name == "fade":
        draw.rectangle([0, 0, size[0], size[1]], fill=0)
    elif name == "block":
        for y in range(0, size[1], 40):
            for x in range(0, size[0], 40):
                if (x//40 + y//40) % 2 == 0:
                    draw.rectangle([x, y, x+40, y+40], fill=255)
    elif name == "wipe":
        draw.rectangle([0, 0, size[0]//2, size[1]], fill=255)

    img.save(path)
    print(f"Created: {path}")

def main():
    print("Generating placeholder images for RMXP Visual Novel Template...")
    print("=" * 60)

    ensure_dir(os.path.join(BASE_DIR, "Graphics", "Titles"))
    ensure_dir(os.path.join(BASE_DIR, "Graphics", "Pictures"))
    ensure_dir(os.path.join(BASE_DIR, "Graphics", "Windowskins"))
    ensure_dir(os.path.join(BASE_DIR, "Graphics", "Transitions"))

    make_title_screen()

    make_background("room", color1=(60,55,50), color2=(30,28,25), label="Room")
    make_background("school", color1=(100,100,115), color2=(60,60,75), label="School")
    make_background("street", color1=(70,70,75), color2=(40,40,45), label="Street")
    make_background("park", color1=(60,90,60), color2=(30,50,30), label="Park")
    make_background("sky", color1=(80,120,180), color2=(180,100,120), label="Sunset Sky")
    make_background("cafe", color1=(80,60,50), color2=(50,35,30), label="Cafe")

    characters = {
        "hero": {"body": (255, 220, 180), "hair": (60, 40, 20), "eyes": (60, 80, 120), "clothes": (80, 100, 140)},
        "heroine": {"body": (255, 210, 190), "hair": (80, 50, 30), "eyes": (120, 60, 80), "clothes": (140, 80, 100)},
        "friend": {"body": (255, 215, 170), "hair": (40, 40, 40), "eyes": (60, 100, 60), "clothes": (80, 120, 80)},
    }

    for char_name, colors in characters.items():
        for emotion in ["neutral", "happy", "sad", "angry", "surprised"]:
            make_portrait(char_name, emotion, colors)

    make_windowskin("vn_skin")
    make_textbox_bg("textbox")
    make_choice_box("choice_box")

    make_transition("fade")
    make_transition("block")
    make_transition("wipe")

    print("=" * 60)
    print("Done! All placeholder images generated.")

if __name__ == "__main__":
    main()
