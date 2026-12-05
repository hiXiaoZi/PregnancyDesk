//
//  ReportImportSheet.swift
//  PregnancyDesk
//
//  导入报告单（需求文档 7.11）：相册多选或直接拍照，上限 20 张；
//  批量导入时统一选择分类与关联产检项，之后可单张修改；
//  图片原样入库，不压缩、不上传；存储不足时明确报错。
//

import PhotosUI
import SwiftData
import SwiftUI

struct ReportImportSheet: View {

    let profile: UserProfile
    var onImported: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @Query(sort: [SortDescriptor(\CheckItem.sortIndex)]) private var checks: [CheckItem]

    @State private var selection: [PhotosPickerItem] = []
    @State private var category: ReportCategory = .other
    @State private var relatedUID: UUID?
    @State private var pickedDate = Date()
    @State private var showsCamera = false
    @State private var cameraImage: UIImage?
    @State private var isImporting = false
    @State private var errorMessage: String?

    private var relatedCheck: CheckItem? {
        checks.first { $0.uid == relatedUID }
    }

    private var totalCount: Int {
        selection.count + (cameraImage == nil ? 0 : 1)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Layout.cardSpacing) {
                    sourceCard
                    detailCard
                    importButton
                }
                .padding(.horizontal, Layout.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 24)
            }
            .scrollIndicators(.hidden)
            .background(Palette.background)
            .navigationTitle(Strings.Report.importTitle)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.Common.cancel) { dismiss() }
                }
            }
            .sheet(isPresented: $showsCamera) {
                CameraPicker { image in
                    cameraImage = image
                }
                .ignoresSafeArea()
            }
            .alert(Strings.Report.importFailed, isPresented: Binding(
                get: { errorMessage != nil },
                set: { if !$0 { errorMessage = nil } }
            )) {
                Button(Strings.Common.confirm, role: .cancel) { errorMessage = nil }
            } message: {
                Text(errorMessage ?? Strings.Report.importFailed)
            }
        }
    }

    // MARK: - 来源

    private var sourceCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Strings.Report.importBatchHint)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            HStack(spacing: 10) {
                PhotosPicker(
                    selection: $selection,
                    maxSelectionCount: ReportStore.maximumBatchCount,
                    matching: .images,
                    photoLibrary: .shared()
                ) {
                    sourceLabel(Strings.Report.importFromLibrary, systemImage: "photo.on.rectangle")
                }

                Button {
                    openCamera()
                } label: {
                    sourceLabel(Strings.Report.importFromCamera, systemImage: "camera")
                }
                .buttonStyle(.plain)
            }

            if totalCount > 0 {
                Text("已选择 \(totalCount) 张")
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.primaryText)
            }

            if let cameraImage {
                HStack(spacing: 10) {
                    Image(uiImage: cameraImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: 56, height: 72)
                        .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

                    Text(Strings.Report.importFromCamera)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)

                    Spacer(minLength: 6)

                    Button(Strings.Common.delete) { self.cameraImage = nil }
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                }
            }
        }
        .cardSurface()
    }

    private func sourceLabel(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(title)
        }
        .font(Typography.font(.body))
        .foregroundStyle(Palette.primaryText)
        .frame(maxWidth: .infinity, minHeight: Layout.minimumTap)
        .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - 统一信息

    private var detailCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(Strings.Report.category)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(ReportCategory.allCases, id: \.rawValue) { item in
                    TagChip(title: item.title, isSelected: category == item) {
                        category = item
                    }
                }
            }

            Divider().overlay(Palette.divider)

            FormRow(title: Strings.Report.relatedCheck) {
                Picker("", selection: $relatedUID) {
                    Text(Strings.Report.importNone).tag(UUID?.none)
                    ForEach(checks.filter { $0.isVisibleInPlan }, id: \.uid) { item in
                        Text(item.name).tag(UUID?.some(item.uid))
                    }
                }
                .labelsHidden()
                .tint(Palette.secondaryText)
            }

            Divider().overlay(Palette.divider)

            DateFieldRow(
                title: Strings.Report.date,
                date: pickedDate,
                range: Date.distantPast...DateUtils.startOfDay(Date()),
                allowsClear: false
            ) { newValue in
                pickedDate = newValue ?? pickedDate
            }

            Text("单张超过 20MB 时会提示加载较慢，仍可继续导入。")
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
        }
        .cardSurface()
    }

    private var importButton: some View {
        Button {
            Task { await startImport() }
        } label: {
            HStack(spacing: 8) {
                if isImporting {
                    ProgressView().tint(Palette.primaryText)
                }
                Text(isImporting ? Strings.Report.importing : Strings.Report.importStart)
                    .font(Typography.font(.cardTitle))
            }
            .foregroundStyle(Palette.primaryText)
            .frame(maxWidth: .infinity, minHeight: 52)
            .background(Palette.pink, in: Capsule())
        }
        .buttonStyle(.plain)
        .disabled(isImporting || totalCount == 0)
        .opacity(totalCount == 0 ? 0.5 : 1)
    }

    // MARK: - 行为

    private func openCamera() {
        guard PermissionManager.isCameraAvailable else {
            errorMessage = Strings.Report.cameraUnavailable
            return
        }
        Task {
            if await PermissionManager.requestCamera() {
                showsCamera = true
            } else {
                errorMessage = Strings.Permission.cameraDenied
            }
        }
    }

    private func startImport() async {
        guard totalCount > 0 else { return }
        isImporting = true
        defer { isImporting = false }

        let name = relatedCheck?.name ?? ReportService.defaultName(for: pickedDate)
        let date = DateUtils.startOfDay(pickedDate)
        var hasLargeImage = false

        do {
            if let cameraImage {
                try ReportService.importImage(
                    cameraImage,
                    name: name,
                    category: category,
                    date: date,
                    relatedCheckUID: relatedUID,
                    context: context
                )
            }

            if !selection.isEmpty {
                guard await PermissionManager.requestPhotoLibraryRead() else {
                    errorMessage = Strings.Report.permissionDenied
                    return
                }
                for photo in selection.prefix(ReportStore.maximumBatchCount) {
                    guard let data = try await photo.loadTransferable(type: Data.self) else { continue }
                    if Int64(data.count) > ReportStore.largeFileThreshold {
                        hasLargeImage = true
                    }
                    try ReportService.importData(
                        data,
                        name: name,
                        category: category,
                        date: date,
                        relatedCheckUID: relatedUID,
                        context: context
                    )
                }
            }

            if hasLargeImage {
                ToastQueue.enqueue(Strings.Report.largeImageWarning)
            }
            onImported()
            Haptics.success()
            dismiss()
        } catch let error as ReportImportError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = Strings.Report.importFailed
        }
    }
}
