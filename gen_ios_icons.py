# iOS AppIcon'ni to'g'ridan-to'g'ri yozadi (flutter_launcher_icons o'rniga).
# flutter create ios dan keyin ishga tushiriladi.
import os, json
from PIL import Image
S = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
os.makedirs(S, exist_ok=True)
# icon.png — shaffof burchakli; iOS alfani qabul qilmaydi, shuning uchun to'q fonga joylaymiz
base = Image.open("assets/icon.png").convert("RGBA")
bg = Image.new("RGBA", base.size, (10, 8, 20, 255))
bg.alpha_composite(base)
icon = bg.convert("RGB").resize((1024, 1024), Image.LANCZOS)
# eski Icon-App-*.png larni tozalab, bitta universal 1024 yozamiz (Xcode 14+ qabul qiladi)
for f in os.listdir(S):
    if f.endswith(".png"):
        os.remove(os.path.join(S, f))
icon.save(os.path.join(S, "Icon-App-1024x1024@1x.png"))
contents = {
    "images": [{
        "filename": "Icon-App-1024x1024@1x.png",
        "idiom": "universal",
        "platform": "ios",
        "size": "1024x1024",
    }],
    "info": {"author": "xcode", "version": 1},
}
with open(os.path.join(S, "Contents.json"), "w") as f:
    json.dump(contents, f, indent=2)
print("ios icon ok")
