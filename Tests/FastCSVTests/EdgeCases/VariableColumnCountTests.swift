import Testing
@testable import FastCSV
#if canImport(FoundationEssentials)
    import FoundationEssentials
#else
    import Foundation
#endif

struct VariableColumnCountTests {
    /// Every row's fields as strings, with each row's error
    private func read(_ csv: String, config: CSVParserConfig) throws -> [(fields: [String?], error: CSVError?)] {
        let rows = try FastCSV.makeArrayRows(fromString: csv, hasHeaders: false, config: config)
        var results: [(fields: [String?], error: CSVError?)] = []
        for row in rows {
            try results.append((row.values.map { try $0.stringIfPresent() }, row.error))
        }
        return results
    }

    @Test
    func `A preamble narrower than the table keeps every field of the rows after it`() throws {
        let csv = "Account statement\nDate;Text;Amount\n2026-04-01;Coffee;-3,50\n"
        let config = CSVParserConfig(delimiter: CSVFormat.semiColonSeparated.delimiter, variableColumnCount: true)
        let rows = try read(csv, config: config)

        #expect(rows.count == 3)
        #expect(rows[0].fields == ["Account statement"])
        #expect(rows[1].fields == ["Date", "Text", "Amount"])
        #expect(rows[2].fields == ["2026-04-01", "Coffee", "-3,50"])
        #expect(rows.allSatisfy { $0.error == nil })
    }

    @Test
    func `Ragged rows return as many fields as they have, with quotes and empty fields`() throws {
        let csv = "a,b\n1,\"x,y\",3,,5\n6\n7,8,9\n"
        let rows = try read(csv, config: CSVParserConfig(variableColumnCount: true))

        #expect(rows.map(\.fields.count) == [2, 5, 1, 3])
        #expect(rows[1].fields == ["1", "x,y", "3", nil, "5"])
        #expect(rows[3].fields == ["7", "8", "9"])
        #expect(rows.allSatisfy { $0.error == nil })
    }

    @Test
    func `A wider last row without a line break keeps its fields`() throws {
        let rows = try read("a\n1,2,3", config: CSVParserConfig(variableColumnCount: true))
        #expect(rows.map(\.fields) == [["a"], ["1", "2", "3"]])
    }

    @Test
    func `Without quotes assumed, a wider row keeps its fields`() throws {
        let config = CSVParserConfig(assumeNoQuotes: true, variableColumnCount: true)
        let rows = try read("a\n1,2,3,4\n5,6\n", config: config)
        #expect(rows.map(\.fields) == [["a"], ["1", "2", "3", "4"], ["5", "6"]])
    }

    @Test
    func `Wide rows across chunk boundaries keep their fields`() throws {
        let wide = (1 ... 40).map(String.init).joined(separator: ",")
        let csv = "title\n" + wide + "\n\"q,1\",2\n" + wide + "\n"
        let config = CSVParserConfig(readBufferSize: 7, variableColumnCount: true)
        let rows = try read(csv, config: config)

        #expect(rows.count == 4)
        #expect(rows[1].fields == (1 ... 40).map { String($0) })
        #expect(rows[2].fields == ["q,1", "2"])
        #expect(rows[3].fields == (1 ... 40).map { String($0) })
    }

    @Test
    func `By default a wider row is cut to the first row's width and flagged`() throws {
        let rows = try read("a\n1,2,3\n", config: CSVParserConfig())
        #expect(rows[1].fields == ["1"])
        #expect(rows[1].error != nil)
    }
}
