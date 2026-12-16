import Foundation
import AppKit

final class IconStore {
    static let shared = IconStore()

    private let cache = NSCache<NSString, NSImage>()
    private var memoryPressureSource: DispatchSourceMemoryPressure?

    private init() {
        cache.countLimit = 64
        let source = DispatchSource.makeMemoryPressureSource(eventMask: [.warning, .critical],
                                                             queue: .main)
        source.setEventHandler { [weak self] in
            self?.clear()
        }
        memoryPressureSource = source
        source.resume()
    }

    deinit {
        memoryPressureSource?.cancel()
    }

    func icon(for app: AppInfo) -> NSImage {
        if PerformanceMode.current == .full, app.icon !== AppInfo.transparentPlaceholderIcon {
            return app.icon
        }
        return icon(forPath: app.url.path)
    }

    func icon(forPath path: String) -> NSImage {
        let key = path as NSString
        if let cached = cache.object(forKey: key) {
            return cached
        }
        let icon = NSWorkspace.shared.icon(forFile: path)
        cache.setObject(icon, forKey: key)
        return icon
    }

    func clear() {
        cache.removeAllObjects()
        FolderIconBitmapCache.shared.clear()
    }
}

final class FolderPreviewCache {
    static let shared = FolderPreviewCache()

    private let cache = NSCache<NSString, NSImage>()
    private var memoryPressureSource: DispatchSourceMemoryPressure?

    private init() {
        cache.countLimit = 48
        let source = DispatchSource.makeMemoryPressureSource(eventMask: [.warning, .critical],
                                                             queue: .main)
        source.setEventHandler { [weak self] in
            self?.clear()
        }
        memoryPressureSource = source
        source.resume()
    }

    deinit {
        memoryPressureSource?.cancel()
    }

    func image(forKey key: String) -> NSImage? {
        cache.object(forKey: key as NSString)
    }

    func store(_ image: NSImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }

    func clear() {
        cache.removeAllObjects()
    }
}
