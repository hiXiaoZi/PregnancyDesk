//
//  ReportFullscreenView.swift
//  PregnancyDesk
//
//  报告单全屏查看（需求文档 7.10）：双指缩放、双击放大、
//  多图左右滑动切换、保存到相册、分享、编辑信息、删除。
//  查看页使用黑色底作为照片展示面，控制项为白色。
//

import SwiftData
import SwiftUI

struct ReportFullscreenView: View {

    let startUID: UUID
    let profile: UserProfile

    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    @Query(sort: [SortDescriptor(\Report.date, order: .reverse)]) private var reports: [Report]

    @State private var selection: UUID
    @State private var editing: Report?
    @State private var pendingDelete: Report?
    @State private var toastMessage: String?
    @State private var isSaving = false

    init(startUID: UUID, profile: UserProfile) {
        self.startUID = startUID
        self.profile = profile
        _selection = State(initialValue: startUID)
    }

    private var current: Report? {
        reports.first { $0.uid == selection } ?? reports.first
    }

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()

            if reports.isEmpty {
                Text(Strings.Report.imageMissing)
                    .font(Typography.font(.body))
                    .foregroundStyle(.white.opacity(0.7))
            } else {
                TabView(selection: $selection) {
                    ForEach(reports, id: \.uid) { report in
                        ZoomableImage(fileName: report.fileName)
                            .tag(report.uid)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .ignoresSafeArea()
            }
        }
        .safeAreaInset(edge: .top) {
            topBar
        }
        .safeAreaInset(edge: .bottom) {
            bottomBar
        }
        .toast($toastMessage)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.hidden, for: .navigationBar)
        .sheet(item: $editing) { report in
            ReportEditSheet(report: report, profile: profile)
        }
        .alert(Strings.Report.deleteTitle, isPresented: Binding(
            get: { pendingDelete != nil },
            set: { if !$0 { pendingDelete = nil } }
        )) {
            Button(Strings.Common.cancel, role: .cancel) { pendingDelete = nil }
            Button(Strings.Common.delete, role: .destructive) {
                deleteCurrent()
            }
        } message: {
            Text(Strings.Report.deleteMessage)
        }
        .onChange(of: reports.count) { _, newValue in
            if newValue == 0 { dismiss() }
        }
    }

    // MARK: - 顶栏

    private var topBar: some View {
        HStack(spacing: 10) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundStyle(.white)
                    .frame(width: Layout.minimumTap, height: Layout.minimumTap)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Strings.Common.back)

            VStack(alignment: .leading, spacing: 1) {
                Text(current?.name ?? "")
                    .font(Typography.font(.caption))
                    .foregroundStyle(.white)
                    .lineLimit(1)
                Text(current.map { DateUtils.Text.monthDayWeekday($0.date) } ?? "")
                    .font(Typography.font(.caption))
                    .foregroundStyle(.white.opacity(0.65))
            }

            Spacer(minLength: 6)

            Text(Strings.Report.zoomHint)
                .font(Typography.font(.caption))
                .foregroundStyle(.white.opacity(0.5))
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.black.opacity(0.55))
    }

    // MARK: - 底栏

    private var bottomBar: some View {
        HStack(spacing: 4) {
            barButton(title: Strings.Report.saveToAlbum, systemImage: "square.and.arrow.down") {
                saveToAlbum()
            }

            if let url = current?.imageURL {
                ShareLink(item: url) {
                    barLabel(title: Strings.Report.share, systemImage: "square.and.arrow.up")
                }
            }

            barButton(title: Strings.Report.editInfo, systemImage: "pencil") {
                editing = current
            }

            barButton(title: Strings.Common.delete, systemImage: "trash") {
                pendingDelete = current
            }
        }
        .padding(.horizontal, 8)
        .padding(.vertical, 6)
        .background(Color.black.opacity(0.55))
        .disabled(current == nil)
    }

    private func barButton(title: String, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            barLabel(title: title, systemImage: systemImage)
        }
        .buttonStyle(.plain)
    }

    private func barLabel(title: String, systemImage: String) -> some View {
        VStack(spacing: 4) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .regular))
            Text(title)
                .font(Typography.font(.caption))
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, minHeight: Layout.minimumTap)
        .contentShape(Rectangle())
    }

    // MARK: - 行为

    private func saveToAlbum() {
        guard let report = current, !isSaving else { return }
        isSaving = true
        Task {
            defer { isSaving = false }
            guard let image = await ImageLoader.fullImage(fileName: report.fileName) else {
                toastMessage = Strings.Report.imageMissing
                return
            }
            do {
                try await PermissionManager.saveImageToAlbum(image)
                toastMessage = Strings.Report.savedToAlbum
            } catch {
                toastMessage = Strings.Report.saveToAlbumFailed
            }
        }
    }

    private func deleteCurrent() {
        guard let report = pendingDelete else { return }
        let nextSelection = reports.first { $0.uid != report.uid }?.uid
        ReportService.delete(report, context: context)
        pendingDelete = nil

        if let nextSelection {
            selection = nextSelection
        }
    }
}

// MARK: - 可缩放图片

struct ZoomableImage: View {

    let fileName: String

    @State private var image: UIImage?
    @State private var isLoading = true
    @State private var scale: CGFloat = 1
    @State private var baseScale: CGFloat = 1
    @State private var offset: CGSize = .zero
    @State private var baseOffset: CGSize = .zero

    var body: some View {
        GeometryReader { proxy in
            ZStack {
                Color.black
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: proxy.size.width, height: proxy.size.height)
                        .scaleEffect(scale)
                        .offset(offset)
                        .gesture(dragGesture, including: scale > 1 ? .all : .none)
                        .simultaneousGesture(magnifyGesture)
                        .simultaneousGesture(
                            TapGesture(count: 2).onEnded { toggleZoom() }
                        )
                } else if isLoading {
                    ProgressView()
                        .tint(.white)
                } else {
                    VStack(spacing: 8) {
                        Image(systemName: "photo")
                            .font(.system(size: 26, weight: .light))
                        Text(Strings.Report.imageMissing)
                            .font(Typography.font(.caption))
                    }
                    .foregroundStyle(.white.opacity(0.7))
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .clipped()
        }
        .task(id: fileName) {
            isLoading = true
            image = await ImageLoader.fullImage(fileName: fileName)
            isLoading = false
        }
    }

    private var magnifyGesture: some Gesture {
        MagnifyGesture()
            .onChanged { value in
                scale = min(max(baseScale * value.magnification, 1), 5)
            }
            .onEnded { _ in
                baseScale = scale
                if scale <= 1 {
                    withAnimation(.easeOut(duration: 0.2)) {
                        offset = .zero
                        baseOffset = .zero
                    }
                }
            }
    }

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                offset = CGSize(
                    width: baseOffset.width + value.translation.width,
                    height: baseOffset.height + value.translation.height
                )
            }
            .onEnded { _ in
                baseOffset = offset
            }
    }

    private func toggleZoom() {
        withAnimation(.easeInOut(duration: 0.25)) {
            if scale > 1 {
                scale = 1
                baseScale = 1
                offset = .zero
                baseOffset = .zero
            } else {
                scale = 2.5
                baseScale = 2.5
            }
        }
    }
}
