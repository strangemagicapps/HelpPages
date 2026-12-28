import Foundation
import HelpContent
import Testing

@Suite struct HelpPageTests {
    private static func page(_ name: String) throws -> HelpPage {
        HelpPage(markdown: try Fixtures.page(name))
    }

    private static func plain(_ text: AttributedString) -> String {
        String(text.characters)
    }

    /// A paragraph with no inline styles.
    private static func paragraph(_ text: String) -> HelpBlock {
        .paragraph(AttributedString(text))
    }

    @Test func `headings have a level and a different anchor each`() throws {
        let headings = try Self.page("headings").blocks.compactMap { block -> HelpHeading? in
            if case .heading(let heading) = block { heading } else { nil }
        }

        #expect(headings.map(\.level) == [1, 2, 2, 2, 2])
        #expect(headings.map(\.anchor) == ["clean-the-lens", "dont-use-soap", "clean-the-lens-2", "café-bar-2", "section"])
        #expect(Self.plain(try #require(headings.first).text) == "Clean the Lens")
        #expect(headings.first?.text.runs.last?.inlinePresentationIntent == .emphasized)
    }

    @Test func `the ID of a heading is its anchor, and is not in its text`() throws {
        let page = try Self.page("heading-ids")
        let headings = page.blocks.compactMap { block -> HelpHeading? in
            if case .heading(let heading) = block { heading } else { nil }
        }

        #expect(headings.map { Self.plain($0.text) } == [
            "Changer la vitesse", "Change the Speed", "Stop", "Arrêt", "See the lens",
            // These have no ID: code font, incorrect characters, an inline
            // style, and no words before the ID.
            "Read {#code}", "Wrong {#Not_An_ID}", "Slow {#slow}", "{#alone}",
            "Fast", "Quiet", "Stop Again", "Halt",
        ])
        #expect(headings.map(\.anchor) == [
            // An anchor from the words is not the same as an ID.
            "change-the-speed", "change-the-speed-2", "stop", "halt", "lens",
            "read-code", "wrong-not-an-id", "slow-slow", "alone",
            // A space before the ID is not necessary.
            "fast",
            // The ID `quiet` comes later in the page, in a quotation.
            "quiet-2",
            // An ID that repeats gets no number.
            "stop",
            "halt-3",
        ])
        #expect(headings[4].text.runs.contains { $0.link == URL(string: "help:lens") })
    }

    @Test func `an anchor is not the same as an ID in a later block of any level`() throws {
        let anchors = try Self.page("heading-ids").anchors

        // The quotation has "Halt" and the ID `quiet`. The list has "Quiet".
        #expect(anchors.suffix(4) == ["halt-2", "quiet", "quiet-3", "halt-3"])
    }

    @Test func `paragraphs keep their inline styles and line breaks`() throws {
        let blocks = try Self.page("paragraphs").blocks
        try #require(blocks.count == 2)
        guard case .paragraph(let first) = blocks[0], case .paragraph(let second) = blocks[1] else {
            Issue.record("Not two paragraphs: \(blocks)")
            return
        }

        #expect(Self.plain(first) == "Push the green button, then read ready now.")
        let styles = first.runs.compactMap { run in
            run.inlinePresentationIntent.map { (Self.plain(AttributedString(first[run.range])), $0) }
        }
        #expect(styles.contains { $0 == ("green", .stronglyEmphasized) })
        #expect(styles.contains { $0 == ("ready", .code) })
        #expect(styles.contains { $0 == ("now", .emphasized) })
        #expect(Self.plain(second) == "The lamp stops turns.\nIt is bright.")
    }

    @Test func `an item of a bulleted list can have more blocks and a list`() throws {
        #expect(try Self.page("bulleted-list").blocks == [
            .bulletedList(items: [
                [Self.paragraph("Cloth")],
                [
                    Self.paragraph("Water"),
                    Self.paragraph("Use cold water."),
                    .numberedList(start: 1, items: [[Self.paragraph("Fill")], [Self.paragraph("Pour")]]),
                ],
            ]),
        ])
    }

    @Test func `a numbered list keeps its first number`() throws {
        #expect(try Self.page("numbered-list").blocks == [
            .numberedList(start: 3, items: [[Self.paragraph("Third")], [Self.paragraph("Fourth")]]),
        ])
    }

    @Test func `a table keeps its alignments, empty cells and empty rows`() throws {
        guard case .table(let table) = try Self.page("table").blocks.first else {
            Issue.record("No table")
            return
        }

        #expect(table.alignments == [.leading, .center, .trailing])
        #expect(table.header.map(Self.plain) == ["Light", "Time", "Place"])
        #expect(table.rows.map { $0.map(Self.plain) } == [["Red", "", "Bay"], ["", "", ""], ["Green", "Day", "Pier"]])
        #expect(table.rows[0][2].link == URL(string: "help:bay"))
    }

    @Test func `a block quote is an alert when its first line is a marker`() throws {
        let blocks = try Self.page("alerts").blocks

        guard case .alert(.note, let first) = blocks.first, case .paragraph(let text) = first.first else {
            Issue.record("No alert at the start: \(blocks)")
            return
        }
        #expect(Self.plain(text) == "The lamp is hot.")
        #expect(text.runs.contains { $0.inlinePresentationIntent == .stronglyEmphasized })

        #expect(blocks[1...3] == [
            .alert(.tip, [Self.paragraph("Work at noon.")]),
            .alert(.important, [.bulletedList(items: [[Self.paragraph("Both hands")]])]),
            .alert(.warning, [Self.paragraph("Wear gloves."), Self.paragraph("Wear boots.")]),
        ])

        guard case .alert(.caution, let last) = blocks.last, case .paragraph(let lines) = last.first else {
            Issue.record("No caution alert at the end: \(blocks)")
            return
        }
        #expect(Self.plain(lines) == "Do not look at the lamp.")
    }

    @Test func `a block quote with no correct marker is a quotation with all its words`() throws {
        let texts = try Self.page("quotations").blocks.map { block -> String? in
            guard case .quotation(let blocks) = block, case .paragraph(let text) = blocks.first else { return nil }
            return Self.plain(text)
        }

        #expect(texts == [
            "The sea is calm.",
            "Note: The lamp is hot.",
            "[!NOTE] Same line.",
            "[!NOTE] Bold marker.",
            "[!OTHER] Unknown marker.",
            "[!TIP]",
        ])
    }

    @Test func `an image is a figure, and the text around it stays`() throws {
        let blocks = try Self.page("figures").blocks

        #expect(blocks.dropLast() == [
            .figure(HelpFigure(path: "Images/lamp.png", alternativeText: "The lamp at night", caption: "Seen from the sea")),
            Self.paragraph("Before"),
            .figure(HelpFigure(path: "lens.png", alternativeText: "A lens")),
            Self.paragraph("after."),
            .figure(HelpFigure(path: "none.png", alternativeText: "")),
        ])
        // An image in a link stays a link.
        guard case .paragraph(let link) = blocks.last else {
            Issue.record("No paragraph at the end")
            return
        }
        #expect(Self.plain(link) == "A map")
        #expect(link.link == URL(string: "help:map"))
    }

    @Test func `a code block keeps its language, spaces and empty lines`() throws {
        #expect(try Self.page("code-block").blocks == [
            .codeBlock(language: "swift", text: "let lamp = 1\n\nlet lens = 2"),
            .codeBlock(language: nil, text: "indented"),
        ])
    }

    @Test func `a code block for a help view is a custom block`() throws {
        #expect(try Self.page("custom-block").blocks == [
            .custom(HelpCustomBlock(name: "lamp-preview", alternativeText: "A lamp that turns slowly.")),
        ])
    }

    @Test func `HTML stays as text, and a dividing line is a divider`() throws {
        let blocks = try Self.page("html").blocks

        #expect(blocks.count == 3)
        #expect(blocks[1] == .divider)
        guard case .paragraph(let first) = blocks[0], case .paragraph(let last) = blocks[2] else {
            Issue.record("No paragraphs: \(blocks)")
            return
        }
        #expect(Self.plain(first) == "<div>Old text</div>")
        #expect(Self.plain(last) == "New text<br>here.")
    }

    @Test func `an empty page has no blocks`() {
        #expect(HelpPage(markdown: "\n").blocks.isEmpty)
    }

    @Test(arguments: [
        "headings", "paragraphs", "bulleted-list", "numbered-list", "table",
        "alerts", "quotations", "figures", "code-block", "custom-block", "html",
    ])
    func `the parser keeps each word of the page`(fixture: String) throws {
        let markdown = try Fixtures.page(fixture)
        let described = String(describing: HelpPage(markdown: markdown))

        // The words without the Markdown marks, link destinations and labels.
        let text = try AttributedString(markdown: markdown, options: .init(interpretedSyntax: .full))
        let words = text.runs
            .filter { $0.presentationIntent?.components.first?.kind != .thematicBreak }
            .flatMap { Self.plain(AttributedString(text[$0.range])).split { !$0.isLetter && !$0.isNumber } }
            .map(String.init)
        for word in words where !HelpAlertKind.allCases.map(\.rawValue).contains(word) {
            #expect(described.contains(word), "Lost the word \(word)")
        }
    }
}
