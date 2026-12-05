//
//  PermissionManager.swift
//  PregnancyDesk
//
//  权限按需申请与降级（需求文档 10.3、11.8）：
//  相机、相册、通知、Face ID 都在功能首次触发时申请，启动时不批量索取；
//  任一项被拒都不影响其余功能。
//

import AVFoundation
import LocalAuthentication
import Photos
import UIKit
import UserNotifications

enum PermissionManager {

    // MARK: 相册

    static func photoLibraryReadStatus() -> PHAuthorizationStatus {
        PHPhotoLibrary.authorizationStatus(for: .readWrite)
    }

    @discardableResult
    static func requestPhotoLibraryRead() async -> Bool {
        let status = photoLibraryReadStatus()
        if status == .authorized || status == .limited { return true }
        if status == .denied || status == .restricted { return false }

        let granted: PHAuthorizationStatus = await withCheckedContinuation { continuation in
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { newStatus in
                continuation.resume(returning: newStatus)
            }
        }
        return granted == .authorized || granted == .limited
    }

    /// 仅写入权限，用于"保存到相册"。
    static func requestPhotoLibraryAdd() async -> Bool {
        let granted: PHAuthorizationStatus = await withCheckedContinuation { continuation in
            PHPhotoLibrary.requestAuthorization(for: .addOnly) { status in
                continuation.resume(returning: status)
            }
        }
        return granted == .authorized || granted == .limited
    }

    /// 保存单张图片到系统相册；失败时抛出，由调用方提示。
    static func saveImageToAlbum(_ image: UIImage) async throws {
        guard await requestPhotoLibraryAdd() else {
            throw PermissionError.photoAddDenied
        }
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            } completionHandler: { success, error in
                if success {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: error ?? PermissionError.photoAddDenied)
                }
            }
        }
    }

    // MARK: 相机

    static var isCameraAvailable: Bool {
        UIImagePickerController.isSourceTypeAvailable(.camera)
    }

    static func requestCamera() async -> Bool {
        switch AVCaptureDevice.authorizationStatus(for: .video) {
        case .authorized:
            return true
        case .notDetermined:
            return await withCheckedContinuation { continuation in
                AVCaptureDevice.requestAccess(for: .video) { granted in
                    continuation.resume(returning: granted)
                }
            }
        default:
            return false
        }
    }

    // MARK: 通知

    static func requestNotifications() async -> Bool {
        let center = UNUserNotificationCenter.current()
        let settings = await center.notificationSettings()
        if settings.authorizationStatus == .authorized || settings.authorizationStatus == .provisional {
            return true
        }
        if settings.authorizationStatus == .denied {
            return false
        }
        return await withCheckedContinuation { continuation in
            center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                continuation.resume(returning: granted)
            }
        }
    }

    static func notificationAuthorizationStatus() async -> UNAuthorizationStatus {
        await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
    }

    // MARK: 面容 ID

    struct BiometricAvailability {
        let isAvailable: Bool
        let reason: String?
    }

    static func biometricAvailability() -> BiometricAvailability {
        let context = LAContext()
        var error: NSError?
        let available = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error)
        if available {
            return BiometricAvailability(isAvailable: true, reason: nil)
        }
        return BiometricAvailability(
            isAvailable: false,
            reason: Strings.Permission.faceIDUnavailable
        )
    }

    // MARK: 跳系统设置

    static func openSystemSettings() {
        guard let url = URL(string: UIApplication.openSettingsURLString) else { return }
        UIApplication.shared.open(url)
    }
}

enum PermissionError: LocalizedError {
    case photoAddDenied
    case photoReadDenied
    case cameraDenied

    var errorDescription: String? {
        switch self {
        case .photoAddDenied: return Strings.Permission.photoAddDenied
        case .photoReadDenied: return Strings.Permission.photoDenied
        case .cameraDenied: return Strings.Permission.cameraDenied
        }
    }
}
