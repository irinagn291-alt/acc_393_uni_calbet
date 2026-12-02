"""Check actual shipped resources plus Swift negotiation across the market list."""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

from verify_brand import ROOT, plist, NAME

TIER1 = (
    "en-US", "en-GB", "en-CA", "fr-CA", "en-AU", "de-DE", "fr-FR", "it-IT", "nl-NL",
    "ja-JP", "ko-KR", "sv-SE", "da-DK", "nb-NO", "fi-FI",
)
LEGACY = ("zh-Hant", "ar-SA", "en", "de", "es", "it", "pt-BR", "el")
STRUCTURE = ("lessons", "questions", "cases", "terms")

CONTENT_TEXT = {
    "lessons": ("title", "kicker", "summary", "body", "takeaway"),
    "questions": ("prompt", "choices", "reason"),
    "cases": ("title", "observation", "interpretation", "limitation"),
    "terms": ("term", "definition"),
}
SHARED_LAB = {
    "fr": {"labMatch", "openingWindow", "middleWindow", "closingWindow", "labShot", "labCorrect"},
    "de": {"labTeamA", "labTeamB", "labShot"},
    "nl": {"labTeamA", "labTeamB"},
    "sv": {"labMatch"},
    "da": {"onboardPage"},
    "nb": {"onboardPage"},
}


def check_content_translation(locale, category, original, row):
    for key in CONTENT_TEXT[category]:
        reference, value = original[key], row[key]
        if isinstance(reference, list):
            assert isinstance(value, list) and len(reference) == len(value), (locale, row["id"], key)
        else:
            reference, value = [reference], [value]
        for english, translation in zip(reference, value):
            assert translation.strip(), (locale, row["id"], key)
            if translation != english:
                continue
            is_numeric_choice = key == "choices" and re.fullmatch(r"[0-9.,]+(?: xG)?", translation)
            is_shared_term = key == "term" and (
                row["id"] == "ppda" or (row["id"] == "possession" and locale.startswith("fr-"))
            )
            assert is_numeric_choice or is_shared_term, (locale, row["id"], key, translation)



def structure(bundle):
    info = plist(bundle / "Info.plist")
    assert info["CFBundleDevelopmentRegion"] == "en-US", bundle
    base = json.loads((bundle / "en-US.lproj/academy.json").read_text())
    for locale in (*TIER1, *LEGACY):
        folder = bundle / (locale + ".lproj")
        translated = json.loads((folder / "academy.json").read_text())
        assert translated["ui"].keys() == base["ui"].keys(), (bundle, locale)
        assert all(translated["ui"].values()), locale
        is_non_english_tier1 = locale in TIER1 and not locale.startswith("en-")
        if is_non_english_tier1:
            unchanged = {key for key, value in translated["ui"].items() if value == base["ui"][key]}
            assert not unchanged, (locale, unchanged)
        for contents in STRUCTURE:
            rows = translated[contents]
            initial = base[contents]
            assert [item["id"] for item in rows] == [item["id"] for item in initial], (locale, contents)
            for original, row in zip(initial, rows):
                assert row.keys() == original.keys() and all(v != "" for v in row.values()), (locale, row["id"])
                if contents == "questions":
                    assert row["answer"] == original["answer"] and row["lesson"] == original["lesson"]
                if is_non_english_tier1:
                    check_content_translation(locale, contents, original, row)
                elif locale.split("-")[0] != "en":
                    key = "prompt" if contents == "questions" else "definition" if contents == "terms" else "title"
                    assert row[key] != original[key], (locale, row["id"], key)
        messages = plist(folder / "Localizable.strings")
        assert messages["learningDescription"] == translated["ui"]["widgetBody"]
        assert plist(folder / "InfoPlist.strings")["CFBundleDisplayName"] == NAME
    print(f"PASS {bundle.name}: localized course, widget strings, stable IDs and exact brand in 23 locales")


def match_lab(app):
    model = json.loads((app / "match-lab.json").read_text())
    assert len(model) == len({row["id"] for row in model}) == 100
    lab = json.loads((app / "match-lab-locales.json").read_text())
    baseline = lab["en-US"]
    assert set(lab) == set(TIER1 + LEGACY)
    placeholders = r"%(?:\d+\$)?@"
    for locale, messages in lab.items():
        assert messages.keys() == baseline.keys(), locale
        for key in messages:
            assert messages[key] and sorted(re.findall(placeholders, messages[key])) == sorted(re.findall(placeholders, baseline[key])), (locale, key)
        if locale in TIER1 and not locale.startswith("en-"):
            language = locale.split("-")[0]
            shared = {"labAttempt", "labColumnMinute"} | SHARED_LAB.get(language, set())
            unchanged = {key for key in messages if messages[key] == baseline[key]}
            assert unchanged <= shared, (locale, unchanged - shared)
        elif locale.split("-")[0] != "en":
            for key in ("labWelcome", "threatPrompt", "onboardTitle0", "onboardBody1", "onboardBody2"):
                assert messages[key] != baseline[key], (locale, key)
    print(f"PASS 100 stable exercise IDs; {len(baseline)} lab, onboarding and export strings in all 23 locales")
    print("PASS Tier-1 text has no verbatim English copy outside known shared terms, figures and templates")


def resolution():
    source = (ROOT / "Aster/FolioNacre7.swift").read_text()
    rules = source[source.index("let uniCalbetLocales"):source.index("func zM6p_2(")]
    locales = json.dumps(list(TIER1 + LEGACY))
    harness = """
let expected = LOCALES
precondition(Set(uniCalbetLocales) == Set(expected))
let tier = Array(expected.prefix(15))
for locale in tier {
    precondition(resolveUniCalbetLocale(selection: nil, preferred: [locale], region: "US") == locale, locale)
    precondition(resolveUniCalbetLocale(selection: locale, preferred: ["en-US"], region: "US") == locale)
}
let checks: [([String], String?, String)] = [
    (["en"], "CA", "en-CA"), (["en"], "GB", "en-GB"), (["en"], "AU", "en-AU"),
    (["fr"], "CA", "fr-CA"), (["fr"], "FR", "fr-FR"), (["fr_CA"], "US", "fr-CA"),
    (["de"], "AT", "de-DE"), (["de-CH"], "US", "de-DE"), (["it"], "CH", "it-IT"),
    (["nl"], nil, "nl-NL"), (["ja"], nil, "ja-JP"), (["ko"], nil, "ko-KR"),
    (["sv"], "FI", "sv-SE"), (["da"], nil, "da-DK"), (["no"], "NO", "nb-NO"),
    (["nb"], nil, "nb-NO"), (["fi"], nil, "fi-FI"), (["zh-Hant-TW"], "US", "zh-Hant"),
    (["ar-AE"], "DE", "ar-SA"), (["pt"], "PT", "pt-BR"), (["el"], nil, "el"),
    (["es-ES"], nil, "es"), (["ru-RU"], "RU", "en-US"), (["zh-Hans"], "CN", "en-US"),
    (["ru", "fr-CA"], "US", "fr-CA"), ([], "GB", "en-US"), (["xx-ZZ"], nil, "en-US")
]
for (preferred, region, expected) in checks {
    let result = resolveUniCalbetLocale(selection: nil, preferred: preferred, region: region)
    precondition(result == expected, "\\(preferred) -> \\(result) != \\(expected)")
}
precondition(resolveUniCalbetLocale(selection: "de", preferred: ["en-US"], region: "US") == "de")
precondition(resolveUniCalbetLocale(selection: "ru", preferred: ["ru"], region: "RU") == "en-US")
let de = 1.18.formatted(.number.locale(Locale(identifier: "de-DE")))
let us = 1.18.formatted(.number.locale(Locale(identifier: "en-US")))
precondition(de == "1,18" && us == "1.18")
let frCA = 0.65.formatted(.percent.locale(Locale(identifier: "fr-CA")))
precondition(frCA.hasPrefix("65") && frCA.hasSuffix("%"))
print("PASS Swift language negotiation for all Tier-1 tags, generic languages, legacy choices, ordering, and en-US fallback")
print("PASS representative decimal and percentage formats")
""".replace("LOCALES", locales)
    with TemporaryDirectory(prefix="uni-calbet-locales-") as directory:
        path = Path(directory)
        swift = path / "main.swift"
        swift.write_text("import Foundation\n" + rules + harness)
        env = dict(os.environ)
        env.setdefault("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
        subprocess.run(["swift", "-module-cache-path", str(path / "modules"), str(swift)], env=env, check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("app", type=Path)
    args = parser.parse_args()
    structure(args.app)
    structure(args.app / "PlugIns/AsterCards.appex")
    match_lab(args.app)
    resolution()


if __name__ == "__main__":
    main()
