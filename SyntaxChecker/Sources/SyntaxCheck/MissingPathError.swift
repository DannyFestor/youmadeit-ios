public struct MissingPathError: Error, Equatable, CustomStringConvertible {
    public init(path: String) {
        self.path = path
    }

    public let path: String

    public var description: String {
        "\(path): no such file or directory"
    }
}
