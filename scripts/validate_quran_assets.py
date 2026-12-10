import json
import os
import sys

root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
asset_roots = [os.path.join(root, "assets"), os.path.join(root, "packages", "quran_qcf4", "assets")]
errors = []

for asset_root in asset_roots:
    pages_dir = os.path.join(asset_root, "pages")
    fonts_dir = os.path.join(asset_root, "fonts")
    pages = [name for name in os.listdir(pages_dir) if name.endswith(".json")]
    if len(pages) != 604:
        errors.append(f"{asset_root}: عدد ملفات الصفحات غير صحيح: {len(pages)}")
    verse_keys = set()
    for page in range(1, 605):
        filename = os.path.join(pages_dir, f"{page:03d}.json")
        if not os.path.isfile(filename):
            errors.append(f"{asset_root}: الصفحة مفقودة: {page}")
            continue
        with open(filename, encoding="utf-8") as handle:
            data = json.load(handle)
            for line in data.get("lines", []):
                for word in line.get("words", []):
                    if word.get("verse_key"):
                        verse_keys.add(word["verse_key"])
    if len(verse_keys) != 6236:
        errors.append(f"{asset_root}: عدد الآيات غير مطابق: {len(verse_keys)}")
    for font in range(1, 48):
        filename = os.path.join(fonts_dir, f"QCF4_Hafs_{font:02d}_W.ttf")
        if not os.path.isfile(filename) or os.path.getsize(filename) == 0:
            errors.append(f"{asset_root}: الخط مفقود أو فارغ: QCF4_Hafs_{font:02d}_W.ttf")
    with open(os.path.join(asset_root, "font-map.json"), encoding="utf-8") as handle:
        font_map = json.load(handle)
    if set(font_map) != {str(page) for page in range(1, 605)}:
        errors.append(f"{asset_root}: خريطة الخطوط لا تغطي الصفحات من 1 إلى 604")

if errors:
    print("فشل التحقق")
    print("\n".join(errors))
    sys.exit(1)

print("نجح التحقق: 604 صفحة، 6236 آية، 47 خطاً، وخريطة مكتملة في أصول التطبيق والحزمة")
