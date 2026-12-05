//
//  ToastQueue.swift
//  PregnancyDesk
//
//  跨页面的一次性轻提示（例如引导页保存后需要在首页提示"已按你填的日期为准"）。
//  页面切换会销毁 Toast 状态，故用 UserDefaults 暂存一条消息。
//

import Foundation

enum ToastQueue {

    private static let key = "pending.toast"

    static func enqueue(_ message: String) {
        UserDefaults.standard.set(message, forKey: key)
    }

    static func dequeue() -> String? {
        guard let message = UserDefaults.standard.string(forKey: key) else { return nil }
        UserDefaults.standard.removeObject(forKey: key)
        return message
    }
}
