//
//  AvatarPickerSheet.swift
//  PregnancyDesk
//
//  头像选择（需求文档 7.1）：6 张内置插画或一张相册图片。
//  相册图片按头像尺寸重新编码后存入 Documents/Avatars，不保留原图，控制占用。
//

import PhotosUI
import SwiftData
import SwiftUI

enum AvatarStore {

    static var folderURL: URL {
        ReportStore.documentsURL.appendingPathComponent("Avatars", isDirectory: true)
    }

    static func load(named name: String) -> UIImage? {
        UIImage(contentsOfFile: folderURL.appendingPathComponent(name).path)
    }

    /// 清除全部数据时调用。
    static func deleteAll() {
        try? FileManager.default.removeItem(at: folderURL)
    }

    /// 等比裁切到正方形后写入，返回文件名。
    static func save(_ image: UIImage) throws -> String {
        let manager = FileManager.default
        if !manager.fileExists(atPath: folderURL.path) {
            try manager.createDirectory(at: folderURL, withIntermediateDirectories: true)
        }
        let side = min(image.size.width, image.size.height)
        let square = image.croppedToSquare(side: side, target: 240)
        guard let data = square.jpegData(compressionQuality: 0.9) else {
            throw ReportImportError.writeFailed
        }
        let fileName = "avatar-\(UUID().uuidString).jpg"
        try data.write(to: folderURL.appendingPathComponent(fileName), options: [.atomic])
        return fileName
    }
}

struct AvatarPickerSheet: View {

    let profile: UserProfile
    var onSaved: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var photoItem: PhotosPickerItem?
    @State private var errorMessage: String?

    private let columns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 3)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Layout.cardSpacing) {
                    Text(Strings.Home.avatarAccessibility)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)

                    LazyVGrid(columns: columns, spacing: 12) {
                        ForEach(0..<AvatarKind.illustrationCount, id: \.self) { index in
                            Button {
                                profile.avatarKind = .illustration(index)
                                try? context.save()
                                onSaved()
                                dismiss()
                            } label: {
                                AvatarIllustration(index: index)
                                    .frame(width: 84, height: 84)
                                    .overlay {
                                        Circle()
                                            .strokeBorder(
                                                isSelected(index: index) ? Palette.pink : Color.clear,
                                                lineWidth: 3
                                            )
                                    }
                            }
                            .buttonStyle(.plain)
                            .accessibilityLabel("内置头像 \(index + 1)")
                            .accessibilityAddTraits(isSelected(index: index) ? .isSelected : [])
                        }
                    }

                    PhotosPicker(
                        selection: $photoItem,
                        matching: .images,
                        photoLibrary: .shared()
                    ) {
                        HStack(spacing: 8) {
                            Image(systemName: "photo")
                            Text(Strings.Check.library)
                        }
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.primaryText)
                        .frame(maxWidth: .infinity, minHeight: Layout.minimumTap)
                        .background(Palette.inset, in: RoundedRectangle(cornerRadius: 14, style: .continuous))
                    }

                    if let errorMessage {
                        Text(errorMessage)
                            .font(Typography.font(.caption))
                            .foregroundStyle(Palette.primaryText)
                    }
                }
                .padding(Layout.pagePadding)
            }
            .background(Palette.background)
            .navigationTitle(Strings.Home.avatarAccessibility)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.Common.close) { dismiss() }
                }
            }
        }
        .onChange(of: photoItem) { _, newItem in
            guard let newItem else { return }
            Task { await importPhoto(newItem) }
        }
    }

    private func isSelected(index: Int) -> Bool {
        profile.avatarKind == .illustration(index)
    }

    private func importPhoto(_ item: PhotosPickerItem) async {
        do {
            guard let data = try await item.loadTransferable(type: Data.self),
                  let image = UIImage(data: data) else {
                errorMessage = Strings.Report.importFailed
                return
            }
            let fileName = try AvatarStore.save(image)
            let previous = profile.avatarPhotoName
            profile.avatarKindRaw = AvatarKind.photo.storageValue
            profile.avatarPhotoName = fileName
            try context.save()

            if let previous, previous != fileName {
                try? FileManager.default.removeItem(at: AvatarStore.folderURL.appendingPathComponent(previous))
            }
            onSaved()
            dismiss()
        } catch {
            errorMessage = Strings.Report.importFailed
        }
    }
}

private extension UIImage {
    /// 以中心为基准裁成正方形并缩放，避免头像被拉伸。
    func croppedToSquare(side: CGFloat, target: CGFloat) -> UIImage {
        let origin = CGPoint(x: (size.width - side) / 2, y: (size.height - side) / 2)
        guard let cgImage = cgImage?.cropping(to: CGRect(origin: origin, size: CGSize(width: side, height: side))) else {
            return self
        }
        let cropped = UIImage(cgImage: cgImage, scale: scale, orientation: imageOrientation)
        let targetSize = CGSize(width: target, height: target)
        let renderer = UIGraphicsImageRenderer(size: targetSize)
        return renderer.image { _ in
            cropped.draw(in: CGRect(origin: .zero, size: targetSize))
        }
    }
}
