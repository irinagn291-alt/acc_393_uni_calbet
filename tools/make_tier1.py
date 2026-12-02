"""Build the runtime Tier-1 resources from the checked-in translations."""
from copy import deepcopy
from pathlib import Path
import hashlib
import json
import re

ROOT = Path(__file__).resolve().parents[1]
APP = ROOT / "Aster"
DATA = ROOT / "tools/tier1"
LANGUAGES = ("fr-FR", "nl-NL", "ja-JP", "ko-KR", "sv-SE", "da-DK", "nb-NO", "fi-FI")
ALIASES = {"fr-CA": "fr-FR", "en-CA": "en-GB", "en-AU": "en-GB", "de-DE": "de", "it-IT": "it"}
LEGACY_LAB = ("es", "pt-BR", "el")


def matrix(file, locales):
    rows = {locale: {} for locale in locales}
    for line in (DATA / file).read_text().splitlines():
        key, *columns = line.split("\t")
        assert len(columns) == len(locales), (file, key, len(columns))
        for locale, text in zip(locales, columns):
            assert text.strip() and key not in rows[locale], (file, key, locale)
            rows[locale][key] = text.strip()
    return rows


def read_course(locale):
    return json.loads((APP / (locale + ".lproj") / "academy.json").read_text())


def write_json(path, data):
    path.write_text(json.dumps(data, ensure_ascii=False, indent=2) + "\n")


def write_course(locale, course):
    target = APP / (locale + ".lproj")
    target.mkdir(exist_ok=True)
    write_json(target / "academy.json", course)
    ui = course["ui"]
    (target / "Localizable.strings").write_text(
        f'"learningWidget" = {json.dumps(ui["widgetTitle"], ensure_ascii=False)};\n'
        f'"learningDescription" = {json.dumps(ui["widgetBody"], ensure_ascii=False)};\n'
    )


def courses():
    english = read_course("en-US")
    labels = matrix("course-ui.tsv", LANGUAGES)
    lessons = matrix("course-content.tsv", LANGUAGES)
    exercises = matrix("course-exercises.tsv", LANGUAGES)
    terms = matrix("terms.tsv", LANGUAGES)
    english["ui"]["tagCentre"] = "Center"
    english["ui"]["certBody"] = english["ui"]["certBody"].replace("football statistics", "soccer statistics")
    write_course("en-US", english)
    for locale in LANGUAGES:
        course = deepcopy(english)
        assert labels[locale].keys() == english["ui"].keys(), locale
        course["ui"] = labels[locale]
        chunks = {}
        for old, lesson in zip(english["lessons"], course["lessons"]):
            lesson["title"], lesson["kicker"], lesson["summary"], *paragraphs, lesson["takeaway"] = (
                lessons[locale][lesson["id"]].split("|")
            )
            assert len(paragraphs) == 3, lesson["id"]
            lesson["body"] = paragraphs
            chunks.update(zip(old["body"] + [old["takeaway"]], paragraphs + [lesson["takeaway"]]))
        for question in course["questions"]:
            question["prompt"], *question["choices"] = exercises[locale][question["id"]].split("|")
            assert len(question["choices"]) == 3, question["id"]
            question["reason"] = chunks[question["reason"]]
        for case in course["cases"]:
            case["title"], case["observation"] = exercises[locale][case["id"]].split("|")
            case["interpretation"] = chunks[case["interpretation"]]
            case["limitation"] = chunks[case["limitation"]]
            if locale not in ("ja-JP", "ko-KR"):
                case["numbers"] = case["numbers"].replace("%", " %")
        for term in course["terms"]:
            term["term"] = terms[locale][term["id"]]
            term["definition"] = chunks[term["definition"]]
        write_course(locale, course)
    for locale, shared in ALIASES.items():
        course = read_course(shared)
        if locale == "fr-CA":
            course["ui"]["certBody"] = course["ui"]["certBody"].replace("du football", "du soccer")
            course["ui"]["settings"] = "Votre apprentissage"
        if locale == "en-CA":
            course["ui"]["certBody"] = course["ui"]["certBody"].replace("football statistics", "soccer statistics")
        write_course(locale, course)


def lab():
    path = APP / "match-lab-locales.json"
    values = json.loads(path.read_text())
    additional_keys = ("exportFile", "importFile", "fileImported", "certificateFilename", "progressFilename", "fileFailed")
    extras = {
        "en-US": ("Export file", "Import file", "File imported", "Certificate", "Course progress",
                  "Could not complete the file operation."),
        "zh-Hant": ("匯出檔案", "匯入檔案", "已匯入檔案", "證書", "課程進度", "無法完成檔案操作。"),
        "ar-SA": ("صدّر الملف", "استورد الملف", "تم استيراد الملف", "الشهادة", "تقدّم الدورة", "تعذر إكمال عملية الملف."),
    }
    for locale in ("en", "en-US", "en-GB", "zh-Hant", "ar-SA"):
        values[locale].update(zip(additional_keys, extras.get(locale, extras["en-US"])))
    for locale in ("en", "en-US", "en-GB"):
        values[locale]["labInputsTotal"] = "Total: %@ xG · Shots: %@"
        values[locale]["labInputsCount"] = "Qualifying shots: %@ / %@"
    values["ar-SA"].update({
        "labInputsTotal": "المجموع: %@ xG · عدد التسديدات: %@",
        "labInputsCount": "التسديدات المطابقة: %@ / %@",
        "labMasteryRow": "الإجابات الصحيحة: %@ · المحاولات: %@ · المتاح: %@",
    })
    values.update(matrix("lab.tsv", LANGUAGES + ("de", "it")))
    values.update(matrix("lab-legacy.tsv", LEGACY_LAB))
    for locale, shared in ALIASES.items():
        values[locale] = dict(values[shared])
    base = values["en-US"]
    for locale, translated in values.items():
        assert translated.keys() == base.keys(), (locale, base.keys() - translated.keys(), translated.keys() - base.keys())
        for key, original in base.items():
            placeholders = r"%(?:\d+\$)?@"
            assert sorted(re.findall(placeholders, original)) == sorted(re.findall(placeholders, translated[key])), (locale, key)
    write_json(path, values)


def resources():
    p = ROOT / "AnalyticsSchool.xcodeproj/project.pbxproj"
    text = p.read_text()
    refs = []
    for name, kind, group in [
        ("academy.json", "text.json", "8CC7105507D348229093245D"),
        ("Localizable.strings", "text.plist.strings", "5C89B45CC8E44F38B2A124EC"),
    ]:
        children = []
        for locale in (*LANGUAGES, *ALIASES):
            if f'{locale}.lproj/{name}' in text:
                continue
            reference = hashlib.sha256(f"com.analyticsschool.app:{locale}:{name}".encode()).hexdigest()[:24].upper()
            refs.append(f'\t\t"{reference}" = {{ isa = PBXFileReference; lastKnownFileType = {kind}; name = "{locale}"; path = "{locale}.lproj/{name}"; sourceTree = "<group>"; }};\n')
            children.append(f'"{reference}", ')
        start = text.index('"children" = ( ', text.index(f'"{group}" =')) + len('"children" = ( ')
        text = text[:start] + "".join(children) + text[start:]
    text = text.replace('"objects" = {\n', '"objects" = {\n' + "".join(refs), 1)
    text = text.replace('"developmentRegion" = "en";', '"developmentRegion" = "en-US";')
    match = re.search(r'"knownRegions" = \( (.*?) \)', text)
    existing = re.findall(r'"([^"]+)"', match.group(1))
    declared = dict.fromkeys(existing + list(LANGUAGES) + list(ALIASES))
    text = text[:match.start(1)] + ", ".join(f'"{locale}"' for locale in declared) + text[match.end(1):]
    p.write_text(text)
    path = ROOT / "Support/InfoPlist.xcstrings"
    catalog = json.loads(path.read_text())
    catalog["sourceLanguage"] = "en-US"
    entries = catalog["strings"]["CFBundleDisplayName"]["localizations"]
    for locale in declared:
        if locale != "Base":
            entries[locale] = {"stringUnit": {"state": "translated", "value": "Uni Calbet"}}
    write_json(path, catalog)
    for file in ("Study-Info.plist", "Card-Info.plist"):
        p = ROOT / "Support" / file
        text = p.read_text().replace("<key>CFBundleDevelopmentRegion</key>\n\t<string>en</string>",
                                     "<key>CFBundleDevelopmentRegion</key>\n\t<string>en-US</string>")
        p.write_text(text)


if __name__ == "__main__":
    courses()
    lab()
    resources()
