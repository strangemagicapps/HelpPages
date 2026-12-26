import Foundation

extension HelpBook {
    /// Finds the file of an image from its path in a page. Gives `nil` when
    /// the file does not exist, or is not in the folder of the book.
    public func imageFile(at path: String) -> URL? {
        guard !path.isEmpty, !path.hasPrefix("/") else { return nil }
        let folderPath = folder.standardizedFileURL.path(percentEncoded: false)
        let file = folder.appending(path: path).standardizedFileURL
        let filePath = file.path(percentEncoded: false)
        guard filePath.hasPrefix(folderPath.hasSuffix("/") ? folderPath : folderPath + "/") else { return nil }

        var isFolder: ObjCBool = false
        guard FileManager.default.fileExists(atPath: filePath, isDirectory: &isFolder), !isFolder.boolValue else {
            return nil
        }
        return file
    }
}
