//
//  CheckDetailView.swift
//  PregnancyDesk
//
//  检查详情页（需求文档 7.4 / 7.11）：
//  建议孕周与建议日期只读；实际日期、完成开关、备注、报告照片可编辑。
//  上传的照片自动写入报告单模块，并带上本次检查名称与分类。
//

import PhotosUI
import SwiftData
import SwiftUI

struct CheckDetailView: View {

    let itemUID: UUID
    let profile: UserProfile
    let today: Date

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Query private var items: [CheckItem]
    @Query private var reports: [Report]

    @State private var actualDate: Date?
    @State private var isDone = false
    @State private var note = ""
    @State private var didLoad = false

    @State private var photoSelection: [PhotosPickerItem] = []
    @State private var showsCamera = false
    @State private var isImporting = false
    @State private var errorMessage: String?

    private var item: CheckItem? {
        items.first { $0.uid == itemUID }
    }

    private var relatedReports: [Report] {
        reports
            .filter { $0.relatedCheckUID == itemUID }
            .sorted { $0.date > $1.date }
    }

    var body: some View {
        ScrollView {
            if let item {
                VStack(spacing: Layout.cardSpacing) {
                    infoCard(item)
                    noteCard
                    photoCard(item)

                    if isImporting {
                        HStack(spacing: 8) {
                            ProgressView()
                            Text(Strings.Report.importing)
                                .font(Typography.font(.caption))
                                .foregroundStyle(Palette.secondaryText)
                        }
                    }
                }
                .padding(.horizontal, Layout.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, Layout.cardSpacing)
            } else {
                EmptyStateView(text: Strings.Check.empty, systemImage: "calendar")
                    .padding(Layout.pagePadding)
            }
        }
        .scrollIndicators(.hidden)
        .background(Palette.background)
        .safeAreaInset(edge: .bottom) {
            DisclaimerFooter()
                .background(Palette.background.opacity(0.96))
        }
        .navigationTitle(Strings.Check.detailTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(Strings.Common.save) { save() }
                    .fontWeight(.semibold)
                    .disabled(item == nil)
            }
        }
        .onAppear(perform: loadOnce)
        .onChange(of: photoSelection) { _, items in
            guard !items.isEmpty else { return }
            Task { await importPhotos(items) }
        }
        .sheet(isPresented: $showsCamera) {
            CameraPicker { image in
                saveCameraImage(image)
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

    // MARK: - 卡片

    private func infoCard(_ item: CheckItem) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(item.name)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)
                .fixedSize(horizontal: false, vertical: true)
                .padding(.bottom, 6)

            FormRow(title: Strings.Check.recommendedWeeks) {
                Text(item.weeksLabel)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.secondaryText)
            }

            Divider().overlay(Palette.divider)

            FormRow(title: Strings.Check.recommendedDate) {
                Text(DateUtils.Text.yearMonthDay(item.suggestedDate))
                    .font(Typography.number(.body))
                    .foregroundStyle(Palette.secondaryText)
            }

            Divider().overlay(Palette.divider)

            DateFieldRow(title: Strings.Check.actualDate, date: actualDate) { newValue in
                actualDate = newValue
            }

            Divider().overlay(Palette.divider)

            FormRow(title: Strings.Check.isDone) {
                Toggle("", isOn: $isDone)
                    .labelsHidden()
                    .tint(Palette.pink)
            }

            if !item.detail.isEmpty {
                Text(item.detail)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.top, 6)
            }
        }
        .cardSurface()
        .onChange(of: isDone) { _, newValue in
            if newValue, actualDate == nil {
                actualDate = DateUtils.startOfDay(today)
            }
        }
    }

    private var noteCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Strings.Check.note)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)

            ZStack(alignment: .topLeading) {
                if note.isEmpty {
                    Text(Strings.Check.notePlaceholder)
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.secondaryText.opacity(0.7))
                        .padding(.top, 6)
                        .padding(.leading, 4)
                }
                TextEditor(text: $note)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 110)
                    .onChange(of: note) { _, newValue in
                        if newValue.count > Strings.Check.noteLimit {
                            note = String(newValue.prefix(Strings.Check.noteLimit))
                        }
                    }
            }
            .padding(8)
            .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            Text("\(note.count) / \(Strings.Check.noteLimit)")
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .cardSurface()
    }

    private func photoCard(_ item: CheckItem) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Strings.Check.photos)
                .font(Typography.font(.cardTitle))
                .foregroundStyle(Palette.primaryText)

            if relatedReports.isEmpty {
                Text(Strings.Report.empty)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
            } else {
                ScrollView(.horizontal) {
                    HStack(spacing: 10) {
                        ForEach(relatedReports, id: \.uid) { report in
                            AsyncThumbnail(fileName: report.fileName, maxPixel: 260, cornerRadius: 12)
                                .frame(width: 84, height: 108)
                        }
                    }
                }
                .scrollIndicators(.hidden)
            }

            HStack(spacing: 10) {
                PhotosPicker(
                    selection: $photoSelection,
                    maxSelectionCount: ReportStore.maximumBatchCount,
                    matching: .images,
                    photoLibrary: .shared()
                ) {
                    actionLabel(Strings.Check.library, systemImage: "photo")
                }

                Button {
                    openCamera()
                } label: {
                    actionLabel(Strings.Check.camera, systemImage: "camera")
                }
                .buttonStyle(.plain)
            }

            Text(Strings.Report.importBatchHint)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)
        }
        .cardSurface()
    }

    private func actionLabel(_ title: String, systemImage: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: systemImage)
            Text(title)
        }
        .font(Typography.font(.body))
        .foregroundStyle(Palette.primaryText)
        .frame(maxWidth: .infinity, minHeight: Layout.minimumTap)
        .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    // MARK: - 行为

    private func loadOnce() {
        guard !didLoad, let item else { return }
        didLoad = true
        actualDate = item.actualDate
        isDone = item.isDone
        note = item.note
    }

    private func save() {
        guard let item else { return }
        item.actualDate = actualDate
        item.isDone = isDone
        item.note = note
        try? context.save()
        WidgetSnapshotWriter.refresh(context: context, today: today)
        dismiss()
    }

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

    private func importPhotos(_ selection: [PhotosPickerItem]) async {
        guard let item else { return }
        isImporting = true
        defer {
            isImporting = false
            photoSelection = []
        }

        guard await PermissionManager.requestPhotoLibraryRead() else {
            errorMessage = Strings.Report.permissionDenied
            return
        }

        do {
            for photo in selection.prefix(ReportStore.maximumBatchCount) {
                guard let data = try await photo.loadTransferable(type: Data.self) else { continue }
                try ReportService.importData(
                    data,
                    name: item.name,
                    category: ReportCategory.inferred(fromCheckName: item.name),
                    date: actualDate ?? DateUtils.startOfDay(today),
                    relatedCheckUID: item.uid,
                    context: context
                )
            }
            if selection.count > ReportStore.maximumBatchCount {
                errorMessage = Strings.Report.tooManyImages
            }
        } catch let error as ReportImportError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = Strings.Report.importFailed
        }
    }

    private func saveCameraImage(_ image: UIImage) {
        guard let item else { return }
        do {
            try ReportService.importImage(
                image,
                name: item.name,
                category: ReportCategory.inferred(fromCheckName: item.name),
                date: actualDate ?? DateUtils.startOfDay(today),
                relatedCheckUID: item.uid,
                context: context
            )
        } catch let error as ReportImportError {
            errorMessage = error.errorDescription
        } catch {
            errorMessage = Strings.Report.importFailed
        }
    }
}
