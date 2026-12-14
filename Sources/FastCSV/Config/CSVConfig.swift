#if canImport(FoundationEssentials)
    import FoundationEssentials
#else
    import Foundation
#endif

/// Configuration options for CSV parsing and writing.
public struct CSVConfig {
    /// Delimiters used in the CSV file (field, row, quote).
    public let delimiter: Delimiter

    /// Size of the buffer used when reading from disk (in bytes). Ignored by the writer.
    /// A larger buffer size can improve performance when reading large files, but will use more
    /// memory. Defaults to 256 KB, which is a good balance for most use cases.
    public let readBufferSize: Int

    /// Whether to assume that the CSV file does not contain any quoted fields. Ignored by the writer.
    /// The parser will report an error if it encounters a quote character when this is true.
    /// Setting this to true can improve performance when parsing large files that do not contain
    /// any quoted fields, but it should only be used if you are certain that the file does not
    /// contain any quotes.
    public let assumeNoQuotes: Bool

    /// Date strategy for Date values. Defaults to ISO 8601 date-only (`yyyy-MM-dd`).
    /// Used by the writer for encoding and by the Codable decoder when no per-field
    /// override is provided.
    public let dateStrategy: CSVDateStrategy

    /// Whether rows may have different numbers of fields. Ignored by the writer.
    /// By default the first row sets the width: a longer row is cut to it and a row of
    /// another width carries a `rowError`. When this is true every row returns all of its
    /// fields, however many, and no row is flagged for its width. Useful for files with
    /// a preamble (a title or account line before the table) or ragged rows, where the
    /// caller works out the table itself.
    public let variableColumnCount: Bool

    public init(
        delimiter: Delimiter? = nil,
        readBufferSize: Int = 256 * 1024,
        assumeNoQuotes: Bool = false,
        dateStrategy: CSVDateStrategy = .iso8601Date,
        variableColumnCount: Bool = false,
    ) {
        self.delimiter = delimiter ?? CSVFormat.csv.delimiter
        self.readBufferSize = readBufferSize
        self.assumeNoQuotes = assumeNoQuotes
        self.dateStrategy = dateStrategy
        self.variableColumnCount = variableColumnCount
    }
}

/// Backward compatibility aliases.
public typealias CSVParserConfig = CSVConfig
public typealias CSVWriterConfig = CSVConfig
