import Foundation
import Testing

/// Safari can hand the share sheet two URLs for one page. The extension
/// activation rule has to keep Samaan visible in that case.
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

        if let predicate = rule as? String {
            #expect(predicate.contains("public.url"))
            #expect(predicate.contains("@count >= 1") || predicate.contains("@count > 0"))
            #expect(!predicate.contains("@count == 1"))
            return
        }

        let dictionary = try #require(rule as? [String: Any])
        let maxURLs = try #require(dictionary["NSExtensionActivationSupportsWebURLWithMaxCount"] as? Int)
        #expect(maxURLs >= 2)
        #expect(dictionary["NSExtensionActivationSupportsMovieWithMaxCount"] == nil)
    }
}
