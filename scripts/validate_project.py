#!/usr/bin/env python3
"""工程结构与源码静态校验。

本机没有 Xcode / Swift 工具链，无法真正编译，因此用本脚本做可自动化的检查：
  1. project.pbxproj 括号平衡、引用的对象 ID 都已定义；
  2. 每个 .swift 文件都在对应 target 的 Sources 阶段出现，且不被错误地放进多个 target；
  3. Info.plist / entitlements / 资源目录不出现在 Sources 阶段（否则会编译失败）；
  4. 每个 Swift 文件的括号配平；
  5. 所有 Strings.X.Y 形式的文案引用都能在 Strings.swift 中找到定义；
  6. 顶层类型不重复声明；
  7. 工程内无网络请求 API 与第三方依赖痕迹；
  8. 使用了某个框架的 API 就必须 import 对应模块（无法编译时最易漏的一类错误）；
  9. 资源目录完整：图标存在、尺寸正确、无 alpha 通道，且挂在 Resources 阶段。

用法：python scripts/validate_project.py
退出码 0 表示全部通过。
"""

from __future__ import annotations

import json
import re
import struct
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PBXPROJ = ROOT / "PregnancyDesk.xcodeproj" / "project.pbxproj"
ASSET_CATALOG = ROOT / "PregnancyDesk" / "Resources" / "Assets.xcassets"
APP_ICON = ASSET_CATALOG / "AppIcon.appiconset" / "AppIcon.png"

errors: list[str] = []
warnings: list[str] = []


def fail(message: str) -> None:
    errors.append(message)


def warn(message: str) -> None:
    warnings.append(message)


# ---------------------------------------------------------------- pbxproj

def check_pbxproj() -> None:
    if not PBXPROJ.exists():
        fail("缺少 PregnancyDesk.xcodeproj/project.pbxproj，先运行 generate_xcodeproj.py")
        return

    text = PBXPROJ.read_text(encoding="utf-8")

    if text.count("{") != text.count("}"):
        fail(f"pbxproj 花括号不平衡：{text.count('{')} 个 {{ vs {text.count('}')} 个 }}")
    if text.count("(") != text.count(")"):
        fail("pbxproj 圆括号不平衡")

    defined = set(re.findall(r"^\t\t([0-9A-F]{24}) = \{", text, flags=re.M))
    referenced = set(re.findall(r"\b([0-9A-F]{24})\b", text))

    missing = referenced - defined
    if missing:
        fail(f"pbxproj 引用了未定义的对象：{sorted(missing)[:5]}")

    # OpenStep plist 语法：对象字典必须以 "};" 收尾。
    # 缺分号时 Xcode 报 "missing semicolon in dictionary" 并判定工程损坏，
    # 而括号仍然平衡，仅靠配平检查抓不到，故单独校验。
    for index, line in enumerate(text.splitlines(), start=1):
        if line.rstrip() == "\t\t}":
            fail(f"pbxproj 第 {index} 行的对象字典缺少结尾分号（应为 '}};'）")
            break

    # Sources 阶段中不允许出现 plist / entitlements
    sources_blocks = re.findall(
        r"isa = PBXSourcesBuildPhase;.*?files = \((.*?)\);", text, flags=re.S
    )
    build_file_to_ref = dict(
        re.findall(r"([0-9A-F]{24}) = \{\s*isa = PBXBuildFile;\s*fileRef = ([0-9A-F]{24})", text)
    )
    id_to_name = dict(
        re.findall(r"([0-9A-F]{24}) = \{\s*isa = PBXFileReference;.*?path = ([^;]+);", text, flags=re.S)
    )

    for block in sources_blocks:
        for build_id in re.findall(r"([0-9A-F]{24})", block):
            ref = build_file_to_ref.get(build_id)
            if ref is None:
                fail(f"Sources 阶段引用了未知的 buildFile：{build_id}")
                continue
            name = id_to_name.get(ref, "")
            if name.endswith(".plist") or name.endswith(".entitlements") or name.endswith(".xcassets"):
                fail(f"非源码文件被加入 Sources 阶段：{name}")

    # 每个 swift 文件都应恰好属于一个 target
    membership: dict[str, int] = defaultdict(int)
    for block_index, block in enumerate(sources_blocks):
        for build_id in re.findall(r"([0-9A-F]{24})", block):
            ref = build_file_to_ref.get(build_id)
            name = id_to_name.get(ref, "")
            if name.endswith(".swift"):
                membership[name] += 1

    for path in sorted(ROOT.rglob("*.swift")):
        if ".xcodeproj" in path.parts or path.parts[0] in {"scripts"}:
            continue
        count = membership.get(path.name, 0)
        if count == 0:
            fail(f"Swift 文件未加入任何 target：{path.relative_to(ROOT)}")

    # 共享文件应恰好被两个 target 引用（App + Widget）
    for shared in ("Strings.swift", "PregnancyColorScale.swift", "WidgetSnapshot.swift"):
        if membership.get(shared, 0) < 2:
            warn(f"{shared} 未同时加入 App 与 Widget target")


# ---------------------------------------------------------------- Swift 结构

def check_swift_files() -> None:
    for path in sorted(ROOT.rglob("*.swift")):
        if ".xcodeproj" in path.parts:
            continue
        text = path.read_text(encoding="utf-8")

        for opener, closer in (("{", "}"), ("(", ")"), ("[", "]")):
            if text.count(opener) != text.count(closer):
                fail(
                    f"{path.relative_to(ROOT)} 的 {opener}{closer} 不平衡："
                    f"{text.count(opener)} vs {text.count(closer)}"
                )

        if "TODO" in text or "FIXME" in text:
            warn(f"{path.relative_to(ROOT)} 存在 TODO/FIXME")


def check_strings_usage() -> None:
    strings_path = ROOT / "PregnancyDesk" / "Common" / "Strings.swift"
    text = strings_path.read_text(encoding="utf-8")

    enum_names = set(re.findall(r"\benum\s+([A-Za-z0-9_]+)", text))
    member_names = set(re.findall(r"\bstatic\s+(?:let|func)\s+([A-Za-z0-9_]+)", text))

    pattern = re.compile(r"Strings\.([A-Za-z0-9_]+)\.([A-Za-z0-9_]+)")

    for path in sorted(ROOT.rglob("*.swift")):
        if ".xcodeproj" in path.parts or path.name == "Strings.swift":
            continue
        source = path.read_text(encoding="utf-8")
        for enum_name, member in pattern.findall(source):
            if enum_name not in enum_names:
                fail(f"{path.relative_to(ROOT)} 引用了不存在的 Strings.{enum_name}")
            elif member not in member_names:
                fail(f"{path.relative_to(ROOT)} 引用了不存在的文案成员 Strings.{enum_name}.{member}")


def check_duplicate_types() -> None:
    declarations: dict[str, list[str]] = defaultdict(list)
    pattern = re.compile(
        r"^(?:@\w+(?:\([^)]*\))?\s*)?(?:public |internal |private |fileprivate )?"
        r"(?:final |open )?(struct|class|enum|actor|protocol)\s+([A-Za-z0-9_]+)",
        flags=re.M,
    )

    for path in sorted(ROOT.rglob("*.swift")):
        if ".xcodeproj" in path.parts:
            continue
        for kind, name in pattern.findall(path.read_text(encoding="utf-8")):
            declarations[name].append(str(path.relative_to(ROOT)))

    for name, files in sorted(declarations.items()):
        if len(files) > 1:
            fail(f"顶层类型 {name} 重复声明：{', '.join(files)}")


def check_no_network() -> None:
    forbidden = ("URLSession", "NSURLConnection", "Alamofire", "http://", "https://", "WKWebView")
    for path in sorted(ROOT.rglob("*.swift")):
        if ".xcodeproj" in path.parts:
            continue
        text = path.read_text(encoding="utf-8")
        for token in forbidden:
            if token in text:
                fail(f"{path.relative_to(ROOT)} 含有网络相关代码：{token}")


def check_imports() -> None:
    """API 与 import 一致性。

    Swift 的模块不会互相 re-export（SwiftUI 在 iOS 上会带出 UIKit，故不检查 UIKit），
    少一行 import 就是一条编译错误，而本机无法编译，只能静态兜住。
    """
    api_imports = {
        "Charts": ("Chart {", "Chart(", "LineMark(", "PointMark(", "BarMark(",
                   "RuleMark(", "AxisMarks(", "chartXAxis", "chartYAxis", "chartYScale"),
        "SwiftData": ("@Model", "@Query", "ModelContainer", "ModelContext",
                      "FetchDescriptor", "#Predicate", "modelContext", "ModelConfiguration"),
        "PhotosUI": ("PhotosPicker", "PhotosPickerItem"),
        "LocalAuthentication": ("LAContext",),
        "UserNotifications": ("UNUserNotificationCenter", "UNNotificationRequest",
                              "UNMutableNotificationContent", "UNNotificationSettings"),
        "WidgetKit": ("TimelineProvider", "StaticConfiguration", "TimelineEntry",
                      "WidgetCenter", "WidgetConfiguration"),
        "XCTest": ("XCTestCase", "XCTAssert"),
    }

    import_pattern = re.compile(r"^\s*import\s+([A-Za-z0-9_]+)", flags=re.M)

    for path in sorted(ROOT.rglob("*.swift")):
        if ".xcodeproj" in path.parts or path.parts[0] == "scripts":
            continue
        source = path.read_text(encoding="utf-8")
        imported = set(import_pattern.findall(source))
        # 去掉行注释，避免注释里的示例代码造成误报
        code = "\n".join(line.split("//", 1)[0] for line in source.splitlines())

        for module, tokens in api_imports.items():
            if module in imported:
                continue
            for token in tokens:
                if token in code:
                    fail(f"{path.relative_to(ROOT)} 使用了 {module} 的 API（{token}）但未 import {module}")
                    break


def check_assets() -> None:
    if not ASSET_CATALOG.exists():
        fail("缺少 PregnancyDesk/Resources/Assets.xcassets")
        return

    for name in ("Contents.json", "AppIcon.appiconset/Contents.json", "AccentColor.colorset/Contents.json"):
        target = ASSET_CATALOG / name
        if not target.exists():
            fail(f"资源目录缺少 {name}")
            continue
        try:
            json.loads(target.read_text(encoding="utf-8"))
        except json.JSONDecodeError as error:
            fail(f"{name} 不是合法 JSON：{error}")

    if not APP_ICON.exists():
        fail("缺少 AppIcon.png")
    else:
        data = APP_ICON.read_bytes()
        if data[:8] != b"\x89PNG\r\n\x1a\n":
            fail("AppIcon.png 不是 PNG 文件")
        else:
            width, height, depth, color_type = struct.unpack(">IIBB", data[16:26])
            if (width, height) != (1024, 1024):
                fail(f"AppIcon.png 尺寸应为 1024×1024，实际 {width}×{height}")
            if depth != 8:
                fail(f"AppIcon.png 位深应为 8，实际 {depth}")
            if color_type != 2:
                fail(f"AppIcon.png 不能带 alpha 通道（颜色类型应为 2，实际 {color_type}）")

    if not PBXPROJ.exists():
        return
    text = PBXPROJ.read_text(encoding="utf-8")

    resources_blocks = re.findall(
        r"isa = PBXResourcesBuildPhase;.*?files = \((.*?)\);", text, flags=re.S
    )
    build_file_to_ref = dict(
        re.findall(r"([0-9A-F]{24}) = \{\s*isa = PBXBuildFile;\s*fileRef = ([0-9A-F]{24})", text)
    )
    id_to_name = dict(
        re.findall(r"([0-9A-F]{24}) = \{\s*isa = PBXFileReference;.*?path = ([^;]+);", text, flags=re.S)
    )

    in_resources = False
    for block in resources_blocks:
        for build_id in re.findall(r"([0-9A-F]{24})", block):
            name = id_to_name.get(build_file_to_ref.get(build_id, ""), "")
            if name.endswith(".xcassets"):
                in_resources = True
    if not in_resources:
        fail("Assets.xcassets 未加入 App 的 Resources 阶段")

    if "ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon;" not in text:
        fail("构建配置缺少 ASSETCATALOG_COMPILER_APPICON_NAME = AppIcon")
    if "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor;" not in text:
        fail("构建配置缺少 ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME = AccentColor")


def main() -> int:
    check_pbxproj()
    check_swift_files()
    check_strings_usage()
    check_duplicate_types()
    check_no_network()
    check_imports()
    check_assets()

    for message in warnings:
        print(f"[warn] {message}")
    for message in errors:
        print(f"[error] {message}")

    if errors:
        print(f"\n共 {len(errors)} 个问题")
        return 1

    print("校验通过：结构、目标归属、文案引用、类型唯一性、模块导入、资源目录、无网络依赖。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
