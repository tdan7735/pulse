import Foundation

enum Codex {
    struct Window: Decodable { let usedPercent: Int32, windowDurationMins: Int, resetsAt: Double? }
    struct Limits: Decodable { let primary: Window?, secondary: Window? }
    struct Result: Decodable { let rateLimits: Limits }
    struct Reply: Decodable { let id: Int, result: Result }
    static func fetch() throws -> Sample {
        let p = Process()
        let input = Pipe()
        let output = Pipe()
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        guard
            let path = [
                home + "/.local/bin/codex", "/opt/homebrew/bin/codex", "/usr/local/bin/codex",
            ].first(where: FileManager.default.isExecutableFile)
        else { throw CocoaError(.fileNoSuchFile) }
        p.executableURL = URL(fileURLWithPath: path)
        p.arguments = ["app-server"]
        p.standardInput = input
        p.standardOutput = output
        p.standardError = FileHandle.nullDevice
        try p.run()
        defer { if p.isRunning { p.terminate() } }
        DispatchQueue.global().asyncAfter(deadline: .now() + 25) {
            if p.isRunning { p.terminate() }
        }
        func send(_ msg: String) throws {
            try input.fileHandleForWriting.write(contentsOf: Data((msg + "\n").utf8))
        }
        try send(
            #"{"id":1,"method":"initialize","params":{"clientInfo":{"name":"pulse","version":"1"}}}"#
        )
        var buffer = Data()
        while true {
            let chunk = output.fileHandleForReading.availableData
            if chunk.isEmpty { throw CocoaError(.fileReadUnknown) }
            buffer.append(chunk)
            while let end = buffer.firstIndex(of: 10) {
                let line = buffer.prefix(upTo: end)
                buffer.removeSubrange(...end)
                guard let obj = try JSONSerialization.jsonObject(with: line) as? [String: Any],
                    let id = obj["id"] as? Int
                else { continue }
                if id == 1 {
                    try send(#"{"method":"initialized","params":{}}"#)
                    try send(#"{"id":2,"method":"account/rateLimits/read","params":null}"#)
                } else if id == 2 {
                    let l = try JSONDecoder().decode(Reply.self, from: line).result.rateLimits
                    let rows = [l.primary, l.secondary].compactMap { w -> Reading? in
                        guard let w, w.windowDurationMins > 0 else { return nil }
                        let left = pulse_remaining(w.usedPercent)
                        guard left >= 0 else { return nil }
                        return Reading(
                            minutes: w.windowDurationMins, left: left,
                            reset: w.resetsAt.map(Date.init(timeIntervalSince1970:)))
                    }
                    guard !rows.isEmpty else { throw CocoaError(.fileReadCorruptFile) }
                    return Sample(rows: rows, date: Date())
                }
            }
        }
    }
}
