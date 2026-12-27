import UIKit
import UniformTypeIdentifiers

final class ShareViewController: UIViewController {
    private let statusLabel = UILabel()
    private let detailLabel = UILabel()
    private let doneButton = UIButton(type: .system)
    private var didStart = false

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor(red: 0.988, green: 0.973, blue: 0.933, alpha: 1)
        configureChrome()
        showStatus("Opening Samaan…", detail: nil, showsDone: false)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        guard !didStart else { return }
        didStart = true
        Task { await forward() }
    }

    private func forward() async {
        guard let shared = await lastSharedURL() else {
            showStatus(
                "Samaan needs a recipe link.",
                detail: "Share a webpage or a link, then try again.",
                showsDone: true
            )
            return
        }

        var parts = URLComponents(string: "samaan://import")
        parts?.queryItems = [URLQueryItem(name: "url", value: shared.absoluteString)]
        guard let open = parts?.url else {
            showStatus(
                "Couldn't open that link.",
                detail: shared.absoluteString,
                showsDone: true
            )
            return
        }

        // TestFlight builds tear the extension down as soon as completeRequest
        // runs. Wait until the host app actually opens, or the share dies here.
        let opened = await openHost(open)
        if opened {
            extensionContext?.completeRequest(returningItems: nil)
            return
        }

        showStatus(
            "Open Samaan Pantry to import this recipe.",
            detail: shared.absoluteString,
            showsDone: true
        )
    }

    /// Safari can attach more than one URL for a single page share, including
    /// a redirect source such as hersheyland.com beside www.hersheyland.com.
    /// Prefer the last http(s) URL so the destination page wins.
    private func lastSharedURL() async -> URL? {
        let items = (extensionContext?.inputItems as? [NSExtensionItem]) ?? []
        var found: URL?
        for item in items {
            for provider in item.attachments ?? [] {
                if let url = await sharedURL(from: provider) {
                    found = url
                }
            }
        }
        return found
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
        guard let raw, !raw.isEmpty else { return nil }
        if let url = parseHTTP(raw) { return url }
        return firstHTTPURL(in: raw)
    }

    private static func parseHTTP(_ raw: String) -> URL? {
        guard let url = URL(string: raw),
              let scheme = url.scheme?.lowercased(),
              scheme == "https" || scheme == "http",
              url.host != nil else { return nil }
        return url
    }

    private static func firstHTTPURL(in text: String) -> URL? {
        guard let detector = try? NSDataDetector(types: NSTextCheckingResult.CheckingType.link.rawValue) else {
            return nil
        }
        let range = NSRange(text.startIndex..<text.endIndex, in: text)
        for match in detector.matches(in: text, options: [], range: range) {
            if let url = match.url, parseHTTP(url.absoluteString) != nil {
                return url
            }
        }
        return nil
    }

    /// Share extensions cannot use `UIApplication.shared`, and `extensionContext.open`
    /// is not reliable for this extension point. Walk the responder chain and use
    /// the non-deprecated open call so the host app comes forward.
    private func openHost(_ url: URL) async -> Bool {
        await withCheckedContinuation { continuation in
            let finish = OpenHostFinish(continuation)
            var responder: UIResponder? = self
            while let current = responder {
                if let application = current as? UIApplication {
                    application.open(url, options: [:]) { success in
                        finish.resume(success)
                    }
                    finish.scheduleTimeout()
                    return
                }
                responder = current.next
            }
            if let context = extensionContext {
                context.open(url) { success in
                    finish.resume(success)
                }
                finish.scheduleTimeout()
                return
            }
            finish.resume(false)
        }
    }

    private func configureChrome() {
        statusLabel.font = .preferredFont(forTextStyle: .headline)
        statusLabel.textColor = UIColor(red: 0.173, green: 0.165, blue: 0.141, alpha: 1)
        statusLabel.textAlignment = .center
        statusLabel.numberOfLines = 0

        detailLabel.font = .preferredFont(forTextStyle: .footnote)
        detailLabel.textColor = UIColor(red: 0.365, green: 0.329, blue: 0.282, alpha: 1)
        detailLabel.textAlignment = .center
        detailLabel.numberOfLines = 0

        doneButton.setTitle("Done", for: .normal)
        doneButton.titleLabel?.font = .preferredFont(forTextStyle: .headline)
        doneButton.addTarget(self, action: #selector(doneTapped), for: .touchUpInside)
        doneButton.isHidden = true

        let stack = UIStackView(arrangedSubviews: [statusLabel, detailLabel, doneButton])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: view.layoutMarginsGuide.leadingAnchor),
            stack.trailingAnchor.constraint(equalTo: view.layoutMarginsGuide.trailingAnchor),
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
        ])
    }

    private func showStatus(_ status: String, detail: String?, showsDone: Bool) {
        statusLabel.text = status
        detailLabel.text = detail
        detailLabel.isHidden = detail == nil
        doneButton.isHidden = !showsDone
    }

    @objc private func doneTapped() {
        extensionContext?.completeRequest(returningItems: nil)
    }
}

/// Resumes the open-host continuation once. TestFlight sometimes never calls
/// the open completion handler, so a timeout keeps the share sheet from hanging.
private final class OpenHostFinish: @unchecked Sendable {
    private let lock = NSLock()
    private var resumed = false
    private let continuation: CheckedContinuation<Bool, Never>

    init(_ continuation: CheckedContinuation<Bool, Never>) {
        self.continuation = continuation
    }

    func resume(_ success: Bool) {
        lock.lock()
        defer { lock.unlock() }
        guard !resumed else { return }
        resumed = true
        continuation.resume(returning: success)
    }

    func scheduleTimeout() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            self.resume(false)
        }
    }
}
