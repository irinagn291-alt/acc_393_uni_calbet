import SwiftUI
import UserNotifications
#if DEBUG && targetEnvironment(simulator)
import UIKit
#endif

@main struct qH8z1_19: App {
 @StateObject private var m: qH8z1_27
 @StateObject private var labProgress: LabProgress
 @AppStorage("uniCalbet.onboardingComplete") private var onboardingComplete = false
 @State private var openOpeningShot = false
 #if DEBUG
 @State private var replayOnboarding = ProcessInfo.processInfo.arguments.contains("-replayOnboardingQA")
 #else
 @State private var replayOnboarding = false
 #endif
 private let note=qH8z1_28()

 init() {
  #if DEBUG && targetEnvironment(simulator)
  if let screen = ScreenshotLaunch.screen {
   UIView.setAnimationsEnabled(false)
   _m = StateObject(wrappedValue: screen.makeAcademy())
   _labProgress = StateObject(wrappedValue: screen.makeLabProgress())
   return
  }
  #endif
  _m = StateObject(wrappedValue: qH8z1_27())
  _labProgress = StateObject(wrappedValue: LabProgress())
  UNUserNotificationCenter.current().delegate=note
 }
 var body: some Scene {
  WindowGroup {
      WebLaunchView { _ in
          Group {
    #if DEBUG && targetEnvironment(simulator)
    if ScreenshotLaunch.screen != nil {
     qH8z1_14().preferredColorScheme(.dark)
      .defaultAppStorage(ScreenshotLaunch.store)
      .transaction { $0.disablesAnimations = true; $0.animation = nil }
    } else {
     normalLaunch
    }
    #else
    normalLaunch
    #endif
   }.environmentObject(m).environmentObject(labProgress).tint(vL)
    .environment(\.locale,m.labLocale)
    .environment(\.layoutDirection,zM6p_1(m.lang) == "ar-SA" ? .rightToLeft : .leftToRight)
      }
  }
 }

 @ViewBuilder private var normalLaunch: some View {
  if onboardingComplete && !replayOnboarding {
   qH8z1_14(openingLab: openOpeningShot).preferredColorScheme(.dark)
  } else {
   LabOnboarding { inspect in
    openOpeningShot = inspect
    replayOnboarding = false
    onboardingComplete = true
   }
  }
 }
}

#if DEBUG && targetEnvironment(simulator)
enum ScreenshotLaunch: String, CaseIterable {
 // Declaration order is the zero-based App Store capture order.
 case courseHome = "course-home"
 case shotMap = "shot-map"
 case topicMastery = "topic-mastery"
 case chanceQuality = "chance-quality-chapter"
 case matchStudy = "fictional-match-study"
 case notebook = "shot-notebook"

 static let screen: ScreenshotLaunch? = {
  // The project defines DEBUG in both configurations. Release uses -O.
  guard _isDebugAssertConfiguration() else { return nil }
  let process = ProcessInfo.processInfo
  let arguments = process.arguments
  let environment = process.environment

  func value(after flag: String) -> String? {
   guard let index = arguments.firstIndex(of: flag), arguments.indices.contains(index + 1)
   else { return nil }
   return arguments[index + 1]
  }

  if let key = value(after: "-ReviewScreen"), let route = ScreenshotLaunch(rawValue: key) {
   return route
  }
  guard arguments.contains("-AppStoreScreenshots") || environment["APPSTORE_SCREENSHOTS"] == "1"
  else { return nil }

  let rawIndex = value(after: "-AppStoreScreenshotScreen") ?? environment["APPSTORE_SCREENSHOT_SCREEN"] ?? "0"
  guard let index = Int(rawIndex), ScreenshotLaunch.allCases.indices.contains(index) else { return nil }
  return ScreenshotLaunch.allCases[index]
 }()

 @MainActor static let store: UserDefaults = {
  let suite = "com.analyticsschool.app.screenshots"
  let defaults = UserDefaults(suiteName: suite)!
  defaults.removePersistentDomain(forName: suite)
  defaults.set("en-US", forKey: "studyLocale")
  if screen == .notebook {
   let outcomesByZone = [[true, false, false], [true, true, false, false], [true, false]]
   var events = ""
   for (zone, outcomes) in outcomesByZone.enumerated() {
    for goal in outcomes {
     events = PitchLog.recording(zone: zone, goal: goal, in: events)
    }
   }
   defaults.set(events, forKey: PitchLog.eventsKey)
  }
  return defaults
 }()

 @MainActor func makeAcademy() -> qH8z1_27 {
  let academy = qH8z1_27(defaults: Self.store)
  switch self {
  case .courseHome:
   completeChapter("possession", in: academy)
   completeChapter("xg", in: academy)
  case .chanceQuality:
   completeChapter("xg", in: academy)
  case .matchStudy:
   academy.zM6p_11("meadow")
  default:
   break
  }
  return academy
 }

 @MainActor private func completeChapter(_ id: String, in academy: qH8z1_27) {
  let questions = academy.e.questions.filter { $0.lesson == id }
  let answers = Dictionary(uniqueKeysWithValues: questions.map { ($0.id, $0.answer) })
  academy.zM6p_12(id, answers.count, questions.count, answers: answers)
 }

 @MainActor func makeLabProgress() -> LabProgress {
  let progress = LabProgress(defaults: Self.store)
  switch self {
  case .shotMap:
   if let match = LabMatch.bank.first(where: { $0.id == "threat-01" }),
      let shot = match.shots.first(where: { $0.id == "B3" }) {
    progress.setNote("Central chance, close to goal.", for: match, shot: shot)
   }
  case .topicMastery:
   let submissions: [(String, LabChoice)] = [("threat-01", .b), ("quality-01", .b), ("territory-01", .a)]
   for (id, choice) in submissions {
    if let match = LabMatch.bank.first(where: { $0.id == id }) {
     _ = progress.submit(match, choice, weekly: false)
    }
   }
  default:
   break
  }
  return progress
 }

 var tab: Int {
  switch self {
  case .matchStudy, .notebook: 1
  default: 0
  }
 }

 enum Destination: Hashable {
  case lab, shotMap, mastery, chapter, study, notebook
 }

 var path: [Destination] {
  switch self {
  case .courseHome: []
  case .shotMap: [.lab, .shotMap]
  case .topicMastery: [.lab, .mastery]
  case .chanceQuality: [.chapter]
  case .matchStudy: [.study]
  case .notebook: [.notebook]
  }
 }
}
#endif

struct qH8z1_13:ViewModifier {func body(content:Content)->some View {content.padding(18).frame(maxWidth:.infinity,alignment:.leading).background(vP,in:RoundedRectangle(cornerRadius:22)).overlay(RoundedRectangle(cornerRadius:22).stroke(.white.opacity(0.07)))}}
extension View {func zM6p_21()->some View{modifier(qH8z1_13())}}
struct qH8z1_14:View {
 @Environment(\.nativeLaunchLink) private var nativeLaunchLink
 @EnvironmentObject var m:qH8z1_27
 @Environment(\.scenePhase) private var phase
 @State private var tab=0
 @State private var settings=false
 @State private var open:qH8z1_8?
 @State private var openingLab: Bool
 #if DEBUG && targetEnvironment(simulator)
 @State private var screenshotPath: [ScreenshotLaunch.Destination] = []
 #endif
 init(openingLab: Bool = false) {
  _openingLab = State(initialValue: openingLab)
  #if DEBUG && targetEnvironment(simulator)
  if let screen = ScreenshotLaunch.screen {
   _tab = State(initialValue: screen.tab)
   _screenshotPath = State(initialValue: screen.path)
  }
  #endif
 }
 var body:some View {
  TabView(selection:$tab){
   tabStack(0) { qH8z1_2().navigationTitle(uniCalbetDisplayName).navigationBarTitleDisplayMode(.inline).toolbar{gear} }
    .tabItem{Label(m.zM6p_7("course"),systemImage:"book.closed.fill")}.tag(0)
   tabStack(1) { qH8z1_1().navigationTitle(m.zM6p_7("cases")).toolbar{gear} }
    .tabItem{Label(m.zM6p_7("cases"),systemImage:"chart.bar.xaxis")}.tag(1)
   NavigationStack{qH8z1_5().navigationTitle(m.zM6p_7("glossary")).toolbar{gear}}.tabItem{Label(m.zM6p_7("glossary"),systemImage:"text.book.closed")}.tag(2)
   NavigationStack{qH8z1_4().navigationTitle(m.zM6p_7("final")).toolbar{gear}}.tabItem{Label(m.zM6p_7("final"),systemImage:"graduationcap.fill")}.tag(3)
  }.sheet(isPresented:$settings){NavigationStack{qH8z1_18()}}
  .sheet(item:$open){z in NavigationStack{qH8z1_0(z:z)}}
 .sheet(isPresented: $openingLab) {
  if let match = LabMatch.bank.first {
   NavigationStack {
    MatchLabExercise(match: match, openingShot: "B3")
     .toolbar {
      ToolbarItem(placement: .cancellationAction) {
       Button(m.zM6p_7("done")) { openingLab = false }
        .tint(labRed).accessibilityIdentifier("close-opening-lab")
      }
     }
   }.preferredColorScheme(.light)
  }
 }
  .onChange(of: nativeLaunchLink, initial: true) { _, event in if let event { zM6p_20(event.url) } }
  .onReceive(NotificationCenter.default.publisher(for:Notification.Name("studyOpen"))){_ in open=zM6p_4(m.e)}
  .onChange(of:phase){_,v in if v == .active {Task{await m.zM6p_13();await m.zM6p_17();await m.zM6p_18()}}}
 }
 @ViewBuilder private func tabStack<Content: View>(_ index: Int, @ViewBuilder content: () -> Content) -> some View {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.screen?.tab == index {
   NavigationStack(path: $screenshotPath) {
    content().navigationDestination(for: ScreenshotLaunch.Destination.self) { destination in
     screenshotDestination(destination)
    }
   }
  } else {
   NavigationStack { content() }
  }
  #else
  NavigationStack { content() }
  #endif
 }
 #if DEBUG && targetEnvironment(simulator)
 @ViewBuilder private func screenshotDestination(_ destination: ScreenshotLaunch.Destination) -> some View {
  switch destination {
  case .lab:
   MatchLabHome()
  case .shotMap:
   if let match = LabMatch.bank.first(where: { $0.id == "threat-01" }) {
    MatchLabExercise.screenshotWorksheet(match: match, shot: "B3")
   }
  case .mastery:
   LabMasteryView()
  case .chapter:
   if let lesson = m.e.lessons.first(where: { $0.id == "xg" }) {
    qH8z1_0(z: lesson)
   }
  case .study:
   if let study = m.e.cases.first(where: { $0.id == "meadow" }) {
    qH8z1_3(z: study)
   }
  case .notebook:
   PitchLog()
  }
 }
 #endif
 private var gear: some ToolbarContent {
  ToolbarItem(placement: .topBarTrailing) {
   Button { settings = true } label: { Image(systemName: "gearshape") }
    .tint(tab == 0 || tab == 1 ? labRed : vL)
    .accessibilityLabel(m.zM6p_7("settings"))
    .accessibilityIdentifier("learning-settings")
  }
 }
 private func zM6p_20(_ u:URL) {
  switch u.host {case "final":tab=3
  case "cases":tab=1
  case "glossary":tab=2
  case "lesson": open=m.e.lessons.first{$0.id == u.lastPathComponent} ?? zM6p_4(m.e)
  default:tab=0;open=zM6p_4(m.e)}
 }
}
struct qH8z1_2: View {
 @EnvironmentObject var m: qH8z1_27
 @Environment(\.horizontalSizeClass) private var size
 @Environment(\.dynamicTypeSize) private var typeSize

 var body: some View {
  ScrollView {
   VStack(alignment: .leading, spacing: 26) {
    if let match = LabMatch.bank.first {
     let layout = size == .regular && !typeSize.isAccessibilitySize
      ? AnyLayout(HStackLayout(alignment: .center, spacing: 32))
      : AnyLayout(VStackLayout(alignment: .leading, spacing: 18))
     layout {
      VStack(alignment: .leading, spacing: 12) {
       Rectangle().fill(labInk).frame(height: 3)
       Text(m.zM6p_7("headline")).font(.system(.largeTitle, design: .serif).weight(.black))
       Text(m.zM6p_7("intro")).foregroundStyle(labMuted)
       NavigationLink { MatchLabHome() } label: {
        Label(m.lab("labTitle"), systemImage: "arrow.up.forward").labAction()
       }.buttonStyle(.plain).accessibilityIdentifier("open-match-lab")
      }.frame(maxWidth: size == .regular && !typeSize.isAccessibilitySize ? 365 : .infinity, alignment: .leading)
      LabPitch(shots: match.shots, selected: .constant("B3"), isPreview: true)
       .frame(maxWidth: typeSize.isAccessibilitySize ? 550 : .infinity)
     }
    }
    let daily = zM6p_4(m.e)
    NavigationLink { qH8z1_0(z: daily) } label: {
     LabIndexLine(title: m.zM6p_7("today") + " · " + daily.title, subtitle: daily.summary, symbol: "arrow.up.forward")
    }.buttonStyle(.plain).accessibilityIdentifier("daily-lesson")
    VStack(alignment: .leading, spacing: 8) {
     LabRule()
     let metrics = typeSize.isAccessibilitySize
      ? AnyLayout(VStackLayout(alignment: .leading, spacing: 8))
      : AnyLayout(HStackLayout(spacing: 18))
     metrics {
      Label(m.zM6p_7("progress") + " · \(m.p.chapters.count) / 6", systemImage: "book.closed")
      Label(m.zM6p_7("streak") + " · \(m.p.zM6p_6())", systemImage: "flame")
       .foregroundStyle(labRed)
     }.font(.subheadline.weight(.semibold))
     ProgressView(value: Double(m.p.chapters.count), total: 6).tint(labRed)
    }.accessibilityElement(children: .combine).accessibilityIdentifier("course-progress")
    Text(m.zM6p_7("chapters")).font(.system(.title, design: .serif).bold())
    VStack(spacing: 0) {
     ForEach(m.e.lessons) { lesson in
      NavigationLink { qH8z1_0(z: lesson) } label: {
       LabIndexLine(title: lesson.title, subtitle: lesson.summary,
                    symbol: m.p.chapters.contains(lesson.id) ? "checkmark" : "arrow.up.forward")
      }.buttonStyle(.plain).accessibilityIdentifier("lesson-\(lesson.id)")
     }
     LabRule()
    }
   }.labMargins()
  }.labPaperPage()
 }
}
struct qH8z1_0:View {
 @EnvironmentObject var m:qH8z1_27
 @Environment(\.horizontalSizeClass) private var size
 var z:qH8z1_8
 @State private var quiz=false
 var body:some View{ScrollView{VStack(alignment:.leading,spacing:22){
  Label(z.kicker,systemImage:z.icon).font(.caption.bold()).foregroundStyle(vL).textCase(.uppercase)
  Text(z.title).font(.largeTitle.bold());Text(z.summary).font(.title3).foregroundStyle(.secondary)
  qH8z1_6(z:z)
  LazyVGrid(columns:Array(repeating:GridItem(.flexible(),alignment:.top),count:size == .regular ? 2:1),alignment:.leading,spacing:20){ForEach(Array(z.body.enumerated()),id:\.offset){i,s in VStack(alignment:.leading,spacing:12){Text(String(format:"%02d",i+1)).font(.caption.monospaced().bold()).foregroundStyle(vL);Text(s).font(.body).lineSpacing(5).fixedSize(horizontal:false,vertical:true)}.zM6p_21()}}
  VStack(alignment:.leading,spacing:10){Label(m.zM6p_7("key"),systemImage:"lightbulb.fill").font(.caption.bold()).foregroundStyle(vL);Text(z.takeaway).font(.title3.bold())}.zM6p_21()
  VStack(alignment:.leading,spacing:16){Text(m.zM6p_7("quiz")).font(.title2.bold());Text(m.zM6p_7("chapterRule")).foregroundStyle(.secondary);if m.p.chapters.contains(z.id){Label(m.zM6p_7("completed"),systemImage:"checkmark.circle.fill").foregroundStyle(vL)};Button{quiz=true}label:{Text(m.zM6p_7("startQuiz")).frame(maxWidth:.infinity)}.buttonStyle(.borderedProminent).foregroundStyle(vB).accessibilityIdentifier("start-chapter")}.zM6p_21()
  if let first = m.p.firstChapters?[z.id] {
   let questions = m.e.questions.filter { $0.lesson == z.id }
   DisclosureGroup(m.lab("labFirst") + " · \(first.score) / \(questions.count)") {
    ForEach(questions) { question in
     if let choice = first.answers[question.id], question.choices.indices.contains(choice) {
      VStack(alignment: .leading, spacing: 5) {
       Text(question.prompt).font(.subheadline.bold())
       Label(question.choices[choice], systemImage: choice == question.answer ? "checkmark.circle" : "arrow.uturn.left")
      }.frame(maxWidth: .infinity, alignment: .leading).padding(.vertical, 8)
     }
    }
   }.zM6p_21()
  }
 }.padding(20).frame(maxWidth:1040).frame(maxWidth:.infinity)}.background(vB).navigationTitle(z.title).navigationBarTitleDisplayMode(.inline).sheet(isPresented:$quiz){NavigationStack{qH8z1_15(lesson:z.id)}}}
}
struct qH8z1_6:View {
 @Environment(\.locale) private var locale
 var z:qH8z1_8
 var value: String {
  func decimal(_ value: Double, digits: Int) -> String {
   value.formatted(.number.precision(.fractionLength(digits)).locale(locale))
  }
  switch z.id {
  case "possession": return [0.65, 0.35].map { $0.formatted(.percent.locale(locale)) }.joined(separator: " / ")
  case "xg": return "5 × " + decimal(0.10, digits: 2) + " = " + decimal(0.50, digits: 2) + " xG"
  case "shots": return "12 / 4"
  case "press": return 0.70.formatted(.percent.locale(locale))
  case "sample": return "4 → 8 → 6"
  default: return "3 ÷ 180 × 90 = " + decimal(1.5, digits: 1)
  }
 }
 var body:some View{HStack(spacing:18){Image(systemName:z.icon).font(.system(size:32)).foregroundStyle(vL).frame(width:60);VStack(alignment:.leading,spacing:8){Text(value).font(.title2.monospaced().bold()).minimumScaleFactor(0.65);Text(z.kicker).font(.subheadline).foregroundStyle(.secondary)}}.zM6p_21().accessibilityElement(children:.combine)}
}
struct qH8z1_1: View {
 @EnvironmentObject var m: qH8z1_27

 var body: some View {
  ScrollView {
   VStack(alignment: .leading, spacing: 24) {
    Rectangle().fill(labInk).frame(height: 3)
    Text(m.zM6p_7("cases")).font(.system(.largeTitle, design: .serif).weight(.black))
    Text(m.zM6p_7("labIntro")).foregroundStyle(labMuted)
    NavigationLink { MatchLabHome() } label: {
     Label(m.lab("labTitle"), systemImage: "arrow.up.forward").labAction()
    }.buttonStyle(.plain)
    VStack(alignment: .leading, spacing: 0) {
     ForEach(m.e.cases) { study in
      NavigationLink { qH8z1_3(z: study) } label: {
       LabIndexLine(title: study.title, subtitle: study.numbers + " · " + study.observation,
                    symbol: m.p.studies.contains(study.id) ? "checkmark" : "arrow.up.forward")
      }.buttonStyle(.plain).accessibilityIdentifier("case-\(study.id)")
     }
     NavigationLink { PitchLog() } label: {
      LabIndexLine(title: m.zM6p_7("tagLab"), symbol: "square.and.pencil")
     }.buttonStyle(.plain).accessibilityIdentifier("shot-notebook")
     LabRule()
    }
   }.labMargins()
  }.labPaperPage().navigationBarTitleDisplayMode(.inline)
 }
}
struct qH8z1_3:View {
 @EnvironmentObject var m:qH8z1_27
 var z:qH8z1_10
 var body:some View{ScrollView{VStack(alignment:.leading,spacing:20){Text(m.zM6p_7("fiction")).font(.caption.bold()).foregroundStyle(vL);Text(z.numbers).font(.largeTitle.monospaced().bold());ForEach(Array([(m.zM6p_7("observation"),z.observation),(m.zM6p_7("interpret"),z.interpretation),(m.zM6p_7("caution"),z.limitation)].enumerated()),id:\.offset){_,p in VStack(alignment:.leading,spacing:12){Text(p.0).font(.headline).foregroundStyle(vL);Text(p.1).lineSpacing(5)}.zM6p_21()};Button{m.zM6p_11(z.id)}label:{Label(m.p.studies.contains(z.id) ? m.zM6p_7("studied"):m.zM6p_7("markRead"),systemImage:m.p.studies.contains(z.id) ? "checkmark.circle.fill":"checkmark.circle").frame(maxWidth:.infinity)}.buttonStyle(.borderedProminent).foregroundStyle(vB).accessibilityIdentifier("mark-studied");if let l=m.e.lessons.first(where:{$0.id==z.lesson}){NavigationLink(m.zM6p_7("readChapter")){qH8z1_0(z:l)}}}.padding(20).frame(maxWidth:900).frame(maxWidth:.infinity)}.background(vB).navigationTitle(z.title).navigationBarTitleDisplayMode(.inline)}
}
struct qH8z1_5:View {
 @EnvironmentObject var m:qH8z1_27
 @State private var search=""
 var items:[qH8z1_11]{m.e.terms.filter{search.isEmpty || ($0.term+" "+$0.definition).localizedStandardContains(search)}}
 var body:some View {ScrollView{LazyVStack(alignment:.leading,spacing:16){if items.isEmpty{ContentUnavailableView(m.zM6p_7("noTerms"),systemImage:"magnifyingglass")};ForEach(items){z in VStack(alignment:.leading,spacing:10){Text(z.term).font(.title3.bold()).foregroundStyle(vL);Text(z.definition).lineSpacing(4).foregroundStyle(.secondary)}.zM6p_21().accessibilityIdentifier("term-\(z.id)")}}.padding(20).frame(maxWidth:900).frame(maxWidth:.infinity)}.background(vB).scrollDismissesKeyboard(.immediately).searchable(text:$search,prompt:m.zM6p_7("search"))}
}

private struct PitchLog:View {
 static let eventsKey = "academy.firing.positions"
 nonisolated static func recording(zone: Int, goal: Bool, in events: String) -> String {
  String((events + String(zone + (goal ? 3 : 0))).suffix(240))
 }
 @EnvironmentObject var m:qH8z1_27
 @AppStorage(PitchLog.eventsKey) private var events=""
 @State private var goal=false
 private let labels=["tagLeft","tagCentre","tagRight"]
 var body:some View{ScrollView{VStack(alignment:.leading,spacing:22){
  Text(m.zM6p_7("tagGuide"))
  Picker(m.zM6p_7("tagLab"),selection:$goal){Text(m.zM6p_7("tagMiss")).tag(false);Text(m.zM6p_7("tagGoal")).tag(true)}.pickerStyle(.segmented)
  HStack(spacing:4){ForEach(0..<3){zone in
   let hit=String(zone+3),miss=String(zone),hits=events.filter{String($0)==hit}.count,total=hits+events.filter{String($0)==miss}.count
   Button{events=Self.recording(zone: zone, goal: goal, in: events)}label:{
    VStack(spacing:12){Text(m.zM6p_7(labels[zone])).font(.headline);Image(systemName:"plus.circle");Text(String(hits)+" / "+String(total)).monospacedDigit()}
     .frame(maxWidth:.infinity,minHeight:150).background(vL.opacity(0.16),in:RoundedRectangle(cornerRadius:10))
   }.buttonStyle(.plain).accessibilityIdentifier("tag-zone-"+String(zone))
  }}
  Label(m.zM6p_7("tagCount"),systemImage:"scope").font(.caption)
  Button(m.zM6p_7("tagUndo")){if !events.isEmpty{events.removeLast()}}.disabled(events.isEmpty)
  Text(m.zM6p_7("tagLimit")).foregroundStyle(.secondary)
 }.padding(20).frame(maxWidth:820)}.navigationTitle(m.zM6p_7("tagLab"))}
}
