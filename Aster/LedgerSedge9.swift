import SwiftUI
import WidgetKit
import UserNotifications
import UIKit

@MainActor final class qH8z1_27: ObservableObject {
 @Published var p:qH8z1_17
 @Published var lang:String
 @Published var e:qH8z1_12
 @Published var cloud="local"
 @Published var allowed=false
 @Published var denied=false
 @Published var reminder:Bool
 @Published var hour:Int
 @Published var minute:Int
 @Published var name:String { didSet { desk.set(name,forKey:"learnerName") } }
 private var pulse:Task<Void,Never>?
 private var busy=false
 private let desk:UserDefaults
 init(defaults d: UserDefaults = .standard) {
  desk=d
  let chosen=d.string(forKey:"studyLocale") ?? "auto";lang=chosen; e=zM6p_2(zM6p_1(chosen))
  p=(d.data(forKey:"learningRecord").flatMap{try? JSONDecoder().decode(qH8z1_17.self,from:$0)}) ?? qH8z1_17()
  name=d.string(forKey:"learnerName") ?? ""; reminder=d.bool(forKey:"dailyReminder");hour=d.object(forKey:"dailyHour") as? Int ?? 18;minute=d.integer(forKey:"dailyMinute")
  zM6p_9()
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.screen != nil { return }
  #endif
  Task { await zM6p_13(); await zM6p_18() }
 }
 func zM6p_7(_ s:String)->String {zM6p_3(s,e)}
 func zM6p_8(_ s:String) { lang=s; e=zM6p_2(zM6p_1(s));desk.set(s,forKey:"studyLocale");zM6p_9(); Task{ await zM6p_17() } }
 func zM6p_9() {
  let record = try? JSONEncoder().encode(p)
  if let record { desk.set(record,forKey:"learningRecord") }
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.screen != nil { return }
  #endif
  if let record { UserDefaults(suiteName:vG)?.set(record,forKey:"learningRecord") }
  UserDefaults(suiteName:vG)?.set(lang,forKey:"studyLocale");WidgetCenter.shared.reloadAllTimelines()
 }
 func zM6p_10() {
  zM6p_9()
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.screen != nil { return }
  #endif
  Task{ await zM6p_17() };pulse?.cancel();pulse=Task{try? await Task.sleep(for:.seconds(1));guard !Task.isCancelled else{return};await zM6p_18()}
 }
 func zM6p_11(_ s:String) {p.studies.insert(s);p.days.insert(zM6p_0(Date()));zM6p_10()}
 func zM6p_12(_ lesson:String?, _ score:Int,_ total:Int, answers: [String: Int]) {
  p.days.insert(zM6p_0(Date()))
  if let lesson {
   p.recordFirstChapter(lesson, answers: answers, score: score)
   p.marks[lesson]=max(p.marks[lesson] ?? 0,score)
   if score == total {p.chapters.insert(lesson)}
  }
  else {p.attempts.append(qH8z1_16(score:score,total:total,date:Date()))}
  zM6p_10()
 }
 func zM6p_13() async {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.screen != nil { return }
  #endif
  let x=await UNUserNotificationCenter.current().notificationSettings(); allowed = x.authorizationStatus == .authorized || x.authorizationStatus == .provisional
  denied=x.authorizationStatus == .denied
 }
 func zM6p_14() async {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.screen != nil { return }
  #endif
  do {allowed=try await UNUserNotificationCenter.current().requestAuthorization(options:[.alert,.sound]);reminder=allowed;desk.set(reminder,forKey:"dailyReminder");await zM6p_13();await zM6p_17()} catch {denied=true}
 }
 func zM6p_15() {
  reminder=false;desk.set(false,forKey:"dailyReminder")
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.screen != nil { return }
  #endif
  UNUserNotificationCenter.current().removeAllPendingNotificationRequests()
 }
 func zM6p_16(_ date:Date) {let c=Calendar.current.dateComponents([.hour,.minute],from:date);hour=c.hour ?? 18;minute=c.minute ?? 0;desk.set(hour,forKey:"dailyHour");desk.set(minute,forKey:"dailyMinute");Task{await zM6p_17()}}
 private var reminderSound: UNNotificationSound? {
  #if DEBUG
  if ProcessInfo.processInfo.arguments.contains("-silentQA") { return nil }
  #endif
  return .default
 }
 var time:Date { Calendar.current.date(from:DateComponents(hour:hour,minute:minute)) ?? Date() }
 func zM6p_17() async {
  #if DEBUG && targetEnvironment(simulator)
  if ScreenshotLaunch.screen != nil { return }
  #endif
  let c=UNUserNotificationCenter.current(); c.removeAllPendingNotificationRequests();await zM6p_13();guard reminder && allowed else{return}
  let a=UNMutableNotificationContent();a.title=zM6p_7("lessonNotice");a.body=zM6p_7("intro");a.sound = reminderSound;a.userInfo=["url":"astercourse://today"]
  do {
   try await c.add(UNNotificationRequest(identifier:"daily-study",content:a,trigger:UNCalendarNotificationTrigger(dateMatching:DateComponents(hour:hour,minute:minute),repeats:true)))
   if p.zM6p_6()>0 {
    let now=Date(), cal=Calendar.current
    let delta=p.days.contains(zM6p_0(now)) ? 1 : 0
    let day=cal.date(byAdding:.day,value:delta,to:now)!
    if let at=cal.date(bySettingHour:20,minute:30,second:0,of:day),at>now {
     let b=UNMutableNotificationContent();b.title=zM6p_7("streakNotice");b.body=zM6p_7("streakBody");b.sound = reminderSound;b.userInfo=["url":"astercourse://today"]
     try await c.add(UNNotificationRequest(identifier:"streak-care",content:b,trigger:UNCalendarNotificationTrigger(dateMatching:cal.dateComponents([.year,.month,.day,.hour,.minute],from:at),repeats:false)))
    }
   }
  } catch {denied=true}
 }
 func zM6p_18() async {}
 func prepare48adf() throws -> Data {
  let value: qH8z1_17 = p
  return try JSONEncoder().encode(value)
 }
 func accept48adf(_ data:Data) throws {
  let incoming = try JSONDecoder().decode(qH8z1_17.self, from:data)
  p.zM6p_5(incoming);zM6p_9()
 }

 func zM6p_19() throws -> URL {
  let label = localText("certificateFilename", zM6p_1(lang))
  let url = FileManager.default.temporaryDirectory.appendingPathComponent(uniCalbetDisplayName + " - " + label + ".pdf")
  let size=CGRect(x:0,y:0,width:842,height:595)
  let d=UIGraphicsPDFRenderer(bounds:size)
  try d.writePDF(to:url) {ctx in
   ctx.beginPage();UIColor(red:14/255,green:17/255,blue:22/255,alpha:1).setFill();ctx.cgContext.fill(size)
   UIColor(red:205/255,green:1,blue:61/255,alpha:1).setStroke();ctx.cgContext.setLineWidth(2);ctx.cgContext.stroke(size.insetBy(dx:25,dy:25))
   func text(_ s:String,_ y:CGFloat,_ font:UIFont,_ color:UIColor = .white,_ h:CGFloat=70){ let a=NSMutableParagraphStyle();a.alignment = .center;(s as NSString).draw(in:CGRect(x:70,y:y,width:702,height:h),withAttributes:[.font:font,.foregroundColor:color,.paragraphStyle:a]) }
   let lime=UIColor(red:205/255,green:1,blue:61/255,alpha:1)
   text(uniCalbetDisplayName,64,.systemFont(ofSize:16,weight:.bold),lime)
   text(zM6p_7("certificate"),110,.systemFont(ofSize:38,weight:.bold))
   let aP9 = name
   let xP9=UIFont.systemFont(ofSize:30,weight:.semibold)
   let qP9=(aP9 as NSString).size(withAttributes:[.font:xP9]).width
   text(aP9,190,.systemFont(ofSize:min(30,680/max(qP9,1)*30),weight:.semibold))
   text(zM6p_7("certBody"),258,.systemFont(ofSize:18),.white,90)
   let f=DateFormatter();f.locale=Locale(identifier:zM6p_1(lang));f.dateStyle = .long
   text("\(f.string(from:Date()))  ·  \(zM6p_7("best")): \(p.best)/12",370,.systemFont(ofSize:16),lime)
   text(zM6p_7("certNote"),470,.systemFont(ofSize:12),.lightGray,55)
  }
  return url
 }
}
final class qH8z1_28:NSObject,UNUserNotificationCenterDelegate {
 func userNotificationCenter(_ center:UNUserNotificationCenter,didReceive response:UNNotificationResponse,withCompletionHandler done:@escaping()->Void) {DispatchQueue.main.async{NotificationCenter.default.post(name:Notification.Name("studyOpen"),object:nil)};done()}
}
