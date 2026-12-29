import SwiftSyntax

final class NestingCheck: SyntaxAnyVisitor {
    init(file: String, converter: SourceLocationConverter) {
        self.file = file
        self.converter = converter
        super.init(viewMode: .sourceAccurate)
    }

    static let maximumDepth = 5

    private(set) var findings: [Finding] = []

    override func visitAny(_ node: Syntax) -> SyntaxVisitorContinueKind {
        if startsNewCount(node) {
            depths.append(0)
        } else if isControlFlow(node) {
            enterControlFlow(node)
        }
        return .visitChildren
    }

    override func visitAnyPost(_ node: Syntax) {
        if startsNewCount(node) {
            depths.removeLast()
        } else if isControlFlow(node) {
            depths[depths.count - 1] -= 1
        }
    }

    func findings(in tree: SourceFileSyntax) -> [Finding] {
        walk(tree)
        return findings
    }

    private let file: String
    private let converter: SourceLocationConverter
    private var depths = [0]

    private func enterControlFlow(_ node: Syntax) {
        depths[depths.count - 1] += 1
        if depths[depths.count - 1] == Self.maximumDepth + 1 {
            let line = converter.location(for: node.positionAfterSkippingLeadingTrivia).line
            findings.append(Finding(
                file: file,
                line: line,
                rule: .nesting(limit: Self.maximumDepth),
            ))
        }
    }

    private func startsNewCount(_ node: Syntax) -> Bool {
        switch node.kind {
        case .accessorDecl,
             .closureExpr,
             .deinitializerDecl,
             .functionDecl,
             .initializerDecl:
            true
        default:
            false
        }
    }

    private func isControlFlow(_ node: Syntax) -> Bool {
        switch node.kind {
        case .ifExpr:
            node.parent?.kind != .ifExpr
        case .doStmt,
             .forStmt,
             .guardStmt,
             .repeatStmt,
             .switchExpr,
             .whileStmt:
            true
        default:
            false
        }
    }
}
