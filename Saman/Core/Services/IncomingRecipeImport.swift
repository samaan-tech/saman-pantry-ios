import Foundation

nonisolated enum IncomingRecipeImport: Equatable {
    case link(URL)
    case movie(path: String)

    static func parse(_ url: URL) -> IncomingRecipeImport? {
        guard url.scheme?.lowercased() == "samaan", url.host?.lowercased() == "import" else { return nil }
        guard let parts = URLComponents(url: url, resolvingAgainstBaseURL: false) else { return nil }
        let items = parts.queryItems ?? []
        if let raw = items.first(where: { $0.name == "url" })?.value,
           let link = URL(string: raw),
           let scheme = link.scheme?.lowercased(),
           scheme == "https" || scheme == "http",
           link.host != nil {
            return .link(link)
        }
        if let raw = items.first(where: { $0.name == "movie" })?.value {
            let path = raw.removingPercentEncoding ?? raw
            guard path.hasPrefix("Imports/"),
                  !path.contains(".."),
                  !path.hasPrefix("/"),
                  path.split(separator: "/").count == 2 else { return nil }
            return .movie(path: path)
        }
        return nil
    }
}
