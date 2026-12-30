import Foundation

enum AppInfo {
    static let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "ClawdNook"
    static let author = "Mx-huntr"
    static let authorURL = URL(string: "https://github.com/Mx-huntr")!
}
