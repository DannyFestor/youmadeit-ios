import SwiftParser
import SwiftSyntax

public enum SourceChecker {
    public static func findings(in source: String, file: String) -> [Finding] {
        let tree = Parser.parse(source: source)
        let converter = SourceLocationConverter(fileName: file, tree: tree)
        let comments = CommentCheck(file: file, converter: converter).findings(in: tree)
        let nesting = NestingCheck(file: file, converter: converter).findings(in: tree)
        return (comments + nesting).sorted { ($0.line, $0.message) < ($1.line, $1.message) }
    }
}
