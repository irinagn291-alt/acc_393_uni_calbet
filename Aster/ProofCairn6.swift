import SwiftUI

struct qH8z1_15:View {
 @EnvironmentObject var m:qH8z1_27
 @Environment(\.dismiss) private var dismiss
 var lesson:String?
 @State private var index=0
 @State private var pick:Int?
 @State private var checked=false
 @State private var score=0
 @State private var finished=false
 @State private var answers:[String:Int]=[:]
 var questions:[qH8z1_9] {if let lesson{return m.e.questions.filter{$0.lesson == lesson}};return m.e.questions.sorted{$0.id < $1.id}}
 var passed:Bool {lesson == nil ? score>=10:score == questions.count}
 var body:some View {ScrollView{VStack(alignment:.leading,spacing:24){
  if finished {
   Image(systemName:passed ? "checkmark.seal.fill":"book.fill").font(.system(size:60)).foregroundStyle(vL).padding(.top,20)
   Text(m.zM6p_7(passed ? "pass":"retryTitle")).font(.largeTitle.bold());Text("\(score) / \(questions.count)").font(.system(size:48,weight:.bold,design:.rounded)).foregroundStyle(vL).accessibilityIdentifier("quiz-score")
   Text(m.zM6p_7(lesson == nil ? "finalRule":"chapterRule")).foregroundStyle(.secondary)
   Button(m.zM6p_7("retry")){index=0;pick=nil;checked=false;score=0;finished=false;answers=[:]}.buttonStyle(.borderedProminent).foregroundStyle(vB).accessibilityIdentifier("retry-quiz")
   Text(m.zM6p_7("review")).font(.title2.bold());ForEach(questions){q in VStack(alignment:.leading,spacing:10){Label(q.prompt,systemImage:answers[q.id] == q.answer ? "checkmark.circle":"arrow.counterclockwise").font(.headline).foregroundStyle(answers[q.id] == q.answer ? vL:.white);Text(q.choices[q.answer]).font(.subheadline.bold());Text(q.reason).foregroundStyle(.secondary)}.zM6p_21()}
  } else if index < questions.count {
   let q=questions[index]
   HStack{Text("\(index+1) / \(questions.count)").font(.caption.monospaced().bold()).foregroundStyle(vL);Spacer();Image(systemName:"graduationcap")};ProgressView(value:Double(index),total:Double(questions.count)).tint(vL)
   Text(q.prompt).font(.title2.bold()).accessibilityIdentifier("question-prompt")
   ForEach(Array(q.choices.enumerated()),id:\.offset){i,c in Button{pick=i}label:{HStack(alignment:.top,spacing:14){Image(systemName:checked && i == q.answer ? "checkmark.circle.fill":pick == i ? "largecircle.fill.circle":"circle").foregroundStyle(checked && i == q.answer ? vL:pick == i ? vL:.secondary);Text(c).foregroundStyle(.white).frame(maxWidth:.infinity,alignment:.leading)}.padding(18).background(pick == i ? vL.opacity(0.1):vP,in:RoundedRectangle(cornerRadius:16)).overlay(RoundedRectangle(cornerRadius:16).stroke(pick == i ? vL:.clear,lineWidth:1))}.buttonStyle(.plain).disabled(checked).accessibilityIdentifier("choice-\(i)").accessibilityAddTraits(pick == i ? .isSelected:[])}
   if checked {VStack(alignment:.leading,spacing:12){Label(m.zM6p_7(pick == q.answer ? "correct":"incorrect"),systemImage:pick == q.answer ? "checkmark.circle":"lightbulb").foregroundStyle(vL).font(.headline);Text(q.reason).lineSpacing(4)}.zM6p_21()}
   Button{zM6p_22(q)}label:{Text(m.zM6p_7(checked ? (index == questions.count-1 ? "finish":"next"):"answer")).frame(maxWidth:.infinity)}.buttonStyle(.borderedProminent).foregroundStyle(vB).disabled(pick == nil).accessibilityIdentifier("submit-answer")
  }
 }.padding(24).frame(maxWidth:760).frame(maxWidth:.infinity)}.id(index).background(vB).navigationTitle(m.zM6p_7(lesson == nil ? "final":"quiz")).navigationBarTitleDisplayMode(.inline).toolbar{ToolbarItem(placement:.topBarTrailing){Button(m.zM6p_7("done")){dismiss()}.accessibilityIdentifier("close-quiz")}}.interactiveDismissDisabled(!finished && checked)}
 private func zM6p_22(_ q:qH8z1_9){
  if !checked {checked=true;answers[q.id]=pick;if pick == q.answer{score += 1}}
  else if index == questions.count-1 {finished=true;m.zM6p_12(lesson,score,questions.count,answers:answers)}
  else {index += 1;pick=nil;checked=false}
 }
}
struct qH8z1_4:View {
 @EnvironmentObject var m:qH8z1_27
 @State private var quiz=false
 @State private var url:URL?
 @State private var pdfIssue=false
 @FocusState private var certificateNameFocused:Bool
 var body:some View {ScrollView{VStack(alignment:.leading,spacing:22){
  Image(systemName:"graduationcap.fill").font(.system(size:54)).foregroundStyle(vL).padding(.top,12)
  Text(m.zM6p_7("finalIntro")).font(.largeTitle.bold());Text(m.zM6p_7("finalRule")).foregroundStyle(.secondary).lineSpacing(4)
  HStack{VStack(alignment:.leading,spacing:8){Text(m.zM6p_7("best")).font(.caption).foregroundStyle(.secondary);Text("\(m.p.best) / 12").font(.title.bold())};Spacer();VStack(alignment:.trailing,spacing:8){Text(m.zM6p_7("attempts")).font(.caption).foregroundStyle(.secondary);Text("\(m.p.attempts.count)").font(.title.bold())}}.zM6p_21().accessibilityIdentifier("final-record")
  Button{quiz=true}label:{Text(m.zM6p_7("beginFinal")).frame(maxWidth:.infinity)}.buttonStyle(.borderedProminent).foregroundStyle(vB).accessibilityIdentifier("start-final")
  VStack(alignment:.leading,spacing:16){Label(m.zM6p_7("certificate"),systemImage:m.p.eligible ? "checkmark.seal.fill":"lock.fill").font(.title2.bold()).foregroundStyle(vL);Text(m.zM6p_7("certificateRule")).foregroundStyle(.secondary)
   Label("\(m.p.chapters.count) / 6 · \(m.zM6p_7("chapters"))",systemImage:m.p.chapters.count == 6 ? "checkmark.circle":"circle")
   Label("\(m.p.studies.count) / 3 · \(m.zM6p_7("cases"))",systemImage:m.p.studies.count == 3 ? "checkmark.circle":"circle")
   Label("\(m.p.best) / 12 · \(m.zM6p_7("final"))",systemImage:m.p.best >= 10 ? "checkmark.circle":"circle")
   if m.p.eligible {
    TextField(m.zM6p_7("name"),text:$m.name).textFieldStyle(.roundedBorder).textContentType(.name)
     .focused($certificateNameFocused).submitLabel(.done).onSubmit{certificateNameFocused=false}
     .accessibilityIdentifier("certificate-name")
    Button(m.zM6p_7("export")){do{url=try m.zM6p_19()}catch{pdfIssue=true}}.buttonStyle(.borderedProminent).foregroundStyle(vB).disabled(m.name.trimmingCharacters(in:.whitespacesAndNewlines).isEmpty).accessibilityIdentifier("create-certificate")
    if let url {ShareLink(item:url){Label(m.zM6p_7("share"),systemImage:"square.and.arrow.up")}.accessibilityIdentifier("share-certificate")}
   }
   Text(m.zM6p_7("certNote")).font(.caption).foregroundStyle(.secondary)
  }.zM6p_21()
 }.padding(20).frame(maxWidth:800).frame(maxWidth:.infinity)}.background(vB).onChange(of:m.name){_,_ in url=nil}.sheet(isPresented:$quiz){NavigationStack{qH8z1_15(lesson:nil)}}.alert(m.zM6p_7("errorPDF"),isPresented:$pdfIssue){Button(m.zM6p_7("done"),role:.cancel){}}}
}
struct qH8z1_18:View {
 @EnvironmentObject var m:qH8z1_27
 @Environment(\.dismiss) private var dismiss
 @Environment(\.openURL) private var openURL
 var body:some View {Form {
  Section(m.zM6p_7("language")){Picker(m.zM6p_7("language"),selection:Binding(get:{m.lang},set:{m.zM6p_8($0)})) {Text(m.zM6p_7("device")).tag("auto");ForEach(uniCalbetLocales, id: \.self) { identifier in
    Text(Locale(identifier: identifier).localizedString(forIdentifier: identifier) ?? identifier).tag(identifier)
   }}.accessibilityIdentifier("language-picker")}
  Section(m.zM6p_7("reminders")){
   Text(m.zM6p_7("reminderInfo")).font(.subheadline).foregroundStyle(.secondary)
   DatePicker(m.zM6p_7("time"),selection:Binding(get:{m.time},set:{m.zM6p_16($0)}),displayedComponents:.hourAndMinute)
   if m.reminder && m.allowed {Button(m.zM6p_7("disable"),role:.destructive){m.zM6p_15()}.accessibilityIdentifier("disable-reminders")}
   else {Button(m.zM6p_7("enable")){Task{await m.zM6p_14()}}.accessibilityIdentifier("enable-reminders")}
   if m.denied{Text(m.zM6p_7("denied")).font(.footnote);Button(m.zM6p_7("openSettings")){openURL(URL(string:UIApplication.openSettingsURLString)!)}}
  }
   F48adf(encode: m.prepare48adf, apply: m.accept48adf)
  Section{NavigationLink{qH8z1_21()}label:{Label(m.zM6p_7("widgetTitle"),systemImage:"square.grid.2x2")}.accessibilityIdentifier("widget-gallery")}
  Section(m.zM6p_7("privacy")){Text(m.zM6p_7("privacyBody")).font(.subheadline).lineSpacing(3)}
  Section{Label(m.zM6p_7("offline"),systemImage:"wifi.slash");Text(verbatim: uniCalbetDisplayName + " · 1.3.0").font(.footnote).foregroundStyle(.secondary)}
 }.scrollContentBackground(.hidden).background(vB).navigationTitle(m.zM6p_7("settings")).navigationBarTitleDisplayMode(.inline).toolbar{ToolbarItem(placement:.topBarTrailing){Button(m.zM6p_7("done")){dismiss()}.accessibilityIdentifier("close-settings")}}.task{await m.zM6p_13()}}
}

import UniformTypeIdentifiers

private struct F48adf:View {
 let encode:() throws -> Data
 let apply:(Data) throws -> Void
 @Environment(\.locale) private var language
 @State private var exporting=false
 @State private var importing=false
 @State private var document:Envelope?
 @State private var status=""
 private var locale: String {
  resolveUniCalbetLocale(selection: language.identifier.replacingOccurrences(of: "_", with: "-"),
                       preferred: [language.identifier], region: language.region?.identifier)
 }
 private struct Envelope:FileDocument {
  static var readableContentTypes:[UTType]{[.json]}
  let contents:Data
  init(contents:Data){self.contents=contents}
  init(configuration:ReadConfiguration)throws{guard let data=configuration.file.regularFileContents else{throw CocoaError(.fileReadCorruptFile)};contents=data}
  func fileWrapper(configuration:WriteConfiguration)throws->FileWrapper{FileWrapper(regularFileWithContents:contents)}
 }
 var body:some View {
  VStack(alignment:.leading,spacing:12){
   Button {do {let payload=try encode();let obj=try JSONSerialization.jsonObject(with:payload,options:[.fragmentsAllowed])
    document=Envelope(contents:try JSONSerialization.data(withJSONObject:["format":"com.analyticsschool.app/1","payload":obj]));status="";exporting=true
   }catch{status=localText("fileFailed", locale)}} label:{Label(localText("exportFile", locale),systemImage:"square.and.arrow.up")}.buttonStyle(.borderless)
   Button {importing=true} label:{Label(localText("importFile", locale),systemImage:"square.and.arrow.down")}.buttonStyle(.borderless)
   if !status.isEmpty{Text(status).font(.footnote).foregroundStyle(.secondary)}
  }.fileExporter(isPresented:$exporting,document:document,contentType:.json,defaultFilename:uniCalbetDisplayName + " - " + localText("progressFilename", locale)){
   if case .failure(let error)=$0{status=localText("fileFailed", locale)}
  }.fileImporter(isPresented:$importing,allowedContentTypes:[.json]){
   do {let url=try $0.get();let scoped=url.startAccessingSecurityScopedResource();defer{if scoped{url.stopAccessingSecurityScopedResource()}}
    guard let size=try url.resourceValues(forKeys:[.fileSizeKey]).fileSize,size>0,size<100_000_000 else{throw CocoaError(.fileReadTooLarge)}
    let raw=try JSONSerialization.jsonObject(with:Data(contentsOf:url))
    guard let envelope=raw as? [String:Any],envelope["format"] as? String=="com.analyticsschool.app/1",let payload=envelope["payload"] else{throw CocoaError(.fileReadCorruptFile)}
    try apply(JSONSerialization.data(withJSONObject:payload,options:[.fragmentsAllowed]));status=localText("fileImported", locale)
   }catch{status=localText("fileFailed", locale)}
  }
 }
}
