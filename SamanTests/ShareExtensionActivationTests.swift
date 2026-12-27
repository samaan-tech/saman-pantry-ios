import Foundation
import Testing

/// Safari can hand the share sheet two URLs for one page, plus extra
/// attachments such as text. The extension activation rule has to keep
/// Samaan visible in that case.
struct ShareExtensionActivationTests {
    private func activationRule() throws -> Any {
        let file = URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("ShareExtension/Info.plist")
        let data = try Data(contentsOf: file)
        let plist = try #require(
            PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any]
        )
        let extensionDict = try #require(plist["NSExtension"] as? [String: Any])
        #expect(extensionDict["NSExtensionPointIdentifier"] as? String == "com.apple.share-services")
        let attributes = try #require(extensionDict["NSExtensionAttributes"] as? [String: Any])
        return try #require(attributes["NSExtensionActivationRule"])
    }

    @Test func safariShareWithTwoURLsStillActivates() throws {
        let rule = try activationRule()
        #expect((rule as? String) != "TRUEPREDICATE")

        let predicate = try #require(rule as? String)
        let compact = predicate.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        #expect(compact.contains("public.url"))
        #expect(compact.contains("@count >= 1") || compact.contains("@count > 0"))
        #expect(!compact.contains("@count == 1"))
        #expect(!compact.contains("TRUEPREDICATE"))
    }
}
