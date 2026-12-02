"""Collect stable evidence filenames and lay out raw simulator captures."""
import argparse
import json
from pathlib import Path
import shutil

from PIL import Image, ImageDraw, ImageFont

APP = Path(__file__).resolve().parents[1]
VISUAL = APP / "QA" / "uni-calbet-visual"
SHOTS = {
    "editorial-entry": ("entry", "Entry"),
    "editorial-action": ("action", "Shot map and annotation"),
    "editorial-result": ("result", "Answer review"),
}
ONBOARDING = {
    "onboarding-point": ("point", "Shot location"),
    "onboarding-xg": ("xg", "xG contour"),
    "onboarding-map": ("map", "Shot map"),
}
LOCALES = {
    "shot-lab-de-DE": ("de-DE", "German (Germany)"),
    "shot-lab-ja-JP": ("ja-JP", "Japanese (Japan)"),
}
FONTS = Path("/System/Library/Fonts/Supplemental")


def collect(attachments, selected, target, required=True):
    manifest = json.loads((attachments / "manifest.json").read_text())
    target.mkdir(parents=True, exist_ok=True)
    found = {}
    for test in manifest:
        for shot in test["attachments"]:
            title = shot.get("suggestedHumanReadableName", "").split("_", 1)[0]
            if title not in selected:
                continue
            name, _ = selected[title]
            output = target / f"{name}.png"
            shutil.copyfile(attachments / shot["exportedFileName"], output)
            found[name] = output
    expected = {value[0] for value in selected.values()}
    missing = expected - found.keys()
    if missing and required:
        raise ValueError(f"{attachments} missing {', '.join(sorted(missing))}")
    return found


def font(name, size):
    return ImageFont.truetype(str(FONTS / name), size)


def sheet(groups):
    width, margin, spacing, row_height = 2220, 60, 30, 790
    tile_width = (width - 2 * margin - 2 * spacing) // 3
    height = 131 + len(groups) * row_height + 40
    paper = Image.new("RGB", (width, height), "#faf7ef")
    draw = ImageDraw.Draw(paper)
    ink, red = "#25241f", "#ba2c1c"
    draw.text((margin, 34), "Uni Calbet", font=font("Georgia Bold.ttf", 56), fill=ink)
    draw.text((margin + 470, 59), "Simulator screenshots · iOS 27.2", font=font("Arial.ttf", 28), fill=ink)
    for row, (device, captures, kinds) in enumerate(groups):
        top = 128 + row * row_height
        draw.line((margin, top, width - margin, top), fill=red, width=3)
        draw.text((margin, top + 13), device, font=font("Arial Bold.ttf", 27), fill=red)
        for col, (name, title) in enumerate(kinds.values()):
            left = margin + col * (tile_width + spacing)
            draw.text((left, top + 62), title, font=font("Arial Bold.ttf", 28), fill=ink)
            with Image.open(captures[name]) as screenshot:
                shot = screenshot.convert("RGB")
                shot.thumbnail((tile_width - 12, 663), Image.Resampling.LANCZOS)
                x = left + (tile_width - shot.width) // 2
                y = top + 110
                draw.rectangle((x - 1, y - 1, x + shot.width, y + shot.height), outline="#d0c8b7")
                paper.paste(shot, (x, y))
    paper.save(VISUAL / "overview.png", optimize=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--iphone", required=True, type=Path)
    parser.add_argument("--ipad", required=True, type=Path)
    parser.add_argument("--onboarding", type=Path)
    args = parser.parse_args()
    iphone = collect(args.iphone, SHOTS, VISUAL / "iPhone")
    ipad = collect(args.ipad, SHOTS, VISUAL / "iPad")
    collect(args.iphone, LOCALES, VISUAL / "Locales", required=False)
    groups = [("iPhone 18 Pro", iphone, SHOTS), ("iPad Pro 13″", ipad, SHOTS)]
    if args.onboarding:
        onboarding = collect(args.onboarding, ONBOARDING, VISUAL / "Onboarding")
        groups.append(("Onboarding · iPhone", onboarding, ONBOARDING))
    sheet(groups)


if __name__ == "__main__":
    main()
