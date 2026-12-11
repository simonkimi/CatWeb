import Foundation
import Photos
import ImageIO
import Darwin
#if os(iOS)
import Flutter
import UIKit
import UniformTypeIdentifiers
#else
import FlutterMacOS
import Cocoa
#endif

/// Shared Apple implementation; only explicit setup methods may present UI.
final class ImageSavePlugin: NSObject, FlutterPlugin {
    private weak var registrar: FlutterPluginRegistrar?
    private let worker = DispatchQueue(label: "ink.z31.catweb.image-save", qos: .utility)
    private var pendingPicker: FlutterResult?
    #if os(iOS)
    private var picker: UIDocumentPickerViewController?
    #endif

    init(registrar: FlutterPluginRegistrar) { self.registrar = registrar }

    static func register(with registrar: FlutterPluginRegistrar) {
        #if os(iOS)
        let messenger = registrar.messenger()
        #else
        let messenger = registrar.messenger
        #endif
        let channel = FlutterMethodChannel(name: "ink.z31.catweb/image_save", binaryMessenger: messenger)
        registrar.addMethodCallDelegate(ImageSavePlugin(registrar: registrar), channel: channel)
    }

    func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        let args = call.arguments as? [String: Any] ?? [:]
        switch call.method {
        case "requestAlbumAuthorization":
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { _ in self.reply(result, nil) }
        case "selectDirectory": selectDirectory(result)
        case "releaseDirectory":
            // Bookmarks do not hold an active access scope. Every operation
            // balances its own start/stop; replacing the stored bookmark suffices.
            result(nil)
        case "check":
            worker.async {
                do {
                    let reason: String
                    if args["mode"] as? String == "album" { reason = self.albumReason() }
                    else { reason = try self.checkDirectory(args["credential"] as? String) }
                    self.reply(result, ["authorized": reason == "ready", "reason": reason])
                } catch { self.replyError(result, error) }
            }
        case "save":
            guard let bytes = args["bytes"] as? FlutterStandardTypedData,
                  let name = args["fileName"] as? String else {
                result(FlutterError(code: "invalidInput", message: "Missing image data", details: nil)); return
            }
            if args["mode"] as? String == "album" {
                worker.async { self.savePhoto(bytes.data, name: name, result: result) }
            } else {
                worker.async {
                    do {
                        let receipt = try self.withDirectory(args["credential"] as? String) { url in
                            try self.writeFile(bytes.data, name: name, directory: url)
                        }
                        self.reply(result, receipt)
                    } catch { self.replyError(result, error) }
                }
            }
        default: result(FlutterMethodNotImplemented)
        }
    }

    private func albumReason() -> String {
        switch PHPhotoLibrary.authorizationStatus(for: .addOnly) {
        case .authorized, .limited: return "ready"
        case .notDetermined: return "notRequested"
        case .denied: return "denied"
        case .restricted: return "restricted"
        @unknown default: return "checkFailed"
        }
    }

    private struct SaveError: Error {
        let code: String
        let message: String
        init(_ code: String, _ message: String) { self.code = code; self.message = message }
    }
    private func reply(_ result: @escaping FlutterResult, _ value: Any?) {
        DispatchQueue.main.async { result(value) }
    }
    private func replyError(_ result: @escaping FlutterResult, _ error: Error) {
        let nsError = error as NSError
        let code: String
        if let typed = error as? SaveError { code = typed.code }
        else if nsError.domain == NSPOSIXErrorDomain {
            switch Int32(nsError.code) {
            case ENOSPC, EDQUOT: code = "noSpace"
            case EACCES, EPERM, EROFS: code = "denied"
            case ENOENT, ENOTDIR, ENODEV: code = "targetUnavailable"
            default: code = "io"
            }
        } else if nsError.domain == NSCocoaErrorDomain {
            switch nsError.code {
            case NSFileWriteOutOfSpaceError: code = "noSpace"
            case NSFileReadNoPermissionError, NSFileWriteNoPermissionError: code = "denied"
            case NSFileNoSuchFileError, NSFileReadNoSuchFileError: code = "targetUnavailable"
            default: code = "io"
            }
        } else { code = "io" }
        reply(result, FlutterError(code: code, message: nsError.localizedDescription, details: nsError.description))
    }

    private func savePhoto(_ data: Data, name: String, result: @escaping FlutterResult) {
        let reason = albumReason()
        guard reason == "ready" else {
            replyError(result, SaveError(reason, "Photo library is not authorized")); return
        }
        guard let image = CGImageSourceCreateWithData(data as CFData, nil), CGImageSourceGetCount(image) > 0 else {
            replyError(result, SaveError("unsupportedFormat", "Unsupported image data")); return
        }
        var identifier: String?
        PHPhotoLibrary.shared().performChanges({
            let request = PHAssetCreationRequest.forAsset()
            let options = PHAssetResourceCreationOptions()
            options.originalFilename = name
            request.addResource(with: .photo, data: data, options: options)
            identifier = request.placeholderForCreatedAsset?.localIdentifier
        }) { success, error in
            if success {
                var receipt: [String: Any] = ["fileName": name]
                if let identifier = identifier { receipt["identifier"] = identifier }
                self.reply(result, receipt)
            } else if self.albumReason() != "ready" {
                self.replyError(result, SaveError(self.albumReason(), "Photo library access changed"))
            } else if let error = error {
                let native = error as NSError
                if native.domain == PHPhotosErrorDomain && native.code == PHPhotosError.Code.invalidResource.rawValue {
                    self.replyError(result, SaveError("unsupportedFormat", native.localizedDescription))
                } else { self.replyError(result, error) }
            } else { self.replyError(result, SaveError("io", "Photo library did not save the image")) }
        }
    }

    private func bookmark(_ url: URL) throws -> [String: String] {
        guard url.startAccessingSecurityScopedResource() else { throw SaveError("denied", "Directory access was not granted") }
        defer { url.stopAccessingSecurityScopedResource() }
        #if os(iOS)
        let data = try url.bookmarkData(options: .minimalBookmark, includingResourceValuesForKeys: nil, relativeTo: nil)
        #else
        let data = try url.bookmarkData(options: .withSecurityScope, includingResourceValuesForKeys: nil, relativeTo: nil)
        #endif
        return ["credential": data.base64EncodedString(), "displayName": url.path]
    }

    private func withDirectory<T>(_ credential: String?, operation: (URL) throws -> T) throws -> T {
        guard let credential = credential, let data = Data(base64Encoded: credential) else {
            throw SaveError("authorizationExpired", "Invalid directory bookmark")
        }
        var stale = false
        let url: URL
        do {
            #if os(iOS)
            url = try URL(resolvingBookmarkData: data, options: .withoutUI, relativeTo: nil, bookmarkDataIsStale: &stale)
            #else
            url = try URL(resolvingBookmarkData: data, options: [.withSecurityScope, .withoutUI], relativeTo: nil, bookmarkDataIsStale: &stale)
            #endif
        } catch { throw SaveError("authorizationExpired", "Cannot resolve directory bookmark: \(error)") }
        guard !stale, url.startAccessingSecurityScopedResource() else {
            throw SaveError("authorizationExpired", "Directory bookmark is stale or no longer authorized")
        }
        defer { url.stopAccessingSecurityScopedResource() }
        var isDirectory: ObjCBool = false
        guard FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory), isDirectory.boolValue else {
            throw SaveError("targetUnavailable", "Directory is unavailable")
        }
        return try operation(url)
    }

    private func checkDirectory(_ credential: String?) throws -> String {
        try withDirectory(credential) { directory in
            let receipt = try writeFile(Data([0]), name: ".catweb-write-check-\(UUID().uuidString)", directory: directory)
            if let identifier = receipt["identifier"], let url = URL(string: identifier) {
                try FileManager.default.removeItem(at: url)
            }
        }
        return "ready"
    }

    private func writeFile(_ data: Data, name: String, directory: URL) throws -> [String: String] {
        var coordinatorError: NSError?
        var outcome: Result<[String: String], Error>?
        // Coordinate the directory so File Providers can synchronize new children.
        NSFileCoordinator().coordinate(writingItemAt: directory, options: [], error: &coordinatorError) { parent in
            outcome = Result { try self.writeExclusive(data, name: name, directory: parent) }
        }
        if let error = coordinatorError { throw error }
        guard let outcome = outcome else { throw SaveError("io", "File coordinator did not grant access") }
        return try outcome.get()
    }

    private func writeExclusive(_ data: Data, name: String, directory: URL) throws -> [String: String] {
        let ext = (name as NSString).pathExtension
        let stem = (name as NSString).deletingPathExtension
        for suffix in 0..<10000 {
            let candidate = suffix == 0 ? name : "\(stem) (\(suffix))" + (ext.isEmpty ? "" : ".\(ext)")
            let url = directory.appendingPathComponent(candidate)
            let fd = url.withUnsafeFileSystemRepresentation { Darwin.open($0!, O_WRONLY | O_CREAT | O_EXCL, S_IRUSR | S_IWUSR) }
            if fd < 0 {
                if errno == EEXIST { continue }
                throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno))
            }
            var saved = false
            defer {
                Darwin.close(fd)
                if !saved { try? FileManager.default.removeItem(at: url) }
            }
            try data.withUnsafeBytes { (buffer: UnsafeRawBufferPointer) in
                var offset = 0
                while offset < buffer.count {
                    let count = Darwin.write(fd, buffer.baseAddress!.advanced(by: offset), buffer.count - offset)
                    if count < 0 && errno == EINTR { continue }
                    if count <= 0 { throw NSError(domain: NSPOSIXErrorDomain, code: Int(count == 0 ? EIO : errno)) }
                    offset += count
                }
            }
            guard Darwin.fsync(fd) == 0 else { throw NSError(domain: NSPOSIXErrorDomain, code: Int(errno)) }
            saved = true
            return ["fileName": candidate, "identifier": url.absoluteString]
        }
        throw SaveError("io", "Too many filename collisions")
    }

    private func selectDirectory(_ result: @escaping FlutterResult) {
        guard pendingPicker == nil else { result(FlutterError(code: "io", message: "Another directory picker is active", details: nil)); return }
        pendingPicker = result
        #if os(iOS)
        guard var presenter = registrar?.viewController else {
            pendingPicker = nil
            result(FlutterError(code: "targetUnavailable", message: "No view controller", details: nil)); return
        }
        while let presented = presenter.presentedViewController { presenter = presented }
        let picker = UIDocumentPickerViewController(forOpeningContentTypes: [.folder], asCopy: false)
        picker.delegate = self
        picker.allowsMultipleSelection = false
        picker.presentationController?.delegate = self
        self.picker = picker
        presenter.present(picker, animated: true)
        #else
        let panel = NSOpenPanel()
        panel.canChooseFiles = false
        panel.canChooseDirectories = true
        panel.allowsMultipleSelection = false
        panel.canCreateDirectories = true
        let completion: (NSApplication.ModalResponse) -> Void = { response in
            self.pendingPicker = nil
            guard response == .OK, let url = panel.url else { result(nil); return }
            do { result(try self.bookmark(url)) } catch { self.replyError(result, error) }
        }
        if let window = registrar?.view?.window { panel.beginSheetModal(for: window, completionHandler: completion) }
        else { panel.begin(completionHandler: completion) }
        #endif
    }
}

#if os(iOS)
extension ImageSavePlugin: UIDocumentPickerDelegate, UIAdaptivePresentationControllerDelegate {
    func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
        guard let result = pendingPicker else { return }
        pendingPicker = nil
        picker = nil
        guard let url = urls.first else { result(nil); return }
        do { result(try bookmark(url)) } catch { replyError(result, error) }
    }
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) { cancelPicker() }
    func presentationControllerDidDismiss(_ presentationController: UIPresentationController) { cancelPicker() }
    private func cancelPicker() {
        let result = pendingPicker
        pendingPicker = nil
        picker = nil
        result?(nil)
    }
}
#endif
