import SwiftSyntax

struct CommentCheck {
    let file: String
    let converter: SourceLocationConverter

    func findings(in tree: SourceFileSyntax) -> [Finding] {
        tree.tokens(viewMode: .sourceAccurate).flatMap(findings(in:))
    }

    private func findings(in token: TokenSyntax) -> [Finding] {
        findings(in: token.leadingTrivia, startingAt: token.position)
            + findings(in: token.trailingTrivia, startingAt: token.endPositionBeforeTrailingTrivia)
    }

    private func findings(in trivia: Trivia, startingAt start: AbsolutePosition) -> [Finding] {
        var position = start
        var found = [Finding]()
        for piece in trivia {
            if let rule = rule(for: piece) {
                let line = converter.location(for: position).line
                found.append(Finding(file: file, line: line, rule: rule))
            }
            position = position + piece.sourceLength
        }
        return found
    }

    private func rule(for piece: TriviaPiece) -> Finding.Rule? {
        switch piece {
        case .docBlockComment,
             .docLineComment:
            .docComment
        case .blockComment:
            .blockComment
        default:
            nil
        }
    }
}
