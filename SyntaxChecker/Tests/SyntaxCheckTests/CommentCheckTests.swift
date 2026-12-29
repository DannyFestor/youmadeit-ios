import SyntaxCheck
import Testing

struct CommentCheckTests {
    @Test func `reports a doc line comment on a declaration`() {
        let source = #"""
        /// Says hello.
        func hello() {}
        """#

        #expect(findings(source) == [finding(1, .docComment)])
    }

    @Test func `reports every line of a doc line comment`() {
        let source = #"""
        /// Says hello.
        /// Loudly.
        func hello() {}
        """#

        #expect(findings(source) == [finding(1, .docComment), finding(2, .docComment)])
    }

    @Test func `reports a doc block comment`() {
        let source = #"""
        /** Says hello. */
        func hello() {}
        """#

        #expect(findings(source) == [finding(1, .docComment)])
    }

    @Test func `reports a block comment in a body`() {
        let source = #"""
        func hello() {
            /* greet */
            print("hello")
        }
        """#

        #expect(findings(source) == [finding(2, .blockComment)])
    }

    @Test func `reports a block comment at the top level`() {
        let source = #"""
        /* greeting */
        let greeting = "hello"
        """#

        #expect(findings(source) == [finding(1, .blockComment)])
    }

    @Test func `reports a trailing block comment`() {
        let source = #"""
        let greeting = "hello" /* greet */
        """#

        #expect(findings(source) == [finding(1, .blockComment)])
    }

    @Test func `reports a doc comment at the end of the file`() {
        let source = "let greeting = \"hello\"\n/// Dangling.\n"

        #expect(findings(source) == [finding(2, .docComment)])
    }

    @Test func `ignores a line comment`() {
        let source = #"""
        // Says hello.
        func hello() {}
        """#

        #expect(findings(source).isEmpty)
    }

    @Test func `ignores a line comment that contains a block comment opener`() {
        let source = #"""
        // see /* here
        func hello() {}
        """#

        #expect(findings(source).isEmpty)
    }

    @Test func `ignores comment markers in a normal string`() {
        let source = #"""
        let one = "/* not a comment */"
        let two = "/** nor this */"
        let three = "// nor this"
        let four = "/// nor this"
        """#

        #expect(findings(source).isEmpty)
    }

    @Test func `ignores comment markers in a multiline string`() {
        let source = #"""
        let text = """
        /* not a comment
        /** nor this
        */
        /// nor this
        """
        """#

        #expect(findings(source).isEmpty)
    }

    @Test func `ignores comment markers in a raw string`() {
        let source = ##"""
        let text = #"/* not a comment */ and /** this */"#
        let more = #"""
        /* nor
        this */
        """#
        """##

        #expect(findings(source).isEmpty)
    }

    @Test func `ignores a file without comments`() {
        let source = #"""
        struct Greeter {
            func hello() {
                print("hello")
            }
        }
        """#

        #expect(findings(source).isEmpty)
    }

    @Test func `reports findings in line order`() {
        let source = #"""
        /* first */
        /// second
        func hello() {
            /** third */
        }
        """#

        #expect(
            findings(source) == [
                finding(1, .blockComment),
                finding(2, .docComment),
                finding(4, .docComment),
            ],
        )
    }

    private func findings(_ source: String) -> [Finding] {
        SourceChecker.findings(in: source, file: "Sample.swift")
    }

    private func finding(_ line: Int, _ rule: Finding.Rule) -> Finding {
        Finding(file: "Sample.swift", line: line, rule: rule)
    }
}
