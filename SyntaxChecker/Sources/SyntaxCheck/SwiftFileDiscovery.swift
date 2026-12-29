import Foundation

public enum SwiftFileDiscovery {
    public static func swiftFiles(
        in paths: [String],
        excluding excludedNames: [String],
    ) throws -> [String] {
        let excluded = Set(excludedNames)
        return try paths.flatMap { try swiftFiles(at: $0, excluding: excluded) }
    }

    private static func swiftFiles(
        at path: String,
        excluding excluded: Set<String>,
    ) throws -> [String] {
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: path, isDirectory: &isDirectory) else {
            throw MissingPathError(path: path)
        }
        guard isDirectory.boolValue else {
            return isSwiftFile(path) ? [path] : []
        }

        return swiftFilesInDirectory(at: path, excluding: excluded)
    }

    private static func swiftFilesInDirectory(
        at directory: String,
        excluding excluded: Set<String>,
    ) -> [String] {
        guard let entries = FileManager.default.enumerator(atPath: directory) else {
            return []
        }

        var found = [String]()
        for case let relativePath as String in entries {
            let name = URL(filePath: relativePath, directoryHint: .notDirectory).lastPathComponent
            if excluded.contains(name) {
                entries.skipDescendants()
            } else if isSwiftFile(name) {
                found.append(directory + "/" + relativePath)
            }
        }
        return found.sorted()
    }

    private static func isSwiftFile(_ path: String) -> Bool {
        path.hasSuffix(".swift")
    }
}
