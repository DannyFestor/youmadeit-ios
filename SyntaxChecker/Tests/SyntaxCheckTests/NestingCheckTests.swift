import SyntaxCheck
import Testing

struct NestingCheckTests {
    @Test func `allows control flow five deep`() {
        #expect(findings(nestedIfs(depth: 5)).isEmpty)
    }

    @Test func `reports control flow six deep at the sixth level`() {
        #expect(findings(nestedIfs(depth: 6)) == [finding(7)])
    }

    @Test func `counts every kind of control flow`() {
        let source = #"""
        func run() {
            for item in items {
                while condition {
                    repeat {
                        switch item {
                        case 1:
                            do {
                                guard let value = item else { return }
                            }
                        default:
                            break
                        }
                    } while condition
                }
            }
        }
        """#

        #expect(findings(source) == [finding(8)])
    }

    @Test func `counts an else if chain as one level`() {
        let source = #"""
        func run() {
            if first {
            } else if second {
            } else if third {
            } else if fourth {
            } else if fifth {
            } else if sixth {
            } else {
            }
        }
        """#

        #expect(findings(source).isEmpty)
    }

    @Test func `starts a new count in a closure`() {
        let body = "items.forEach { item in\n" + nestedIfsInsideClosure(depth: 5) + "\n}"

        #expect(findings(nestedIfs(depth: 5, body: body)).isEmpty)
    }

    @Test func `reports control flow six deep inside a closure`() {
        let source = #"""
        func run() {
            items.forEach { item in
                if one { if two { if three { if four { if five {
                    if six {
                    }
                } } } }
            }
        }
        """#

        #expect(findings(source) == [finding(4)])
    }

    @Test func `starts a new count in a nested function`() {
        let body = "func inner() {\n" + nestedIfsInsideClosure(depth: 5) + "\n}"

        #expect(findings(nestedIfs(depth: 5, body: body)).isEmpty)
    }

    @Test func `reports each function body on its own`() {
        let source = nestedIfs(depth: 6) + "\n" + nestedIfs(depth: 6)

        #expect(findings(source) == [finding(7), finding(22)])
    }

    private func findings(_ source: String) -> [Finding] {
        SourceChecker.findings(in: source, file: "Sample.swift")
    }

    private func finding(_ line: Int) -> Finding {
        Finding(file: "Sample.swift", line: line, rule: .nesting(limit: 5))
    }

    private func nestedIfs(depth: Int, body: String = "print(1)") -> String {
        var lines = ["func run() {"]
        for level in 0 ..< depth {
            lines.append(String(repeating: "    ", count: level + 1) + "if condition {")
        }
        lines.append(String(repeating: "    ", count: depth + 1) + body)
        for level in (0 ..< depth).reversed() {
            lines.append(String(repeating: "    ", count: level + 1) + "}")
        }
        lines.append("}")
        return lines.joined(separator: "\n")
    }

    private func nestedIfsInsideClosure(depth: Int) -> String {
        var lines = [String]()
        for _ in 0 ..< depth {
            lines.append("if condition {")
        }
        lines.append("print(1)")
        for _ in 0 ..< depth {
            lines.append("}")
        }
        return lines.joined(separator: "\n")
    }
}
