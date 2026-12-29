import Foundation
import SyntaxCheck
import Testing

struct SwiftFileDiscoveryTests {
    @Test func `finds swift files recursively`() throws {
        try withTree(["App/A.swift", "App/Views/B.swift", "App/notes.md"]) { root in
            let found = try SwiftFileDiscovery.swiftFiles(in: [root.path], excluding: [])

            #expect(relativePaths(found, in: root) == ["App/A.swift", "App/Views/B.swift"])
        }
    }

    @Test func `skips an excluded directory at any depth`() throws {
        let files = [
            "App/A.swift",
            "App/Contract/Generated.swift",
            "Package/.build/Checkout.swift",
            "Package/Sources/C.swift",
        ]
        try withTree(files) { root in
            let found = try SwiftFileDiscovery.swiftFiles(
                in: [root.path],
                excluding: ["Contract", ".build"],
            )

            #expect(relativePaths(found, in: root) == ["App/A.swift", "Package/Sources/C.swift"])
        }
    }

    @Test func `accepts a single swift file`() throws {
        try withTree(["A.swift"]) { root in
            let file = root.appending(path: "A.swift").path

            let found = try SwiftFileDiscovery.swiftFiles(in: [file], excluding: [])

            #expect(found == [file])
        }
    }

    @Test func `rejects a path that does not exist`() throws {
        try withTree([]) { root in
            let missing = root.appending(path: "Missing").path

            #expect(throws: MissingPathError(path: missing)) {
                try SwiftFileDiscovery.swiftFiles(in: [missing], excluding: [])
            }
        }
    }

    private func withTree(_ files: [String], _ body: (URL) throws -> Void) throws {
        let root = FileManager.default
            .temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        defer { try? FileManager.default.removeItem(at: root) }
        try FileManager.default.createDirectory(at: root, withIntermediateDirectories: true)
        for file in files {
            let url = root.appending(path: file)
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true,
            )
            try Data().write(to: url)
        }
        try body(root)
    }

    private func relativePaths(_ found: [String], in root: URL) -> [String] {
        let prefix = root.path + "/"
        return found.map { String($0.dropFirst(prefix.count)) }.sorted()
    }
}
