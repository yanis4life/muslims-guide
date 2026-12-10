import io
import json
import shutil
import urllib.request
import zipfile
from pathlib import Path

root = Path(__file__).resolve().parents[1]
archive_url = "https://github.com/MohamadHajjRabee/quran-qcf4/archive/refs/heads/main.zip"
with urllib.request.urlopen(archive_url, timeout=60) as response:
    archive = zipfile.ZipFile(io.BytesIO(response.read()))
prefix = archive.namelist()[0].split('/')[0] + '/'
destinations = [root / "assets", root / "packages/quran_qcf4/assets"]
for destination in destinations:
    (destination / "pages").mkdir(parents=True, exist_ok=True)
    (destination / "fonts").mkdir(parents=True, exist_ok=True)
    for page in range(1, 605):
        source = f"{prefix}pages/{page:03d}.json"
        (destination / "pages" / f"{page:03d}.json").write_bytes(archive.read(source))
    for font in range(1, 48):
        source = f"{prefix}fonts/QCF4_Hafs_{font:02d}_W.ttf"
        (destination / "fonts" / f"QCF4_Hafs_{font:02d}_W.ttf").write_bytes(archive.read(source))
    if destination == destinations[0]:
        qbsml_font = destinations[1] / "fonts" / "QCF4_QBSML.ttf"
        (destination / "fonts" / "QCF4_QBSML.ttf").write_bytes(qbsml_font.read_bytes())
    for filename in ("index.json", "verses.json", "font-map.json"):
        (destination / filename).write_bytes(archive.read(f"{prefix}{filename}"))
print(json.dumps({"pages": 604, "fonts": 47, "source": archive_url}, ensure_ascii=False))
