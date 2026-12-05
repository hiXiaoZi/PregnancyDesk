//
//  PregnancyDeskApp.swift
//  PregnancyDesk
//
//  应用入口。全部数据落本机 SwiftData 容器，无网络、无账号、无云同步。
//  竖屏与 iPhone-only 由工程配置与 Info.plist 约束。
//

import SwiftData
import SwiftUI

@main
struct PregnancyDeskApp: App {

    private let container: ModelContainer

    init() {
        do {
            container = try AppSchema.makeContainer()
        } catch {
            // 本地存储损坏时降级到内存容器，保证 App 仍可打开并记录当天数据；
            // 该情况属于已知限制，README 中有说明。
            container = try! AppSchema.makeContainer(inMemory: true)
        }
    }

    var body: some Scene {
        WindowGroup {
            RootView()
                .tint(Palette.pink)
                .dynamicTypeSize(...DynamicTypeSize.accessibility2)
        }
        .modelContainer(container)
    }
}
