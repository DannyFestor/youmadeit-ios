import Foundation
import SyntaxCheck

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data("syntax-checker: \(message)\n".utf8))
    exit(2)
}

var paths: [String] = []
var excludedNames: [String] = []
var arguments = CommandLine.arguments.dropFirst().makeIterator()
while let argument = arguments.next() {
    if argument == "--exclude" {
        guard let name = arguments.next() else {
            fail("--exclude needs a directory name")
        }

        excludedNames.append(name)
    } else {
        paths.append(argument)
    }
}

if paths.isEmpty {
    fail("usage: syntax-checker <path>... [--exclude <directory name>]...")
}

let files: [String]
do {
    files = try SwiftFileDiscovery.swiftFiles(in: paths, excluding: excludedNames)
} catch {
    fail("\(error)")
}

var findingCount = 0
for file in files {
    guard let source = try? String(contentsOfFile: file, encoding: .utf8) else {
        fail("\(file): cannot read the file")
    }

    for finding in SourceChecker.findings(in: source, file: file) {
        print(finding)
        findingCount += 1
    }
}

exit(findingCount == 0 ? 0 : 1)
