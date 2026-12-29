import SyntaxCheck
import Testing

struct CommentCheckTests {
    @Test func `reports adoc line comment on adeclaration`() {
        let source = #"""
        /// Says hello.
        func hello() {}
        """#

        #expect(findings(source) == [finding(1, .docComment)])
    }

    @Test func `reports every line of adoc line comment`() {
        let source = #"""
        /// Says hello.
        /// Loudly.
        func hello() {}
        """#

        #expect(findings(source) == [finding(1, .docComment), finding(2, .docComment)])
    }

    @Test func `reports adoc block comment`() {
        let source = #"""
        /** Says hello. */
        func hello() {}
        """#

        #expect(findings(source) == [finding(1, .docComment)])
    }

    @Test func `reports ablock comment in abody`() {
        let source = #"""
        func hello() {
            /* greet */
            print("hello")
        }
        """#

        #expect(findings(source) == [finding(2, .blockComment)])
    }

    @Test func `reports ablock comment at the top level`() {
        let source = #"""
        /* greeting */
        let greeting = "hello"
        """#

        #expect(findings(source) == [finding(1, .blockComment)])
    }

    @Test func `reports atrailing block comment`() {
        let source = #"""
        let greeting = "hello" /* greet */
        """#

        #expect(findings(source) == [finding(1, .blockComment)])
    }

    @Test func `reports adoc comment at the end of the file`() {
        let source = "let greeting = \"hello\"\n/// Dangling.\n"

        #expect(findings(source) == [finding(2, .docComment)])
    }

    @Test func `ignores aline comment`() {
        let source = #"""
        // Says hello.
        func hello() {}
        """#

        #expect(findings(source).isEmpty)
    }

    @Test func `ignores aline comment that contains ablock comment opener`() {
        let source = #"""
        // see /* here
        func hello() {}
        """#

        #expect(findings(source).isEmpty)
    }

    @Test func `ignores comment markers in anormal string`() {
        let source = #"""
        let one = "/* not a comment */"
        let two = "/** nor this */"
        let three = "// nor this"
        let four = "/// nor this"
        """#

        #expect(findings(source).isEmpty)
    }

    @Test func `ignores comment markers in amultiline string`() {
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

    @Test func `ignores comment markers in araw string`() {
        let source = ##"""
        let text = #"/* not a comment */ and /** this */"#
        let more = #"""
        /* nor
        this */
        """#
        """##

        #expect(findings(source).isEmpty)
    }

    @Test func `ignores afile without comments`() {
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
