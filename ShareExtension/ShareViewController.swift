import UIKit
import UniformTypeIdentifiers

final class ShareViewController: UIViewController {
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        Task { await forward() }
    }

    private func forward() async {
        defer { extensionContext?.completeRequest(returningItems: nil) }
        guard let item = extensionContext?.inputItems.first as? NSExtensionItem,
              let provider = item.attachments?.first else { return }
        guard let shared = await sharedURL(from: provider) else { return }
        var parts = URLComponents(string: "samaan://import")
        parts?.queryItems = [URLQueryItem(name: "url", value: shared.absoluteString)]
        guard let open = parts?.url else { return }
        openHost(open)
    }

    private func sharedURL(from provider: NSItemProvider) async -> URL? {
        if provider.hasItemConformingToTypeIdentifier(UTType.url.identifier),
           let item = try? await provider.loadItem(forTypeIdentifier: UTType.url.identifier),
           let url = Self.httpURL(from: item) {
            return url
        }
        if provider.hasItemConformingToTypeIdentifier(UTType.plainText.identifier),
           let item = try? await provider.loadItem(forTypeIdentifier: UTType.plainText.identifier),
           let url = Self.httpURL(from: item) {
            return url
        }
        // Movie files are handled in a later task. A movie-only share completes without opening.
        return nil
    }

    private static func httpURL(from item: NSSecureCoding) -> URL? {
        let raw: String?
        switch item {
        case let url as URL:
            raw = url.absoluteString
        case let text as String:
            raw = text.trimmingCharacters(in: .whitespacesAndNewlines)
        case let data as Data:
            raw = String(data: data, encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines)
        default:
            raw = nil
        }
        guard let raw, let url = URL(string: raw),
              let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http",
              url.host != nil else { return nil }
        return url
    }

    /// Share extensions cannot use `UIApplication.shared`, and `extensionContext.open`
    /// is not reliable for this extension point. Walk the responder chain and use
    /// the non-deprecated open call so the host app comes forward.
    private func openHost(_ url: URL) {
        var responder: UIResponder? = self
        while let current = responder {
            if let application = current as? UIApplication {
                application.open(url, options: [:], completionHandler: nil)
                return
            }
            responder = current.next
        }
    }
}
