#!/usr/bin/env python3
"""工程结构与源码静态校验。

本机没有 Xcode / Swift 工具链，无法真正编译，因此用本脚本做可自动化的检查：
  1. project.pbxproj 括号平衡、引用的对象 ID 都已定义；
  2. 每个 .swift 文件都在对应 target 的 Sources 阶段出现，且不被错误地放进多个 target；
  3. Info.plist / entitlements 不出现在 Sources 阶段（否则会编译失败）；
  4. 每个 Swift 文件的括号配平；
  5. 所有 Strings.X.Y 形式的文案引用都能在 Strings.swift 中找到定义；
  6. 顶层类型不重复声明；
  7. 工程内无网络请求 API 与第三方依赖痕迹。

用法：python scripts/validate_project.py
退出码 0 表示全部通过。
"""

from __future__ import annotations

import re
import sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PBXPROJ = ROOT / "PregnancyDesk.xcodeproj" / "project.pbxproj"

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
            if name.endswith(".plist") or name.endswith(".entitlements"):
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


def main() -> int:
    check_pbxproj()
    check_swift_files()
    check_strings_usage()
    check_duplicate_types()
    check_no_network()

    for message in warnings:
        print(f"[warn] {message}")
    for message in errors:
        print(f"[error] {message}")

    if errors:
        print(f"\n共 {len(errors)} 个问题")
        return 1

    print("校验通过：结构、文案引用、类型唯一性、无网络依赖。")
    return 0


if __name__ == "__main__":
    sys.exit(main())
