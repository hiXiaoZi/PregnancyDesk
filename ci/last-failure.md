# 最近一次构建失败

- 运行：#2
- 提交：651cd317ea034f36c876cc46bc269fd7e58cfe5f
- 模拟器：7A2652BF-7906-405B-8874-BDCBE0DAEEE8

## 编译错误（error:）

```
```

## 构建日志末尾 60 行

```
Command line invocation:
    /Applications/Xcode_16.4.app/Contents/Developer/usr/bin/xcodebuild build -project PregnancyDesk.xcodeproj -scheme PregnancyDesk -configuration Debug -destination "platform=iOS Simulator,id=7A2652BF-7906-405B-8874-BDCBE0DAEEE8" -derivedDataPath build CODE_SIGNING_ALLOWED=NO

Build settings from command line:
    CODE_SIGNING_ALLOWED = NO

```

## 工程可见的 scheme 与 target（排查用）

```
Command line invocation:
    /Applications/Xcode_16.4.app/Contents/Developer/usr/bin/xcodebuild -list -project PregnancyDesk.xcodeproj

2026-12-06 02:12:08.600 xcodebuild[1380:7510] CFPropertyListCreateFromXMLData(): Old-style plist parser: missing semicolon in dictionary on line 13. Parsing will be abandoned. Break on _CFPropertyListMissingSemicolon to debug.
2026-12-06 02:12:08.601 xcodebuild[1380:7510] Error Domain=NSCocoaErrorDomain Code=3840 "JSON text did not start with array or object and option to allow fragments not set. around line 1, column 0." UserInfo={NSDebugDescription=JSON text did not start with array or object and option to allow fragments not set. around line 1, column 0., NSJSONSerializationErrorIndex=0}
2026-12-06 02:12:08.606 xcodebuild[1380:7510] Writing error result bundle to /var/folders/9d/l02zfgrs7c16twd3wbpdmhkc0000gn/T/ResultBundle_2026-06-12_02-12-0008.xcresult
xcodebuild: error: Unable to read project 'PregnancyDesk.xcodeproj'.
	Reason: The project ‘PregnancyDesk’ is damaged and cannot be opened due to a parse error. Examine the project file for invalid edits or unresolved source control conflicts.

Path: /Users/runner/work/PregnancyDesk/PregnancyDesk/PregnancyDesk.xcodeproj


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
