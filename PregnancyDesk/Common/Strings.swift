//
//  Strings.swift
//  PregnancyDesk
//
//  全部用户可见文案的唯一来源（需求文档 13、NFR-08）。
//  文案与需求文档保持一致，标点统一使用中文全角。
//

import Foundation

enum Strings {

    // MARK: - 通用

    enum App {
        static let name = "孕期工作台"
    }

    enum Common {
        static let cancel = "取消"
        static let save = "保存"
        static let confirm = "确定"
        static let delete = "删除"
        static let edit = "编辑"
        static let add = "添加"
        static let close = "关闭"
        static let done = "完成"
        static let back = "返回"
        static let next = "下一步"
        static let seeAll = "全部"
        static let plus = "＋"
        static let minus = "－"
        static let notFilled = "未填写"
        static let optional = "选填"
        static let loading = "正在加载…"
        static let retry = "重试"
        static let reset = "重置"
        static let manage = "管理"
        static let unknown = "未知"
        static let today = "今天"
    }

    /// 统一免责话术（需求文档 11.4），出现在涉及身体数据与检查的页面底部。
    enum Disclaimer {
        static let body = "本 App 仅作记录，不提供医疗建议，请以医生意见为准"
        /// 产检清单页顶部常驻小字（需求文档 11.5）。
        static let checkScheduleHint = "时间为常规参考，请以医生安排为准"
    }

    // MARK: - 日期与孕周

    enum Gestation {
        static func label(weeks: Int, days: Int) -> String {
            days == 0 ? "孕 \(weeks) 周" : "孕 \(weeks) 周 + \(days) 天"
        }

        static func remaining(days: Int) -> String {
            "还有 \(days) 天"
        }

        static func overdue(days: Int) -> String {
            "已超预产期 \(days) 天"
        }

        static let over45Weeks = "已超过 45 周，请核对日期"
        static let readyForBaby = "随时准备迎接宝宝"
        static let dateRolledBack = "检测到日期变化"
        static let conflictResolved = "已按你填的日期为准，可以随时在设置里改"
        static let lmpInFuture = "末次月经不能晚于今天"
    }

    // MARK: - 引导页

    enum Onboarding {
        static let title = "先记下两个日期"
        static let subtitle = "用来算孕周和预产期，只存在这台手机上。"
        static let lmpLabel = "末次月经第一天"
        static let eddLabel = "预产期"
        static let tip = "两个都填也可以，填一个另一个会自动推算。"
        static let start = "开始使用"
        static let pickerTitle = "选择日期"
        static let clearDate = "清除日期"
        static let missingDate = "请至少填写一个日期"
        static let privacy = "不联网、不上传，数据只在本机。"
    }

    // MARK: - 首页

    enum Home {
        static let checkCardTitle = "检查"
        static let dailyCardTitle = "每日"
        static let healthCardTitle = "健康"
        static let reportCardTitle = "报告单"
        static let shoppingCardTitle = "购物"

        static let thisWeek = "本周该做"
        static let noCheckThisWeek = "本周没有安排检查"
        static let nextCheck = "下次产检"
        static let noUpcomingCheck = "近期暂无产检安排"

        static let healthEmpty = "今天还没记录，点＋开始"
        static let reportEmpty = "还没有报告单，产检后拍照存进来吧"
        static let shoppingEmpty = "购物清单还是空的，加一条吧"

        static let addWater = "＋200"
        static let waterUnit = "ml"
        static let dailyProgress = "今日完成"

        static let greetingMorning = "早上好"
        static let greetingNoon = "中午好"
        static let greetingEvening = "晚上好"

        static let settingsAccessibility = "设置"
        static let avatarAccessibility = "更换头像"
    }

    // MARK: - 检查

    enum Check {
        static let listTitle = "产检清单"
        static let detailTitle = "检查详情"
        static let recommendedWeeks = "建议孕周"
        static let recommendedDate = "建议日期"
        static let actualDate = "实际日期"
        static let isDone = "是否完成"
        static let note = "备注"
        static let notePlaceholder = "想记的都写在这里，比如医生说的注意事项"
        static let photos = "报告单照片"
        static let addPhoto = "添加照片"
        static let camera = "拍照"
        static let library = "从相册选择"
        static let optionalSection = "按医嘱加做"
        static let optionalHint = "勾选后才会出现在清单与提醒里"
        static let addCustom = "新增检查项"
        static let customNamePlaceholder = "检查名称"
        static let deleteCustomTitle = "删除这项检查？"
        static let deleteCustomMessage = "删除后，已上传的报告单会保留在报告单归档里。"
        static let noteLimit = 500

        static let statusPending = "未完成"
        static let statusDone = "已完成"
        static let statusMissed = "已错过"

        static func weeksRange(start: Int, end: Int) -> String {
            start == end ? "\(start) 周" : "\(start)–\(end) 周"
        }

        static let empty = "还没有检查记录"
    }

    // MARK: - 每日

    enum Daily {
        static let water = "喝水"
        static let move = "运动"
        static let care = "护理"
        static let waterGoal = "喝水目标"
        static let waterGoalUnit = "ml"
        static let waterHint = "点 ＋200 记录，长按可减 200"
        static let inputTotal = "输入总量"
        static let waterInputTitle = "今天的喝水量"
        static let waterRange = "请输入 0–4000 ml"

        static let addCustom = "新增项目"
        static let customNamePlaceholder = "项目名称"
        static let manageTitle = "管理打卡项目"
        static let hide = "隐藏"
        static let unhide = "恢复"
        static let presetCannotDelete = "预置项目不能删除，可以隐藏"
        static let deleteCustomTitle = "删除这个项目？"
        static let deleteCustomMessage = "删除后，今天及以前的打卡记录也会一起移除。"
        static let allDone = "今天全部完成"
    }

    // MARK: - 健康

    enum Health {
        static let title = "今日身体记录"
        static let temperature = "体温"
        static let weight = "体重"
        static let bowel = "排便"
        static let mood = "心情"
        static let moodNote = "心情备注"
        static let moodNotePlaceholder = "一句话记下今天的心情"
        static let symptoms = "症状"
        static let supplements = "营养补充"
        static let note = "备注"
        static let notePlaceholder = "今天的身体感受，随便写"
        static let addSymptom = "新增症状"
        static let symptomPlaceholder = "症状名称"
        static let noRecord = "还没有记录"

        static let temperatureUnit = "℃"
        static let weightUnit = "kg"

        static let temperatureRange = "请输入 34.0–42.0"
        static let weightRange = "请输入 30.0–150.0"
        static let invalidNumber = "只支持数字"

        static let bowelNormal = "正常"
        static let bowelDry = "偏干"
        static let bowelLoose = "偏稀"

        static let noteLimit = 500
        static let moodNoteLimit = 100

        static let summaryEmpty = "今天还没记录，点＋开始"
    }

    // MARK: - 报告单

    enum Report {
        static let archiveTitle = "报告单归档"
        static let categoryAll = "全部"
        static let name = "名称"
        static let date = "日期"
        static let category = "分类"
        static let relatedCheck = "关联产检项"
        static let note = "备注"
        static let notePlaceholder = "这张单子想记的备注"
        static let namePlaceholder = "例如：NT 检查报告"

        static let importTitle = "导入报告单"
        static let importFromLibrary = "从相册选择"
        static let importFromCamera = "拍照"
        static let importBatchHint = "一次最多 20 张，导入后可单张修改"
        static let importCategory = "分类"
        static let importRelatedCheck = "关联产检项"
        static let importNone = "不关联"
        static let importStart = "开始导入"
        static let importing = "正在导入…"

        static let largeImageWarning = "图片较大，可能影响加载速度"
        static let storageInsufficient = "存储空间不足，清理后再试"
        static let importFailed = "导入失败，请重试"
        static let tooManyImages = "一次最多选择 20 张"
        static let permissionDenied = "需要相册权限才能选照片"
        static let cameraUnavailable = "无法使用相机，已切换为从相册选择"

        static let saveToAlbum = "保存到相册"
        static let savedToAlbum = "已保存到相册"
        static let saveToAlbumFailed = "保存失败，请检查相册权限"
        static let share = "分享"
        static let editInfo = "编辑信息"
        static let deleteTitle = "删除这张报告单？"
        static let deleteMessage = "照片会从本机删除，无法恢复。"
        static let empty = "还没有报告单，产检后拍照存进来吧"
        static let loading = "正在加载图片…"
        static let imageMissing = "图片文件已丢失"
        static let zoomHint = "双指缩放，双击放大"
    }

    // MARK: - 购物

    enum Shopping {
        static let title = "购物清单"
        static let spentThisMonth = "本月已花"
        static let totalBudget = "总预算"
        static let overBudget = "已超预算"
        static let category = "分类"
        static let budget = "预算金额"
        static let priority = "优先级"
        static let isBought = "是否已买"
        static let imageOrLink = "图片或链接"
        static let imageOrLinkPlaceholder = "链接地址，或一句话备注在哪里看到的"
        static let note = "备注"
        static let notePlaceholder = "尺码、颜色、型号都可以写在这里"
        static let namePlaceholder = "要买什么"
        static let addTitle = "新增条目"
        static let editTitle = "编辑条目"
        static let markBought = "标记已买"
        static let markUnbought = "标记未买"
        static let deleteTitle = "删除这条？"
        static let deleteMessage = "删除后无法恢复。"
        static let empty = "购物清单还是空的，加一条吧"
        static let categoryEmpty = "这一组还没有条目"
        static let nameRequired = "名称不能为空"
        static let progressLabel = "已完成"

        static let priorityHigh = "高"
        static let priorityMedium = "中"
        static let priorityLow = "低"
    }

    // MARK: - 设置

    enum Settings {
        static let title = "设置"
        static let groupDate = "日期"
        static let groupTargets = "目标与提醒"
        static let groupData = "数据"
        static let groupSecurity = "安全"
        static let groupDanger = "危险操作"

        static let lmp = "末次月经"
        static let edd = "预产期"
        static let waterGoal = "喝水目标"
        static let supplementReminder = "补剂提醒时间"
        static let checkReminder = "产检提醒"
        static let checkReminderValue = "提前 1 天 20:00"
        static let reportArchive = "报告单归档"
        static let statistics = "数据统计"
        static let emergencyCard = "紧急信息卡"
        static let exportPDF = "导出 PDF"
        static let faceIDLock = "面容 ID 锁"
        static let clearAll = "清除全部数据"

        static let faceIDUnavailable = "面容 ID 不可用"
        static let faceIDReason = "解锁孕期工作台"
        static let lockScreenTitle = "已锁定"
        static let lockScreenButton = "用面容 ID 解锁"
        static let unlockFailed = "验证未通过，请再试一次"

        static let notificationsOff = "提醒已关闭"
        static let notificationsOn = "提醒已开启"
        static let notificationDenied = "系统通知权限未开启，提醒不会送达"
        static let openSystemSettings = "去系统设置"
        static let requestNotification = "开启提醒"

        static let clearConfirmTitle = "清除全部数据"
        static let clearConfirmMessage = "所有记录与报告单照片都会被删除，且无法恢复。请输入「清除」确认。"
        static let clearConfirmKeyword = "清除"
        static let clearConfirmPlaceholder = "请输入「清除」"
        static let clearConfirmButton = "确认清除"

        static let about = "关于"
        static let version = "版本"
        static let disclaimer = Strings.Disclaimer.body
    }

    enum Statistics {
        static let title = "数据统计"
        static let weightChart = "体重（kg）"
        static let temperatureChart = "体温（℃）"
        static let moodChart = "心情"
        static let weekAxis = "孕周"
        static let empty = "还没有记录哦"
        static let hint = "横轴按孕周显示，体温与心情为每天一个点"
    }

    enum Emergency {
        static let title = "紧急信息卡"
        static let hospital = "医院"
        static let hospitalPlaceholder = "产检医院名称"
        static let doctorPhone = "产科医生电话"
        static let doctorPhonePlaceholder = "电话号码"
        static let edd = "预产期"
        static let bloodType = "血型"
        static let bloodTypePlaceholder = "例如：A 型 Rh 阳性"
        static let allergy = "过敏史"
        static let allergyPlaceholder = "药物或食物过敏，没有就写「无」"
        static let call = "拨打"
        static let noPhone = "还没填电话"
        static let editHint = "字段可直接修改，改完点右上角保存"
    }

    enum Export {
        static let title = "导出 PDF"
        static let rangeAll = "全部记录"
        static let rangeRecent7 = "近 7 天"
        static let rangeRecent30 = "近 30 天"
        static let rangeSingleCheck = "某次产检"
        static let selectCheck = "选择产检项"
        static let generate = "生成 PDF"
        static let generating = "正在生成…"
        static let finished = "已生成，正在打开分享"
        static let cancelled = "已取消"
        static let documentTitle = "孕期记录"
        static let sectionChecks = "检查记录"
        static let sectionHealth = "健康记录"
        static let sectionReports = "报告单"
        static let noData = "所选范围内没有记录"
        static let failed = "生成失败，请重试"
    }

    enum Notification {
        static let title = "提醒"
        static let checkTitle = "产检提醒"
        static let checkBodyFormat = "明天有产检安排：%@"
        static let waterTitle = "该喝水啦"
        static let waterBody = "起身接杯水，顺手记一下"
        static let supplementTitle = "补剂提醒"
        static let supplementBodyFormat = "别忘了今天的%@"
        static let bedtimeTitle = "该准备休息了"
        static let bedtimeBody = "涂油、护肤，然后早点睡"
        static let waterInterval = "每 2 小时"
        static let allowedRange = "9:00–21:00"
        static let supplementMorning = "早 8:00"
        static let supplementNoon = "中 12:00"
        static let supplementEvening = "晚 19:00"
        static let bedtime = "22:00"
    }

    enum Permission {
        static let photoDenied = "需要相册权限才能选照片"
        static let photoAddDenied = "没有相册写入权限，无法保存"
        static let cameraDenied = "相机权限未开启"
        static let notificationDenied = "提醒已关闭"
        static let faceIDUnavailable = "面容 ID 不可用"
        static let openSettings = "去设置"
    }

    enum Widget {
        static let displayName = "孕期工作台"
        static let description = "孕周、倒计时和今天的打卡进度"
        static let small = "孕周与倒计时"
        static let medium = "孕周、打卡进度与下次产检"
        static let large = "孕周、三项打卡、心情与产检"
        static let todayProgress = "今日打卡"
        static let nextCheck = "下次产检"
        static let noCheck = "近期暂无安排"
        static let daysUnit = "天"
        static let weeksUnit = "周"
        /// 读不到 App 写入的快照时（如首次安装未打开过 App）不编造孕周，只做提示。
        static let unavailableTitle = "暂未同步"
        static let unavailableHint = "打开 App 后这里会显示孕周与打卡"
    }

    // MARK: - 问候语库（30 条，早晨/中午/晚上各 10 条）

    enum Greeting {
        static let morning = [
            "今天也要好好爱自己呀～",
            "新的一天，慢慢来就好",
            "早安，宝宝今天也在长",
            "早上好，今天有几件小事想做",
            "今天想吃点什么，慢慢选",
            "睡得好不好，都比昨天更靠近宝宝一点",
            "早上好，今天也一起加油",
            "窗外的光很好，晒晒手背也好",
            "有不舒服就慢一点，不着急",
            "早安，今天的小目标留一件就够"
        ]

        static let noon = [
            "记得吃口热乎的，宝宝也在等你",
            "中午小憩一会儿吧",
            "吃饱了就走两步，别急着坐下",
            "今天的午饭，慢一点吃完",
            "午后有点困就闭眼十分钟",
            "喝水了吗，顺手记一下",
            "阳光正好，靠着窗边坐一会儿",
            "中午好，今天已经过半啦",
            "坐久了就起来动一动",
            "吃点水果，给自己一点甜"
        ]

        static let evening = [
            "今天辛苦了，早点休息哦",
            "你和宝宝今天都很棒",
            "睡前把今天的感受记一句吧",
            "晚上好，灯光调暗一点更好睡",
            "泡个脚，放松一下再上床",
            "今天有好好喝水吗",
            "别忘了涂油，慢慢来",
            "十点半了，该放下手机啦",
            "夜里醒了也没关系，慢慢再睡",
            "晚安，明天见"
        ]
    }
}
