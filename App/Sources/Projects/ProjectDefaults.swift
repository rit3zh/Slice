//
//  ProjectDefaults.swift
//  Slice
//
//  Created by rit3zh CX on 11/30/26.
//

import Foundation
import SliceCore

/// The look and export settings someone chose to start every new recording with. Each is saved from a project in the
/// editor; until it is, new projects get a random wallpaper and export as the last export did.
@MainActor
final class ProjectDefaults: ObservableObject {
    static let shared = ProjectDefaults()

    @Published private(set) var look: FrameStyle? = ProjectDefaults.storedLook
    @Published private(set) var export: ExportSettings? = ProjectDefaults.storedExport

    private nonisolated static let lookKey = "defaults.look"
    private nonisolated static let exportKey = "defaults.export"

    /// The saved look's background image is copied here, under its own name, so it outlives the project it came from
    /// and the library image it may have been picked from.
    private nonisolated static var backgroundDirectory: URL {
        BackgroundLibrary.directory.deletingLastPathComponent().appendingPathComponent("Default Background")
    }

    nonisolated static var storedLook: FrameStyle? { decode(lookKey) }
    nonisolated static var storedExport: ExportSettings? { decode(exportKey) }

    /// The saved look's background image, if it has one and the copy is still there.
    nonisolated static var storedBackground: URL? {
        guard let path = storedLook?.backgroundImage else { return nil }
        let url = backgroundDirectory.appendingPathComponent((path as NSString).lastPathComponent)
        return FileManager.default.fileExists(atPath: url.path) ? url : nil
    }

    func saveLook(_ style: FrameStyle, from bundle: ProjectBundle) throws {
        let dir = Self.backgroundDirectory
        let fm = FileManager.default
        if let path = style.backgroundImage {
            let source = bundle.url.appendingPathComponent(path)
            let staged = fm.temporaryDirectory.appendingPathComponent(UUID().uuidString)
            try fm.createDirectory(at: staged, withIntermediateDirectories: true)
            try fm.copyItem(at: source, to: staged.appendingPathComponent(source.lastPathComponent))
            try? fm.removeItem(at: dir)
            try fm.createDirectory(at: dir.deletingLastPathComponent(), withIntermediateDirectories: true)
            try fm.moveItem(at: staged, to: dir)
        } else {
            try? fm.removeItem(at: dir)
        }
        try Self.store(style, Self.lookKey)
        look = style
    }

    func forgetLook() {
        UserDefaults.standard.removeObject(forKey: Self.lookKey)
        try? FileManager.default.removeItem(at: Self.backgroundDirectory)
        look = nil
    }

    func saveExport(_ settings: ExportSettings) throws {
        try Self.store(settings, Self.exportKey)
        export = settings
    }

    func forgetExport() {
        UserDefaults.standard.removeObject(forKey: Self.exportKey)
        export = nil
    }

    private nonisolated static func decode<T: Decodable>(_ key: String) -> T? {
        guard let data = UserDefaults.standard.data(forKey: key) else { return nil }
        return try? JSONDecoder().decode(T.self, from: data)
    }

    private nonisolated static func store(_ value: some Encodable, _ key: String) throws {
        UserDefaults.standard.set(try JSONEncoder().encode(value), forKey: key)
    }
}
