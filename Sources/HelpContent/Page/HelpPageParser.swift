import Foundation

/// Changes the Markdown text of a topic into blocks.
///
/// Foundation reads the Markdown, and gives an `AttributedString`. Each run of
/// it has a `PresentationIntent`: the blocks that contain the run, from the
/// innermost to the outermost. The parser puts the runs with the same blocks
/// together again, one level at a time.
struct HelpPageParser {
    /// A piece of text, and the Markdown blocks that contain it, from the
    /// outermost to the innermost.
    private struct Piece {
        let containers: [PresentationIntent.IntentType]
        let text: AttributedString
    }

    /// The word that starts the info string of a custom block.
    private static let customBlockWord = "help-view"

    private var anchors = AnchorMaker()

    mutating func blocks(in markdown: String) -> [HelpBlock] {
        let options = AttributedString.MarkdownParsingOptions(
            interpretedSyntax: .full,
            failurePolicy: .returnPartiallyParsedIfPossible
        )
        guard let parsed = try? AttributedString(markdown: markdown, options: options) else {
            // Text with its Markdown marks is better than no text.
            return [.paragraph(AttributedString(markdown))]
        }
        let pieces = parsed.runs.map { run in
            var text = AttributedString(parsed[run.range])
            // The blocks replace these. Only the inline styles stay.
            text.presentationIntent = nil
            text.listItemDelimiter = nil
            return Piece(containers: run.presentationIntent?.components.reversed() ?? [], text: text)
        }
        anchors = AnchorMaker(ids: Self.headingIDs(in: pieces))
        return blocks(of: pieces, depth: 0)
    }

    /// The IDs that the author gives to the headings, at all levels of the
    /// page. An anchor must not be the same as an ID that comes later, so the
    /// parser gets the IDs before it makes the blocks.
    private static func headingIDs(in pieces: [Piece]) -> Set<String> {
        let ids = pieces
            .chunked { $0.containers.last?.identity == $1.containers.last?.identity }
            .compactMap { group -> String? in
                guard case .header = group[0].containers.last?.kind else { return nil }
                return HeadingID.divide(text(of: group)).id
            }
        return Set(ids)
    }

    /// Makes the blocks at one level.
    private mutating func blocks(of pieces: [Piece], depth: Int) -> [HelpBlock] {
        var blocks: [HelpBlock] = []
        for group in Self.groups(of: pieces, depth: depth) {
            blocks += self.blocks(ofGroup: group.pieces, kind: group.kind, depth: depth)
        }
        return blocks
    }

    /// Makes the blocks of one Markdown block. This can be more than one
    /// block, because a figure divides its paragraph.
    private mutating func blocks(
        ofGroup pieces: [Piece],
        kind: PresentationIntent.Kind?,
        depth: Int
    ) -> [HelpBlock] {
        switch kind {
        case .header(let level):
            // An ID is the anchor as it is, also when another heading has it.
            // `HelpBook.problems()` reports that mistake.
            let (text, id) = HeadingID.divide(Self.text(of: pieces))
            let anchor = id ?? anchors.anchor(for: String(text.characters))
            return [.heading(HelpHeading(level: level, anchor: anchor, text: text))]
        case .unorderedList:
            return [.bulletedList(items: items(of: pieces, depth: depth + 1).map(\.blocks))]
        case .orderedList:
            let items = items(of: pieces, depth: depth + 1)
            return [.numberedList(start: items.first?.ordinal ?? 1, items: items.map(\.blocks))]
        case .blockQuote:
            return [Self.alertOrQuotation(blocks(of: pieces, depth: depth + 1))]
        case .table(let columns):
            return [.table(Self.table(of: pieces, columns: columns, depth: depth + 1))]
        case .codeBlock(let info):
            return [Self.codeOrCustomBlock(info: info, text: Self.text(of: pieces))]
        case .thematicBreak:
            return [.divider]
        default:
            return Self.paragraphsAndFigures(of: pieces)
        }
    }

    private mutating func items(of pieces: [Piece], depth: Int) -> [(ordinal: Int, blocks: [HelpBlock])] {
        var items: [(ordinal: Int, blocks: [HelpBlock])] = []
        for group in Self.groups(of: pieces, depth: depth) {
            var ordinal = items.count + 1
            if case .listItem(let number) = group.kind { ordinal = number }
            items.append((ordinal, blocks(of: group.pieces, depth: depth + 1)))
        }
        return items
    }

    /// Puts adjacent pieces together when the same block contains them at a
    /// level. The kind is `nil` for text that has no block at that level, for
    /// example HTML.
    private static func groups(
        of pieces: [Piece],
        depth: Int
    ) -> [(kind: PresentationIntent.Kind?, pieces: [Piece])] {
        func container(of piece: Piece) -> PresentationIntent.IntentType? {
            piece.containers.indices.contains(depth) ? piece.containers[depth] : nil
        }
        return pieces
            .chunked { container(of: $0)?.identity == container(of: $1)?.identity }
            .map { (container(of: $0[0])?.kind, $0) }
    }

    private static func text(of pieces: [Piece]) -> AttributedString {
        pieces.reduce(into: AttributedString()) { $0 += $1.text }
    }
}

// MARK: - Blocks with no blocks inside them

extension HelpPageParser {
    /// An image becomes a figure, and the text before and after it becomes
    /// paragraphs. An image in a link stays in the text, because a figure has
    /// no link.
    private static func paragraphsAndFigures(of pieces: [Piece]) -> [HelpBlock] {
        var blocks: [HelpBlock] = []
        var text = AttributedString()

        func endParagraph() {
            let trimmed = text.trimmed
            if !trimmed.characters.isEmpty { blocks.append(.paragraph(trimmed)) }
            text = AttributedString()
        }

        for piece in pieces {
            if let url = piece.text.imageURL, piece.text.link == nil {
                endParagraph()
                blocks.append(.figure(HelpFigure(
                    path: HelpFigure.path(of: url),
                    alternativeText: piece.text.alternativeTextOfImage,
                    caption: piece.text.alternateDescription
                )))
            } else {
                text += piece.text
            }
        }
        endParagraph()
        return blocks
    }

    /// A quotation is an alert when its first line is only the marker of a
    /// ``HelpAlertKind``, for example `[!TIP]`. The marker goes, because the
    /// kind replaces it. Text on the same line as the marker, or no text after
    /// it, makes a usual quotation.
    private static func alertOrQuotation(_ blocks: [HelpBlock]) -> HelpBlock {
        guard case .paragraph(let text) = blocks.first,
              let firstLine = text.runs.first,
              firstLine.inlinePresentationIntent == nil,
              let kind = HelpAlertKind.allCases.first(where: { text[firstLine.range].characters.elementsEqual($0.marker) })
        else { return .quotation(blocks) }

        // Foundation changes a line break in a paragraph to a space. Only the
        // style of the space shows that it was a line break.
        let remaining = text[firstLine.range.upperBound...]
        if let next = remaining.runs.first {
            let lineBreaks: InlinePresentationIntent = [.softBreak, .lineBreak]
            guard let style = next.inlinePresentationIntent, !style.isDisjoint(with: lineBreaks) else {
                return .quotation(blocks)
            }
        }

        let trimmed = AttributedString(remaining).trimmed
        let first: [HelpBlock] = trimmed.characters.isEmpty ? [] : [.paragraph(trimmed)]
        let contents = first + blocks.dropFirst()
        return contents.isEmpty ? .quotation(blocks) : .alert(kind, contents)
    }

    private static func codeOrCustomBlock(info: String?, text: AttributedString) -> HelpBlock {
        var code = String(text.characters)
        if code.last?.isNewline == true { code.removeLast() }

        let words = (info ?? "").split(maxSplits: 1, whereSeparator: \.isWhitespace).map(String.init)
        if words.count == 2, words[0] == customBlockWord {
            return .custom(HelpCustomBlock(name: words[1].trimmingCharacters(in: .whitespaces), alternativeText: code))
        }
        return .codeBlock(language: words.first, text: code)
    }

    /// Makes a table. Foundation gives no text for an empty cell, so each row
    /// starts with empty cells.
    private static func table(
        of pieces: [Piece],
        columns: [PresentationIntent.TableColumn],
        depth: Int
    ) -> HelpTable {
        let emptyRow = [AttributedString](repeating: AttributedString(), count: columns.count)
        var header = emptyRow
        var rows: [[AttributedString]] = []

        for rowGroup in groups(of: pieces, depth: depth) {
            var row = emptyRow
            for cell in groups(of: rowGroup.pieces, depth: depth + 1) {
                if case .tableCell(let column) = cell.kind, row.indices.contains(column) {
                    row[column] = text(of: cell.pieces)
                }
            }
            if case .tableRow(let number) = rowGroup.kind {
                // Rows start at 1. A row with only empty cells has no pieces.
                while rows.count < number - 1 { rows.append(emptyRow) }
                rows.append(row)
            } else {
                header = row
            }
        }
        return HelpTable(alignments: columns.map { .init($0.alignment) }, header: header, rows: rows)
    }
}

extension HelpTable.ColumnAlignment {
    fileprivate init(_ alignment: PresentationIntent.TableColumn.Alignment) {
        switch alignment {
        case .center: self = .center
        case .right: self = .trailing
        default: self = .leading
        }
    }
}

extension HelpFigure {
    /// The path as the author wrote it, without the percent encoding.
    static func path(of url: URL) -> String {
        url.scheme == nil ? url.path(percentEncoded: false) : url.absoluteString
    }
}

extension AttributedString {
    /// The alternative text of a run that is an image. Foundation puts an
    /// object replacement character in the place of an image that has none.
    var alternativeTextOfImage: String {
        let text = String(characters).trimmingCharacters(in: .whitespacesAndNewlines)
        return text == "\u{FFFC}" ? "" : text
    }

    /// The text without the spaces and line breaks at its ends.
    fileprivate var trimmed: AttributedString {
        guard let start = characters.firstIndex(where: { !$0.isWhitespace }),
              let last = characters.lastIndex(where: { !$0.isWhitespace })
        else { return AttributedString() }
        return AttributedString(self[start...last])
    }
}

extension Array {
    /// Divides the array between two adjacent elements that do not belong
    /// together.
    fileprivate func chunked(by belongTogether: (Element, Element) -> Bool) -> [[Element]] {
        var chunks: [[Element]] = []
        for element in self {
            if let previous = chunks.last?.last, belongTogether(previous, element) {
                chunks[chunks.count - 1].append(element)
            } else {
                chunks.append([element])
            }
        }
        return chunks
    }
}
