//
//  ImageLoader.swift
//  PregnancyDesk
//
//  报告单缩略图的异步加载与内存缓存（需求文档 10.4：缩略图异步加载，不掉帧）。
//  原图只在全屏查看时按需解码，列表滚动只处理缩略图。
//

import ImageIO
import SwiftUI
import UIKit

final class ImageCache {

    static let shared = ImageCache()

    private let cache = NSCache<NSString, UIImage>()

    private init() {
        cache.countLimit = 120
    }

    func image(forKey key: String) -> UIImage? {
        cache.object(forKey: key as NSString)
    }

    func store(_ image: UIImage, forKey key: String) {
        cache.setObject(image, forKey: key as NSString)
    }

    func removeAll() {
        cache.removeAllObjects()
    }
}

enum ImageLoader {

    /// 缩略图：按最长边降采样解码，避免大图直接进内存。
    static func thumbnail(fileName: String, maxPixel: CGFloat = 400) async -> UIImage? {
        let key = "thumb-\(Int(maxPixel))-\(fileName)"
        if let cached = ImageCache.shared.image(forKey: key) { return cached }

        let url = ReportStore.fileURL(for: fileName)
        let image: UIImage? = await Task.detached(priority: .userInitiated) {
            guard let source = CGImageSourceCreateWithURL(url as CFURL, nil) else { return nil }
            let options: [CFString: Any] = [
                kCGImageSourceCreateThumbnailFromImageAlways: true,
                kCGImageSourceCreateThumbnailWithTransform: true,
                kCGImageSourceThumbnailMaxPixelSize: maxPixel
            ]
            guard let cgImage = CGImageSourceCreateThumbnailAtIndex(source, 0, options as CFDictionary) else {
                return nil
            }
            return UIImage(cgImage: cgImage)
        }.value

        if let image {
            ImageCache.shared.store(image, forKey: key)
        }
        return image
    }

    /// 原图：全屏查看时使用。
    static func fullImage(fileName: String) async -> UIImage? {
        let key = "full-\(fileName)"
        if let cached = ImageCache.shared.image(forKey: key) { return cached }

        let url = ReportStore.fileURL(for: fileName)
        let image: UIImage? = await Task.detached(priority: .userInitiated) {
            guard let data = try? Data(contentsOf: url) else { return nil }
            return UIImage(data: data)
        }.value

        if let image {
            ImageCache.shared.store(image, forKey: key)
        }
        return image
    }
}

/// 异步缩略图视图，占位保持固定比例，避免滚动时跳动。
struct AsyncThumbnail: View {

    let fileName: String
    var maxPixel: CGFloat = 400
    var cornerRadius: CGFloat = 14

    @State private var image: UIImage?

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                .fill(Palette.inset)

            if let image {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            } else {
                Image(systemName: "doc.text.image")
                    .font(.system(size: 20, weight: .light))
                    .foregroundStyle(Palette.secondaryText.opacity(0.6))
            }
        }
        .task(id: fileName) {
            image = await ImageLoader.thumbnail(fileName: fileName, maxPixel: maxPixel)
        }
    }
}
