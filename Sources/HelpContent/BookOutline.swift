/// The contents of the `book.json` file of a help book.
struct BookOutline: Decodable {
    static let fileName = "book.json"

    let title: String
    let introduction: String
    let sections: [BookSection]
}
