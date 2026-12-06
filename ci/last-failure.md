# 最近一次构建失败

- 运行：#5
- 提交：460e4d57e5e224480bd342eb17c8240f170a813f
- 模拟器：7A2652BF-7906-405B-8874-BDCBE0DAEEE8

## 编译错误（error:）

```
1061:/Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDeskTests/GreetingLibraryTests.swift:33: error: -[PregnancyDeskTests.GreetingLibraryTests testSameDayIsStable] : XCTAssertEqual failed: ("吃点水果，给自己一点甜") is not equal to ("早上好，今天也一起加油")
1075:/Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDeskTests/DailyAndShoppingTests.swift:96: error: -[PregnancyDeskTests.NumberInputTests testOnlyOneDecimalPoint] : XCTAssertEqual failed: ("36.7") is not equal to ("36.75")
```

## 构建日志末尾 200 行

```

SwiftMergeGeneratedHeaders /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/DerivedSources/PregnancyDesk-Swift.h /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk-Swift.h (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-swiftHeaderTool -arch arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk-Swift.h -o /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/DerivedSources/PregnancyDesk-Swift.h

Copy /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.swiftmodule/arm64-apple-ios-simulator.swiftmodule /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.swiftmodule (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.swiftmodule /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.swiftmodule/arm64-apple-ios-simulator.swiftmodule

Copy /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.swiftmodule/arm64-apple-ios-simulator.swiftdoc /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.swiftdoc (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.swiftdoc /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.swiftmodule/arm64-apple-ios-simulator.swiftdoc

Copy /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.swiftmodule/arm64-apple-ios-simulator.abi.json /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.abi.json (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.abi.json /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.swiftmodule/arm64-apple-ios-simulator.abi.json

Copy /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.swiftmodule/Project/arm64-apple-ios-simulator.swiftsourceinfo /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.swiftsourceinfo (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -resolve-src-symlinks -rename /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.swiftsourceinfo /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.swiftmodule/Project/arm64-apple-ios-simulator.swiftsourceinfo

SwiftCompile normal arm64 Compiling\ AppLockGate.swift,\ PregnancyDeskApp.swift,\ RootView.swift,\ CheckDetailView.swift,\ CheckListView.swift,\ CameraPicker.swift,\ DateFieldRow.swift,\ DateUtils.swift,\ DesignToken.swift,\ Haptics.swift,\ ImageLoader.swift,\ NotificationScheduler.swift,\ PDFExporter.swift,\ PermissionManager.swift,\ ShareSheet.swift,\ Strings.swift,\ ToastQueue.swift,\ ViewComponents.swift,\ PregnancyColorScale.swift,\ WidgetSnapshot.swift,\ WidgetSnapshotWriter.swift,\ DailyCardView.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/App/AppLockGate.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/App/PregnancyDeskApp.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/App/RootView.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Check/CheckDetailView.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Check/CheckListView.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/CameraPicker.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/DateFieldRow.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/DateUtils.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/DesignToken.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/Haptics.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/ImageLoader.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/NotificationScheduler.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/PDFExporter.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/PermissionManager.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/ShareSheet.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/Strings.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/ToastQueue.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/ViewComponents.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/WidgetShared/PregnancyColorScale.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/WidgetShared/WidgetSnapshot.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/WidgetSnapshotWriter.swift /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Daily/DailyCardView.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/App/AppLockGate.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/App/PregnancyDeskApp.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/App/RootView.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Check/CheckDetailView.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Check/CheckListView.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/CameraPicker.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/DateFieldRow.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/DateUtils.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/DesignToken.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/Haptics.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/ImageLoader.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/NotificationScheduler.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/PDFExporter.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/PermissionManager.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/ShareSheet.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/Strings.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/ToastQueue.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/ViewComponents.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/WidgetShared/PregnancyColorScale.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/WidgetShared/WidgetSnapshot.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Common/WidgetSnapshotWriter.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftCompile normal arm64 /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Daily/DailyCardView.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    

SwiftDriverJobDiscovery normal arm64 Compiling DailyManageView.swift, DailyService.swift, WaterTotalSheet.swift, HealthRecordSheet.swift, AvatarPickerSheet.swift, CheckCardView.swift, HealthCardView.swift, HomeHeaderView.swift, HomeView.swift, OnboardingView.swift, ReportCardView.swift, ShoppingCardView.swift, AppSchema.swift, CheckItem.swift, CheckPlanCatalog.swift, CheckPlanner.swift, CheckStatus.swift, DailyCatalog.swift, DailyModels.swift, DateInputResolver.swift, GreetingLibrary.swift, HealthRecord.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')

ExtractAppIntentsMetadata (in target 'PregnancyDeskWidget' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/appintentsmetadataprocessor --toolchain-dir /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain --module-name PregnancyDeskWidget --sdk-root /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneSimulator.platform/Developer/SDKs/iPhoneSimulator18.5.sdk --xcode-version 16F6 --platform-family iOS --deployment-target 17.0 --bundle-identifier com.example.pregnancydesk.widget --output /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex --target-triple arm64-apple-ios17.0-simulator --binary-file /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex/PregnancyDeskWidget --dependency-file /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDeskWidget.build/Objects-normal/arm64/PregnancyDeskWidget_dependency_info.dat --stringsdata-file /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDeskWidget.build/Objects-normal/arm64/ExtractedAppShortcutsMetadata.stringsdata --source-file-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDeskWidget.build/Objects-normal/arm64/PregnancyDeskWidget.SwiftFileList --metadata-file-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDeskWidget.build/PregnancyDeskWidget.DependencyMetadataFileList --static-metadata-file-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDeskWidget.build/PregnancyDeskWidget.DependencyStaticMetadataFileList --swift-const-vals-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDeskWidget.build/Objects-normal/arm64/PregnancyDeskWidget.SwiftConstValuesFileList --compile-time-extraction --deployment-aware-processing --validate-assistant-intents --no-app-shortcuts-localization
2026-12-06 02:20:10.116 appintentsmetadataprocessor[3053:12565] Starting appintentsmetadataprocessor export
2026-12-06 02:20:10.181 appintentsmetadataprocessor[3053:12565] Extracted no relevant App Intents symbols, skipping writing output

SwiftDriverJobDiscovery normal arm64 Compiling PregnancyCalculator.swift, Report.swift, ShoppingItem.swift, ShoppingMath.swift, UserProfile.swift, WaterMath.swift, ReportArchiveView.swift, ReportEditSheet.swift, ReportFullscreenView.swift, ReportImportSheet.swift, ReportService.swift, ReportStore.swift, EmergencyInfoView.swift, ExportPDFView.swift, NotificationSettingsView.swift, SettingRows.swift, SettingsView.swift, StatisticsView.swift, ShoppingCategoryDetailView.swift, ShoppingItemEditor.swift, GeneratedAssetSymbols.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')

SwiftDriverJobDiscovery normal arm64 Compiling AppLockGate.swift, PregnancyDeskApp.swift, RootView.swift, CheckDetailView.swift, CheckListView.swift, CameraPicker.swift, DateFieldRow.swift, DateUtils.swift, DesignToken.swift, Haptics.swift, ImageLoader.swift, NotificationScheduler.swift, PDFExporter.swift, PermissionManager.swift, ShareSheet.swift, Strings.swift, ToastQueue.swift, ViewComponents.swift, PregnancyColorScale.swift, WidgetSnapshot.swift, WidgetSnapshotWriter.swift, DailyCardView.swift (in target 'PregnancyDesk' from project 'PregnancyDesk')

SwiftDriver\ Compilation PregnancyDesk normal arm64 com.apple.xcode.tools.swift.compiler (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-Swift-Compilation -- /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/swiftc -module-name PregnancyDesk -Onone -enforce-exclusivity\=checked @/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.SwiftFileList -DDEBUG -enable-bare-slash-regex -enable-experimental-feature DebugDescriptionMacro -sdk /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneSimulator.platform/Developer/SDKs/iPhoneSimulator18.5.sdk -target arm64-apple-ios17.0-simulator -g -module-cache-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/ModuleCache.noindex -Xfrontend -serialize-debugging-options -enable-testing -index-store-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Index.noindex/DataStore -swift-version 5 -I /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator -F /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator -emit-localized-strings -emit-localized-strings-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64 -c -j3 -enable-batch-mode -incremental -Xcc -ivfsstatcache -Xcc /Users/runner/work/PregnancyDesk/PregnancyDesk/build/SDKStatCaches.noindex/iphonesimulator18.5-22F76-96ae0914227b19deccb34b33ba7b5dea.sdkstatcache -output-file-map /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk-OutputFileMap.json -use-frontend-parseable-output -save-temps -no-color-diagnostics -serialize-diagnostics -emit-dependencies -emit-module -emit-module-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.swiftmodule -validate-clang-modules-once -clang-build-session-file /Users/runner/work/PregnancyDesk/PregnancyDesk/build/ModuleCache.noindex/Session.modulevalidation -Xcc -I/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/swift-overrides.hmap -emit-const-values -Xfrontend -const-gather-protocols-file -Xfrontend /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk_const_extract_protocols.json -Xcc -iquote -Xcc /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk-generated-files.hmap -Xcc -I/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk-own-target-headers.hmap -Xcc -I/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk-all-target-headers.hmap -Xcc -iquote -Xcc /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk-project-headers.hmap -Xcc -I/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/include -Xcc -I/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/DerivedSources-normal/arm64 -Xcc -I/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/DerivedSources/arm64 -Xcc -I/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/DerivedSources -Xcc -DDEBUG\=1 -emit-objc-header -emit-objc-header-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk-Swift.h -working-directory /Users/runner/work/PregnancyDesk/PregnancyDesk -experimental-emit-module-separately -disable-cmo

AppIntentsSSUTraining (in target 'PregnancyDeskWidget' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/appintentsnltrainingprocessor --infoplist-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex/Info.plist --temp-dir-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDeskWidget.build/ssu --bundle-id com.example.pregnancydesk.widget --product-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex --extracted-metadata-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex/Metadata.appintents --metadata-file-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDeskWidget.build/PregnancyDeskWidget.DependencyMetadataFileList --archive-ssu-assets
2026-12-06 02:20:10.217 appintentsnltrainingprocessor[3054:12571] Parsing options for appintentsnltrainingprocessor
2026-12-06 02:20:10.218 appintentsnltrainingprocessor[3054:12571] No AppShortcuts found - Skipping.

RegisterExecutionPolicyException /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex (in target 'PregnancyDeskWidget' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-RegisterExecutionPolicyException /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex

Touch /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex (in target 'PregnancyDeskWidget' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /usr/bin/touch -c /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex

Ld /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PregnancyDesk.debug.dylib normal (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang -Xlinker -reproducible -target arm64-apple-ios17.0-simulator -dynamiclib -isysroot /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneSimulator.platform/Developer/SDKs/iPhoneSimulator18.5.sdk -O0 -L/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/EagerLinkingTBDs/Debug-iphonesimulator -L/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator -F/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/EagerLinkingTBDs/Debug-iphonesimulator -F/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator -filelist /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.LinkFileList -install_name @rpath/PregnancyDesk.debug.dylib -Xlinker -rpath -Xlinker @executable_path/Frameworks -dead_strip -Xlinker -object_path_lto -Xlinker /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk_lto.o -rdynamic -Xlinker -no_deduplicate -Xlinker -objc_abi_version -Xlinker 2 -Xlinker -dependency_info -Xlinker /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk_dependency_info.dat -fobjc-link-runtime -L/Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/lib/swift/iphonesimulator -L/usr/lib/swift -Xlinker -add_ast_path -Xlinker /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.swiftmodule -Xlinker -alias -Xlinker _main -Xlinker ___debug_main_executable_dylib_entry_point -o /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PregnancyDesk.debug.dylib

Ld /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/__preview.dylib normal (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang -Xlinker -reproducible -target arm64-apple-ios17.0-simulator -dynamiclib -isysroot /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneSimulator.platform/Developer/SDKs/iPhoneSimulator18.5.sdk -O0 -L/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator -F/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator -install_name @rpath/PregnancyDesk.debug.dylib -dead_strip -rdynamic -Xlinker -no_deduplicate -Xlinker -objc_abi_version -Xlinker 2 -Xlinker -dependency_info -Xlinker /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk_dependency_info.dat -o /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/__preview.dylib

ConstructStubExecutorLinkFileList /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk-ExecutorLinkFileList-normal-arm64.txt (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    construct-stub-executor-link-file-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PregnancyDesk.debug.dylib /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneSimulator.platform/Developer/usr/lib/libPreviewsJITStubExecutor_no_swift_entry_point.a /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneSimulator.platform/Developer/usr/lib/libPreviewsJITStubExecutor.a --output /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk-ExecutorLinkFileList-normal-arm64.txt
note: Using stub executor library with Swift entry point. (in target 'PregnancyDesk' from project 'PregnancyDesk')

Ld /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PregnancyDesk normal (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/clang -Xlinker -reproducible -target arm64-apple-ios17.0-simulator -isysroot /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneSimulator.platform/Developer/SDKs/iPhoneSimulator18.5.sdk -O0 -L/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator -F/Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator -Xlinker -rpath -Xlinker @executable_path -Xlinker -rpath -Xlinker @executable_path/Frameworks -rdynamic -Xlinker -no_deduplicate -Xlinker -objc_abi_version -Xlinker 2 -e ___debug_blank_executor_main -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __debug_dylib -Xlinker /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk-DebugDylibPath-normal-arm64.txt -Xlinker -sectcreate -Xlinker __TEXT -Xlinker __debug_instlnm -Xlinker /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk-DebugDylibInstallName-normal-arm64.txt -Xlinker -filelist -Xlinker /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk-ExecutorLinkFileList-normal-arm64.txt /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PregnancyDesk.debug.dylib -o /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PregnancyDesk

Copy /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PlugIns/PregnancyDeskWidget.appex /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-copy -exclude .DS_Store -exclude CVS -exclude .svn -exclude .git -exclude .hg -exclude Headers -exclude PrivateHeaders -exclude Modules -exclude \*.tbd -resolve-src-symlinks -remove-static-executable /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDeskWidget.appex /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PlugIns

ProcessInfoPlistFile /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/Info.plist /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Supporting/Info.plist (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-infoPlistUtility /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk/Supporting/Info.plist -producttype com.apple.product-type.application -genpkginfo /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PkgInfo -expandbuildsettings -format binary -platform iphonesimulator -additionalcontentfile /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/assetcatalog_generated_info.plist -scanforprivacyfile /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PlugIns/PregnancyDeskWidget.appex -o /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/Info.plist

ExtractAppIntentsMetadata (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/appintentsmetadataprocessor --toolchain-dir /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain --module-name PregnancyDesk --sdk-root /Applications/Xcode_16.4.app/Contents/Developer/Platforms/iPhoneSimulator.platform/Developer/SDKs/iPhoneSimulator18.5.sdk --xcode-version 16F6 --platform-family iOS --deployment-target 17.0 --bundle-identifier com.example.pregnancydesk --output /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app --target-triple arm64-apple-ios17.0-simulator --binary-file /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PregnancyDesk --dependency-file /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk_dependency_info.dat --stringsdata-file /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/ExtractedAppShortcutsMetadata.stringsdata --source-file-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.SwiftFileList --metadata-file-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk.DependencyMetadataFileList --static-metadata-file-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk.DependencyStaticMetadataFileList --swift-const-vals-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/Objects-normal/arm64/PregnancyDesk.SwiftConstValuesFileList --compile-time-extraction --deployment-aware-processing --validate-assistant-intents --no-app-shortcuts-localization
2026-12-06 02:20:10.783 appintentsmetadataprocessor[3066:12604] Starting appintentsmetadataprocessor export
2026-12-06 02:20:10.839 appintentsmetadataprocessor[3066:12604] Extracted no relevant App Intents symbols, skipping writing output

CopySwiftLibs /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-swiftStdLibTool --copy --verbose --scan-executable /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PregnancyDesk.debug.dylib --scan-folder /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/Frameworks --scan-folder /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PlugIns --scan-folder /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/SystemExtensions --scan-folder /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/Extensions --platform iphonesimulator --toolchain /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain --destination /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/Frameworks --strip-bitcode --strip-bitcode-tool /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/bitcode_strip --emit-dependency-info /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/SwiftStdLibToolInputDependencies.dep --filter-for-swift-os
Ignoring --strip-bitcode because --sign was not passed

ValidateEmbeddedBinary /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PlugIns/PregnancyDeskWidget.appex (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /Applications/Xcode_16.4.app/Contents/Developer/usr/bin/embeddedBinaryValidationUtility /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/PlugIns/PregnancyDeskWidget.appex -info-plist-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/Info.plist

AppIntentsSSUTraining (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /Applications/Xcode_16.4.app/Contents/Developer/Toolchains/XcodeDefault.xctoolchain/usr/bin/appintentsnltrainingprocessor --infoplist-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/Info.plist --temp-dir-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/ssu --bundle-id com.example.pregnancydesk --product-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app --extracted-metadata-path /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app/Metadata.appintents --metadata-file-list /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Intermediates.noindex/PregnancyDesk.build/Debug-iphonesimulator/PregnancyDesk.build/PregnancyDesk.DependencyMetadataFileList --archive-ssu-assets
2026-12-06 02:20:10.874 appintentsnltrainingprocessor[3068:12608] Parsing options for appintentsnltrainingprocessor
2026-12-06 02:20:10.874 appintentsnltrainingprocessor[3068:12608] No AppShortcuts found - Skipping.

RegisterExecutionPolicyException /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-RegisterExecutionPolicyException /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app

Validate /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    builtin-validationUtility /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app -infoplist-subpath Info.plist

Touch /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app (in target 'PregnancyDesk' from project 'PregnancyDesk')
    cd /Users/runner/work/PregnancyDesk/PregnancyDesk
    /usr/bin/touch -c /Users/runner/work/PregnancyDesk/PregnancyDesk/build/Build/Products/Debug-iphonesimulator/PregnancyDesk.app

** BUILD SUCCEEDED **

```

## 工程可见的 scheme 与 target（排查用）

```
Command line invocation:
    /Applications/Xcode_16.4.app/Contents/Developer/usr/bin/xcodebuild -list -project PregnancyDesk.xcodeproj

Information about project "PregnancyDesk":
    Targets:
        PregnancyDesk
        PregnancyDeskWidget
        PregnancyDeskTests

    Build Configurations:
        Debug
        Release

    If no build configuration is specified and -scheme is not passed then "Release" is used.

    Schemes:
        PregnancyDesk
        PregnancyDeskWidget

```

## 可用 iPhone 模拟器（排查用）

```
    iPhone 16 Pro (47076EB9-5427-4D3A-85CA-454592ACB077) (Shutdown) 
    iPhone 16 Pro Max (9001C34B-37BD-4A20-9862-F35846808C34) (Shutdown) 
    iPhone 16e (A6B43557-531D-4A64-BA96-A6937A2A531E) (Shutdown) 
    iPhone 16 (C3C16630-7AE6-482B-AEEA-A3C11730F79F) (Shutdown) 
    iPhone 16 Plus (72D0DE89-7F07-43BA-B248-FBCD4DABDA96) (Shutdown) 
    iPhone SE (3rd generation) (A3544D99-73F3-40A9-97F1-C832C382D424) (Shutdown) 
    iPhone 16 Pro (C5369E94-3EE1-4ED7-8C01-5D5E73BA924C) (Shutdown) 
    iPhone 16 Pro Max (B041AEB8-BB4A-4EF4-99ED-D32F2EF50D7C) (Shutdown) 
    iPhone 16e (C004D3D3-DD12-42E4-A0A3-52CDE2796FCD) (Shutdown) 
    iPhone 16 (4838035C-12B0-429A-AA1F-DDC1B8559C01) (Shutdown) 
    iPhone 16 Plus (E08072F2-D014-4C07-91D6-25357DD9F413) (Shutdown) 
    iPhone SE (3rd generation) (E20A3CF5-2930-4AB7-8E94-B0226F185AFF) (Shutdown) 
    iPhone 17 Pro (9F96EAE9-A982-4514-AB64-A0ABB4FD01AF) (Shutdown) 
    iPhone 17 Pro Max (D3E06FC0-C89D-43A4-A091-634596392CB6) (Shutdown) 
    iPhone Air (A330DD1E-FE29-4A9C-83B6-C291DB17DA28) (Shutdown) 
    iPhone 17 (3FDE27EA-1CAD-4FB7-88E5-EEF5A78E1120) (Shutdown) 
    iPhone 16 Pro (6D94CD76-5503-41C1-BB35-CA58C54C99E7) (Shutdown) 
    iPhone 16 Pro Max (1D3E6FA8-4538-42F5-9DF6-62ABD52A5AB2) (Shutdown) 
    iPhone 16e (4171A2C1-6788-452B-BEBC-72BD32A2BC9A) (Shutdown) 
    iPhone 16 (3F20A7BC-4C8F-4697-BB6B-0D929D253FB9) (Shutdown) 
```
