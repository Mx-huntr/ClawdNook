import Foundation

enum AppInfo {
    /// Comes from `APP_NAME` in build.sh.
    static let name = Bundle.main.object(forInfoDictionaryKey: "CFBundleName") as? String ?? "ClawdNook"
    static let author = "Mx-huntr"
    static let authorURL = URL(string: "https://github.com/Mx-huntr")!
}
