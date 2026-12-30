import XCTest
import AVFoundation
import StoreKitTest
@testable import CoinBriefAI

final class ReleaseTests: XCTestCase {
    @MainActor
    func testSpeechAudio() async throws {
        let utterance = try XCTUnwrap(ArticleReader.utterance("Welcome to the morning briefing.", language: "en"))
        let synth = AVSpeechSynthesizer()
        let audio = expectation(description: "Speech engine produces non-silent samples")
        audio.assertForOverFulfill = false
        synth.write(utterance, toBufferCallback: Self.audioCheck(audio))
        await fulfillment(of: [audio], timeout: 30)
        synth.stopSpeaking(at: .immediate)
    }

    private nonisolated static func audioCheck(_ expectation: XCTestExpectation) -> @Sendable (AVAudioBuffer) -> Void {
        { buffer in
            guard let pcm = buffer as? AVAudioPCMBuffer, pcm.frameLength > 0 else { return }
            let count = Int(pcm.frameLength)
            if let channel = pcm.floatChannelData?[0],
               UnsafeBufferPointer(start: channel, count: count).contains(where: { abs($0) > 0.001 }) {
                expectation.fulfill()
            } else if let channel = pcm.int16ChannelData?[0],
                      UnsafeBufferPointer(start: channel, count: count).contains(where: { $0.magnitude > 32 }) {
                expectation.fulfill()
            }
        }
    }

    @MainActor
    func testIncompleteTransactionsNeverUnlockPro() async {
        for (failure, message) in [(SubscriptionError.purchaseCancelled, "Purchase cancelled."),
                                   (.purchasePending, "Purchase is pending approval."),
                                   (.failedVerification, "Purchase could not be completed.")] {
            let paywall = PaywallViewModel()
            paywall.configure(subscriptionService: FailedStore(error: failure))
            await paywall.purchase("com.coinbriefai.pro.monthly")
            XCTAssertFalse(paywall.entitlement.isActive)
            XCTAssertFalse(paywall.isWorking)
            XCTAssertEqual(paywall.statusMessage, L(message))
            await paywall.restore()
            XCTAssertEqual(paywall.statusMessage, L("Restore failed."))
            XCTAssertFalse(paywall.entitlement.isActive)
        }
    }

    @MainActor
    func testShortcutRouting() async throws {
        let defaults = UserDefaults.standard
        let tab = defaults.string(forKey: "readerTab")
        let edition = defaults.string(forKey: "requestedEdition")
        defer {
            defaults.set(tab, forKey: "readerTab")
            defaults.set(edition, forKey: "requestedEdition")
        }
        _ = try await OpenSourcesIntent().perform()
        XCTAssertEqual(defaults.string(forKey: "readerTab"), "sources")
        _ = try await OpenBriefingIntent(edition: .evening).perform()
        XCTAssertEqual(defaults.string(forKey: "readerTab"), "briefing")
        XCTAssertEqual(defaults.string(forKey: "requestedEdition"), "evening")
    }

    func testLanguageSelectionAndCoverage() {
        XCTAssertEqual(LocalCopy.resolve(["zh-TW"]), "zh-Hant")
        XCTAssertEqual(LocalCopy.resolve(["zh-CN"]), "zh-Hans")
        XCTAssertEqual(LocalCopy.resolve(["pt-PT"]), "pt-PT")
        XCTAssertEqual(LocalCopy.resolve(["pt-BR"]), "pt-BR")
        XCTAssertEqual(LocalCopy.resolve(["no-NO"]), "nb")
        XCTAssertEqual(LocalCopy.resolve(["fi", "ar-EG"]), "fi")
        XCTAssertEqual(LocalCopy.resolve(["is-IS"]), "en")
        XCTAssertEqual(Set(LocalCopy.languages.filter(LocalCopy.isRTL)), ["ar","he","ur"])
        XCTAssertEqual(LocalCopy.languages.count, 45)
        let keys = Set(LocalCopy.table["en", default: [:]].keys)
        XCTAssertGreaterThan(keys.count, 200)
        for code in LocalCopy.languages {
            XCTAssertEqual(LocalCopy.resolve([code]), code)
            let translations = LocalCopy.table[code, default: [:]]
            XCTAssertEqual(Set(translations.keys), keys, code)
            XCTAssertFalse(translations.values.contains(where: { $0.isEmpty }), code)
        }
    }

    @MainActor
    func testVoiceSelection() {
        XCTAssertEqual(ArticleReader.language(for: "Hello", override: "ja"), "ja")
        XCTAssertEqual(ArticleReader.language(for: "This is a detailed report about the latest developments in computer science.", override: ""), "en")
        let reader = ArticleReader()
        XCTAssertFalse(reader.start("", id: UUID(), language: "en"))
        reader.stop()
        XCTAssertNil(reader.active)
    }

    func testLocalStoreSubscriptions() async throws {
        let session = try SKTestSession(configurationFileNamed: "CoinBriefAI")
        session.resetToDefaultState()
        session.disableDialogs = true
        session.clearTransactions()
        defer { session.clearTransactions() }
        let service = StoreKitSubscriptionService()
        var products = try await service.products()
        for _ in 0..<5 where products.count != 2 {
            try await Task.sleep(for: .seconds(1))
            products = try await service.products()
        }
        XCTAssertEqual(products.map(\.id), ["com.coinbriefai.pro.monthly", "com.coinbriefai.pro.annual"])
        for product in products {
            let result = try await service.purchase(productID: product.id)
            XCTAssertTrue(result.isActive)
            let active = await service.currentEntitlement()
            XCTAssertTrue(active.capabilities.contains(.customSources))
            try session.expireSubscription(productIdentifier: product.id)
            var expired = await service.currentEntitlement()
            for _ in 0..<10 where expired.isActive {
                try await Task.sleep(for: .milliseconds(250))
                expired = await service.currentEntitlement()
            }
            XCTAssertFalse(expired.isActive)
            session.clearTransactions()
        }
        do {
            _ = try await service.purchase(productID: "unknown")
            XCTFail("Unexpected product accepted")
        } catch SubscriptionError.productUnavailable {}
    }
}

private struct FailedStore: SubscriptionServicing {
    let error: SubscriptionError
    func products() async throws -> [SubscriptionProduct] { [] }
    func currentEntitlement() async -> SubscriptionEntitlement { .free }
    func purchase(productID: String) async throws -> SubscriptionEntitlement { throw error }
    func restorePurchases() async throws -> SubscriptionEntitlement { throw error }
}
