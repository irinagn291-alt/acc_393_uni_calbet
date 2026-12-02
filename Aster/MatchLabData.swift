import Foundation

enum LabSide: String, Codable, CaseIterable {
    case a, b
}

enum LabWindow: String, Codable, CaseIterable {
    case all, opening, middle, closing

    var limits: ClosedRange<Int> {
        switch self {
        case .all: 1...90
        case .opening: 1...30
        case .middle: 31...60
        case .closing: 61...90
        }
    }

    var segments: [LabWindow] {
        self == .all ? [.opening, .middle, .closing] : [self]
    }
}

enum LabMetric: String, Codable, CaseIterable, Identifiable {
    case threat, quality, territory, opening, middle, closing, possession, accuracy, finishing, concentration
    var id: String { rawValue }

    var window: LabWindow {
        switch self {
        case .opening: .opening
        case .middle: .middle
        case .closing: .closing
        default: .all
        }
    }

    func includes(_ shot: LabShot) -> Bool {
        switch self {
        case .territory: shot.x >= 84 && (20...80).contains(shot.y)
        case .accuracy: shot.outcome != .miss
        case .finishing: shot.outcome == .goal
        default: true
        }
    }
}

enum LabOutcome: String, Codable { case miss, saved, goal }

struct LabShot: Codable, Identifiable {
    let id: String
    let side: LabSide
    let minute: Int
    let x: Int
    let y: Int
    let chance: Int
    let outcome: LabOutcome
}

enum LabChoice: String, Codable, CaseIterable, Identifiable {
    case a, b, equal
    var id: String { rawValue }
}

struct LabMatch: Codable, Identifiable {
    let id: String
    let metric: LabMetric
    let possessionA: [Int]
    let shots: [LabShot]
    let answer: LabChoice

    func visibleShots(_ window: LabWindow, _ side: LabSide) -> [LabShot] {
        shots.filter { $0.side == side && window.limits.contains($0.minute) }
            .sorted { ($0.minute, $0.id) < ($1.minute, $1.id) }
    }

    func possession(_ window: LabWindow, _ side: LabSide) -> Int {
        let home = window.segments.reduce(0) { total, segment in
            total + possessionA[(segment.limits.lowerBound - 1) / 30]
        }
        return side == .a ? home : window.segments.count * 1_800 - home
    }

    func evidence(_ side: LabSide) -> [LabShot] {
        let eligible = visibleShots(metric.window, side).filter(metric.includes)
        let ranked = eligible.sorted { (-$0.chance, $0.minute, $0.id) < (-$1.chance, $1.minute, $1.id) }
        return Array(ranked.prefix(metric == .concentration ? 1 : 2))
    }

    func score(_ side: LabSide) -> LabFraction {
        let group = visibleShots(metric.window, side)
        let weighted = group.reduce(0) { $0 + $1.chance }
        switch metric {
        case .quality: return LabFraction(weighted, max(1, group.count) * 100)
        case .territory, .finishing: return LabFraction(group.filter(metric.includes).count, 1)
        case .accuracy: return LabFraction(group.filter(metric.includes).count, max(1, group.count))
        case .concentration: return LabFraction(group.map(\.chance).max() ?? 0, max(1, weighted))
        case .possession: return LabFraction(weighted * 600, possession(metric.window, side) * 100)
        default: return LabFraction(weighted, 100)
        }
    }

    var computedAnswer: LabChoice {
        let a = score(.a)
        let b = score(.b)
        let left = a.numerator * b.denominator
        let right = b.numerator * a.denominator
        if left == right { return .equal }
        return left > right ? .a : .b
    }

    static func weekID(_ date: Date) -> String {
        var calendar = Calendar(identifier: .iso8601)
        calendar.timeZone = TimeZone(secondsFromGMT: 0)!
        return "weekly-\(calendar.component(.yearForWeekOfYear, from: date))-\(calendar.component(.weekOfYear, from: date))"
    }

    static func weekly(_ date: Date, bank: [LabMatch]) -> LabMatch? {
        let id = weekID(date)
        let seed = id.split(separator: "-").dropFirst().compactMap { Int($0) }.reduce(0) { $0 * 53 + $1 }
        guard !bank.isEmpty else { return nil }
        let base = bank[seed % bank.count]
        let flip = (seed / bank.count).isMultiple(of: 2)
        let shots = base.shots.enumerated().map { index, shot in
            let minute = (shot.minute - 1) / 30 * 30 + 1 + (shot.minute - 1 + seed + index) % 30
            let y = shot.y + (seed / 3 + index) % 9 - 4
            let x = shot.x + (seed / 11 + index * 2) % 7 - 3
            let chance = shot.chance + (seed / 7 + index * 5) % 9 - 4
            let side: LabSide = flip ? (shot.side == .a ? .b : .a) : shot.side
            let suffix = shot.id.dropFirst()
            return LabShot(id: side.rawValue.uppercased() + suffix, side: side,
                           minute: minute, x: max(1, min(99, x)), y: max(1, min(99, y)),
                           chance: max(1, chance), outcome: shot.outcome)
        }
        let possession = flip ? base.possessionA.map { 1_800 - $0 } : base.possessionA
        let task = LabMatch(id: id, metric: base.metric, possessionA: possession, shots: shots, answer: .equal)
        return LabMatch(id: id, metric: task.metric, possessionA: possession, shots: shots, answer: task.computedAnswer)
    }

    static let bank: [LabMatch] = {
        guard let url = Bundle.main.url(forResource: "match-lab", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [] }
        return (try? JSONDecoder().decode([LabMatch].self, from: data)) ?? []
    }()
}

struct LabFraction {
    let numerator: Int
    let denominator: Int
    init(_ numerator: Int, _ denominator: Int) {
        self.numerator = numerator
        self.denominator = denominator
    }
    var value: Double { Double(numerator) / Double(denominator) }
}

struct LabAttempt: Codable, Identifiable {
    var id = UUID()
    let task: String
    let date: Date
    let choice: LabChoice
    let correct: Bool
}

struct LabRecord: Codable {
    private(set) var attempts: [LabAttempt] = []
    private(set) var newMapStreak = 0
    private(set) var earnedThree = false

    func history(_ task: String) -> [LabAttempt] { attempts.filter { $0.task == task } }
    func first(_ task: String) -> LabAttempt? { attempts.first { $0.task == task } }

    mutating func record(_ task: LabMatch, _ choice: LabChoice, at date: Date = Date()) -> LabAttempt {
        let attempt = LabAttempt(task: task.id, date: date, choice: choice, correct: choice == task.computedAnswer)
        if first(task.id) == nil {
            newMapStreak = attempt.correct ? newMapStreak + 1 : 0
            earnedThree = earnedThree || newMapStreak >= 3
        }
        attempts.append(attempt)
        return attempt
    }
}
