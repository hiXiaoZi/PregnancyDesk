//
//  AppLockGate.swift
//  PregnancyDesk
//
//  面容 ID 锁（需求文档 8.1、10.3）。
//  开启后冷启动必须解锁；后台停留超过 60 秒回前台重新解锁。
//  设备不支持或验证不可用时降级为不加密进入，并提示一次「面容 ID 不可用」。
//

import LocalAuthentication
import SwiftUI

@MainActor
final class AppLockController: ObservableObject {

    @Published private(set) var isLocked = false
    @Published var warningMessage: String?
    @Published var unlockMessage: String?

    /// 后台停留超过该时长，回前台需要重新验证。
    private let backgroundThreshold: TimeInterval = 60
    private var backgroundedAt: Date?

    private static let warningKey = "did.show.faceid.warning"

    func prepare(lockEnabled: Bool) {
        guard lockEnabled else {
            isLocked = false
            return
        }
        let availability = PermissionManager.biometricAvailability()
        if availability.isAvailable {
            isLocked = true
        } else {
            isLocked = false
            warnUnavailableOnce(availability.reason)
        }
    }

    func handleScenePhase(_ phase: ScenePhase, lockEnabled: Bool) {
        switch phase {
        case .background:
            backgroundedAt = Date()
        case .active:
            guard lockEnabled else { return }
            let availability = PermissionManager.biometricAvailability()
            guard availability.isAvailable else {
                isLocked = false
                warnUnavailableOnce(availability.reason)
                return
            }
            if let backgroundedAt, Date().timeIntervalSince(backgroundedAt) > backgroundThreshold {
                isLocked = true
                unlockMessage = nil
            }
            self.backgroundedAt = nil
        default:
            break
        }
    }

    func unlock() async {
        guard isLocked else { return }

        let context = LAContext()
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            isLocked = false
            warnUnavailableOnce(error?.localizedDescription)
            return
        }

        do {
            let success = try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: Strings.Settings.faceIDReason
            )
            if success {
                isLocked = false
                unlockMessage = nil
                Haptics.success()
            } else {
                unlockMessage = Strings.Settings.unlockFailed
            }
        } catch {
            unlockMessage = Strings.Settings.unlockFailed
        }
    }

    private func warnUnavailableOnce(_ reason: String?) {
        guard !UserDefaults.standard.bool(forKey: Self.warningKey) else { return }
        UserDefaults.standard.set(true, forKey: Self.warningKey)
        warningMessage = reason ?? Strings.Permission.faceIDUnavailable
    }
}

struct LockScreenView: View {

    @ObservedObject var controller: AppLockController

    var body: some View {
        ZStack {
            Palette.background.ignoresSafeArea()

            VStack(spacing: 16) {
                Image(systemName: "lock.fill")
                    .font(.system(size: 34, weight: .light))
                    .foregroundStyle(Palette.secondaryText)

                Text(Strings.Settings.lockScreenTitle)
                    .font(Typography.font(.cardTitle))
                    .foregroundStyle(Palette.primaryText)

                if let message = controller.unlockMessage {
                    Text(message)
                        .font(Typography.font(.caption))
                        .foregroundStyle(Palette.secondaryText)
                        .multilineTextAlignment(.center)
                }

                Button {
                    Task { await controller.unlock() }
                } label: {
                    Text(Strings.Settings.lockScreenButton)
                        .font(Typography.font(.body))
                        .foregroundStyle(Palette.primaryText)
                        .padding(.horizontal, 20)
                        .frame(minHeight: Layout.minimumTap)
                        .background(Palette.pink, in: Capsule())
                }
                .buttonStyle(.plain)
                .padding(.top, 4)
            }
            .padding(Layout.pagePadding)
        }
        .task {
            await controller.unlock()
        }
    }
}
