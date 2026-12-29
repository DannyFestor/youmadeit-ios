import Foundation
import SyntaxCheck

func fail(_ message: String, exitCode: Int32) -> Never {
    FileHandle.standardError.write(Data("syntax-checker: \(message)\n".utf8))
    exit(exitCode)
}

var paths: [String] = []
var excludedNames: [String] = []
var arguments = CommandLine.arguments.dropFirst().makeIterator()

while let argument = arguments.next() {
    if argument == "--exclude" {
        guard let name = arguments.next() else {
            fail("--exclude needs a directory name", exitCode: EX_USAGE)
        }

        excludedNames.append(name)
    } else {
        paths.append(argument)
    }
}

if paths.isEmpty {
    fail("usage: syntax-checker <path>... [--exclude <directory name>]...", exitCode: EX_USAGE)
}

let files: [String]

do {
    files = try SwiftFileDiscovery.swiftFiles(in: paths, excluding: excludedNames)
} catch {
    fail("\(error)", exitCode: EX_NOINPUT)
}

var findingCount = 0

for file in files {
    guard let source = try? String(contentsOfFile: file, encoding: .utf8) else {
        fail("\(file): cannot read the file", exitCode: EX_NOINPUT)
    }

    for finding in SourceChecker.findings(in: source, file: file) {
        print(finding)
        findingCount += 1
    }
}

exit(findingCount == 0 ? EXIT_SUCCESS : EXIT_FAILURE)
