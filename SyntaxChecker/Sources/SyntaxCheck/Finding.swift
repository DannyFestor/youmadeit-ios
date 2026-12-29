public struct Finding: Equatable, Sendable, CustomStringConvertible {
    public init(file: String, line: Int, rule: Rule) {
        self.file = file
        self.line = line
        self.rule = rule
    }

    public enum Rule: Equatable, Sendable {
        case docComment
        case blockComment
        case nesting(limit: Int)
    }

    public let file: String
    public let line: Int
    public let rule: Rule

    public var message: String {
        switch rule {
        case .docComment:
            """
            Doc comments are not allowed: rename the declaration so its name says what the comment \
            said, or extract the code the comment explains.
            """

        case .blockComment:
            """
            Block comments are not allowed: rename or extract so the code says what the comment \
            said.
            """

        case let .nesting(limit):
            """
            Control flow is nested more than \(limit) deep: extract the inner \
            levels into a function.
            """
        }
    }

    public var description: String {
        "\(file):\(line): \(message)"
    }
}
