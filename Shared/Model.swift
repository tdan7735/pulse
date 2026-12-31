import Foundation
struct Reading: Codable {
    let minutes:Int, left:Int32, reset:Date?
}
struct Sample: Codable {
    let rows:[Reading], date:Date
    static var file:URL {
        #if LOCAL_MENU
        let root = URL.applicationSupportDirectory
        #else
        let root = FileManager.default.containerURL(forSecurityApplicationGroupIdentifier: "group.dev.dannytran.Pulse") ?? URL.applicationSupportDirectory
        #endif
        return root.appendingPathComponent("PulseUsage.json")
    }
    static var saved:Sample? { try? JSONDecoder().decode(Self.self,from: Data(contentsOf:file)) }
}
