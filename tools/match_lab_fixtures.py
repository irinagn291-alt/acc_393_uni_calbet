"""Produce the bundled offline match bank from the exercise scenarios below."""
from fractions import Fraction
from pathlib import Path
import json
import random

ROOT = Path(__file__).resolve().parents[1]
BANK = ROOT / "Aster/match-lab.json"

# Each pair gives xG hundredths for the two attacks. The timed modules put
# these shots inside the question window and add contrasting play outside it.
PATTERNS = {
    "threat": [
        ([5, 7, 6, 4], [36, 12, 49, 21]),
        ([4, 8, 41, 12], [20, 19, 13, 14]),
        ([10, 8, 25], [6, 32, 5]),
        ([31, 18, 30], [13, 20, 15]),
        ([4, 17, 47, 8, 6], [19, 15, 20, 17, 14]),
        ([20, 8, 18], [6, 4, 34]),
        ([5, 7, 14, 29], [8, 13, 20, 14]),
        ([39, 23, 8], [41, 10, 15]),
        ([18, 14, 20, 24], [5, 5, 46, 22]),
        ([17, 5, 7, 4, 8], [8, 3, 5, 24, 4]),
    ],
    "quality": [
        ([12, 8, 15, 4, 11], [17, 19]),
        ([12, 24, 21], [10, 9, 8, 12, 25]),
        ([12, 16, 11], [5, 9, 18, 20]),
        ([29, 13], [14, 12, 12, 16]),
        ([5, 4, 39], [18, 18, 15, 15, 14]),
        ([10, 17, 26, 19], [6, 30, 21]),
        ([19, 28, 17], [9, 12, 40, 10, 16, 10]),
        ([5, 6, 6, 14, 8, 15], [12, 12, 5]),
        ([11, 26, 3], [4, 10, 8, 15, 27, 16]),
        ([19, 32, 7, 16, 11], [5, 45, 6]),
    ],
    "territory": [
        ([29, 25, 10, 6], [20, 17, 16, 11, 8]),
        ([16, 23, 5], [28, 27, 44]),
        ([24, 11, 25], [27, 32, 8, 9, 7]),
        ([36, 31, 35, 18], [40, 7]),
        ([31, 13], [26, 31, 23, 10, 5]),
        ([29, 11, 33, 37, 17], [15, 18, 20, 13, 9]),
        ([28, 9, 9], [31, 8, 8]),
        ([41, 12], [25, 24, 16, 13]),
        ([20, 27, 18, 23], [32, 7, 41, 19]),
        ([38, 42, 18, 13], [29, 31, 26]),
    ],
    "opening": [
        ([15, 11], [14, 23]), ([24, 9, 13], [11, 19]), ([24], [11, 13]),
        ([17, 18], [21]), ([15, 16], [6, 10, 22]), ([5, 12], [15]),
        ([18, 8, 9], [19, 22]), ([33], [15, 6, 11]), ([4, 17, 10], [31]), ([21, 18], [13, 25]),
    ],
    "middle": [
        ([13, 10], [25]), ([10, 20, 19], [21, 10]), ([9, 11, 10], [30]),
        ([31], [18, 12]), ([15, 22], [28, 11]), ([12], [5, 6]),
        ([25, 20], [31, 16]), ([26, 9], [9, 14, 10]), ([12, 27], [20, 13, 6]), ([7, 16, 18], [28, 15]),
    ],
    "closing": [
        ([11], [12, 9]), ([6, 8, 22], [17, 18]), ([11, 17], [28]),
        ([22, 6], [27]), ([29, 15], [17, 13, 16]), ([25], [15, 9]),
        ([14, 7, 20], [26, 17]), ([14, 9, 25], [39, 8]), ([9, 12, 9], [17, 13]), ([21, 8], [15, 11, 8]),
    ],
    "possession": [
        ([20, 25, 27], [18, 12, 20]), ([10, 13, 18], [21, 20, 20]),
        ([22, 19, 13], [18, 16, 20]), ([25, 21, 23, 21], [20, 20, 20]),
        ([15, 15, 15], [10, 14, 12]), ([12, 19, 19], [26, 12, 17]),
        ([22, 10, 10], [21, 20, 13]), ([7, 23, 19], [28, 16, 13]),
        ([12, 16, 17], [30, 15]), ([22, 13], [16, 10, 15, 9]),
    ],
    "accuracy": [
        ("smssg", "mgm"), ("sms", "mmsss"), ("sgmm", "gm"), ("mms", "sm"),
        ("smsmm", "gms"), ("sgmsg", "msms"), ("gm", "ggmm"), ("mss", "sssss"),
        ("smssgm", "mms"), ("sm", "mmsgg"),
    ],
    "finishing": [
        ("mssm", "mgm"), ("gmg", "mssmg"), ("ssgsm", "msg"), ("mgmg", "ssssg"),
        ("msms", "gmm"), ("gmmsg", "msg"), ("smsg", "gmms"), ("mssg", "gsgm"),
        ("ggmms", "mms"), ("mm", "msmsg"),
    ],
    "concentration": [
        ([48, 7, 8, 9], [19, 21, 19]), ([14, 17, 20, 19], [8, 11, 40]),
        ([34, 20, 14], [18, 36, 18]), ([36, 31, 25], [24, 11, 9]),
        ([20, 22, 20, 14], [31, 10, 10, 9]), ([22, 14, 16], [25, 19, 16]),
        ([37, 13, 8], [29, 22, 11]), ([30, 7, 8], [20, 26, 10]),
        ([24, 12, 12], [12, 20, 8]), ([46, 29, 33], [35, 7, 6]),
    ],
}
POSSESSION = [(1080, 1100, 1060), (600, 700, 860), (800, 990, 910), (1000, 900, 800),
              (1100, 920, 980), (800, 880, 910), (580, 820, 780), (860, 710, 900),
              (740, 1010, 950), (920, 680, 700)]
WINDOWS = {"opening": (1, 30), "middle": (31, 60), "closing": (61, 90)}
OUTCOMES = dict(m="miss", s="saved", g="goal")


def score(match, side):
    metric = match["metric"]
    lower, upper = WINDOWS.get(metric, (1, 90))
    shots = [s for s in match["shots"] if s["side"] == side and lower <= s["minute"] <= upper]
    weight = sum(s["chance"] for s in shots)
    if metric == "quality":
        return Fraction(weight, 100 * len(shots))
    if metric == "territory":
        return sum(s["x"] >= 84 and 20 <= s["y"] <= 80 for s in shots)
    if metric == "possession":
        seconds_a = sum(match["possessionA"])
        return Fraction(6 * weight, seconds_a if side == "a" else 5400 - seconds_a)
    if metric == "accuracy":
        return Fraction(sum(s["outcome"] != "miss" for s in shots), len(shots))
    if metric == "finishing":
        return sum(s["outcome"] == "goal" for s in shots)
    if metric == "concentration":
        return Fraction(max(s["chance"] for s in shots), weight)
    return Fraction(weight, 100)


def create():
    matches = []
    for module, (metric, patterns) in enumerate(PATTERNS.items()):
        for index, pattern in enumerate(patterns, 1):
            rng = random.Random(1604 + 97 * module + index)
            possession = POSSESSION[index - 1] if metric == "possession" else [rng.randrange(680, 1141, 20) for _ in range(3)]
            shots = []
            for side, values in zip("ab", pattern):
                if isinstance(values, str):
                    events = [(rng.randint(6, 38), OUTCOMES[result]) for result in values]
                else:
                    events = [(chance, rng.choices(["miss", "saved", "goal"], [100 - chance, 28, chance / 2])[0])
                              for chance in values]
                if metric in WINDOWS:
                    first, last = WINDOWS[metric]
                    times = rng.sample(range(first, last + 1), len(events))
                    outside = rng.sample([minute for minute in range(1, 91) if not first <= minute <= last], 2)
                    times += outside
                    events += [(rng.randint(7, 44), rng.choice(["miss", "saved", "goal"])) for _ in outside]
                else:
                    times = sorted(rng.sample(range(3, 90), len(events)))
                # Space the markers around the goalmouth while keeping the
                # highest-rated chances relatively central and close.
                lanes = rng.sample([15, 27, 39, 51, 63, 75, 87], len(events))
                for n, (minute, (chance, outcome), lane) in enumerate(zip(times, events, lanes), 1):
                    inside = chance >= 24
                    if inside:
                        x, y = rng.randint(85, 97), max(24, min(76, lane))
                    else:
                        x, y = rng.randint(57, 82), lane
                    shots.append(dict(id=f"{side.upper()}{n}", side=side, minute=minute, x=x, y=y,
                                      chance=chance, outcome=outcome))
            if (metric, index) == ("threat", 1):
                shots = [
                    dict(id=f"{side.upper()}{i}", side=side, minute=minute, x=x, y=y, chance=chance, outcome=OUTCOMES[result])
                    for side, rows in zip("ab", [
                        [(9, 64, 26, 5, "m"), (21, 70, 66, 7, "s"), (41, 77, 15, 6, "m"), (73, 65, 78, 4, "m")],
                        [(14, 90, 46, 36, "s"), (28, 81, 70, 12, "m"), (52, 94, 58, 49, "g"), (82, 87, 29, 21, "s")],
                    ])
                    for i, (minute, x, y, chance, result) in enumerate(rows, 1)
                ]
                possession = [1040, 900, 1020]
            match = dict(id=f"{metric}-{index:02}", metric=metric, possessionA=possession, shots=shots)
            a, b = score(match, "a"), score(match, "b")
            match["answer"] = "a" if a > b else "b" if b > a else "equal"
            matches.append(match)
    return matches


def serialize(matches):
    rows = []
    for match in matches:
        header = {key: value for key, value in match.items() if key != "shots"}
        properties = json.dumps(header, ensure_ascii=False)[1:-1]
        shots = ",\n".join("      " + json.dumps(shot, ensure_ascii=False) for shot in match["shots"])
        rows.append(f'  {{\n    {properties},\n    "shots": [\n{shots}\n    ]\n  }}')
    return "[\n" + ",\n".join(rows) + "\n]\n"


if __name__ == "__main__":
    BANK.write_text(serialize(create()))
