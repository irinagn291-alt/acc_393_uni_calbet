import Foundation
import SwiftUI

let uniCalbetDisplayName = "Uni Calbet"
let vG = "group.com.analyticsschool.app"
let vC = "iCloud.com.analyticsschool.app"
let vL = Color(red:205/255, green:1, blue:61/255)
let vB = Color(red:14/255, green:17/255, blue:22/255)
let vP = Color(red:24/255, green:29/255, blue:36/255)
struct qH8z1_8: Codable, Identifiable { var id:String; var icon:String; var title:String; var kicker:String; var summary:String; var body:[String]; var takeaway:String }
struct qH8z1_9: Codable, Identifiable { var id:String; var lesson:String; var prompt:String; var choices:[String]; var answer:Int; var reason:String }
struct qH8z1_10: Codable, Identifiable { var id:String; var title:String; var numbers:String; var observation:String; var interpretation:String; var limitation:String; var lesson:String }
struct qH8z1_11: Codable, Identifiable { var id:String; var term:String; var definition:String }
struct qH8z1_12: Codable { var ui:[String:String]; var lessons:[qH8z1_8]; var questions:[qH8z1_9]; var cases:[qH8z1_10]; var terms:[qH8z1_11] }
struct qH8z1_16: Codable, Equatable, Identifiable { var id=UUID().uuidString; var score:Int; var total:Int; var date:Date }
struct FirstChapterAttempt: Codable, Equatable {
 let id: UUID
 let date: Date
 let answers: [String: Int]
 let score: Int

 init(date: Date, answers: [String: Int], score: Int) {
  id = UUID()
  self.date = date
  self.answers = answers
  self.score = score
 }
}
struct qH8z1_17: Codable, Equatable {
 var chapters:Set<String>=[]; var studies:Set<String>=[]; var days:Set<String>=[]; var marks:[String:Int]=[:]; var attempts:[qH8z1_16]=[]
 var firstChapters: [String: FirstChapterAttempt]?
 mutating func recordFirstChapter(_ chapter: String, answers: [String: Int], score: Int, date: Date = Date()) {
  var first = firstChapters ?? [:]
  guard first[chapter] == nil else { return }
  first[chapter] = FirstChapterAttempt(date: date, answers: answers, score: score)
  firstChapters = first
 }
 var best:Int { attempts.map(\.score).max() ?? 0 }
 var eligible:Bool { chapters.count == 6 && studies.count == 3 && best >= 10 }
 mutating func zM6p_5(_ x:qH8z1_17) {
  chapters.formUnion(x.chapters); studies.formUnion(x.studies); days.formUnion(x.days)
  for (k,v) in x.marks { marks[k] = max(marks[k] ?? 0,v) }
  if let incoming = x.firstChapters {
   firstChapters = (firstChapters ?? [:]).merging(incoming) { local, remote in
    (local.date, local.id.uuidString) <= (remote.date, remote.id.uuidString) ? local : remote
   }
  }
  let old=Set(attempts.map(\.id)); attempts += x.attempts.filter{ !old.contains($0.id) }; attempts.sort{$0.date == $1.date ? $0.id < $1.id : $0.date < $1.date}
 }
 func zM6p_6(_ now:Date=Date()) -> Int {
  let cal=Calendar.current; let t=cal.startOfDay(for:now)
  var at=days.contains(zM6p_0(t)) ? t : cal.date(byAdding:.day,value:-1,to:t)!
  var n=0
  while days.contains(zM6p_0(at)) { n += 1; at=cal.date(byAdding:.day,value:-1,to:at)! }
  return n
 }
}
func zM6p_0(_ d:Date) -> String { let f=DateFormatter(); f.locale=Locale(identifier:"en_US_POSIX"); f.calendar=Calendar(identifier:.gregorian); f.timeZone = .current; f.dateFormat="yyyy-MM-dd"; return f.string(from:d) }
let uniCalbetLocales = [
 "en-US", "en-GB", "en-CA", "fr-CA", "en-AU", "de-DE", "fr-FR", "it-IT", "nl-NL",
 "ja-JP", "ko-KR", "sv-SE", "da-DK", "nb-NO", "fi-FI", "zh-Hant", "ar-SA",
 "en", "de", "es", "it", "pt-BR", "el"
]

func resolveUniCalbetLocale(selection: String?, preferred: [String], region: String?) -> String {
 if let selection, uniCalbetLocales.contains(selection) { return selection }
 let exact = Dictionary(uniqueKeysWithValues: uniCalbetLocales.filter { $0.contains("-") }
  .map { ($0.lowercased(), $0) })
 let byLanguage = [
  "en": "en-US", "fr": "fr-FR", "de": "de-DE", "it": "it-IT", "nl": "nl-NL",
  "ja": "ja-JP", "ko": "ko-KR", "sv": "sv-SE", "da": "da-DK", "nb": "nb-NO",
  "no": "nb-NO", "fi": "fi-FI", "zh": "zh-Hant", "ar": "ar-SA", "es": "es",
  "pt": "pt-BR", "el": "el"
 ]
 for preference in preferred {
  let parts = preference.replacingOccurrences(of: "_", with: "-").lowercased().split(separator: "-")
  guard let code = parts.first else { continue }
  let language = String(code)
  guard let fallback = byLanguage[language] else { continue }
  if language == "zh" && (parts.contains("hans") || parts.contains("cn") || parts.contains("sg")) { continue }
  let languageRegion = parts.dropFirst().first { $0.count == 2 }
  if let languageRegion, let tagged = exact["\(language)-\(languageRegion)"] { return tagged }
  if languageRegion == nil, !parts.contains("hant"),
     let region, let regional = exact["\(language)-\(region.lowercased())"] { return regional }
  return fallback
 }
 return "en-US"
}

func zM6p_1(_ selection: String? = nil) -> String {
 resolveUniCalbetLocale(selection: selection, preferred: Locale.preferredLanguages,
                       region: Locale.current.region?.identifier)
}
func zM6p_2(_ l:String) -> qH8z1_12 {
 let url=Bundle.main.url(forResource:"academy",withExtension:"json",subdirectory:nil,localization:l) ?? Bundle.main.url(forResource:"academy",withExtension:"json",subdirectory:nil,localization:"en-US")!
 return try! JSONDecoder().decode(qH8z1_12.self,from:Data(contentsOf:url))
}
func zM6p_3(_ s:String,_ e:qH8z1_12) -> String { e.ui[s] ?? s }
func zM6p_4(_ e:qH8z1_12,_ now:Date=Date())->qH8z1_8 { let n=Calendar.current.ordinality(of:.day,in:.era,for:now) ?? 1; return e.lessons[(n-1)%e.lessons.count] }
