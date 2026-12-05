//
//  HealthRecordSheet.swift
//  PregnancyDesk
//
//  当日健康记录（需求文档 7.7）：体温、体重、排便、心情、心情备注、
//  症状、营养补充、备注。同一天重复进入为编辑，不新增第二条。
//  数值越界只给行内提示，不阻断其他字段保存。
//

import SwiftData
import SwiftUI

struct HealthRecordSheet: View {

    let profile: UserProfile
    let date: Date
    let existing: HealthRecord?
    var onSaved: () -> Void = {}

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context

    @State private var temperatureText = ""
    @State private var weightText = ""
    @State private var bowel: BowelState?
    @State private var mood: Mood?
    @State private var moodNote = ""
    @State private var selectedSymptoms: Set<String> = []
    @State private var selectedSupplements: Set<String> = []
    @State private var note = ""

    @State private var customSymptom = ""
    @State private var showsAddSymptom = false
    @State private var temperatureError: String?
    @State private var weightError: String?

    init(profile: UserProfile, date: Date, existing: HealthRecord?, onSaved: @escaping () -> Void = {}) {
        self.profile = profile
        self.date = date
        self.existing = existing
        self.onSaved = onSaved

        _temperatureText = State(initialValue: existing?.temperature.map { String(format: "%.1f", $0) } ?? "")
        _weightText = State(initialValue: existing?.weight.map { String(format: "%.1f", $0) } ?? "")
        _bowel = State(initialValue: existing?.bowel)
        _mood = State(initialValue: existing?.mood)
        _moodNote = State(initialValue: existing?.moodNote ?? "")
        _selectedSymptoms = State(initialValue: Set(existing?.symptoms ?? []))
        _selectedSupplements = State(initialValue: Set(existing?.supplements ?? []))
        _note = State(initialValue: existing?.note ?? "")
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Layout.cardSpacing) {
                    metricCard
                    moodCard
                    symptomCard
                    supplementCard
                    noteCard
                }
                .padding(.horizontal, Layout.pagePadding)
                .padding(.top, 8)
                .padding(.bottom, 20)
            }
            .scrollIndicators(.hidden)
            .background(Palette.background)
            .navigationTitle(Strings.Health.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button(Strings.Common.cancel) { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(Strings.Common.save) { save() }
                        .fontWeight(.semibold)
                }
            }
            .alert(Strings.Health.addSymptom, isPresented: $showsAddSymptom) {
                TextField(Strings.Health.symptomPlaceholder, text: $customSymptom)
                Button(Strings.Common.cancel, role: .cancel) { customSymptom = "" }
                Button(Strings.Common.add) { addCustomSymptom() }
            }
        }
    }

    // MARK: - 数值

    private var metricCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(alignment: .top, spacing: 12) {
                numericField(
                    title: Strings.Health.temperature,
                    unit: Strings.Health.temperatureUnit,
                    text: $temperatureText,
                    error: temperatureError,
                    hint: Strings.Health.temperatureRange
                )

                numericField(
                    title: Strings.Health.weight,
                    unit: Strings.Health.weightUnit,
                    text: $weightText,
                    error: weightError,
                    hint: Strings.Health.weightRange
                )
            }

            Divider().overlay(Palette.divider)

            Text(Strings.Health.bowel)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(BowelState.allCases, id: \.rawValue) { state in
                    TagChip(title: state.title, isSelected: bowel == state) {
                        bowel = bowel == state ? nil : state
                    }
                }
            }
        }
        .cardSurface()
    }

    private func numericField(
        title: String,
        unit: String,
        text: Binding<String>,
        error: String?,
        hint: String
    ) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            HStack(spacing: 4) {
                TextField("--", text: text)
                    .font(Typography.number(.cardTitle))
                    .foregroundStyle(Palette.primaryText)
                    .keyboardType(.decimalPad)
                    .onChange(of: text.wrappedValue) { _, newValue in
                        let sanitized = NumberInput.sanitize(newValue, allowsDecimal: true, maxFractionDigits: 1)
                        if sanitized != newValue {
                            text.wrappedValue = String(sanitized.prefix(5))
                        }
                        validateNumbers()
                    }

                Text(unit)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
            }
            .padding(8)
            .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            if let error {
                Text(error)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.primaryText)
            } else {
                Text(hint)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText.opacity(0.7))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    // MARK: - 心情

    private var moodCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Strings.Health.mood)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            HStack(spacing: 6) {
                ForEach(Mood.allCases, id: \.rawValue) { item in
                    Button {
                        mood = mood == item ? nil : item
                        Haptics.impact()
                    } label: {
                        Text(item.emoji)
                            .font(.system(size: 26))
                            .frame(maxWidth: .infinity, minHeight: 48)
                            .background(
                                mood == item ? Palette.pink.opacity(0.5) : Palette.inset,
                                in: RoundedRectangle(cornerRadius: 12, style: .continuous)
                            )
                            .overlay {
                                RoundedRectangle(cornerRadius: 12, style: .continuous)
                                    .strokeBorder(mood == item ? Palette.pink : Color.clear, lineWidth: 1.5)
                            }
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.emoji)
                    .accessibilityAddTraits(mood == item ? .isSelected : [])
                }
            }

            TextField(Strings.Health.moodNotePlaceholder, text: $moodNote)
                .font(Typography.font(.body))
                .foregroundStyle(Palette.primaryText)
                .padding(10)
                .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))
                .onChange(of: moodNote) { _, newValue in
                    if newValue.count > Strings.Health.moodNoteLimit {
                        moodNote = String(newValue.prefix(Strings.Health.moodNoteLimit))
                    }
                }
        }
        .cardSurface()
    }

    // MARK: - 症状

    private var symptomCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                Text(Strings.Health.symptoms)
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)

                Spacer(minLength: 6)

                Button {
                    customSymptom = ""
                    showsAddSymptom = true
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "plus")
                        Text(Strings.Health.addSymptom)
                    }
                    .font(Typography.font(.caption))
                    .foregroundStyle(Palette.secondaryText)
                    .frame(minHeight: Layout.minimumTap)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(profile.symptomOptions, id: \.self) { symptom in
                    TagChip(title: symptom, isSelected: selectedSymptoms.contains(symptom)) {
                        toggleSymptom(symptom)
                    }
                }
            }
        }
        .cardSurface()
    }

    // MARK: - 补剂

    private var supplementCard: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(Strings.Health.supplements)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            FlowLayout(spacing: 8, lineSpacing: 8) {
                ForEach(SupplementCatalog.presets, id: \.self) { item in
                    TagChip(title: item, isSelected: selectedSupplements.contains(item)) {
                        toggleSupplement(item)
                    }
                }
            }
        }
        .cardSurface()
    }

    // MARK: - 备注

    private var noteCard: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(Strings.Health.note)
                .font(Typography.font(.caption))
                .foregroundStyle(Palette.secondaryText)

            ZStack(alignment: .topLeading) {
                if note.isEmpty {
                    Text(Strings.Health.notePlaceholder)
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.secondaryText.opacity(0.7))
                        .padding(.top, 6)
                        .padding(.leading, 4)
                }
                TextEditor(text: $note)
                    .font(Typography.font(.body))
                    .foregroundStyle(Palette.primaryText)
                    .scrollContentBackground(.hidden)
                    .frame(minHeight: 100)
                    .onChange(of: note) { _, newValue in
                        if newValue.count > Strings.Health.noteLimit {
                            note = String(newValue.prefix(Strings.Health.noteLimit))
                        }
                    }
            }
            .padding(8)
            .background(Palette.inset, in: RoundedRectangle(cornerRadius: 12, style: .continuous))

            DisclaimerFooter()
        }
        .cardSurface()
    }

    // MARK: - 行为

    private func toggleSymptom(_ value: String) {
        if selectedSymptoms.contains(value) {
            selectedSymptoms.remove(value)
        } else {
            selectedSymptoms.insert(value)
        }
    }

    private func toggleSupplement(_ value: String) {
        if selectedSupplements.contains(value) {
            selectedSupplements.remove(value)
        } else {
            selectedSupplements.insert(value)
        }
    }

    private func addCustomSymptom() {
        let name = customSymptom.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty else { return }
        if !profile.customSymptoms.contains(name), !SymptomCatalog.presets.contains(name) {
            profile.customSymptoms.append(name)
            try? context.save()
        }
        selectedSymptoms.insert(name)
        customSymptom = ""
    }

    private func fetchExistingRecord() -> HealthRecord? {
        let key = DateUtils.dayKey(for: date)
        let descriptor = FetchDescriptor<HealthRecord>(predicate: #Predicate { $0.dayKey == key })
        return (try? context.fetch(descriptor))?.first
    }

    private func validateNumbers() {
        temperatureError = nil
        weightError = nil

        if !temperatureText.isEmpty {
            if let value = Double(temperatureText), (34.0...42.0).contains(value) {
                temperatureError = nil
            } else {
                temperatureError = Strings.Health.temperatureRange
            }
        }

        if !weightText.isEmpty {
            if let value = Double(weightText), (30.0...150.0).contains(value) {
                weightError = nil
            } else {
                weightError = Strings.Health.weightRange
            }
        }
    }

    private func save() {
        validateNumbers()

        let record: HealthRecord
        if let existing {
            record = existing
        } else if let found = fetchExistingRecord() {
            // 防止"越界提示后再次保存"造成同一天两条记录。
            record = found
        } else {
            record = HealthRecord(date: date)
            context.insert(record)
        }

        if !temperatureText.isEmpty, let value = Double(temperatureText), (34.0...42.0).contains(value) {
            record.temperature = value
        } else if temperatureText.isEmpty {
            record.temperature = nil
        }

        if !weightText.isEmpty, let value = Double(weightText), (30.0...150.0).contains(value) {
            record.weight = value
        } else if weightText.isEmpty {
            record.weight = nil
        }

        record.bowel = bowel
        record.mood = mood
        record.moodNote = moodNote
        record.symptoms = profile.symptomOptions.filter { selectedSymptoms.contains($0) }
        record.supplements = SupplementCatalog.presets.filter { selectedSupplements.contains($0) }
        record.note = note
        record.updatedAt = Date()

        try? context.save()
        onSaved()
        Haptics.success()

        // 越界字段保留在页面上提示，其他字段已保存，避免整页丢失。
        if temperatureError == nil && weightError == nil {
            dismiss()
        }
    }
}
