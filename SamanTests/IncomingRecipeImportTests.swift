import Foundation
import Testing
@testable import Saman

struct IncomingRecipeImportTests {
    @Test func parsesSharedHttpsLink() throws {
        let url = try #require(URL(string: "samaan://import?url=https://www.tiktok.com/@cook/video/1"))
        let parsed = IncomingRecipeImport.parse(url)
        #expect(parsed == .link(try #require(URL(string: "https://www.tiktok.com/@cook/video/1"))))
    }

    @Test func rejectsAuthCallbackAndFamilyJoin() {
        #expect(IncomingRecipeImport.parse(URL(string: "samaan://auth-callback")!) == nil)
        #expect(IncomingRecipeImport.parse(URL(string: "https://www.samanpantry.com/join/ABCD1234")!) == nil)
    }

    @Test func rejectsNonHttpImportAndKeepsMoviePathInsideAppGroup() throws {
        #expect(IncomingRecipeImport.parse(URL(string: "samaan://import?url=file:///tmp/a.mp4")!) == nil)
        let movie = try #require(URL(string: "samaan://import?movie=Imports/clip.mp4"))
        #expect(IncomingRecipeImport.parse(movie) == .movie(path: "Imports/clip.mp4"))
        #expect(IncomingRecipeImport.parse(URL(string: "samaan://import?movie=../secret.mp4")!) == nil)
    }
}
