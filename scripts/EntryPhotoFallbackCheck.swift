import Foundation

@main
struct EntryPhotoFallbackCheck {
    static func main() throws {
        let json = """
        {"id":"story","user_id":"fixture","headline":"","category":"Story","content":"An older story",
         "created_at":"2000-01-01T00:00:00Z","image_url":"","photo_url":"https://example.com/legacy.jpg"}
        """
        var entry = try JSONDecoder().decode(Entry.self, from: Data(json.utf8))
        let legacyURL = "https://example.com/legacy.jpg"
        for newerValue in [nil, "", "   ", "file:///private/image.jpg"] as [String?] {
            entry.imageUrl = newerValue
            precondition(entry.posterImageUrl == legacyURL, "The valid legacy photo should be visible")
            precondition(entry.displayableImages.map(\.url) == [legacyURL])
        }

        entry.imageUrl = "https://example.com/newer.jpg"
        precondition(entry.posterImageUrl == entry.imageUrl, "A valid newer photo has priority")

        entry.imageUrl = nil
        entry.photoUrl = ""
        precondition(!entry.hasImages, "An entry without a valid photo should have no poster")
        print("PASS: an older photo survives an unusable replacement, and valid newer photos take priority")
    }
}
