import Foundation

/// A small reader for comma separated text with quoted cells (RFC 4180).
enum CSV {
    /// Rows of cells. Handles quotes, doubled quotes, and commas and line breaks inside quotes.
    static func parse(_ text: String) -> [[String]] {
        var rows: [[String]] = []
        var row: [String] = []
        var cell = String.UnicodeScalarView()
        var inQuotes = false
        var cellStarted = false
        var scalars = text.unicodeScalars.makeIterator()
        var pending: Unicode.Scalar? = nil

        func next() -> Unicode.Scalar? {
            if let p = pending { pending = nil; return p }
            return scalars.next()
        }
        func endCell() { row.append(String(cell)); cell = String.UnicodeScalarView(); cellStarted = false }
        func endRow() {
            endCell()
            if !(row.count == 1 && row[0].isEmpty) { rows.append(row) }
            row = []
        }

        while let c = next() {
            if c == "\u{FEFF}" && rows.isEmpty && row.isEmpty && !cellStarted { continue }
            if inQuotes {
                if c == "\"" {
                    if let n = next() {
                        if n == "\"" { cell.append(c) } else { inQuotes = false; pending = n }
                    } else { inQuotes = false }
                } else { cell.append(c) }
                continue
            }
            switch c {
            case "\"" where !cellStarted: inQuotes = true; cellStarted = true
            case ",": endCell()
            case "\r":
                if let n = next(), n != "\n" { pending = n }
                endRow()
            case "\n": endRow()
            default: cell.append(c); cellStarted = true
            }
        }
        if cellStarted || !row.isEmpty || !cell.isEmpty { endRow() }
        return rows
    }
}
