import Contacts
import Intents
import ContactsUI
import Flutter
import Speech
import UIKit
import UserNotifications
import XCTest
@testable import Runner

class RunnerTests: XCTestCase {
  func testFrameworkDeepLinkRoutingIsDisabled() {
    XCTAssertEqual(
      Bundle.main.object(forInfoDictionaryKey: "FlutterDeepLinkingEnabled") as? Bool,
      false
    )
  }

  func testColdLaunchLinkIsReturnedOnlyOnce() throws {
    let delivery = AppleDeepLinkDelivery()
    let wrapped = try XCTUnwrap(
      URL(string: "nctalk://open?uri=https%3A%2F%2Fcloud.example.test%2Fcall%2Froom-a")
    )

    XCTAssertTrue(delivery.open(wrapped))
    XCTAssertEqual(
      delivery.takeLaunchLink()?["uri"] as? String,
      "https://cloud.example.test/call/room-a"
    )
    XCTAssertNil(delivery.takeLaunchLink())
  }

  func testWarmLinkIsEmittedAfterLaunchLinkWasTaken() throws {
    let delivery = AppleDeepLinkDelivery()
    var emitted: [[String: Any]] = []
    delivery.attach { emitted.append($0) }

    XCTAssertNil(delivery.takeLaunchLink())
    XCTAssertTrue(
      delivery.open(
        try XCTUnwrap(URL(string: "https://cloud.example.test/index.php/call/room-b"))
      )
    )

    XCTAssertEqual(emitted.count, 1)
    XCTAssertEqual(
      emitted.first?["uri"] as? String,
      "https://cloud.example.test/index.php/call/room-b"
    )
  }

  func testInvalidWrapperIsRejected() throws {
    let delivery = AppleDeepLinkDelivery()

    XCTAssertFalse(
      delivery.open(
        try XCTUnwrap(URL(string: "nctalk://open?uri=http%3A%2F%2Fexample.test%2Fcall%2Froom"))
      )
    )
    XCTAssertFalse(
      delivery.open(try XCTUnwrap(URL(string: "nctalk://other?uri=invalid")))
    )
    XCTAssertNil(delivery.takeLaunchLink())
  }

  func testUniversalLinkBrowsingActivityUsesTheExistingDelivery() throws {
    let delivery = AppleDeepLinkDelivery()
    let activity = NSUserActivity(activityType: NSUserActivityTypeBrowsingWeb)
    activity.webpageURL = try XCTUnwrap(
      URL(string: "https://cloud.example.test/index.php/call/room-a")
    )

    XCTAssertTrue(delivery.open(activity))
    XCTAssertEqual(
      delivery.takeLaunchLink()?["uri"] as? String,
      "https://cloud.example.test/index.php/call/room-a"
    )
  }

  func testUniversalLinkRejectsNonBrowsingActivity() throws {
    let delivery = AppleDeepLinkDelivery()
    let activity = NSUserActivity(activityType: "com.example.test.unrelated")
    activity.webpageURL = try XCTUnwrap(
      URL(string: "https://cloud.example.test/call/room-a")
    )

    XCTAssertFalse(delivery.open(activity))
    XCTAssertNil(delivery.takeLaunchLink())
  }

  func testUniversalLinkRejectsHttpAndUserInfo() throws {
    let delivery = AppleDeepLinkDelivery()

    XCTAssertFalse(
      delivery.open(try XCTUnwrap(URL(string: "http://cloud.example.test/call/room-a")))
    )
    XCTAssertFalse(
      delivery.open(
        try XCTUnwrap(URL(string: "https://user@cloud.example.test/call/room-a"))
      )
    )
    XCTAssertNil(delivery.takeLaunchLink())
  }

  func testContactPickerCancellationCompletesWithNil() {
    let presenter = ContactPickerPresentingViewController()
    let channel = ContactPickerChannel(presentingViewController: { presenter })
    var results: [Any?] = []

    channel.handle(
      FlutterMethodCall(methodName: "pickContact", arguments: nil),
      result: { results.append($0) }
    )
    XCTAssertTrue(presenter.lastPresented is CNContactPickerViewController)

    channel.contactPickerDidCancel(CNContactPickerViewController())

    XCTAssertEqual(results.count, 1)
    XCTAssertNil(results[0])
  }

  func testContactPickerRemovesPhotoFromBoundedVCard() throws {
    let presenter = ContactPickerPresentingViewController()
    let channel = ContactPickerChannel(presentingViewController: { presenter })
    var result: Any?
    channel.handle(
      FlutterMethodCall(methodName: "pickContact", arguments: nil),
      result: { result = $0 }
    )
    let contact = CNMutableContact()
    contact.givenName = "Alice"
    contact.familyName = "Example"
    contact.phoneNumbers = [
      CNLabeledValue(label: CNLabelPhoneNumberMobile, value: CNPhoneNumber(stringValue: "+420123456"))
    ]
    contact.imageData = Data(repeating: 0x2a, count: 1024)

    channel.contactPicker(CNContactPickerViewController(), didSelect: contact)

    let payload = try XCTUnwrap(result as? [String: Any])
    let typedData = try XCTUnwrap(payload["vcard"] as? FlutterStandardTypedData)
    let text = try XCTUnwrap(String(data: typedData.data, encoding: .utf8))
    XCTAssertTrue(text.contains("BEGIN:VCARD"))
    XCTAssertFalse(text.contains("PHOTO"))
    XCTAssertLessThanOrEqual(typedData.data.count, ContactPickerChannel.maximumVCardBytes)
  }

  func testContactPickerRejectsOversizedVCard() throws {
    let presenter = ContactPickerPresentingViewController()
    let channel = ContactPickerChannel(presentingViewController: { presenter })
    var result: Any?
    channel.handle(
      FlutterMethodCall(methodName: "pickContact", arguments: nil),
      result: { result = $0 }
    )
    let contact = CNMutableContact()
    contact.givenName = String(
      repeating: "A",
      count: ContactPickerChannel.maximumVCardBytes + 1
    )

    channel.contactPicker(CNContactPickerViewController(), didSelect: contact)

    let error = try XCTUnwrap(result as? FlutterError)
    XCTAssertEqual(error.code, "invalid_contact")
  }

  func testColdAndWarmUniversalLinksKeepArrivalOrder() throws {
    let delivery = AppleDeepLinkDelivery()
    var emitted: [String] = []
    delivery.attach { payload in
      if let uri = payload["uri"] as? String {
        emitted.append(uri)
      }
    }

    XCTAssertTrue(
      delivery.open(try XCTUnwrap(URL(string: "https://cloud.example.test/call/room-a")))
    )
    XCTAssertTrue(
      delivery.open(try XCTUnwrap(URL(string: "https://cloud.example.test/call/room-b")))
    )
    XCTAssertTrue(
      delivery.open(try XCTUnwrap(URL(string: "https://cloud.example.test/call/room-c")))
    )
    XCTAssertTrue(emitted.isEmpty)

    XCTAssertEqual(
      delivery.takeLaunchLink()?["uri"] as? String,
      "https://cloud.example.test/call/room-a"
    )
    XCTAssertEqual(
      emitted,
      [
        "https://cloud.example.test/call/room-b",
        "https://cloud.example.test/call/room-c",
      ]
    )
  }

  // MARK: - PushEnvelopeDecryptor

  private func makeTestKeyPair() throws -> (privateKey: SecKey, publicKey: SecKey) {
    let attributes: [String: Any] = [
      kSecAttrKeyType as String: kSecAttrKeyTypeRSA,
      kSecAttrKeySizeInBits as String: 2048,
    ]
    let privateKey = try XCTUnwrap(SecKeyCreateRandomKey(attributes as CFDictionary, nil))
    return (privateKey, try XCTUnwrap(SecKeyCopyPublicKey(privateKey)))
  }

  private func encrypt(
    _ plaintext: Data, with publicKey: SecKey, using algorithm: SecKeyAlgorithm = .rsaEncryptionPKCS1
  ) throws -> Data {
    try XCTUnwrap(SecKeyCreateEncryptedData(publicKey, algorithm, plaintext as CFData, nil)) as Data
  }

  func testDecryptorRecoversThePayloadEncryptedForTheOnlyCandidateKey() throws {
    let (privateKey, publicKey) = try makeTestKeyPair()
    let plaintext = Data(#"{"app":"spreed","subject":"New message"}"#.utf8)
    let ciphertext = try encrypt(plaintext, with: publicKey)

    let envelope = PushEnvelopeDecryptor.decodeWakeUpPayload(
      ciphertext: ciphertext,
      candidates: [privateKey]
    )

    XCTAssertEqual(envelope?.payload["subject"] as? String, "New message")
    XCTAssertEqual(envelope?.matchedKeyIndex, 0)
  }

  func testDecryptorRestoresChatPreviewForTheMatchingAccountWithBothPaddings() throws {
    let (generated, publicKey) = try makeTestKeyPair()
    // A freshly generated key can reject bad padding differently from a reloaded key.
    let bytes = try XCTUnwrap(SecKeyCopyExternalRepresentation(generated, nil))
    let attributes = [kSecAttrKeyType: kSecAttrKeyTypeRSA, kSecAttrKeyClass: kSecAttrKeyClassPrivate]
    let key = try XCTUnwrap(SecKeyCreateWithData(bytes, attributes as CFDictionary, nil))
    let (other, _) = try makeTestKeyPair()
    let preview = "Alex\nPříští týden"
    let plaintext = try JSONSerialization.data(withJSONObject: [
      "app": "spreed", "type": "chat", "subject": preview, "id": "room", "nid": 42,
    ])

    for algorithm: SecKeyAlgorithm in [.rsaEncryptionOAEPSHA1, .rsaEncryptionPKCS1] {
      let ciphertext = try encrypt(plaintext, with: publicKey, using: algorithm)
      let envelope = try XCTUnwrap(
        PushEnvelopeDecryptor.decodeWakeUpPayload(ciphertext: ciphertext, candidates: [other, key])
      )
      XCTAssertEqual(envelope.payload["subject"] as? String, preview)
      XCTAssertEqual(envelope.matchedKeyIndex, 1)
      XCTAssertNil(
        PushEnvelopeDecryptor.decodeWakeUpPayload(ciphertext: ciphertext, candidates: [key, key])
      )
    }
  }

  func testDecryptorReturnsNilWhenNoCandidateKeyMatches() throws {
    let (_, publicKey) = try makeTestKeyPair()
    let (wrongPrivateKey, _) = try makeTestKeyPair()
    let plaintext = Data(#"{"app":"spreed"}"#.utf8)
    let ciphertext = try encrypt(plaintext, with: publicKey)

    XCTAssertNil(
      PushEnvelopeDecryptor.decodeWakeUpPayload(
        ciphertext: ciphertext,
        candidates: [wrongPrivateKey]
      )
    )
  }

  func testDecryptorRejectsCiphertextThatDecryptsToNonJson() throws {
    let (privateKey, publicKey) = try makeTestKeyPair()
    let ciphertext = try encrypt(Data("not json".utf8), with: publicKey)

    XCTAssertNil(
      PushEnvelopeDecryptor.decodeWakeUpPayload(
        ciphertext: ciphertext,
        candidates: [privateKey]
      )
    )
  }

  func testDecryptorRejectsInputThatIsNotExactlyOneRsaBlock() throws {
    let (privateKey, _) = try makeTestKeyPair()

    for length in [0, 255, 257, 4096] {
      let ciphertext = Data(repeating: 0, count: length)
      XCTAssertNil(
        PushEnvelopeDecryptor.decodeWakeUpPayload(ciphertext: ciphertext, candidates: [privateKey])
      )
    }
  }

  func testDecryptorRejectsJsonWithoutAnAppField() throws {
    let (privateKey, publicKey) = try makeTestKeyPair()
    let plaintext = Data(#"{"subject":"New message"}"#.utf8)
    let ciphertext = try encrypt(plaintext, with: publicKey)

    XCTAssertNil(
      PushEnvelopeDecryptor.decodeWakeUpPayload(
        ciphertext: ciphertext,
        candidates: [privateKey]
      )
    )
  }

  func testAPushIsAnnouncedWhileTheAppIsOpen() throws {
    // UNNotification has no public initializer and the handler never reads it.
    let notification = try XCTUnwrap(
      (UNNotification.self as NSObject.Type).init() as? UNNotification
    )
    var answers: [UNNotificationPresentationOptions] = []

    AppDelegate().userNotificationCenter(
      UNUserNotificationCenter.current(),
      willPresent: notification
    ) { answers.append($0) }

    XCTAssertEqual(answers, [[.banner, .list, .badge, .sound]])
  }

  func testColdNotificationOpenKeepsTheDecryptingAccount() {
    let delivery = ApplePushNotificationOpenDelivery()
    var emitted: [[String: Any]] = []
    delivery.attach { emitted.append($0) }

    delivery.enqueue(accountId: "account-a", roomToken: "room-a")
    XCTAssertEqual(delivery.takeLaunchOpen()?["accountId"] as? String, "account-a")
    XCTAssertNil(delivery.takeLaunchOpen())

    delivery.enqueue(accountId: "account-b", roomToken: "room-b")
    XCTAssertEqual(emitted.first?["accountId"] as? String, "account-b")
    XCTAssertEqual(emitted.first?["roomToken"] as? String, "room-b")
  }

  func testColdNotificationActionWaitsForFlutterAndCompletesOnce() {
    var timeout: (() -> Void)?
    let delivery = ApplePushNotificationActionDelivery(
      maximumPendingActions: 16,
      completionTimeout: 20,
      schedule: { _, action in
        timeout = action
        return {}
      }
    )
    var emitted: [[String: Any]] = []
    var completions = 0

    delivery.enqueue(
      kind: "markRead",
      accountId: "account-a",
      roomToken: "room-a",
      replyText: nil,
      completion: { completions += 1 }
    )
    XCTAssertTrue(emitted.isEmpty)
    XCTAssertEqual(completions, 0)

    delivery.attach { payload, completion in
      emitted.append(payload)
      completion()
      completion()
    }
    XCTAssertTrue(emitted.isEmpty)
    XCTAssertEqual(completions, 0)

    delivery.markFlutterReady()
    delivery.markFlutterReady()
    XCTAssertEqual(emitted.first?["kind"] as? String, "markRead")
    XCTAssertEqual(emitted.first?["accountId"] as? String, "account-a")
    XCTAssertEqual(emitted.count, 1)
    XCTAssertEqual(completions, 1)
    timeout?()
    XCTAssertEqual(completions, 1)
  }

  func testNotificationActionTimesOutBeforeFlutterIsReady() {
    var timeout: (() -> Void)?
    let delivery = ApplePushNotificationActionDelivery(
      maximumPendingActions: 16,
      completionTimeout: 20,
      schedule: { _, action in
        timeout = action
        return {}
      }
    )
    var emitted = 0
    var completions = 0

    delivery.enqueue(
      kind: "markRead",
      accountId: "account-a",
      roomToken: "room-a",
      replyText: nil,
      completion: { completions += 1 }
    )
    timeout?()
    delivery.attach { _, completion in
      emitted += 1
      completion()
    }
    delivery.markFlutterReady()

    XCTAssertEqual(emitted, 0)
    XCTAssertEqual(completions, 1)
  }

  func testNotificationActionTimeoutWinsOverLateAcknowledgement() throws {
    var timeout: (() -> Void)?
    var acknowledgement: (() -> Void)?
    let delivery = ApplePushNotificationActionDelivery(
      maximumPendingActions: 16,
      completionTimeout: 20,
      schedule: { _, action in
        timeout = action
        return {}
      }
    )
    var completions = 0
    delivery.attach { _, completion in acknowledgement = completion }
    delivery.markFlutterReady()

    delivery.enqueue(
      kind: "reply",
      accountId: "account-a",
      roomToken: "room-a",
      replyText: "hello",
      completion: { completions += 1 }
    )
    timeout?()
    try XCTUnwrap(acknowledgement)()

    XCTAssertEqual(completions, 1)
  }

  func testNotificationActionAcknowledgementCancelsItsTimeout() {
    var timeout: (() -> Void)?
    var cancellations = 0
    let delivery = ApplePushNotificationActionDelivery(
      maximumPendingActions: 16,
      completionTimeout: 20,
      schedule: { _, action in
        timeout = action
        return { cancellations += 1 }
      }
    )
    var completions = 0
    delivery.attach { _, completion in completion() }
    delivery.markFlutterReady()

    delivery.enqueue(
      kind: "markRead",
      accountId: "account-a",
      roomToken: "room-a",
      replyText: nil,
      completion: { completions += 1 }
    )

    XCTAssertEqual(completions, 1)
    XCTAssertEqual(cancellations, 1)
    timeout?()
    XCTAssertEqual(completions, 1)
  }

  func testNotificationActionOverflowCompletesOnlyTheOldestAction() {
    var timeouts: [() -> Void] = []
    let delivery = ApplePushNotificationActionDelivery(
      maximumPendingActions: 2,
      completionTimeout: 20,
      schedule: { _, action in
        timeouts.append(action)
        return {}
      }
    )
    var completions = [0, 0, 0]

    for index in completions.indices {
      delivery.enqueue(
        kind: "markRead",
        accountId: "account-\(index)",
        roomToken: "room-\(index)",
        replyText: nil,
        completion: { completions[index] += 1 }
      )
    }
    XCTAssertEqual(completions, [1, 0, 0])

    delivery.attach { _, completion in completion() }
    delivery.markFlutterReady()
    XCTAssertEqual(completions, [1, 1, 1])
    timeouts.forEach { $0() }
    XCTAssertEqual(completions, [1, 1, 1])
  }

  func testNotificationRouteRoundTripIsConsumedFromTheKeychain() throws {
    let store = PushNotificationRouteStore(
      service: "com.nkshub.nextcloudtalk.tests.\(UUID().uuidString)",
      maximumEntries: 20,
      accessGroup: nil,
      useDataProtectionKeychain: false
    )
    defer { store.removeAll() }
    let identifier = UUID().uuidString
    store.remember(
      identifier: identifier,
      route: PushNotificationRouteStore.Route(
        accountId: "account-a",
        roomToken: "room-a"
      )
    )

    let route = try XCTUnwrap(store.take(identifier: identifier))
    XCTAssertEqual(route.accountId, "account-a")
    XCTAssertEqual(route.roomToken, "room-a")
    XCTAssertNil(store.take(identifier: identifier))
  }

  func testNotificationRoutesSurviveConcurrentIndependentWrites() throws {
    let store = PushNotificationRouteStore(
      service: "com.nkshub.nextcloudtalk.tests.\(UUID().uuidString)",
      maximumEntries: 8,
      accessGroup: nil,
      useDataProtectionKeychain: false
    )
    defer { store.removeAll() }
    let routes = (0..<8).map { index in
      (
        identifier: UUID().uuidString,
        accountId: "account-\(index)",
        roomToken: "room-\(index)"
      )
    }

    DispatchQueue.concurrentPerform(iterations: routes.count) { index in
      let route = routes[index]
      store.remember(
        identifier: route.identifier,
        route: PushNotificationRouteStore.Route(
          accountId: route.accountId,
          roomToken: route.roomToken
        )
      )
    }

    for route in routes {
      let stored = try XCTUnwrap(
        store.take(identifier: route.identifier)
      )
      XCTAssertEqual(stored.accountId, route.accountId)
      XCTAssertEqual(stored.roomToken, route.roomToken)
      XCTAssertNil(store.take(identifier: route.identifier))
    }
  }

  func testNotificationRouteStoreRetainsAtMostTwentyEntries() {
    let store = PushNotificationRouteStore(
      service: "com.nkshub.nextcloudtalk.tests.\(UUID().uuidString)",
      maximumEntries: 20,
      accessGroup: nil,
      useDataProtectionKeychain: false
    )
    defer { store.removeAll() }
    let identifiers = (0..<25).map { _ in UUID().uuidString }
    for (index, identifier) in identifiers.enumerated() {
      store.remember(
        identifier: identifier,
        route: PushNotificationRouteStore.Route(
          accountId: "account-\(index)",
          roomToken: "room-\(index)"
        )
      )
    }

    let retained = identifiers.compactMap {
      store.take(identifier: $0)
    }
    XCTAssertEqual(retained.count, 20)
  }

  func testNotificationRouteNamespacesDoNotShareEntries() throws {
    let first = PushNotificationRouteStore(
      service: "com.nkshub.nextcloudtalk.tests.\(UUID().uuidString)",
      maximumEntries: 1,
      accessGroup: nil,
      useDataProtectionKeychain: false
    )
    let second = PushNotificationRouteStore(
      service: "com.nkshub.nextcloudtalk.tests.\(UUID().uuidString)",
      maximumEntries: 1,
      accessGroup: nil,
      useDataProtectionKeychain: false
    )
    defer {
      first.removeAll()
      second.removeAll()
    }
    let identifier = UUID().uuidString
    first.remember(
      identifier: identifier,
      route: .init(accountId: "account-a", roomToken: "room-a")
    )
    second.remember(
      identifier: identifier,
      route: .init(accountId: "account-b", roomToken: "room-b")
    )

    XCTAssertEqual(try XCTUnwrap(first.take(identifier: identifier)).accountId, "account-a")
    XCTAssertEqual(try XCTUnwrap(second.take(identifier: identifier)).accountId, "account-b")
  }

  func testVoiceTranscriberRejectsRelativeAndEscapedFiles() throws {
    let root = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    let outside = FileManager.default.temporaryDirectory
      .appendingPathComponent("\(UUID().uuidString).m4a")
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    try Data([0x01]).write(to: outside)
    defer {
      try? FileManager.default.removeItem(at: root)
      try? FileManager.default.removeItem(at: outside)
    }
    let escaped = root.appendingPathComponent("escaped.m4a")
    try FileManager.default.createSymbolicLink(at: escaped, withDestinationURL: outside)
    let transcriber = VoiceMessageTranscriber(
      allowedRootURL: root,
      authorizationStatus: { .authorized },
      requestAuthorization: { _ in XCTFail("Permission was already decided") },
      startRecognition: { _, _, _ in
        XCTFail("Invalid files must not reach Speech")
        return {}
      }
    )

    for path in ["relative.m4a", escaped.path] {
      var received: Any?
      transcriber.handle(
        FlutterMethodCall(
          methodName: "transcribe",
          arguments: ["filePath": path]
        ),
        result: { received = $0 }
      )
      XCTAssertEqual((received as? FlutterError)?.code, "invalidFile")
    }
  }

  func testVoiceTranscriberPassesTheLocalURLAndLocaleToSpeech() throws {
    let fixture = try voiceTranscriptionFixture()
    defer { try? FileManager.default.removeItem(at: fixture.root) }
    var receivedURL: URL?
    var receivedLocale: Locale?
    var callback: VoiceMessageTranscriber.RecognitionCallback?
    let transcriber = VoiceMessageTranscriber(
      allowedRootURL: fixture.root,
      authorizationStatus: { .authorized },
      requestAuthorization: { _ in XCTFail("Permission was already decided") },
      startRecognition: { request, locale, result in
        receivedURL = request.url
        receivedLocale = locale
        callback = result
        return {}
      }
    )
    var results: [Any?] = []

    transcriber.handle(
      FlutterMethodCall(
        methodName: "transcribe",
        arguments: [
          "filePath": fixture.file.path,
          "localeIdentifier": "cs-CZ",
          "timeoutMillis": 45000,
        ]
      ),
      result: { results.append($0) }
    )

    XCTAssertEqual(receivedURL, fixture.file.resolvingSymlinksInPath())
    XCTAssertEqual(receivedLocale?.identifier, "cs-CZ")
    XCTAssertTrue(results.isEmpty)
    try XCTUnwrap(callback)("spoken words", true, nil)
    XCTAssertEqual(results.count, 1)
    XCTAssertEqual(results.first as? String, "spoken words")
  }

  func testVoiceTranscriptionRequestKeepsUpstreamOnDevicePartialFlags() throws {
    let fixture = try voiceTranscriptionFixture()
    defer { try? FileManager.default.removeItem(at: fixture.root) }

    let request = VoiceMessageTranscriber.makeOnDeviceRequest(fileURL: fixture.file)

    XCTAssertEqual(request.url, fixture.file)
    XCTAssertTrue(request.requiresOnDeviceRecognition)
    XCTAssertTrue(request.shouldReportPartialResults)
  }

  func testOnDeviceRecognizerFallsBackFromALanguageWithoutAModel() throws {
    // Czech has no on-device model on any iOS release so far; the device's
    // English must take over rather than the whole feature reporting itself
    // unavailable.
    guard let english = SFSpeechRecognizer(locale: Locale(identifier: "en-US")),
          english.supportsOnDeviceRecognition
    else {
      throw XCTSkip("this host has no on-device English model")
    }
    let recognizer = VoiceMessageTranscriber.onDeviceRecognizer(
      preferring: Locale(identifier: "cs")
    )
    XCTAssertNotNil(recognizer)
    XCTAssertTrue(recognizer?.supportsOnDeviceRecognition ?? false)
    XCTAssertNotEqual(recognizer?.locale.identifier, "cs")
  }

  func testVoiceTranscriberMapsDeniedRestrictedAndUnavailable() throws {
    let fixture = try voiceTranscriptionFixture()
    defer { try? FileManager.default.removeItem(at: fixture.root) }

    for (status, code) in [
      (SFSpeechRecognizerAuthorizationStatus.denied, "denied"),
      (SFSpeechRecognizerAuthorizationStatus.restricted, "restricted"),
    ] {
      let transcriber = VoiceMessageTranscriber(
        allowedRootURL: fixture.root,
        authorizationStatus: { status },
        requestAuthorization: { _ in XCTFail("Permission was already decided") }
      )
      var received: Any?
      transcriber.handle(
        FlutterMethodCall(
          methodName: "transcribe",
          arguments: ["filePath": fixture.file.path]
        ),
        result: { received = $0 }
      )
      XCTAssertEqual((received as? FlutterError)?.code, code)
    }

    let unavailable = VoiceMessageTranscriber(
      allowedRootURL: fixture.root,
      authorizationStatus: { .authorized },
      requestAuthorization: { _ in XCTFail("Permission was already decided") },
      startRecognition: { _, _, _ in
        throw VoiceMessageTranscriber.StartError.unavailable
      }
    )
    var unavailableResult: Any?
    unavailable.handle(
      FlutterMethodCall(
        methodName: "transcribe",
        arguments: ["filePath": fixture.file.path]
      ),
      result: { unavailableResult = $0 }
    )
    XCTAssertEqual((unavailableResult as? FlutterError)?.code, "unavailable")
  }

  func testVoiceTranscriberSupersedesAndIgnoresTheOldCallback() throws {
    let fixture = try voiceTranscriptionFixture()
    defer { try? FileManager.default.removeItem(at: fixture.root) }
    var callbacks: [VoiceMessageTranscriber.RecognitionCallback] = []
    var cancellations = 0
    let transcriber = VoiceMessageTranscriber(
      allowedRootURL: fixture.root,
      authorizationStatus: { .authorized },
      requestAuthorization: { _ in XCTFail("Permission was already decided") },
      startRecognition: { _, _, callback in
        callbacks.append(callback)
        return { cancellations += 1 }
      }
    )
    var first: [Any?] = []
    var second: [Any?] = []

    transcriber.handle(
      FlutterMethodCall(
        methodName: "transcribe",
        arguments: ["filePath": fixture.file.path]
      ),
      result: { first.append($0) }
    )
    transcriber.handle(
      FlutterMethodCall(
        methodName: "transcribe",
        arguments: ["filePath": fixture.file.path]
      ),
      result: { second.append($0) }
    )

    XCTAssertEqual((first.first as? FlutterError)?.code, "cancelled")
    XCTAssertEqual(cancellations, 1)
    callbacks[0]("stale", true, nil)
    XCTAssertTrue(second.isEmpty)
    callbacks[1]("current", true, nil)
    XCTAssertEqual(second.count, 1)
    XCTAssertEqual(second.first as? String, "current")
  }

  func testVoiceTranscriberCancelDisposeAndTimeoutCompleteOnce() throws {
    let fixture = try voiceTranscriptionFixture()
    defer { try? FileManager.default.removeItem(at: fixture.root) }
    var callbacks: [VoiceMessageTranscriber.RecognitionCallback] = []
    var timeouts: [() -> Void] = []
    var cancellations = 0
    let transcriber = VoiceMessageTranscriber(
      allowedRootURL: fixture.root,
      authorizationStatus: { .authorized },
      requestAuthorization: { _ in XCTFail("Permission was already decided") },
      startRecognition: { _, _, callback in
        callbacks.append(callback)
        return { cancellations += 1 }
      },
      schedule: { _, action in
        timeouts.append(action)
        return {}
      }
    )

    var cancelled: [Any?] = []
    transcriber.handle(
      FlutterMethodCall(
        methodName: "transcribe",
        arguments: ["filePath": fixture.file.path]
      ),
      result: { cancelled.append($0) }
    )
    transcriber.handle(
      FlutterMethodCall(methodName: "cancel", arguments: nil),
      result: { _ in }
    )
    callbacks[0]("late", true, nil)
    XCTAssertEqual(cancelled.count, 1)
    XCTAssertEqual((cancelled.first as? FlutterError)?.code, "cancelled")

    var timedOut: [Any?] = []
    transcriber.handle(
      FlutterMethodCall(
        methodName: "transcribe",
        arguments: ["filePath": fixture.file.path]
      ),
      result: { timedOut.append($0) }
    )
    timeouts.last?()
    callbacks[1]("late", true, nil)
    XCTAssertEqual(timedOut.count, 1)
    XCTAssertEqual((timedOut.first as? FlutterError)?.code, "failed")

    var disposed: [Any?] = []
    transcriber.handle(
      FlutterMethodCall(
        methodName: "transcribe",
        arguments: ["filePath": fixture.file.path]
      ),
      result: { disposed.append($0) }
    )
    transcriber.handle(
      FlutterMethodCall(methodName: "dispose", arguments: nil),
      result: { _ in }
    )
    callbacks[2]("late", true, nil)
    XCTAssertEqual(disposed.count, 1)
    XCTAssertEqual((disposed.first as? FlutterError)?.code, "cancelled")
    XCTAssertEqual(cancellations, 3)

    var afterDispose: [Any?] = []
    transcriber.handle(
      FlutterMethodCall(
        methodName: "transcribe",
        arguments: ["filePath": fixture.file.path]
      ),
      result: { afterDispose.append($0) }
    )
    callbacks[3]("new wrapper generation", true, nil)
    XCTAssertEqual(afterDispose.first as? String, "new wrapper generation")
  }

  private func voiceTranscriptionFixture() throws -> (root: URL, file: URL) {
    let root = FileManager.default.temporaryDirectory
      .appendingPathComponent(UUID().uuidString, isDirectory: true)
    try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
    let file = root.appendingPathComponent("message.m4a")
    try Data([0x00, 0x01]).write(to: file)
    return (root, file)
  }

}

private final class ContactPickerPresentingViewController: UIViewController {
  var lastPresented: UIViewController?

  override func present(
    _ viewControllerToPresent: UIViewController,
    animated flag: Bool,
    completion: (() -> Void)? = nil
  ) {
    lastPresented = viewControllerToPresent
    completion?()
  }
}

/// The identity the Notification Service Extension puts on a banner.
///
/// Run here rather than in the extension because an extension has no test
/// target; the store and the intent both live in a file compiled into both, so
/// what runs here is what the extension runs.
final class ConversationIdentityTests: XCTestCase {
  private let store = ConversationIdentityStore(
    service: "com.nkshub.nextcloudtalk.room-identity.tests",
    maximumEntries: 3,
    accessGroup: nil
  )

  override func setUp() {
    super.setUp()
    store.removeAll()
  }

  override func tearDown() {
    store.removeAll()
    super.tearDown()
  }

  func testARememberedRoomIsReadBackByAccountAndToken() {
    XCTAssertTrue(store.remember(accountId: "a", roomToken: "hqowhbbz", displayName: "Tym NKS"))
    XCTAssertEqual(store.displayName(accountId: "a", roomToken: "hqowhbbz"), "Tym NKS")
  }

  func testTwoAccountsKeepTheirOwnIdentityForTheSameRoomToken() {
    let avatar = Data([137, 80, 78, 71])
    store.remember(accountId: "a", roomToken: "shared", displayName: "On A", avatarPng: avatar)
    store.remember(accountId: "b", roomToken: "shared", displayName: "On B")
    XCTAssertEqual(store.identity(accountId: "a", roomToken: "shared")?.avatar, avatar)
    XCTAssertNil(store.identity(accountId: "b", roomToken: "shared")?.avatar)
    XCTAssertEqual(store.displayName(accountId: "a", roomToken: "shared"), "On A")
    XCTAssertEqual(store.displayName(accountId: "b", roomToken: "shared"), "On B")
  }

  func testReadingDoesNotConsume() {
    store.remember(accountId: "a", roomToken: "t", displayName: "Room")
    XCTAssertEqual(store.displayName(accountId: "a", roomToken: "t"), "Room")
    XCTAssertEqual(store.displayName(accountId: "a", roomToken: "t"), "Room")
  }

  func testAnUnknownRoomHasNoName() {
    XCTAssertNil(store.displayName(accountId: "a", roomToken: "never-seen"))
  }

  func testForgettingRemovesOnlyThatRoom() {
    store.remember(accountId: "a", roomToken: "one", displayName: "One")
    store.remember(accountId: "a", roomToken: "two", displayName: "Two")
    store.forget(accountId: "a", roomToken: "one")
    XCTAssertNil(store.displayName(accountId: "a", roomToken: "one"))
    XCTAssertEqual(store.displayName(accountId: "a", roomToken: "two"), "Two")
  }

  func testEmptyValuesAreRefusedRatherThanStored() {
    XCTAssertFalse(store.remember(accountId: "", roomToken: "t", displayName: "R"))
    XCTAssertFalse(store.remember(accountId: "a", roomToken: "", displayName: "R"))
    XCTAssertFalse(store.remember(accountId: "a", roomToken: "t", displayName: ""))
    XCTAssertNil(store.displayName(accountId: "a", roomToken: "t"))
  }

  /// The store is bounded, so a long-lived install cannot fill the Keychain.
  func testTheStoreStaysWithinItsBound() {
    for index in 0..<8 {
      store.remember(accountId: "a", roomToken: "t\(index)", displayName: "R\(index)")
    }
    let remaining = (0..<8).filter {
      store.displayName(accountId: "a", roomToken: "t\($0)") != nil
    }
    XCTAssertLessThanOrEqual(remaining.count, 3)
    XCTAssertFalse(remaining.isEmpty)
  }

  /// The part that fails silently: `updating(from:)` throws when iOS does not
  /// consider the intent a message, and the extension would then quietly ship
  /// an ordinary banner forever. Accepting the intent is therefore the whole
  /// contract this can check.
  ///
  /// Measured on iPhone 16 Pro Max / iOS 18.6: what comes back carries the
  /// attribution INTERNALLY. `userInfo` is empty, the title is untouched and
  /// the thread identifier is not the conversation - an earlier version of this
  /// test asserted one of those and failed while the feature worked. What the
  /// banner then looks like is not readable from the content object at all; it
  /// takes a real push to see.
  func testIOSAcceptsTheIntentAndKeepsTheMessage() throws {
    let content = UNMutableNotificationContent()
    content.title = "OwnTalk"
    content.body = "Ahoj"

    let updated = try XCTUnwrap(
      communicationNotification(
        from: content,
        conversationIdentifier: "a|hqowhbbz",
        displayName: "Tym NKS",
        donate: false
      ),
      "iOS refused the intent, so no notification would ever be attributed"
    )

    XCTAssertEqual(updated.body, "Ahoj", "the message text must survive")
    XCTAssertFalse(updated === content, "the update is a copy, not an edit")
  }

  func testAnEmptyNameIsNotWorthAnIntent() {
    XCTAssertNil(
      communicationNotification(
        from: UNMutableNotificationContent(),
        conversationIdentifier: "a|t",
        displayName: "",
        donate: false
      )
    )
  }
}
