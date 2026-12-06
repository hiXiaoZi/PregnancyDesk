//
//  EmergencyInfoView.swift
//  PregnancyDesk
//
//  紧急信息卡（需求文档 8.3）：大字号显示医院、产科医生电话（可一键拨号）、
//  预产期、血型、过敏史；字段在本页编辑，右上角保存后生效。
//

import SwiftData
import SwiftUI
import UIKit

struct EmergencyInfoView: View {

    let profile: UserProfile

    @Environment(\.modelContext) private var context

    @State private var hospital: String
    @State private var phone: String
    @State private var bloodType: String
    @State private var allergy: String
    @State private var toastMessage: String?

    init(profile: UserProfile) {
        self.profile = profile
        _hospital = State(initialValue: profile.hospitalName)
        _phone = State(initialValue: profile.doctorPhone)
        _bloodType = State(initialValue: profile.bloodType)
        _allergy = State(initialValue: profile.allergyHistory)
    }

    var body: some View {
        ScrollView {
            VStack(spacing: Layout.cardSpacing) {
                hospitalCard
                phoneCard
                otherCard

                Text(Strings.Emergency.editHint)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .frame(maxWidth: .infinity)
            }
            .padding(.horizontal, Layout.pagePadding)
            .padding(.top, 8)
            .padding(.bottom, 20)
        }
        .scrollIndicators(.hidden)
        .background(Palette.background)
        .safeAreaInset(edge: .bottom) {
            DisclaimerFooter()
                .background(Palette.background.opacity(0.96))
        }
        .navigationTitle(Strings.Emergency.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button(Strings.Common.save) { persist() }
                    .fontWeight(.semibold)
            }
        }
        .toast($toastMessage)
        .onDisappear(perform: persist)
    }

    // MARK: - 卡片

    private var hospitalCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Strings.Emergency.hospital)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            TextField(Strings.Emergency.hospitalPlaceholder, text: $hospital, axis: .vertical)
                .font(Typography.font(.largeTitle))
                .foregroundStyle(Palette.primaryText)
                .lineLimit(1...3)
                .onChange(of: hospital) { _, newValue in
                    if newValue.count > 40 { hospital = String(newValue.prefix(40)) }
                }
        }
        .cardSurface()
    }

    private var phoneCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Strings.Emergency.doctorPhone)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            TextField(Strings.Emergency.doctorPhonePlaceholder, text: $phone)
                .font(Typography.number(.largeTitle))
                .foregroundStyle(Palette.primaryText)
                .keyboardType(.phonePad)
                .onChange(of: phone) { _, newValue in
                    let sanitized = newValue.filter { $0.isNumber || $0 == "-" || $0 == "+" || $0 == " " }
                    if sanitized != newValue { phone = String(sanitized.prefix(20)) }
                }

            Button {
                call()
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: "phone.fill")
                    Text(callableNumber == nil ? Strings.Emergency.noPhone : Strings.Emergency.call)
                }
                .font(Typography.font(.body))
                .foregroundStyle(Palette.primaryText)
                .frame(maxWidth: .infinity, minHeight: Layout.minimumTap)
                .background(Palette.pink.opacity(0.55), in: Capsule())
            }
            .buttonStyle(.plain)
            .disabled(callableNumber == nil)
            .opacity(callableNumber == nil ? 0.5 : 1)
        }
        .cardSurface()
    }

    private var otherCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            VStack(alignment: .leading, spacing: 4) {
                Text(Strings.Emergency.edd)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                Text(DateUtils.Text.yearMonthDay(profile.eddDate))
                    .font(Typography.number(.largeTitle))
                    .foregroundStyle(Palette.primaryText)
            }

            Divider().overlay(Palette.divider)

            VStack(alignment: .leading, spacing: 4) {
                Text(Strings.Emergency.bloodType)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                TextField(Strings.Emergency.bloodTypePlaceholder, text: $bloodType)
                    .font(Typography.font(.cardTitle))
                    .foregroundStyle(Palette.primaryText)
                    .onChange(of: bloodType) { _, newValue in
                        if newValue.count > 20 { bloodType = String(newValue.prefix(20)) }
                    }
            }

            Divider().overlay(Palette.divider)

            VStack(alignment: .leading, spacing: 4) {
                Text(Strings.Emergency.allergy)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                TextField(Strings.Emergency.allergyPlaceholder, text: $allergy, axis: .vertical)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)
                    .lineLimit(1...4)
                    .onChange(of: allergy) { _, newValue in
                        if newValue.count > 200 { allergy = String(newValue.prefix(200)) }
                    }
            }
        }
        .cardSurface()
    }

    // MARK: - 行为

    private var callableNumber: String? {
        let digits = phone.filter { $0.isNumber }
        guard !digits.isEmpty else { return nil }
        return digits
    }

    private func call() {
        guard let number = callableNumber, let url = URL(string: "tel://\(number)") else {
            toastMessage = Strings.Emergency.noPhone
            return
        }
        UIApplication.shared.open(url)
    }

    private func persist() {
        profile.hospitalName = hospital
        profile.doctorPhone = phone
        profile.bloodType = bloodType
        profile.allergyHistory = allergy
        try? context.save()
    }
}
