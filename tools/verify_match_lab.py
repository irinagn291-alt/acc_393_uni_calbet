"""Reproduce the bundled exercises using the same Swift model the app uses.

Run without arguments to audit the bank, or pass one match ID for a shot-by-shot
score sheet. The independently generated answer key is embedded in the bank.
"""
import argparse
import json
import os
from pathlib import Path
import re
import subprocess
from tempfile import TemporaryDirectory

from match_lab_fixtures import BANK, ROOT, create, serialize

HARNESS = r"""
import Foundation

let path = CommandLine.arguments[1]
let bank = try JSONDecoder().decode([LabMatch].self, from: Data(contentsOf: URL(fileURLWithPath: path)))
precondition(bank.count == 100)
precondition(Set(bank.map(\.id)).count == 100)
var maps = Set<String>()
for metric in LabMetric.allCases {
    let matches = bank.filter { $0.metric == metric }
    precondition(matches.count == 10)
    precondition(Set(matches.map(\.answer)) == Set(LabChoice.allCases))
    for match in matches {
        precondition(match.computedAnswer == match.answer, match.id)
        precondition(match.possessionA.count == 3 && match.possessionA.allSatisfy { (1..<1800).contains($0) })
        precondition(Set(match.shots.map(\.id)).count == match.shots.count)
        precondition(match.shots.allSatisfy {
            (1...90).contains($0.minute) && (0...100).contains($0.x) && (0...100).contains($0.y)
            && (1...100).contains($0.chance)
        })
        let map = match.shots.map { "\($0.side.rawValue):\($0.x):\($0.y)" }.sorted().joined(separator: " ")
        precondition(maps.insert(map).inserted, "Repeated map at \(match.id)")
        for side in LabSide.allCases {
            let selected = match.visibleShots(metric.window, side)
            precondition(!selected.isEmpty)
            precondition(match.evidence(side).allSatisfy { metric.window.limits.contains($0.minute) && metric.includes($0) })
            let segments: [LabWindow] = [.opening, .middle, .closing]
            let filtered = segments.flatMap { match.visibleShots($0, side) }
            precondition(Set(filtered.map(\.id)) == Set(match.visibleShots(.all, side).map(\.id)))
        }
    }
}

let pilot = bank[0]
precondition(pilot.id == "threat-01")
precondition(pilot.visibleShots(.all, .a).count == 4 && pilot.visibleShots(.all, .b).count == 4)
precondition(pilot.visibleShots(.opening, .a).map(\.id) == ["A1", "A2"])
precondition(pilot.score(.a).value == 0.22 && pilot.score(.b).value == 1.18)
precondition(pilot.evidence(.b).map(\.id) == ["B3", "B1"])
let normalised = bank.first { $0.id == "possession-01" }!
precondition(normalised.score(.a).value < normalised.score(.b).value)
precondition(normalised.visibleShots(.all, .a).reduce(0) { $0 + $1.chance } >
             normalised.visibleShots(.all, .b).reduce(0) { $0 + $1.chance })
precondition(normalised.possession(.all, .a) == 3240 && normalised.possession(.all, .b) == 2160)

var record = LabRecord()
let bad = record.record(pilot, .a)
precondition(!bad.correct)
precondition(record.record(pilot, .b).correct)
precondition(record.first(pilot.id)?.id == bad.id && record.newMapStreak == 0)
for task in bank.dropFirst().prefix(2) { _ = record.record(task, task.answer) }
_ = record.record(pilot, .a)
precondition(record.newMapStreak == 2 && !record.earnedThree)
_ = record.record(bank[3], bank[3].answer)
precondition(record.newMapStreak == 3 && record.earnedThree)
let different = bank[4]
_ = record.record(different, LabChoice.allCases.first { $0 != different.answer }!)
precondition(record.newMapStreak == 0 && record.earnedThree)
let roundTrip = try JSONDecoder().decode(LabRecord.self, from: JSONEncoder().encode(record))
precondition(roundTrip.history(pilot.id).map(\.id) == record.history(pilot.id).map(\.id))
precondition(roundTrip.first(pilot.id)?.choice == .a && roundTrip.earnedThree)

let iso = ISO8601DateFormatter()
let sunday = iso.date(from: "2026-12-06T23:59:59Z")!
let monday = iso.date(from: "2026-12-07T00:00:00Z")!
let oldWeek = LabMatch.weekly(sunday, bank: bank)!
let newWeek = LabMatch.weekly(monday, bank: bank)!
let later = LabMatch.weekly(monday.addingTimeInterval(400_000), bank: bank)!
let encoder = JSONEncoder()
encoder.outputFormatting = .sortedKeys
precondition(oldWeek.id != newWeek.id && newWeek.id == later.id)
let firstEncoding = try encoder.encode(newWeek)
let laterEncoding = try encoder.encode(later)
precondition(firstEncoding == laterEncoding)
precondition(oldWeek.shots.map(\.x) != newWeek.shots.map(\.x))
precondition(newWeek.answer == newWeek.computedAnswer && oldWeek.answer == oldWeek.computedAnswer)
for week in 0..<156 {
    let match = LabMatch.weekly(monday.addingTimeInterval(Double(week * 604_800)), bank: bank)!
    precondition(match.answer == match.computedAnswer)
    precondition(Set(match.shots.map(\.id)).count == match.shots.count)
}

if CommandLine.arguments.count > 2 {
    let identifier = CommandLine.arguments[2]
    guard let match = bank.first(where: { $0.id == identifier }) else {
        FileHandle.standardError.write(Data("Unknown exercise: \(identifier)\n".utf8))
        exit(2)
    }
    print("\(match.id) | metric \(match.metric.rawValue) | minutes \(match.metric.window.limits)")
    for side in LabSide.allCases {
        let shots = match.visibleShots(match.metric.window, side)
        let score = match.score(side)
        print("Team \(side.rawValue.uppercased()) | \(match.possession(match.metric.window, side)) possession seconds")
        for shot in shots {
            print("  \(shot.id)  min \(shot.minute)  x \(shot.x) y \(shot.y)  xG \(String(format: "%.2f", Double(shot.chance) / 100))  \(shot.outcome.rawValue)")
        }
        print("  \(score.numerator)/\(score.denominator) = \(score.value)")
    }
    print("Computed answer: \(match.computedAnswer.rawValue); bundled answer: \(match.answer.rawValue)")
} else {
    print("PASS: 100/100 exercise answers, ten modules, distinct maps, period filters and evidence")
    print("PASS: pilot 4 shots versus 4, 0.22 versus 1.18 xG; equal-time comparison reverses possession-01")
    print("PASS: first attempt survives repeats and serialisation; streak counts only first answers; weekly rollover")
}
"""


def verify_locales():
    strings = json.loads((ROOT / "Aster/match-lab-locales.json").read_text())
    base = strings["en"]
    required = ("en-GB", "en-US", "zh-Hant", "ar-SA")

    def placeholders(template):
        return sorted(re.findall(r"%(?:\d+\$)?@", template))

    for lang in required:
        assert set(strings[lang]) == set(base), lang
        assert all(strings[lang][f"onboard{part}{stage}"] for part in ("Title", "Body") for stage in range(3)), lang
        assert all(placeholders(value) == placeholders(strings[lang][key]) for key, value in base.items()), lang
        academy = json.loads((ROOT / "Aster" / f"{lang}.lproj" / "academy.json").read_text())
        english = json.loads((ROOT / "Aster/en.lproj/academy.json").read_text())
        assert set(academy["ui"]) == set(english["ui"]), lang
        assert [len(academy[key]) for key in ("lessons", "questions", "cases", "terms")] == [6, 12, 3, 12], lang
        assert [(q["id"], q["answer"]) for q in academy["questions"]] == [
            (q["id"], q["answer"]) for q in english["questions"]
        ]
    for source in ("MatchLabViews.swift", "LabOnboarding.swift"):
        swift = (ROOT / "Aster" / source).read_text()
        assert {key for key in re.findall(r'\.lab\("([^"]+)', swift) if "\\(" not in key} <= set(base)

    print("PASS: en-GB, en-US, zh-Hant and ar-SA strings, placeholders and course answer keys")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("match", nargs="?")
    args = parser.parse_args()
    assert BANK.read_text() == serialize(create()), "The bundled fixture file differs from its source"
    verify_locales()
    with TemporaryDirectory(prefix="uni-calbet-") as directory:
        path = Path(directory)
        main = path / "main.swift"
        main.write_text(HARNESS)
        env = dict(os.environ)
        env.setdefault("DEVELOPER_DIR", "/Applications/Xcode.app/Contents/Developer")
        binary = path / "verify-match-lab"
        subprocess.run(["swiftc", "-module-cache-path", str(path / "modules"),
                        str(ROOT / "Aster/MatchLabData.swift"), str(main), "-o", str(binary)], env=env, check=True)
        subprocess.run([str(binary), str(BANK), *([args.match] if args.match else [])], check=True)


if __name__ == "__main__":
    main()
