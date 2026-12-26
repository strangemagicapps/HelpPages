import Foundation
import Testing

/// Finds the fixture books, headers and pages in the test resources.
enum Fixtures {
    static func book(_ name: String) throws -> URL {
        try resources.appending(path: name, directoryHint: .isDirectory)
    }

    static func header(_ name: String) throws -> String {
        try String(contentsOf: resources.appending(path: "Headers/\(name).md"), encoding: .utf8)
    }

    static func page(_ name: String) throws -> String {
        try String(contentsOf: resources.appending(path: "Pages/\(name).md"), encoding: .utf8)
    }

    /// The folder must not have the name `Resources`. The build system of
    /// Swift 6.3 puts it at the top of the bundle, and `resourceURL` would then
    /// be this folder, not the folder that contains it.
    private static var resources: URL {
        get throws {
            try #require(Bundle.module.resourceURL).appending(path: "Fixtures", directoryHint: .isDirectory)
        }
    }
}
