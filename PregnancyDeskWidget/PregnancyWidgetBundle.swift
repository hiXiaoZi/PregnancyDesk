//
//  PregnancyWidgetBundle.swift
//  PregnancyDeskWidget
//
//  小组件入口（需求文档 8.5）。三个尺寸共用同一份快照数据，
//  数据通过 App Group 读取，不做任何网络请求。
//

import SwiftUI
import WidgetKit

@main
struct PregnancyWidgetBundle: WidgetBundle {
    var body: some Widget {
        PregnancyWidget()
    }
}
