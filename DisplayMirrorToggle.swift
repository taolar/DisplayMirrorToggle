import CoreGraphics
import Foundation

private struct SavedProfile: Codable {
    let displayIDs: [String]
    let arguments: [String]
}

private struct ToggleFailure: LocalizedError {
    let message: String
    var errorDescription: String? { message }
}

private let displayplacerPaths = [
    "/opt/homebrew/bin/displayplacer",
    "/usr/local/bin/displayplacer"
]

private var profileURL: URL {
    FileManager.default.homeDirectoryForCurrentUser
        .appendingPathComponent("Library/Application Support/DisplayMirrorToggle", isDirectory: true)
        .appendingPathComponent("extended-profile.json")
}

private func onlineDisplays() throws -> [CGDirectDisplayID] {
    var count: CGDisplayCount = 0
    guard CGGetOnlineDisplayList(0, nil, &count) == .success else {
        throw ToggleFailure(message: "读取屏幕状态失败。")
    }
    var displays = [CGDirectDisplayID](repeating: 0, count: Int(count))
    guard CGGetOnlineDisplayList(count, &displays, &count) == .success else {
        throw ToggleFailure(message: "读取屏幕状态失败。")
    }
    return Array(displays.prefix(Int(count)))
}

private func displayplacerPath() throws -> String {
    guard let path = displayplacerPaths.first(where: FileManager.default.isExecutableFile(atPath:)) else {
        throw ToggleFailure(message: "找不到 displayplacer。请重新安装后再运行屏幕镜像开关。")
    }
    return path
}

private func run(_ executable: String, arguments: [String]) throws -> (status: Int32, output: String) {
    let process = Process()
    process.executableURL = URL(fileURLWithPath: executable)
    process.arguments = arguments
    let pipe = Pipe()
    process.standardOutput = pipe
    process.standardError = pipe
    try process.run()
    let data = pipe.fileHandleForReading.readDataToEndOfFile()
    process.waitUntilExit()
    return (process.terminationStatus, String(decoding: data, as: UTF8.self))
}

private func currentExtendedProfile(using executable: String) throws -> SavedProfile {
    let result = try run(executable, arguments: ["list"])
    guard result.status == 0 else {
        throw ToggleFailure(message: "无法保存当前屏幕布局：\(result.output.trimmingCharacters(in: .whitespacesAndNewlines))")
    }

    // The final command printed by displayplacer is its exact current-layout profile.
    guard let line = result.output.components(separatedBy: .newlines)
        .last(where: { $0.hasPrefix("displayplacer \"id:") }) else {
        throw ToggleFailure(message: "无法识别当前屏幕布局，未更改显示设置。")
    }
    let expression = try NSRegularExpression(pattern: #""([^"\n]+)""#)
    let lineRange = NSRange(line.startIndex..<line.endIndex, in: line)
    let arguments = expression.matches(in: line, range: lineRange).compactMap { match -> String? in
        guard let range = Range(match.range(at: 1), in: line) else { return nil }
        return String(line[range])
    }
    guard arguments.count == 2,
          arguments.allSatisfy({ $0.hasPrefix("id:") && $0.contains(" origin:") && !$0.contains("+") }) else {
        throw ToggleFailure(message: "当前布局不是可保存的双屏扩展模式，未更改显示设置。")
    }
    let ids = arguments.compactMap { $0.split(separator: " ").first.map(String.init) }
    guard ids.count == 2, Set(ids).count == 2 else {
        throw ToggleFailure(message: "无法确认两个屏幕的身份，未更改显示设置。")
    }
    return SavedProfile(displayIDs: ids, arguments: arguments)
}

private func save(_ profile: SavedProfile) throws {
    let folder = profileURL.deletingLastPathComponent()
    try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
    try JSONEncoder().encode(profile).write(to: profileURL, options: .atomic)
}

private func setMirroring(_ display: CGDirectDisplayID, master: CGDirectDisplayID) throws {
    var configuration: CGDisplayConfigRef?
    let startResult = CGBeginDisplayConfiguration(&configuration)
    guard startResult == .success, let configuration else {
        throw ToggleFailure(message: "无法开始屏幕切换（错误 \(startResult.rawValue)）。")
    }
    let configureResult = CGConfigureDisplayMirrorOfDisplay(configuration, display, master)
    guard configureResult == .success else {
        CGCancelDisplayConfiguration(configuration)
        throw ToggleFailure(message: "屏幕切换失败（错误 \(configureResult.rawValue)）。")
    }
    let completeResult = CGCompleteDisplayConfiguration(configuration, .permanently)
    guard completeResult == .success else {
        throw ToggleFailure(message: "屏幕切换未完成（错误 \(completeResult.rawValue)）。")
    }
}

private func toggle() throws -> String {
    let displays = try onlineDisplays()
    guard displays.count == 2 else {
        throw ToggleFailure(message: "当前检测到 \(displays.count) 块屏幕。请连接好两块屏幕后再双击此程序。")
    }
    let mirroredDisplay = displays.first { CGDisplayMirrorsDisplay($0) != kCGNullDirectDisplay }

    if let mirroredDisplay {
        if let data = try? Data(contentsOf: profileURL),
           let profile = try? JSONDecoder().decode(SavedProfile.self, from: data),
           let executable = try? displayplacerPath() {
            let currentList = try run(executable, arguments: ["list"])
            let matchingIDs = profile.displayIDs.allSatisfy { currentList.output.contains(String($0.dropFirst(3))) }
            if currentList.status == 0 && matchingIDs {
                let restore = try run(executable, arguments: profile.arguments)
                if restore.status == 0,
                   try onlineDisplays().allSatisfy({ CGDisplayMirrorsDisplay($0) == kCGNullDirectDisplay }) {
                    try? FileManager.default.removeItem(at: profileURL)
                    return "已恢复双屏扩展显示和原来的排列。"
                }
            }
        }
        try setMirroring(mirroredDisplay, master: kCGNullDirectDisplay)
        try? FileManager.default.removeItem(at: profileURL)
        return "已恢复双屏扩展显示；原布局未能自动恢复，请在系统设置中检查排列。"
    }

    let executable = try displayplacerPath()
    let profile = try currentExtendedProfile(using: executable)
    try save(profile)
    let main = CGMainDisplayID()
    guard displays.contains(main), let secondary = displays.first(where: { $0 != main }) else {
        throw ToggleFailure(message: "无法确认主屏幕，未更改显示设置。")
    }
    try setMirroring(secondary, master: main)
    return "已切换为双屏镜像显示。"
}

do {
    print(try toggle())
} catch {
    let message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
    fputs("\(message)\n", stderr)
    exit(1)
}
