import SwiftUI

@MainActor final class LabProgress: ObservableObject {
    @Published private(set) var record: LabRecord
    @Published private var notes: [String: String]
    private let defaults: UserDefaults
    private static let key = "uniCalbet.matchLab.attempts.v1"
    private static let notesKey = "uniCalbet.matchLab.notes.v1"

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        notes = defaults.dictionary(forKey: Self.notesKey) as? [String: String] ?? [:]
        record = defaults.data(forKey: Self.key).flatMap {
            try? JSONDecoder().decode(LabRecord.self, from: $0)
        } ?? LabRecord()
    }

    func submit(_ match: LabMatch, _ choice: LabChoice, weekly: Bool) -> LabAttempt {
        if weekly, let existing = record.first(match.id) { return existing }
        let attempt = record.record(match, choice)
        if let data = try? JSONEncoder().encode(record) { defaults.set(data, forKey: Self.key) }
        return attempt
    }
    func note(for match: LabMatch, shot: LabShot) -> String {
        notes[match.id + "/" + shot.id] ?? ""
    }

    func setNote(_ note: String, for match: LabMatch, shot: LabShot) {
        notes[match.id + "/" + shot.id] = note.isEmpty ? nil : note
        defaults.set(notes, forKey: Self.notesKey)
    }

}

struct MatchLabHome: View {
    @EnvironmentObject private var academy: qH8z1_27
    @EnvironmentObject private var progress: LabProgress
    @Environment(\.horizontalSizeClass) private var size
    @Environment(\.dynamicTypeSize) private var typeSize

    private let bank = LabMatch.bank

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 30) {
                if let first = bank.first {
                    if size == .regular && !typeSize.isAccessibilitySize {
                        HStack(alignment: .center, spacing: 44) {
                            introduction(first).frame(maxWidth: 450, alignment: .leading)
                            illustration(first).frame(maxWidth: .infinity)
                        }
                    } else {
                        introduction(first)
                        illustration(first)
                    }
                }
                shortcuts
                Text(academy.lab("labModules")).font(.system(.title, design: .serif).bold())
                LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 40, alignment: .top), count:
                                                size == .regular && !typeSize.isAccessibilitySize ? 2 : 1),
                          alignment: .leading, spacing: 0) {
                    ForEach(LabMetric.allCases) { metric in
                        NavigationLink { module(metric) } label: {
                            LabIndexLine(title: academy.lab(metric.rawValue + "Title"), symbol: "arrow.up.forward")
                        }.buttonStyle(.plain)
                    }
                }
            }.labMargins()
        }.labPaperPage().navigationTitle(academy.lab("labTitle")).navigationBarTitleDisplayMode(.inline)
    }

    private func introduction(_ match: LabMatch) -> some View {
        VStack(alignment: .leading, spacing: 13) {
            Text(verbatim: uniCalbetDisplayName).font(.caption.monospaced().weight(.heavy)).tracking(3).foregroundStyle(labRed)
            Rectangle().fill(labInk).frame(height: 3)
            Text(academy.lab("labWelcome")).font(.system(.largeTitle, design: .serif).weight(.black))
                .accessibilityAddTraits(.isHeader)
            Text(academy.lab("labIntroNew")).foregroundStyle(labMuted)
            NavigationLink { MatchLabExercise(match: match) } label: {
                Label(academy.lab("labStart"), systemImage: "arrow.up.forward").labAction()
            }.buttonStyle(.plain).accessibilityIdentifier("lab-start")
        }
    }

    private func illustration(_ match: LabMatch) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            LabPitch(shots: match.shots, selected: .constant("B3"), isPreview: true)
            Text(academy.lab("labMapEnds")).font(.caption).foregroundStyle(labMuted)
        }
    }

    private var shortcuts: some View {
        VStack(alignment: .leading, spacing: 0) {
            TimelineView(.periodic(from: .now, by: 60)) { context in
                if let weekly = LabMatch.weekly(context.date, bank: bank) {
                    NavigationLink { MatchLabExercise(match: weekly, weekly: true) } label: {
                        LabIndexLine(title: academy.lab("labWeekly"),
                                     subtitle: academy.lab(progress.record.first(weekly.id) == nil ? "labWeeklyIntro" : "labWeeklyDone"),
                                     symbol: "calendar")
                    }.buttonStyle(.plain).accessibilityIdentifier("lab-weekly")
                }
            }
            NavigationLink { LabMasteryView() } label: {
                LabIndexLine(title: academy.lab("labMastery"), symbol: "chart.bar.xaxis")
            }.buttonStyle(.plain).accessibilityIdentifier("lab-mastery")
        }.overlay(alignment: .bottom) { LabRule() }
    }

    private func module(_ metric: LabMetric) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 0) {
                Text(academy.lab(metric.rawValue + "Rule")).foregroundStyle(labMuted).padding(.bottom, 24)
                ForEach(bank.filter { $0.metric == metric }) { match in
                    NavigationLink { MatchLabExercise(match: match) } label: {
                        LabIndexLine(title: academy.lab("labMatch") + " " + match.id.suffix(2),
                                     subtitle: match.id,
                                     symbol: progress.record.first(match.id) == nil ? "arrow.up.forward" : "checkmark")
                    }.buttonStyle(.plain).accessibilityIdentifier("lab-task-\(match.id)")
                }
                LabRule()
            }.labMargins()
        }.labPaperPage().navigationTitle(academy.lab(metric.rawValue + "Title"))
    }
}

struct LabMasteryView: View {
    @EnvironmentObject private var academy: qH8z1_27
    @EnvironmentObject private var progress: LabProgress

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 22) {
                VStack(alignment: .leading, spacing: 10) {
                    LabRule()
                    Text(academy.lab("labAchievement")).font(.system(.title, design: .serif).bold())
                    Label(academy.lab(progress.record.earnedThree ? "labEarned" : "labLocked"),
                          systemImage: progress.record.earnedThree ? "medal.fill" : "medal")
                        .foregroundStyle(labRed)
                    Text(academy.lab("labStreak", number(progress.record.newMapStreak))).foregroundStyle(labMuted)
                }
                Text(academy.lab("labFirstOnly")).font(.system(.title2, design: .serif).bold())
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(LabMetric.allCases) { metric in
                        let tasks = LabMatch.bank.filter { $0.metric == metric }
                        let first = tasks.compactMap { progress.record.first($0.id) }
                        let correct = first.filter(\.correct).count
                        VStack(alignment: .leading, spacing: 8) {
                            LabRule()
                            Text(academy.lab(metric.rawValue + "Title")).font(.headline)
                            Text(academy.lab("labMasteryRow", number(correct), number(first.count), number(tasks.count)))
                                .foregroundStyle(labMuted)
                            ProgressView(value: Double(correct), total: Double(max(1, tasks.count)))
                                .tint(labRed).accessibilityHidden(true)
                        }.padding(.bottom, 15)
                    }
                }
                Text(academy.lab("labPrivacy")).font(.footnote).foregroundStyle(labMuted)
            }.labMargins()
        }.labPaperPage().navigationTitle(academy.lab("labMastery"))
    }

    private func number(_ number: Int) -> String { number.formatted(.number.locale(academy.labLocale)) }
}

struct MatchLabExercise: View {
    let match: LabMatch
    var weekly = false
    var openingShot: String?

    @EnvironmentObject private var academy: qH8z1_27
    @EnvironmentObject private var progress: LabProgress
    @Environment(\.horizontalSizeClass) private var size
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var window: LabWindow = .all
    @State private var table = false
    @State private var normalised = false
    @State private var selectedShot: String?
    @State private var personalNoteExpanded = false
    @State private var choice: LabChoice?
    @State private var revealed: LabAttempt?

    #if DEBUG && targetEnvironment(simulator)
    @State private var focusScreenshotWorksheet = false

    static func screenshotWorksheet(match: LabMatch, shot: String) -> Self {
        var exercise = Self(match: match, openingShot: shot)
        exercise._selectedShot = State(initialValue: shot)
        exercise._personalNoteExpanded = State(initialValue: true)
        exercise._focusScreenshotWorksheet = State(initialValue: true)
        return exercise
    }
    #endif

    private var allShots: [LabShot] {
        LabSide.allCases.flatMap { match.visibleShots(window, $0) }
    }

    var body: some View {
        ScrollViewReader { reader in
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    header
                    ledger
                    controls
                    worksheet.id("worksheet")
                    if let revealed {
                        feedback(revealed) { shot in
                            window = match.metric.window
                            selectedShot = shot.id
                            table = false
                            reader.scrollTo("worksheet", anchor: .top)
                        }.id("feedback")
                    } else {
                        response.id("response")
                    }
                    history
                }.labMargins()
            }
            #if DEBUG && targetEnvironment(simulator)
            .onAppear {
                if ScreenshotLaunch.screen == .shotMap && focusScreenshotWorksheet {
                    reader.scrollTo("worksheet", anchor: .top)
                    focusScreenshotWorksheet = false
                }
            }
            #endif
            .onChange(of: revealed?.id) { previous, current in
                if current != nil && previous == nil && choice != nil {
                    reader.scrollTo("feedback", anchor: .top)
                } else if current == nil {
                    reader.scrollTo("response", anchor: .top)
                }
            }
        }.labPaperPage()
            .navigationTitle(weekly ? academy.lab("labWeekly") : academy.lab(match.metric.rawValue + "Title"))
            .navigationBarTitleDisplayMode(.inline)
            .onAppear {
                window = match.metric.window
                normalised = match.metric == .possession && !weekly
                if selectedShot == nil { selectedShot = openingShot }
                if weekly, let previous = progress.record.first(match.id) {
                    revealed = previous
                    choice = previous.choice
                }
            }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 9) {
            Text(weekly ? academy.lab("labFiction") : academy.lab("labFiction") + " · " + match.id)
                .font(.caption.monospaced().weight(.bold)).foregroundStyle(labRed)
                .accessibilityIdentifier("lab-fixture-id")
            Rectangle().fill(labInk).frame(height: 3)
            Text(academy.lab(match.metric.rawValue + "Prompt"))
                .font(.system(.largeTitle, design: .serif).weight(.black)).accessibilityAddTraits(.isHeader)
            Text(academy.lab(weekly ? "labWeeklyRule" : match.metric.rawValue + "Rule"))
                .font(.subheadline).foregroundStyle(labMuted)
        }
    }

    private var ledger: some View {
        VStack(spacing: 0) {
            let comparison = typeSize.isAccessibilitySize
                ? AnyLayout(VStackLayout(alignment: .leading, spacing: 14))
                : AnyLayout(HStackLayout(alignment: .top, spacing: 20))
            comparison {
                teamLine(.a)
                teamLine(.b)
            }.padding(.vertical, 11)
            LabRule()
        }.overlay(alignment: .top) { LabRule() }
    }

    private func teamLine(_ side: LabSide) -> some View {
        let shots = match.visibleShots(window, side)
        let total = shots.reduce(0) { $0 + $1.chance }
        let seconds = match.possession(window, side)
        return VStack(alignment: .leading, spacing: 5) {
            Label(team(side), systemImage: side == .a ? "circle.fill" : "diamond.fill")
                .font(.system(.headline, design: .serif).bold())
                .foregroundStyle(labSideInk(side))
            Text(academy.lab("labSideSummary", number(shots.count), decimal(Double(seconds) / 60), number(seconds)))
                .font(.footnote).foregroundStyle(labMuted)
            if normalised {
                Text(academy.lab("labEqualTimeValue", decimal(Double(total * 6) / Double(seconds), digits: 2...5)))
                    .font(.caption.monospaced()).foregroundStyle(labRed)
                    .accessibilityIdentifier("lab-normalised-\(side.rawValue)")
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private var controls: some View {
        let layout = size == .regular && !typeSize.isAccessibilitySize
            ? AnyLayout(HStackLayout(alignment: .center, spacing: 28))
            : AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
        return VStack(alignment: .leading, spacing: 8) {
            layout {
                Picker(academy.lab("labPeriod"), selection: $window) {
                    ForEach(LabWindow.allCases, id: \.self) { value in
                        Text(academy.lab(value.rawValue + "Window")).tag(value)
                    }
                }.pickerStyle(.menu).accessibilityIdentifier("lab-window")
                Toggle(academy.lab("labTable"), isOn: $table).accessibilityIdentifier("lab-table")
                if !weekly || revealed != nil {
                    Toggle(academy.lab("labNormalise"), isOn: $normalised).accessibilityIdentifier("lab-normalise")
                }
            }.font(.subheadline)
            if window != match.metric.window {
                Text(academy.lab("labTarget", academy.lab(match.metric.window.rawValue + "Window")))
                    .font(.footnote).foregroundStyle(labMuted)
            }
        }.onChange(of: window) { _, _ in
            if !allShots.contains(where: { $0.id == selectedShot }) { selectedShot = nil }
        }
    }

    private var worksheet: some View {
        VStack(alignment: .leading, spacing: 14) {
            let layout = size == .regular && !typeSize.isAccessibilitySize && !table
                ? AnyLayout(HStackLayout(alignment: .top, spacing: 24))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: 14))
            layout {
                if table {
                    shotTable(allShots)
                } else {
                    VStack(alignment: .leading, spacing: 10) {
                        LabPitch(shots: allShots, selected: $selectedShot)
                        Text(academy.lab("labMapEnds")).font(.caption).foregroundStyle(labMuted)
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }
                marginNotes.frame(maxWidth: size == .regular && !typeSize.isAccessibilitySize && !table ? 250 : .infinity,
                                  alignment: .leading)
            }
        }.padding(.bottom, 14).overlay(alignment: .bottom) { LabRule() }
    }

    private var marginNotes: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(academy.lab("labNotes")).font(.system(.title3, design: .serif).bold())
                .accessibilityAddTraits(.isHeader)
            if let shot = allShots.first(where: { $0.id == selectedShot }) {
                Text(shotSummary(shot)).font(.footnote.monospaced()).foregroundStyle(labInk)
                    .padding(9).frame(maxWidth: .infinity, alignment: .leading)
                    .background(labRed.opacity(0.09))
                    .accessibilityIdentifier("lab-selected-shot")
                if !weekly || revealed != nil {
                    Text(academy.lab(LabMetric.territory.includes(shot) ? "labInsideNote" : "labOutsideNote",
                                     decimal(Double(shot.chance) / 100)))
                        .font(.system(.body, design: .serif).italic()).foregroundStyle(labRed)
                        .accessibilityIdentifier("lab-shot-note")
                }
                DisclosureGroup(academy.lab("labPersonalNote"), isExpanded: $personalNoteExpanded) {
                    TextField(academy.lab("labPersonalNotePrompt"), text: Binding(
                        get: { progress.note(for: match, shot: shot) },
                        set: { progress.setNote($0, for: match, shot: shot) }
                    ), axis: .vertical)
                        .lineLimit(2...4).padding(8)
                        .background(.white).overlay { Rectangle().strokeBorder(labLine) }
                        .accessibilityIdentifier("lab-personal-note-field")
                }.font(.footnote.weight(.semibold))
                  .accessibilityIdentifier("lab-personal-note")
            } else {
                Text(academy.lab(allShots.isEmpty ? "labNoShots" : "labTapShot"))
                    .font(.footnote).foregroundStyle(labMuted)
            }
            if !allShots.isEmpty && !table {
                Picker(academy.lab("labSelectShot"), selection: $selectedShot) {
                    Text(academy.lab("labNone")).tag(Optional<String>.none)
                    ForEach(allShots) { shot in
                        Text(academy.lab("labShotMarker", shot.id, number(shot.minute))).tag(Optional(shot.id))
                    }
                }.pickerStyle(.menu).font(.footnote)
            }
        }.padding(.leading, 14).overlay(alignment: .leading) {
            Rectangle().fill(labRed).frame(width: 2)
        }
    }

    private func shotTable(_ shots: [LabShot]) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(academy.lab("labCoordinates")).font(.footnote).foregroundStyle(labMuted).padding(.bottom, 12)
            ForEach(LabSide.allCases, id: \.self) { side in
                Text(team(side)).font(.system(.headline, design: .serif).bold())
                    .foregroundStyle(labSideInk(side)).padding(.top, 8).padding(.bottom, 5)
                let rows = shots.filter { $0.side == side }
                if rows.isEmpty {
                    Text(academy.lab("labNoShots")).font(.footnote).foregroundStyle(labMuted)
                }
                ForEach(rows) { shot in
                    LabRule()
                    Button { selectedShot = shot.id } label: {
                        Text(shotSummary(shot)).font(.footnote.monospaced()).foregroundStyle(labInk)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .padding(.horizontal, 8).background(selectedShot == shot.id ? labRed.opacity(0.09) : .clear)
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain)
                        .accessibilityAddTraits(selectedShot == shot.id ? .isSelected : [])
                        .accessibilityIdentifier("lab-row-\(shot.id)")
                }
            }
        }.frame(maxWidth: .infinity, alignment: .leading)
    }

    private var response: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(academy.lab("labAnswer")).font(.system(.title2, design: .serif).bold())
            let layout = size == .regular && !typeSize.isAccessibilitySize
                ? AnyLayout(HStackLayout(alignment: .top, spacing: 15))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: 6))
            layout {
                ForEach(LabChoice.allCases) { answer in
                    Button { choice = answer } label: {
                        Label(choiceName(answer), systemImage: choice == answer ? "largecircle.fill.circle" : "circle")
                            .foregroundStyle(choice == answer ? labRed : labInk)
                            .frame(maxWidth: .infinity, minHeight: 44, alignment: .leading)
                            .padding(.horizontal, 10)
                            .overlay { Rectangle().stroke(choice == answer ? labRed : labLine) }
                            .contentShape(Rectangle())
                    }.buttonStyle(.plain)
                        .accessibilityAddTraits(choice == answer ? .isSelected : [])
                        .accessibilityIdentifier("lab-choice-\(answer.rawValue)")
                }
            }
            Button {
                if let choice { revealed = progress.submit(match, choice, weekly: weekly) }
            } label: {
                Text(academy.lab("labSubmit")).labAction().opacity(choice == nil ? 0.55 : 1)
            }.buttonStyle(.plain).disabled(choice == nil).accessibilityIdentifier("lab-submit")
        }
    }

    private func feedback(_ attempt: LabAttempt, inspect: @escaping (LabShot) -> Void) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Rectangle().fill(labRed).frame(height: 3)
            Label(academy.lab(attempt.correct ? "labCorrect" : "labIncorrect"),
                  systemImage: attempt.correct ? "checkmark" : "arrow.uturn.left")
                .font(.system(.title2, design: .serif).bold()).foregroundStyle(labRed)
                .accessibilityIdentifier("lab-feedback")
            if !attempt.correct {
                let reason = match.computedAnswer == .equal ? "labErrorTie" : "labErrorTeam"
                Text(attempt.choice == .equal ? academy.lab("labErrorEqual") : academy.lab(reason, choiceName(attempt.choice)))
            }
            Text(academy.lab("labResult", choiceName(match.computedAnswer),
                             format(match.score(.a)), format(match.score(.b))))
                .font(.system(.title3, design: .serif).bold())
            Text(academy.lab(match.metric.rawValue + "Rule")).font(.subheadline).foregroundStyle(labMuted)
            let layout = size == .regular && !typeSize.isAccessibilitySize
                ? AnyLayout(HStackLayout(alignment: .top, spacing: 24))
                : AnyLayout(VStackLayout(alignment: .leading, spacing: 14))
            layout {
                ForEach(LabSide.allCases, id: \.self) { side in
                    VStack(alignment: .leading, spacing: 6) {
                        LabRule()
                        Text(team(side)).font(.system(.headline, design: .serif).bold()).foregroundStyle(labSideInk(side))
                        Text(calculationInputs(side)).font(.footnote).foregroundStyle(labMuted)
                        let evidence = match.evidence(side)
                        if evidence.isEmpty { Text(academy.lab("labNoEvidence")).foregroundStyle(labMuted) }
                        ForEach(evidence) { shot in
                            Button { inspect(shot) } label: {
                                Label(shotSummary(shot), systemImage: "location.viewfinder")
                                    .font(.caption.monospaced()).foregroundStyle(labSideInk(side))
                                    .frame(maxWidth: .infinity, minHeight: 38, alignment: .leading)
                            }.buttonStyle(.plain)
                                .accessibilityIdentifier("lab-evidence-\(shot.id)")
                        }
                    }.frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            if !weekly {
                Button(academy.lab("labRetry")) {
                    choice = nil
                    revealed = nil
                    window = match.metric.window
                    selectedShot = nil
                }.buttonStyle(.bordered).accessibilityIdentifier("lab-retry")
            }
        }
    }

    @ViewBuilder private var history: some View {
        let attempts = progress.record.history(match.id)
        if !attempts.isEmpty {
            DisclosureGroup(academy.lab("labHistory")) {
                ForEach(Array(attempts.enumerated()), id: \.element.id) { index, attempt in
                    let ordinal = index == 0 ? academy.lab("labFirst") : academy.lab("labReplay")
                    Text(academy.lab("labAttempt", ordinal, choiceName(attempt.choice),
                                     academy.lab(attempt.correct ? "labCorrect" : "labIncorrect")))
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(.vertical, 6)
                        .accessibilityIdentifier("lab-history-\(index)")
                }
            }.padding(.vertical, 12).overlay(alignment: .top) { LabRule() }.accessibilityIdentifier("lab-history")
        }
    }

    private func team(_ side: LabSide) -> String { academy.lab(side == .a ? "labTeamA" : "labTeamB") }
    private func choiceName(_ choice: LabChoice) -> String {
        if choice == .equal { return academy.lab("labEqual") }
        return team(choice == .a ? .a : .b)
    }

    private func number(_ value: Int) -> String { value.formatted(.number.locale(academy.labLocale)) }
    private func decimal(_ value: Double, digits: ClosedRange<Int> = 2...2) -> String {
        value.formatted(.number.precision(.fractionLength(digits)).locale(academy.labLocale))
    }

    private func calculationInputs(_ side: LabSide) -> String {
        let shots = match.visibleShots(match.metric.window, side)
        let total = decimal(Double(shots.reduce(0) { $0 + $1.chance }) / 100)
        switch match.metric {
        case .territory, .accuracy, .finishing:
            return academy.lab("labInputsCount", number(shots.filter(match.metric.includes).count), number(shots.count))
        case .possession:
            return academy.lab("labInputsRate", total, number(match.possession(match.metric.window, side)))
        case .concentration:
            return academy.lab("labInputsShare", decimal(Double(shots.map(\.chance).max() ?? 0) / 100), total)
        default:
            return academy.lab("labInputsTotal", total, number(shots.count))
        }
    }
    private func format(_ score: LabFraction) -> String {
        switch match.metric {
        case .territory, .finishing: return number(score.numerator)
        case .accuracy, .concentration:
            return score.value.formatted(.percent.precision(.fractionLength(1...2)).locale(academy.labLocale))
        case .quality, .possession:
            return score.value.formatted(.number.precision(.fractionLength(2...5)).locale(academy.labLocale)) + " xG"
        default: return decimal(score.value) + " xG"
        }
    }
    private func shotSummary(_ shot: LabShot) -> String {
        academy.lab("labShot", shot.id, number(shot.minute), number(shot.x), number(shot.y),
                    decimal(Double(shot.chance) / 100), academy.lab(shot.outcome.rawValue + "Outcome"))
    }
}

let labPaper = Color(red: 0.99, green: 0.98, blue: 0.96)
let labInk = Color(red: 0.12, green: 0.13, blue: 0.12)
let labRed = Color(red: 0.73, green: 0.17, blue: 0.11)
let labMuted = Color(red: 0.35, green: 0.34, blue: 0.30)
let labLine = Color(red: 0.78, green: 0.75, blue: 0.69)

func labSideInk(_ side: LabSide) -> Color { side == .a ? labInk : labRed }

struct LabRule: View {
    var body: some View { Rectangle().fill(labLine).frame(height: 1).accessibilityHidden(true) }
}

struct LabIndexLine: View {
    let title: String
    var subtitle: String?
    let symbol: String

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            LabRule()
            HStack(alignment: .firstTextBaseline, spacing: 15) {
                VStack(alignment: .leading, spacing: 6) {
                    Text(title).font(.system(.headline, design: .serif).bold())
                    if let subtitle { Text(subtitle).font(.footnote).foregroundStyle(labMuted) }
                }.frame(maxWidth: .infinity, alignment: .leading)
                Image(systemName: symbol).font(.subheadline.weight(.semibold))
                    .foregroundStyle(labRed).accessibilityHidden(true)
            }.padding(.vertical, 12).frame(minHeight: 44).contentShape(Rectangle())
        }
    }
}

extension View {
    func labMargins() -> some View {
        padding(.horizontal, 22).padding(.top, 16).padding(.bottom, 32)
            .frame(maxWidth: 1130, alignment: .leading).frame(maxWidth: .infinity)
    }

    func labPaperPage() -> some View {
        foregroundStyle(labInk).background(labPaper.ignoresSafeArea()).tint(labRed)
            .environment(\.colorScheme, .light)
            .toolbarColorScheme(.light, for: .navigationBar, .tabBar)
            .toolbarBackground(labPaper, for: .navigationBar, .tabBar)
            .toolbarBackground(.visible, for: .navigationBar, .tabBar)
    }

    func labAction() -> some View {
        font(.subheadline.weight(.bold)).padding(.horizontal, 15).padding(.vertical, 12)
            .frame(minHeight: 44).foregroundStyle(.white).background(labRed)
    }
}

struct LabPitch: View {
    let shots: [LabShot]
    @Binding var selected: String?
    var isPreview = false
    @EnvironmentObject private var academy: qH8z1_27

    private var selectionBehindMarkers: Bool {
        #if DEBUG && targetEnvironment(simulator)
        return ScreenshotLaunch.screen == .courseHome || ScreenshotLaunch.screen == .shotMap
        #else
        return false
        #endif
    }

    var body: some View {
        GeometryReader { geometry in
            let field = CGRect(x: 22, y: 22, width: max(1, geometry.size.width - 44),
                               height: max(1, geometry.size.height - 44))
            ZStack(alignment: .topLeading) {
                Rectangle().fill(Color(red: 0.92, green: 0.93, blue: 0.87))
                Canvas { context, _ in
                    var grass = Path()
                    for band in [0, 2, 4, 6, 8] {
                        grass.addRect(CGRect(x: field.minX + field.width * Double(band) / 10, y: field.minY,
                                             width: field.width / 10, height: field.height))
                    }
                    context.fill(grass, with: .color(Color(red: 0.84, green: 0.87, blue: 0.78).opacity(0.55)))
                    context.stroke(Self.lines(in: field), with: .color(labInk.opacity(0.48)), lineWidth: 1)
                    let direction = Path { arrow in
                        let end = CGPoint(x: field.maxX, y: field.maxY + 10)
                        arrow.move(to: CGPoint(x: end.x - 26, y: end.y))
                        arrow.addLine(to: end)
                        arrow.move(to: CGPoint(x: end.x - 4, y: end.y - 3))
                        arrow.addLine(to: end)
                        arrow.addLine(to: CGPoint(x: end.x - 4, y: end.y + 3))
                    }
                    context.stroke(direction, with: .color(labRed.opacity(0.85)),
                                   style: StrokeStyle(lineWidth: 1.25, lineCap: .round, lineJoin: .round))
                    if let active = shots.first(where: { $0.id == selected }) {
                        let spot = position(active, in: field)
                        var guide = Path()
                        guide.move(to: CGPoint(x: spot.x, y: field.minY - 5))
                        guide.addLine(to: spot)
                        guide.addLine(to: CGPoint(x: field.maxX + 8, y: spot.y))
                        context.stroke(guide, with: .color(labSideInk(active.side).opacity(0.53)),
                                       style: StrokeStyle(lineWidth: 1, dash: [3, 4]))
                    }
                }.accessibilityHidden(true)
                if selectionBehindMarkers, let active = shots.first(where: { $0.id == selected }) {
                    selectionHalo(diameter: markerDiameter(active), color: labSideInk(active.side))
                        .position(position(active, in: field))
                        .allowsHitTesting(false)
                        .accessibilityHidden(true)
                }
                ForEach(shots) { shot in
                    Group {
                        if isPreview { marker(shot) }
                        else {
                            Button { selected = shot.id } label: { marker(shot) }
                                .buttonStyle(.plain)
                                .accessibilityLabel(academy.lab("labShotMarker", shot.id,
                                                                shot.minute.formatted(.number.locale(academy.labLocale))))
                                .accessibilityAddTraits(selected == shot.id ? .isSelected : [])
                                .accessibilityIdentifier("lab-shot-\(shot.id)")
                        }
                    }.zIndex(selected == shot.id ? 2 : 1)
                        .position(position(shot, in: field))
                }
            }.overlay { Rectangle().strokeBorder(labLine).allowsHitTesting(false) }
        }.aspectRatio(isPreview ? 1.72 : 1.55, contentMode: .fit)
            .environment(\.layoutDirection, .leftToRight).accessibilityHidden(isPreview)
    }

    private func marker(_ shot: LabShot) -> some View {
        let diameter = markerDiameter(shot)
        let color = labSideInk(shot.side)
        return ZStack {
            if selected == shot.id && !selectionBehindMarkers {
                selectionHalo(diameter: diameter, color: color)
            }
            if shot.side == .a {
                Circle().fill(color).frame(width: diameter, height: diameter)
            } else {
                RoundedRectangle(cornerRadius: 3).fill(color)
                    .frame(width: diameter * 0.82, height: diameter * 0.82).rotationEffect(.degrees(45))
            }
            Text(shot.id).font(.system(size: 9, weight: .heavy, design: .monospaced)).foregroundStyle(.white)
        }.frame(width: 44, height: 44).contentShape(Rectangle())
    }

    private func markerDiameter(_ shot: LabShot) -> Double {
        max(17, min(34, 15 + Double(shot.chance) * 0.40))
    }

    private func selectionHalo(diameter: Double, color: Color) -> some View {
        ZStack {
            Circle().strokeBorder(color, lineWidth: 1.5).frame(width: diameter + 12, height: diameter + 12)
            Circle().fill(labPaper).frame(width: diameter + 3, height: diameter + 3)
        }
    }

    private func position(_ shot: LabShot, in field: CGRect) -> CGPoint {
        CGPoint(x: field.minX + field.width * Double(shot.x) / 100,
                y: field.minY + field.height * Double(shot.y) / 100)
    }

    static func lines(in field: CGRect) -> Path {
        Path { path in
            path.addRect(field)
            path.move(to: CGPoint(x: field.midX, y: field.minY))
            path.addLine(to: CGPoint(x: field.midX, y: field.maxY))
            let radius = field.height * 0.12
            path.addEllipse(in: CGRect(x: field.midX - radius, y: field.midY - radius,
                                       width: radius * 2, height: radius * 2))
            path.addEllipse(in: CGRect(x: field.midX - 1.5, y: field.midY - 1.5, width: 3, height: 3))
            for x in [field.minX, field.minX + field.width * 0.84] {
                path.addRect(CGRect(x: x, y: field.minY + field.height * 0.2,
                                    width: field.width * 0.16, height: field.height * 0.6))
            }
            for x in [field.minX, field.minX + field.width * 0.942] {
                path.addRect(CGRect(x: x, y: field.minY + field.height * 0.36,
                                    width: field.width * 0.058, height: field.height * 0.28))
            }
            for x in [field.minX - 7, field.maxX] {
                path.addRect(CGRect(x: x, y: field.midY - field.height * 0.065,
                                    width: 7, height: field.height * 0.13))
            }
        }
    }
}

extension qH8z1_27 {
    var labLocale: Locale { Locale(identifier: zM6p_1(lang)) }
    func lab(_ key: String, _ arguments: String...) -> String {
        let template = localText(key, zM6p_1(lang))
        return arguments.isEmpty ? template : String(format: template, locale: labLocale, arguments: arguments)
    }
}

private let labStrings: [String: [String: String]] = {
        guard let url = Bundle.main.url(forResource: "match-lab-locales", withExtension: "json"),
              let data = try? Data(contentsOf: url) else { return [:] }
        return (try? JSONDecoder().decode([String: [String: String]].self, from: data)) ?? [:]
    }()

func localText(_ key: String, _ language: String) -> String {
    labStrings[language]?[key] ?? labStrings["en-US"]?[key] ?? key
}
