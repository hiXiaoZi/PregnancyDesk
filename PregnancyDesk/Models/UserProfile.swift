//
//  UserProfile.swift
//  PregnancyDesk
//
//  单例用户配置（需求文档 9）。只保留一条记录，承载日期、目标、提醒、
//  紧急信息与安全设置。
//

import Foundation
import SwiftData

// MARK: - 头像

enum AvatarKind: Equatable {
    case illustration(Int)
    case photo

    static let illustrationCount = 6

    var storageValue: String {
        switch self {
        case .illustration(let index): return "illustration\(index)"
        case .photo: return "photo"
        }
    }

    static func from(_ raw: String) -> AvatarKind {
        if raw == "photo" { return .photo }
        if raw.hasPrefix("illustration"),
           let index = Int(raw.dropFirst("illustration".count)),
           (0..<illustrationCount).contains(index) {
            return .illustration(index)
        }
        return .illustration(0)
    }
}

// MARK: - 提醒设置

struct ReminderSettings: Codable, Equatable {

    var checkEnabled: Bool = true
    var checkLeadDays: Int = 1
    var checkHour: Int = 20

    var waterEnabled: Bool = true
    var waterStartHour: Int = 9
    var waterEndHour: Int = 21
    var waterIntervalHours: Int = 2

    var supplementEnabled: Bool = true
    /// 按项开关，键为补剂名称；缺省视为开启。
    var supplementTakes: [String: Bool] = [:]
    /// 早 / 中 / 晚三档提醒小时。
    var supplementHours: [Int] = [8, 12, 19]

    var bedtimeEnabled: Bool = true
    var bedtimeHour: Int = 22

    func isSupplementEnabled(_ name: String) -> Bool {
        supplementTakes[name] ?? true
    }

    mutating func setSupplement(_ name: String, enabled: Bool) {
        supplementTakes[name] = enabled
    }

    /// 升级兼容：字段缺失时取默认值，避免旧数据解码失败。
    init() {}

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        checkEnabled = try container.decodeIfPresent(Bool.self, forKey: .checkEnabled) ?? true
        checkLeadDays = try container.decodeIfPresent(Int.self, forKey: .checkLeadDays) ?? 1
        checkHour = try container.decodeIfPresent(Int.self, forKey: .checkHour) ?? 20
        waterEnabled = try container.decodeIfPresent(Bool.self, forKey: .waterEnabled) ?? true
        waterStartHour = try container.decodeIfPresent(Int.self, forKey: .waterStartHour) ?? 9
        waterEndHour = try container.decodeIfPresent(Int.self, forKey: .waterEndHour) ?? 21
        waterIntervalHours = try container.decodeIfPresent(Int.self, forKey: .waterIntervalHours) ?? 2
        supplementEnabled = try container.decodeIfPresent(Bool.self, forKey: .supplementEnabled) ?? true
        supplementTakes = try container.decodeIfPresent([String: Bool].self, forKey: .supplementTakes) ?? [:]
        supplementHours = try container.decodeIfPresent([Int].self, forKey: .supplementHours) ?? [8, 12, 19]
        bedtimeEnabled = try container.decodeIfPresent(Bool.self, forKey: .bedtimeEnabled) ?? true
        bedtimeHour = try container.decodeIfPresent(Int.self, forKey: .bedtimeHour) ?? 22
    }
}

// MARK: - 用户配置

@Model
final class UserProfile {

    var lmpDate: Date
    var eddDate: Date

    var waterGoal: Int
    var monthlyBudget: Int

    var avatarKindRaw: String
    var avatarPhotoName: String?

    var lockEnabled: Bool

    // 紧急信息卡字段（需求文档 8.3）
    var hospitalName: String
    var doctorPhone: String
    var bloodType: String
    var allergyHistory: String

    /// 健康记录里用户自定义的症状，供下次快速勾选。
    var customSymptoms: [String]

    /// 提醒设置以 JSON 存储，避免为 12 个开关建 12 个字段。
    var reminderSettingsData: Data?

    /// 上次打开 App 时的自然日，用于识别系统日期被往回调。
    var lastKnownDay: Date
    var dateRollbackDetected: Bool

    var createdAt: Date

    init(
        lmpDate: Date,
        eddDate: Date,
        waterGoal: Int = DailyCatalog.defaultWaterGoal,
        monthlyBudget: Int = ShoppingMath.defaultMonthlyBudget,
        avatarKind: AvatarKind = .illustration(0),
        createdAt: Date = Date()
    ) {
        let day = DateUtils.startOfDay(lmpDate)
        self.lmpDate = day
        self.eddDate = DateUtils.startOfDay(eddDate)
        self.waterGoal = WaterMath.clampedGoal(waterGoal)
        self.monthlyBudget = monthlyBudget
        self.avatarKindRaw = avatarKind.storageValue
        self.avatarPhotoName = nil
        self.lockEnabled = false
        self.hospitalName = ""
        self.doctorPhone = ""
        self.bloodType = ""
        self.allergyHistory = ""
        self.customSymptoms = []
        self.reminderSettingsData = nil
        self.lastKnownDay = DateUtils.startOfDay(createdAt)
        self.dateRollbackDetected = false
        self.createdAt = createdAt
    }

    // MARK: 派生属性

    var avatarKind: AvatarKind {
        get { AvatarKind.from(avatarKindRaw) }
        set {
            avatarKindRaw = newValue.storageValue
            // 切回内置插画时清掉相册头像，避免留下无主文件引用。
            if newValue != .photo {
                avatarPhotoName = nil
            }
        }
    }

    var reminderSettings: ReminderSettings {
        get {
            guard let data = reminderSettingsData,
                  let decoded = try? JSONDecoder().decode(ReminderSettings.self, from: data) else {
                return ReminderSettings()
            }
            return decoded
        }
        set {
            reminderSettingsData = try? JSONEncoder().encode(newValue)
        }
    }

    func gestationalAge(on date: Date) -> GestationalAge {
        PregnancyCalculator.gestationalAge(lmp: lmpDate, today: date)
    }

    func daysRemaining(on date: Date) -> Int {
        PregnancyCalculator.daysRemaining(edd: eddDate, today: date)
    }

    /// 当前可用的症状选项 = 预置 + 自定义。
    var symptomOptions: [String] {
        SymptomCatalog.presets + customSymptoms.filter { !SymptomCatalog.presets.contains($0) }
    }
}
