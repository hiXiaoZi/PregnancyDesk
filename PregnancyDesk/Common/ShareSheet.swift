//
//  ShareSheet.swift
//  PregnancyDesk
//
//  系统分享面板桥接（需求文档 8.4：用系统分享面板导出，不自行上传）。
//  UIKit 封装用于"生成后自动弹出分享"，避免用户多点一次。
//

import SwiftUI
import UIKit

struct ActivityView: UIViewControllerRepresentable {

    let items: [Any]

    func makeUIViewController(context: Context) -> UIActivityViewController {
        UIActivityViewController(activityItems: items, applicationActivities: nil)
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
