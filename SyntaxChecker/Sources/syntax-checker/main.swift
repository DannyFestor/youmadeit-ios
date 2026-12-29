import Foundation
import SyntaxCheck

var paths: [String] = []
var excludedNames: [String] = []
var arguments = CommandLine.arguments.dropFirst().makeIterator()
while let argument = arguments.next() {
    if argument == "--exclude", let name = arguments.next() {
        excludedNames.append(name)
    } else {
        paths.append(argument)
    }
}

var findingCount = 0
for file in SwiftFileDiscovery.swiftFiles(in: paths, excluding: excludedNames) {
    guard let source = try? String(contentsOfFile: file, encoding: .utf8) else {
        FileHandle.standardError.write(Data("\(file): cannot read the file\n".utf8))
        exit(2)
    }

    for finding in SourceChecker.findings(in: source, file: file) {
        print(finding)
        findingCount += 1
    }
}

exit(findingCount == 0 ? 0 : 1)
