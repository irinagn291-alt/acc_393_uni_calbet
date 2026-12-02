import XCTest
final class qH8z1_26:XCTestCase {
 var app:XCUIApplication!
 override func setUpWithError() throws {continueAfterFailure=false;app=XCUIApplication();app.launchArguments=["-AppleLanguages","(en-US)","-AppleLocale","en_US","-silentQA","YES","-uniCalbet.onboardingComplete","YES"];app.launch()}
 func visible(_ e:XCUIElement){for _ in 0..<14{if e.exists && e.isHittable{return};app.swipeUp()};XCTAssertTrue(e.exists)}
 func tap(_ id:String){let b=app.buttons[id];visible(b);b.tap()}
 func snap(_ name:String){let a=XCTAttachment(screenshot:app.screenshot());a.name=name;a.lifetime = .keepAlways;add(a)}
 func back(){app.navigationBars.buttons.element(boundBy:0).tap()}
 func selectTab(_ name:String) {
  let tab=app.tabBars.buttons[name].firstMatch
  let button=tab.isHittable ? tab : app.buttons.matching(NSPredicate(format:"label == %@",name)).firstMatch
  XCTAssertTrue(button.isHittable)
  button.tap()
 }
 func question(_ answer:Int){tap("choice-\(answer)");tap("submit-answer");tap("submit-answer")}
 func test00IncorrectChapterAttempt() throws {
  tap("lesson-possession");tap("start-chapter");question(0);question(0)
  XCTAssertTrue(app.staticTexts["0 / 2"].waitForExistence(timeout:4));snap("incorrect-answer-review");tap("close-quiz");back();app.swipeDown();app.swipeDown()
  XCTAssertFalse(app.staticTexts["Completed"].exists)
 }
 func test01FullCourseCertificateAndPersistence() throws {
  snap("01-course");let lessons=[("possession",[1,2]),("xg",[0,1]),("shots",[2,0]),("press",[1,2]),("sample",[0,1]),("compare",[2,0])]
  for (id,answers) in lessons {
   tap("lesson-\(id)");if id == "possession" {snap("02-lesson")};tap("start-chapter")
   for a in answers {question(a)}
   XCTAssertTrue(app.staticTexts["2 / 2"].waitForExistence(timeout:4));tap("close-quiz");back();app.swipeDown();app.swipeDown()
  }
  selectTab("Match lab");snap("03-match-lab")
  for id in ["harbour","meadow","ridge"] {tap("case-\(id)");tap("mark-studied");back();app.swipeDown()}
  selectTab("Glossary");snap("04-glossary")
  let search=app.searchFields.firstMatch;if !search.isHittable {app.swipeDown()};XCTAssertTrue(search.waitForExistence(timeout:4));search.tap();search.typeText("PPDA");XCTAssertTrue(app.staticTexts["PPDA"].exists)
  app.terminate();app.launch()
  selectTab("Final test");tap("start-final")
  for a in [2,0,1,2,1,2,2,0,0,1,0,1] {question(a)}
  XCTAssertTrue(app.staticTexts["12 / 12"].waitForExistence(timeout:4));snap("05-final-result");tap("close-quiz")
  let field=app.textFields["certificate-name"];visible(field);field.tap();field.typeText("Alex Learner\n");app.swipeUp();tap("create-certificate");XCTAssertTrue(app.buttons["share-certificate"].exists);snap("06-certificate-ready")
  app.terminate();app.launch();selectTab("Final test");XCTAssertTrue(app.staticTexts["12 / 12"].waitForExistence(timeout:5));visible(app.textFields["certificate-name"]);XCTAssertEqual(app.textFields["certificate-name"].value as? String,"Alex Learner")
 }
 func test02WidgetsAndDeniedNotifications() throws {
  tap("learning-settings");tap("enable-reminders")
  let spring=XCUIApplication(bundleIdentifier:"com.apple.springboard")
  if spring.alerts.firstMatch.waitForExistence(timeout:4) {let deny=spring.alerts.firstMatch.buttons.allElementsBoundByIndex.first{$0.label.lowercased().hasPrefix("don")};(deny ?? spring.alerts.buttons.firstMatch).tap()}
  XCTAssertTrue(app.staticTexts["Notifications are off in system settings. The full course remains available here."].waitForExistence(timeout:4));snap("07-permission-denied")
  tap("widget-gallery");snap("08-widget-previews");app.swipeUp();snap("09-widget-large-lock")
 }
 func test03Localizations() throws {
  app.terminate()
  for (language,title) in [("de","Lies das Spiel."),("es","Lee el partido."),("it","Leggi la partita."),("pt-BR","Leia o jogo."),("el","Διάβασε τον αγώνα.")] {
   app.launchArguments=["-AppleLanguages","(\(language))","-AppleLocale",language,"-uniCalbet.onboardingComplete","YES"];app.launch();XCTAssertTrue(app.staticTexts[title].waitForExistence(timeout:5));snap("locale-\(language)");app.terminate()
  }
 }
 func test04AdaptiveLayout() throws {
  XCTAssertTrue(app.staticTexts["Read the game."].waitForExistence(timeout:5));snap("adaptive-portrait")
  XCUIDevice.shared.orientation = .landscapeLeft
  XCTAssertTrue(app.buttons["daily-lesson"].waitForExistence(timeout:4));snap("adaptive-landscape")
  tap("daily-lesson");snap("adaptive-lesson-columns")
  XCUIDevice.shared.orientation = .portrait
 }

}

final class UniCalbetLabChecks: XCTestCase {
    private let app = XCUIApplication()

    private var baseArguments: [String] {
        ["-AppleLanguages", "(en-US)", "-AppleLocale", "en_US", "-silentQA", "YES"]
    }

    override func setUpWithError() throws {
        continueAfterFailure = false
        app.launchArguments = baseArguments + ["-uniCalbet.onboardingComplete", "YES"]
        app.launch()
    }

    private func tap(_ id: String, towardsTop: Bool = false) {
        let element = app.descendants(matching: .any).matching(identifier: id).firstMatch
        for direction in [towardsTop, !towardsTop] {
            for _ in 0..<8 {
                if element.exists && element.isHittable { element.tap(); return }
                if direction { app.swipeDown() } else { app.swipeUp() }
            }
        }
        XCTFail("Could not tap \(id)")
    }

    private func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    func test00FreshProfileWithLargeText() throws {
        app.terminate()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        tap("open-match-lab")
        tap("lab-mastery")
        let empty = app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", "0 correct")).firstMatch
        XCTAssertTrue(empty.waitForExistence(timeout: 5))
        capture("empty-mastery-accessibility-text")
        app.navigationBars.buttons.firstMatch.tap()
        tap("lab-start")
        tap("lab-table", towardsTop: true)
        XCTAssertTrue(app.descendants(matching: .any)["lab-row-A1"].exists)
        capture("shot-table-accessibility-text")
    }

    func test01EqualShotCountsAndHistory() throws {
        XCTAssertTrue(app.navigationBars["Uni Calbet"].waitForExistence(timeout: 5))
        capture("editorial-entry")
        tap("open-match-lab")
        tap("lab-start")
        tap("lab-shot-B3")
        XCTAssertTrue(app.staticTexts["lab-selected-shot"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["lab-shot-note"].exists)
        let note = app.staticTexts["lab-selected-shot"]
        if !note.isHittable || note.frame.maxY > app.frame.maxY - 95 {
            let from = app.coordinate(withNormalizedOffset: CGVector(dx: 0.035, dy: 0.76))
            let to = app.coordinate(withNormalizedOffset: CGVector(dx: 0.035, dy: 0.48))
            from.press(forDuration: 0.05, thenDragTo: to, withVelocity: .slow, thenHoldForDuration: 0)
        }
        capture("editorial-action")
        tap("lab-shot-A1", towardsTop: true)
        XCTAssertTrue(app.staticTexts["lab-selected-shot"].waitForExistence(timeout: 5))
        capture("interactive-shot-map")
        tap("lab-table", towardsTop: true)
        XCTAssertTrue(app.descendants(matching: .any)["lab-row-A1"].exists)
        tap("lab-window", towardsTop: true)
        app.buttons["Minutes 1–30"].firstMatch.tap()
        XCTAssertTrue(app.descendants(matching: .any)["lab-row-A1"].exists)
        XCTAssertFalse(app.descendants(matching: .any)["lab-row-A3"].exists)
        tap("lab-normalise", towardsTop: true)
        XCTAssertTrue(app.staticTexts["lab-normalised-a"].exists)
        capture("shot-table-equal-possession")
        tap("lab-choice-a")
        tap("lab-submit")
        let wrong = app.staticTexts["Needs another look"]
        XCTAssertTrue(wrong.waitForExistence(timeout: 5))
        tap("lab-retry")
        tap("lab-choice-b")
        tap("lab-submit")
        XCTAssertTrue(app.staticTexts["Correct"].waitForExistence(timeout: 5))
        capture("editorial-result")
        tap("lab-evidence-B3")
        XCTAssertTrue(app.staticTexts["lab-selected-shot"].label.hasPrefix("B3"))
        tap("lab-history")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", "First attempt")).firstMatch.exists)
        capture("review-and-first-attempt")

        app.terminate()
        app.launch()
        tap("open-match-lab")
        tap("lab-start")
        tap("lab-history")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label BEGINSWITH %@", "First attempt")).firstMatch.exists)
    }

    func test02WeeklyBlindAndMastery() throws {
        tap("open-match-lab")
        tap("lab-mastery")
        XCTAssertTrue(app.staticTexts["First attempts by topic"].waitForExistence(timeout: 5))
        capture("topic-mastery")
        app.navigationBars.buttons.firstMatch.tap()
        tap("lab-weekly")
        XCTAssertFalse(app.staticTexts["Correct"].exists)
        XCTAssertFalse(app.staticTexts["Needs another look"].exists)
        tap("lab-choice-b")
        tap("lab-submit")
        XCTAssertFalse(app.buttons["lab-submit"].exists)
        XCTAssertFalse(app.buttons["lab-retry"].exists)
        app.navigationBars.buttons.firstMatch.tap()
        tap("lab-weekly")
        XCTAssertFalse(app.buttons["lab-submit"].exists)
    }

    func test03RequestedLocales() throws {
        app.terminate()
        for (locale, title) in [
            ("en-GB", "Shot analysis lab"), ("en-US", "Shot analysis lab"),
            ("zh-Hant", "射門分析實驗室"), ("ar-SA", "مختبر تحليل التسديدات"),
            ("de-DE", "Labor für Schussanalyse"), ("ja-JP", "シュート分析ラボ")
        ] {
            app.launchArguments = ["-AppleLanguages", "(\(locale))", "-AppleLocale", locale, "-silentQA", "YES",
                                   "-uniCalbet.onboardingComplete", "YES"]
            app.launch()
            XCTAssertTrue(app.navigationBars["Uni Calbet"].waitForExistence(timeout: 5))
            tap("open-match-lab")
            XCTAssertTrue(app.navigationBars[title].waitForExistence(timeout: 5))
            tap("lab-start")
            if locale == "de-DE" || locale == "ja-JP" {
                tap("lab-shot-B3")
                XCTAssertTrue(app.staticTexts["lab-selected-shot"].waitForExistence(timeout: 5))
            }
            capture("shot-lab-\(locale)")
            app.terminate()
        }
    }

    func test04OnboardingSkipAndRepeat() throws {
        app.terminate()
        app.launchArguments = baseArguments
        app.launch()
        tap("onboard-skip")
        XCTAssertTrue(app.buttons["open-match-lab"].waitForExistence(timeout: 5))
        app.terminate()
        app.launch()
        XCTAssertTrue(app.buttons["open-match-lab"].waitForExistence(timeout: 5))
        XCTAssertFalse(app.buttons["onboard-skip"].exists)
    }

    func test05OnboardingMorphAndEpisode() throws {
        app.terminate()
        app.launchArguments = baseArguments + ["-replayOnboardingQA"]
        app.launch()
        XCTAssertTrue(app.staticTexts["onboard-title-0"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["Uni Calbet"].exists)
        capture("onboarding-point")
        let right = app.coordinate(withNormalizedOffset: CGVector(dx: 0.79, dy: 0.4))
        let left = app.coordinate(withNormalizedOffset: CGVector(dx: 0.21, dy: 0.4))
        print("UNI_CALBET_MORPH_START \(Date().timeIntervalSince1970)")
        right.press(forDuration: 0.1, thenDragTo: left, withVelocity: .slow, thenHoldForDuration: 0.3)
        XCTAssertTrue(app.staticTexts["onboard-title-1"].waitForExistence(timeout: 5))
        capture("onboarding-xg")
        left.press(forDuration: 0.1, thenDragTo: right, withVelocity: .slow, thenHoldForDuration: 0.3)
        XCTAssertTrue(app.staticTexts["onboard-title-0"].waitForExistence(timeout: 5))
        right.press(forDuration: 0.1, thenDragTo: left, withVelocity: .slow, thenHoldForDuration: 0.3)
        right.press(forDuration: 0.1, thenDragTo: left, withVelocity: .slow, thenHoldForDuration: 0.3)
        XCTAssertTrue(app.staticTexts["onboard-title-2"].waitForExistence(timeout: 5))
        capture("onboarding-map")
        let marker = app.buttons["onboard-open-marker"]
        XCTAssertLessThanOrEqual(marker.frame.width, 56)
        tap("onboard-open-marker")
        XCTAssertTrue(app.staticTexts["lab-selected-shot"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.staticTexts["lab-selected-shot"].label.contains("B3"))
        print("UNI_CALBET_MORPH_END \(Date().timeIntervalSince1970)")
    }

    func test06OnboardingButtonsWithReducedMotion() throws {
        app.terminate()
        app.launchArguments = baseArguments + ["-replayOnboardingQA", "-forceReducedMotionQA"]
        app.launch()
        tap("onboard-next")
        XCTAssertTrue(app.staticTexts["onboard-title-1"].waitForExistence(timeout: 5))
        tap("onboard-page-0")
        XCTAssertTrue(app.staticTexts["onboard-title-0"].waitForExistence(timeout: 5))
        tap("onboard-page-2")
        XCTAssertTrue(app.staticTexts["onboard-title-2"].waitForExistence(timeout: 5))
        tap("onboard-next")
        XCTAssertTrue(app.staticTexts["lab-selected-shot"].waitForExistence(timeout: 5))
    }


    func test07BrandInSettingsAndWidgets() throws {
        tap("learning-settings", towardsTop: true)
        let settingsBrand = app.staticTexts["Uni Calbet · 1.3.0"]
        for _ in 0..<4 where !settingsBrand.exists { app.swipeUp() }
        XCTAssertTrue(settingsBrand.waitForExistence(timeout: 5))
        tap("widget-gallery", towardsTop: true)
        XCTAssertTrue(app.staticTexts.matching(identifier: "Uni Calbet").firstMatch.waitForExistence(timeout: 5))
        capture("widget-brand")
    }

}
