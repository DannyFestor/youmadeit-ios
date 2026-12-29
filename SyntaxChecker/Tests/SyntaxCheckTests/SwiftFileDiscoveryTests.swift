import Foundation
import SyntaxCheck
import Testing

struct SwiftFileDiscoveryTests {
    @Test func `finds swift files recursively`() throws {
        let root = try makeTree(["App/A.swift", "App/Views/B.swift", "App/notes.md"])

        let found = SwiftFileDiscovery.swiftFiles(in: [root.path], excluding: [])

        #expect(relativePaths(found, in: root) == ["App/A.swift", "App/Views/B.swift"])
    }

    @Test func `skips an excluded directory at any depth`() throws {
        let root = try makeTree([
            "App/A.swift",
            "App/Contract/Generated.swift",
            "Package/.build/Checkout.swift",
            "Package/Sources/C.swift",
        ])

        let found = SwiftFileDiscovery.swiftFiles(
            in: [root.path],
            excluding: ["Contract", ".build"],
        )

        #expect(relativePaths(found, in: root) == ["App/A.swift", "Package/Sources/C.swift"])
    }

    @Test func `accepts asingle swift file`() throws {
        let root = try makeTree(["A.swift"])
        let file = root.appending(path: "A.swift").path

        #expect(SwiftFileDiscovery.swiftFiles(in: [file], excluding: []) == [file])
    }

    private func makeTree(_ files: [String]) throws -> URL {
        let root = FileManager.default
            .temporaryDirectory
            .appending(path: UUID().uuidString, directoryHint: .isDirectory)
        for file in files {
            let url = root.appending(path: file)
            try FileManager.default.createDirectory(
                at: url.deletingLastPathComponent(),
                withIntermediateDirectories: true,
            )
            try Data().write(to: url)
        }
        return root
    }

    private func relativePaths(_ found: [String], in root: URL) -> [String] {
        let prefix = root.path + "/"
        return found.map { String($0.dropFirst(prefix.count)) }.sorted()
    }
}
