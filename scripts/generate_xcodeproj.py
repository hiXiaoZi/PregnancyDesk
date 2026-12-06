#!/usr/bin/env python3
"""生成 PregnancyDesk.xcodeproj/project.pbxproj。

背景：本机为 Windows，没有 Xcode / XcodeGen，工程文件由脚本确定性生成，
避免手写 pbxproj 的漏项与错号。生成的工程包含三个 target：
  - PregnancyDesk（App，嵌入扩展）
  - PregnancyDeskWidget（Widget Extension，与 App 共享 App Group）
  - PregnancyDeskTests（单元测试，宿主为 App）

用法：
    python scripts/generate_xcodeproj.py
    python scripts/generate_xcodeproj.py --check   # 只校验，不写文件
"""

from __future__ import annotations

import argparse
import hashlib
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

APP_NAME = "PregnancyDesk"
WIDGET_NAME = "PregnancyDeskWidget"
TESTS_NAME = "PregnancyDeskTests"

BUNDLE_ID = "com.example.pregnancydesk"
WIDGET_BUNDLE_ID = "com.example.pregnancydesk.widget"
TESTS_BUNDLE_ID = "com.example.pregnancydesk.tests"

DEPLOYMENT_TARGET = "17.0"
SWIFT_VERSION = "5.0"
MARKETING_VERSION = "1.0"
BUILD_VERSION = "1"

SOURCE_EXTS = {".swift", ".plist", ".entitlements"}

# 资源目录（图标与强调色），作为 folder reference 进入 Resources 阶段。
ASSET_CATALOG = ROOT / "PregnancyDesk" / "Resources" / "Assets.xcassets"

# Widget 与 App 共享的源码（App Group 快照结构、色阶、文案）。
SHARED_FILES = [
    ROOT / "PregnancyDesk/Common/Strings.swift",
    ROOT / "PregnancyDesk/Common/WidgetShared/PregnancyColorScale.swift",
    ROOT / "PregnancyDesk/Common/WidgetShared/WidgetSnapshot.swift",
]


def oid(*parts: str) -> str:
    """稳定 24 位十六进制 ID，同一逻辑键永远得到同一 ID。"""
    digest = hashlib.md5("||".join(parts).encode("utf-8")).hexdigest()
    return digest[:24].upper()


def collect_files(base: Path) -> list[Path]:
    """收集需要进入工程的文件，跳过隐藏文件与构建产物。"""
    files: list[Path] = []
    for path in sorted(base.rglob("*")):
        if not path.is_file():
            continue
        if any(part.startswith(".") for part in path.relative_to(ROOT).parts):
            continue
        if path.suffix in SOURCE_EXTS:
            files.append(path)
    return files


class ProjectWriter:
    def __init__(self) -> None:
        self.objects: dict[str, list[str]] = {}
        self.file_ref_ids: dict[Path, str] = {}
        self.app_sources = collect_files(ROOT / APP_NAME)
        self.widget_sources = collect_files(ROOT / WIDGET_NAME)
        self.test_sources = collect_files(ROOT / TESTS_NAME)

    # ---------- 基础设施 ----------

    def add(self, section: str, object_id: str, body: str) -> None:
        # OpenStep plist 要求每个字典条目以 "};" 结尾，漏掉分号会导致
        # Xcode 报 "missing semicolon in dictionary" 并判定工程损坏。
        terminator = "" if body.rstrip().endswith(";") else ";"
        self.objects.setdefault(section, []).append(f"\t\t{object_id} = {body}{terminator}")

    def file_ref(self, path: Path) -> str:
        if path in self.file_ref_ids:
            return self.file_ref_ids[path]

        ref_id = oid("fileRef", str(path.relative_to(ROOT)))
        self.file_ref_ids[path] = ref_id

        if path.suffix == ".swift":
            file_type = "sourcecode.swift"
        elif path.suffix == ".plist":
            file_type = "text.plist.xml"
        elif path.suffix == ".entitlements":
            file_type = "text.plist.entitlements"
        elif path.suffix == ".xcassets":
            file_type = "folder.assetcatalog"
        else:
            file_type = "text"

        body = (
            "{\n"
            "\t\t\tisa = PBXFileReference;\n"
            f"\t\t\tlastKnownFileType = {file_type};\n"
            f"\t\t\tpath = {path.name};\n"
            '\t\t\tsourceTree = "<group>";\n'
            "\t\t}"
        )
        self.add("PBXFileReference", ref_id, body)
        return ref_id

    def build_file(self, target: str, path: Path, phase: str = "Sources") -> str:
        ref_id = self.file_ref(path)
        build_id = oid("buildFile", target, str(path.relative_to(ROOT)), phase)
        body = (
            "{\n"
            "\t\t\tisa = PBXBuildFile;\n"
            f"\t\t\tfileRef = {ref_id} /* {path.name} */;\n"
            "\t\t}"
        )
        self.add("PBXBuildFile", build_id, body)
        return build_id

    # ---------- 组树 ----------

    def has_content(self, directory: Path) -> bool:
        """目录下是否有需要进入工程的条目（源码/配置，或资源目录）。"""
        if collect_files(directory):
            return True
        return any(child.suffix == ".xcassets" for child in directory.iterdir())

    def make_group(self, directory: Path, name: str) -> str:
        group_id = oid("group", str(directory.relative_to(ROOT)) if directory != ROOT else "root")
        children: list[str] = []

        for entry in sorted(directory.iterdir(), key=lambda p: (p.is_file(), p.name)):
            if entry.name.startswith("."):
                continue
            if entry.is_dir():
                if entry.suffix == ".xcassets":
                    children.append(self.file_ref(entry))
                elif self.has_content(entry):
                    children.append(self.make_group(entry, entry.name))
            elif entry.suffix in SOURCE_EXTS:
                children.append(self.file_ref(entry))

        child_text = "\n".join(f"\t\t\t\t{child}," for child in children)
        body = (
            "{\n"
            "\t\t\tisa = PBXGroup;\n"
            "\t\t\tchildren = (\n"
            f"{child_text}\n"
            "\t\t\t);\n"
            f"\t\t\tpath = {name};\n"
            '\t\t\tsourceTree = "<group>";\n'
            "\t\t}"
        )
        self.add("PBXGroup", group_id, body)
        return group_id

    # ---------- 构建 ----------

    def generate(self) -> str:
        app_group = self.make_group(ROOT / APP_NAME, APP_NAME)
        widget_group = self.make_group(ROOT / WIDGET_NAME, WIDGET_NAME)
        tests_group = self.make_group(ROOT / TESTS_NAME, TESTS_NAME)

        products_group = oid("group", "Products")
        app_product = oid("product", APP_NAME)
        widget_product = oid("product", WIDGET_NAME)
        test_product = oid("product", TESTS_NAME)

        product_ids = [
            (app_product, f"{APP_NAME}.app", "wrapper.application"),
            (widget_product, f"{WIDGET_NAME}.appex", "wrapper.app-extension"),
            (test_product, f"{TESTS_NAME}.xctest", "wrapper.cfbundle"),
        ]
        for product_id, filename, file_type in product_ids:
            body = (
                "{\n"
                "\t\t\tisa = PBXFileReference;\n"
                f"\t\t\texplicitFileType = {file_type};\n"
                "\t\t\tincludeInIndex = 0;\n"
                f"\t\t\tpath = {filename};\n"
                "\t\t\tsourceTree = BUILT_PRODUCTS_DIR;\n"
                "\t\t}"
            )
            self.add("PBXFileReference", product_id, body)

        products_body = (
            "{\n"
            "\t\t\tisa = PBXGroup;\n"
            "\t\t\tchildren = (\n"
            f"\t\t\t\t{app_product},\n"
            f"\t\t\t\t{widget_product},\n"
            f"\t\t\t\t{test_product},\n"
            "\t\t\t);\n"
            "\t\t\tname = Products;\n"
            '\t\t\tsourceTree = "<group>";\n'
            "\t\t}"
        )
        self.add("PBXGroup", products_group, products_body)

        main_group = oid("group", "root")
        main_body = (
            "{\n"
            "\t\t\tisa = PBXGroup;\n"
            "\t\t\tchildren = (\n"
            f"\t\t\t\t{app_group},\n"
            f"\t\t\t\t{widget_group},\n"
            f"\t\t\t\t{tests_group},\n"
            f"\t\t\t\t{products_group},\n"
            "\t\t\t);\n"
            '\t\t\tsourceTree = "<group>";\n'
            "\t\t}"
        )
        self.add("PBXGroup", main_group, main_body)

        # 三个 target 的构建阶段
        app_phase = oid("phase", APP_NAME, "sources")
        widget_phase = oid("phase", WIDGET_NAME, "sources")
        tests_phase = oid("phase", TESTS_NAME, "sources")

        app_build_files = [self.build_file(APP_NAME, path) for path in self.app_sources if path.suffix == ".swift"]
        widget_paths = [p for p in self.widget_sources if p.suffix == ".swift"] + [
            path for path in SHARED_FILES if path.exists()
        ]
        widget_build_files = [self.build_file(WIDGET_NAME, path) for path in widget_paths]
        tests_build_files = [self.build_file(TESTS_NAME, path) for path in self.test_sources if path.suffix == ".swift"]

        self.add_phase("PBXSourcesBuildPhase", app_phase, "Sources", app_build_files)
        self.add_phase("PBXSourcesBuildPhase", widget_phase, "Sources", widget_build_files)
        self.add_phase("PBXSourcesBuildPhase", tests_phase, "Sources", tests_build_files)

        app_frameworks = oid("phase", APP_NAME, "frameworks")
        widget_frameworks = oid("phase", WIDGET_NAME, "frameworks")
        tests_frameworks = oid("phase", TESTS_NAME, "frameworks")
        for phase_id in (app_frameworks, widget_frameworks, tests_frameworks):
            self.add_empty_phase("PBXFrameworksBuildPhase", phase_id, None)

        app_resources = oid("phase", APP_NAME, "resources")
        widget_resources = oid("phase", WIDGET_NAME, "resources")
        tests_resources = oid("phase", TESTS_NAME, "resources")

        app_resource_files: list[str] = []
        if ASSET_CATALOG.exists():
            app_resource_files.append(self.build_file(APP_NAME, ASSET_CATALOG, phase="Resources"))
        self.add_phase("PBXResourcesBuildPhase", app_resources, "Resources", app_resource_files)
        for phase_id in (widget_resources, tests_resources):
            self.add_empty_phase("PBXResourcesBuildPhase", phase_id, None)

        # App 嵌入 Widget 扩展
        embed_phase = oid("phase", APP_NAME, "embed")
        embed_build_file = oid("buildFile", APP_NAME, WIDGET_NAME, "embed")
        embed_file_body = (
            "{\n"
            "\t\t\tisa = PBXBuildFile;\n"
            f"\t\t\tfileRef = {widget_product} /* {WIDGET_NAME}.appex */;\n"
            "\t\t\tsettings = {\n"
            "\t\t\t\tATTRIBUTES = (\n"
            "\t\t\t\t\tRemoveHeadersOnCopy,\n"
            "\t\t\t\t);\n"
            "\t\t\t};\n"
            "\t\t}"
        )
        self.add("PBXBuildFile", embed_build_file, embed_file_body)
        embed_body = (
            "{\n"
            "\t\t\tisa = PBXCopyFilesBuildPhase;\n"
            "\t\t\tbuildActionMask = 2147483647;\n"
            '\t\t\tdstPath = "";\n'
            "\t\t\tdstSubfolderSpec = 13;\n"
            "\t\t\tfiles = (\n"
            f"\t\t\t\t{embed_build_file},\n"
            "\t\t\t);\n"
            "\t\t\tname = \"Embed Foundation Extensions\";\n"
            "\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
            "\t\t}"
        )
        self.add("PBXCopyFilesBuildPhase", embed_phase, embed_body)

        # 依赖与代理
        app_dep = oid("dependency", APP_NAME, WIDGET_NAME)
        app_proxy = oid("proxy", APP_NAME, WIDGET_NAME)
        tests_dep = oid("dependency", TESTS_NAME, APP_NAME)
        tests_proxy = oid("proxy", TESTS_NAME, APP_NAME)

        self.add_proxy(app_proxy, WIDGET_NAME, widget_product, "wrapper.app-extension")
        self.add_proxy(tests_proxy, APP_NAME, app_product, "wrapper.application")
        self.add_dependency(app_dep, app_proxy, WIDGET_NAME)
        self.add_dependency(tests_dep, tests_proxy, APP_NAME)

        # 三个 target
        app_target = oid("target", APP_NAME)
        widget_target = oid("target", WIDGET_NAME)
        tests_target = oid("target", TESTS_NAME)

        self.add_target(
            name=APP_NAME,
            target_id=app_target,
            product_id=app_product,
            product_type="com.apple.product-type.application",
            build_phases=[app_phase, app_frameworks, app_resources, embed_phase],
            dependencies=[app_dep],
            config_list=oid("configList", APP_NAME),
        )
        self.add_target(
            name=WIDGET_NAME,
            target_id=widget_target,
            product_id=widget_product,
            product_type="com.apple.product-type.app-extension",
            build_phases=[widget_phase, widget_frameworks, widget_resources],
            dependencies=[],
            config_list=oid("configList", WIDGET_NAME),
        )
        self.add_target(
            name=TESTS_NAME,
            target_id=tests_target,
            product_id=test_product,
            product_type="com.apple.product-type.bundle.unit-test",
            build_phases=[tests_phase, tests_frameworks, tests_resources],
            dependencies=[tests_dep],
            config_list=oid("configList", TESTS_NAME),
        )

        # 构建配置
        self.add_target_config(APP_NAME, oid("configList", APP_NAME), self.app_settings())
        self.add_target_config(WIDGET_NAME, oid("configList", WIDGET_NAME), self.widget_settings())
        self.add_target_config(TESTS_NAME, oid("configList", TESTS_NAME), self.test_settings())

        # 工程本体
        project_id = oid("project", APP_NAME)
        project_config_list = oid("configList", "project")
        object_version = 56

        target_attributes = [
            f"\t\t\t\t{app_target} = {{\n\t\t\t\t\tCreatedOnToolsVersion = 15.0;\n\t\t\t\t}};",
            f"\t\t\t\t{widget_target} = {{\n\t\t\t\t\tCreatedOnToolsVersion = 15.0;\n\t\t\t\t}};",
            (
                f"\t\t\t\t{tests_target} = {{\n"
                "\t\t\t\t\tCreatedOnToolsVersion = 15.0;\n"
                f"\t\t\t\t\tTestTargetID = {app_target};\n"
                "\t\t\t\t};"
            ),
        ]
        attributes = (
            "{\n"
            "\t\t\tBuildIndependentTargetsInParallel = 1;\n"
            "\t\t\tLastSwiftUpdateCheck = 1500;\n"
            "\t\t\tLastUpgradeCheck = 1500;\n"
            "\t\t\tTargetAttributes = {\n"
            + "\n".join(target_attributes)
            + "\n\t\t\t};\n"
            "\t\t}"
        )
        project_body = (
            "{\n"
            "\t\t\tisa = PBXProject;\n"
            f"\t\t\tattributes = {attributes};\n"
            f"\t\t\tbuildConfigurationList = {project_config_list};\n"
            '\t\t\tcompatibilityVersion = "Xcode 14.0";\n'
            '\t\t\tdevelopmentRegion = "zh-Hans";\n'
            "\t\t\thasScannedForEncodings = 0;\n"
            "\t\t\tknownRegions = (\n"
            "\t\t\t\t\"zh-Hans\",\n"
            "\t\t\t\ten,\n"
            "\t\t\t\tBase,\n"
            "\t\t\t);\n"
            f"\t\t\tmainGroup = {main_group};\n"
            f"\t\t\tproductRefGroup = {products_group};\n"
            '\t\t\tprojectDirPath = "";\n'
            '\t\t\tprojectRoot = "";\n'
            "\t\t\ttargets = (\n"
            f"\t\t\t\t{app_target},\n"
            f"\t\t\t\t{widget_target},\n"
            f"\t\t\t\t{tests_target},\n"
            "\t\t\t);\n"
            "\t\t}"
        )
        self.add("PBXProject", project_id, project_body)
        self.add_project_config(project_config_list)

        # 组装文件
        order = [
            "PBXBuildFile",
            "PBXContainerItemProxy",
            "PBXCopyFilesBuildPhase",
            "PBXFileReference",
            "PBXFrameworksBuildPhase",
            "PBXGroup",
            "PBXNativeTarget",
            "PBXProject",
            "PBXResourcesBuildPhase",
            "PBXSourcesBuildPhase",
            "PBXTargetDependency",
            "XCBuildConfiguration",
            "XCConfigurationList",
        ]

        chunks = ["// !$*UTF8*$!", "{", "\tarchiveVersion = 1;", "\tclasses = {};", f"\tobjectVersion = {object_version};", "\tobjects = {", ""]
        for section in order:
            body = self.objects.get(section, [])
            chunks.append(f"/* Begin {section} section */")
            chunks.extend(body)
            chunks.append(f"/* End {section} section */")
            chunks.append("")
        chunks.append("\t};")
        chunks.append(f"\trootObject = {project_id} /* Project object */;")
        chunks.append("}")
        chunks.append("")
        return "\n".join(chunks)

    # ---------- 片段 ----------

    def add_phase(self, section: str, phase_id: str, name: str, files: list[str]) -> None:
        body = (
            "{\n"
            f"\t\t\tisa = {section};\n"
            "\t\t\tbuildActionMask = 2147483647;\n"
            "\t\t\tfiles = (\n"
            + "".join(f"\t\t\t\t{file_id},\n" for file_id in files)
            + "\t\t\t);\n"
            "\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
            "\t\t}"
        )
        self.add(section, phase_id, body)

    def add_empty_phase(self, section: str, phase_id: str, name: str | None) -> None:
        body = (
            "{\n"
            f"\t\t\tisa = {section};\n"
            "\t\t\tbuildActionMask = 2147483647;\n"
            "\t\t\tfiles = (\n"
            "\t\t\t);\n"
            "\t\t\trunOnlyForDeploymentPostprocessing = 0;\n"
            "\t\t}"
        )
        self.add(section, phase_id, body)

    def add_proxy(self, proxy_id: str, remote_name: str, product_id: str, product_type: str) -> None:
        body = (
            "{\n"
            "\t\t\tisa = PBXContainerItemProxy;\n"
            "\t\t\tcontainerPortal = " + oid("project", APP_NAME) + " /* Project object */;\n"
            "\t\t\tproxyType = 1;\n"
            f"\t\t\tremoteGlobalIDString = {oid('target', remote_name)};\n"
            f"\t\t\tremoteInfo = {remote_name};\n"
            "\t\t}"
        )
        self.add("PBXContainerItemProxy", proxy_id, body)

    def add_dependency(self, dep_id: str, proxy_id: str, name: str) -> None:
        body = (
            "{\n"
            "\t\t\tisa = PBXTargetDependency;\n"
            f"\t\t\ttarget = {oid('target', name)} /* {name} */;\n"
            f"\t\t\ttargetProxy = {proxy_id} /* PBXContainerItemProxy */;\n"
            "\t\t}"
        )
        self.add("PBXTargetDependency", dep_id, body)

    def add_target(
        self,
        name: str,
        target_id: str,
        product_id: str,
        product_type: str,
        build_phases: list[str],
        dependencies: list[str],
        config_list: str,
    ) -> None:
        phase_names = []
        for phase_id in build_phases:
            phase_names.append(phase_id)
        body = (
            "{\n"
            "\t\t\tisa = PBXNativeTarget;\n"
            "\t\t\tbuildConfigurationList = " + config_list + ";\n"
            "\t\t\tbuildPhases = (\n"
            + "".join(f"\t\t\t\t{phase_id},\n" for phase_id in phase_names)
            + "\t\t\t);\n"
            "\t\t\tbuildRules = (\n"
            "\t\t\t);\n"
            "\t\t\tdependencies = (\n"
            + "".join(f"\t\t\t\t{dep},\n" for dep in dependencies)
            + "\t\t\t);\n"
            f"\t\t\tname = {name};\n"
            f"\t\t\tproductName = {name};\n"
            f"\t\t\tproductReference = {product_id} /* {name} */;\n"
            f"\t\t\tproductType = \"{product_type}\";\n"
            "\t\t}"
        )
        self.add("PBXNativeTarget", target_id, body)

    def add_target_config(self, name: str, config_list_id: str, settings: dict[str, dict[str, str]]) -> None:
        config_ids = []
        for config_name in ("Debug", "Release"):
            config_id = oid("config", name, config_name)
            config_ids.append(config_id)
            body = self.config_body(name, settings[config_name], config_name)
            self.add("XCBuildConfiguration", config_id, body)

        list_body = (
            "{\n"
            "\t\t\tisa = XCConfigurationList;\n"
            "\t\t\tbuildConfigurations = (\n"
            + "".join(f"\t\t\t\t{cid} /* {cn} */,\n" for cid, cn in zip(config_ids, ("Debug", "Release")))
            + "\t\t\t);\n"
            "\t\t\tdefaultConfigurationIsVisible = 0;\n"
            "\t\t\tdefaultConfigurationName = Release;\n"
            "\t\t}"
        )
        self.add("XCConfigurationList", config_list_id, list_body)

    def add_project_config(self, config_list_id: str) -> None:
        config_ids = []
        for config_name in ("Debug", "Release"):
            config_id = oid("config", "project", config_name)
            config_ids.append(config_id)
            settings = self.project_settings()[config_name]
            self.add("XCBuildConfiguration", config_id, self.config_body("Project", settings, config_name))

        list_body = (
            "{\n"
            "\t\t\tisa = XCConfigurationList;\n"
            "\t\t\tbuildConfigurations = (\n"
            + "".join(f"\t\t\t\t{cid} /* {cn} */,\n" for cid, cn in zip(config_ids, ("Debug", "Release")))
            + "\t\t\t);\n"
            "\t\t\tdefaultConfigurationIsVisible = 0;\n"
            "\t\t\tdefaultConfigurationName = Release;\n"
            "\t\t}"
        )
        self.add("XCConfigurationList", config_list_id, list_body)

    def config_body(self, name: str, settings: dict[str, str], config_name: str) -> str:
        lines = [
            "{",
            "\t\t\tisa = XCBuildConfiguration;",
            "\t\t\tbuildSettings = {",
        ]
        for key in sorted(settings):
            lines.append(f"\t\t\t\t{key} = {settings[key]};")
        lines.extend(
            [
                "\t\t\t};",
                f"\t\t\tname = {config_name};",
                "\t\t}"
            ]
        )
        return "\n".join(lines)

    # ---------- 设置 ----------

    def project_settings(self) -> dict[str, dict[str, str]]:
        common = {
            "ALWAYS_SEARCH_USER_PATHS": "NO",
            "CLANG_ANALYZER_NONNULL": "YES",
            "CLANG_ENABLE_MODULES": "YES",
            "CLANG_ENABLE_OBJC_ARC": "YES",
            "COPY_PHASE_STRIP": "NO",
            "ENABLE_STRICT_OBJC_MSGSEND": "YES",
            "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
            "GCC_C_LANGUAGE_STANDARD": "gnu11",
            "IPHONEOS_DEPLOYMENT_TARGET": DEPLOYMENT_TARGET,
            "MTL_FAST_MATH": "YES",
            "SDKROOT": "iphoneos",
            "SWIFT_VERSION": SWIFT_VERSION,
        }
        debug = dict(common)
        debug.update(
            {
                "DEBUG_INFORMATION_FORMAT": "dwarf",
                "ENABLE_TESTABILITY": "YES",
                "GCC_OPTIMIZATION_LEVEL": "0",
                "GCC_PREPROCESSOR_DEFINITIONS": '(\n\t\t\t\t\t"DEBUG=1",\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t)',
                "ONLY_ACTIVE_ARCH": "YES",
                "SWIFT_ACTIVE_COMPILATION_CONDITIONS": '"DEBUG $(inherited)"',
                "SWIFT_OPTIMIZATION_LEVEL": '"-Onone"',
            }
        )
        release = dict(common)
        release.update(
            {
                "DEBUG_INFORMATION_FORMAT": '"dwarf-with-dsym"',
                "ENABLE_NS_ASSERTIONS": "NO",
                "SWIFT_COMPILATION_MODE": "wholemodule",
                "SWIFT_OPTIMIZATION_LEVEL": '"-O"',
                "VALIDATE_PRODUCT": "YES",
            }
        )
        return {"Debug": debug, "Release": release}

    def app_settings(self) -> dict[str, dict[str, str]]:
        base = {
            "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
            "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
            "CODE_SIGN_ENTITLEMENTS": f"{APP_NAME}/Supporting/{APP_NAME}.entitlements",
            "CODE_SIGN_STYLE": "Automatic",
            "CURRENT_PROJECT_VERSION": BUILD_VERSION,
            "DEVELOPMENT_TEAM": '""',
            "ENABLE_PREVIEWS": "YES",
            "GENERATE_INFOPLIST_FILE": "NO",
            "INFOPLIST_FILE": f"{APP_NAME}/Supporting/Info.plist",
            "LD_RUNPATH_SEARCH_PATHS": '(\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t\t"@executable_path/Frameworks",\n\t\t\t\t)',
            "MARKETING_VERSION": MARKETING_VERSION,
            "PRODUCT_BUNDLE_IDENTIFIER": BUNDLE_ID,
            "PRODUCT_NAME": '"$(TARGET_NAME)"',
            "SUPPORTED_PLATFORMS": '"iphoneos iphonesimulator"',
            "SUPPORTS_MACCATALYST": "NO",
            "SUPPORTS_MAC_DESIGNED_FOR_IPHONE_IPAD": "NO",
            "SWIFT_EMIT_LOC_STRINGS": "YES",
            "TARGETED_DEVICE_FAMILY": "1",
        }
        return {"Debug": base, "Release": base}

    def widget_settings(self) -> dict[str, dict[str, str]]:
        base = {
            "CODE_SIGN_ENTITLEMENTS": f"{WIDGET_NAME}/{WIDGET_NAME}.entitlements",
            "CODE_SIGN_STYLE": "Automatic",
            "CURRENT_PROJECT_VERSION": BUILD_VERSION,
            "DEVELOPMENT_TEAM": '""',
            "ENABLE_PREVIEWS": "YES",
            "GENERATE_INFOPLIST_FILE": "NO",
            "INFOPLIST_FILE": f"{WIDGET_NAME}/Info.plist",
            "LD_RUNPATH_SEARCH_PATHS": '(\n\t\t\t\t\t"$(inherited)",\n\t\t\t\t\t"@executable_path/Frameworks",\n\t\t\t\t\t"@executable_path/../../Frameworks",\n\t\t\t\t)',
            "MARKETING_VERSION": MARKETING_VERSION,
            "PRODUCT_BUNDLE_IDENTIFIER": WIDGET_BUNDLE_ID,
            "PRODUCT_NAME": '"$(TARGET_NAME)"',
            "SKIP_INSTALL": "YES",
            "SUPPORTED_PLATFORMS": '"iphoneos iphonesimulator"',
            "SWIFT_EMIT_LOC_STRINGS": "YES",
            "TARGETED_DEVICE_FAMILY": "1",
        }
        return {"Debug": base, "Release": base}

    def test_settings(self) -> dict[str, dict[str, str]]:
        base = {
            "BUNDLE_LOADER": '"$(TEST_HOST)"',
            "CODE_SIGN_STYLE": "Automatic",
            "CURRENT_PROJECT_VERSION": BUILD_VERSION,
            "DEVELOPMENT_TEAM": '""',
            "GENERATE_INFOPLIST_FILE": "YES",
            "MARKETING_VERSION": MARKETING_VERSION,
            "PRODUCT_BUNDLE_IDENTIFIER": TESTS_BUNDLE_ID,
            "PRODUCT_NAME": '"$(TARGET_NAME)"',
            "SUPPORTED_PLATFORMS": '"iphoneos iphonesimulator"',
            "SWIFT_EMIT_LOC_STRINGS": "NO",
            "TARGETED_DEVICE_FAMILY": "1",
            "TEST_HOST": f'"$(BUILT_PRODUCTS_DIR)/{APP_NAME}.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/{APP_NAME}"',
        }
        return {"Debug": base, "Release": base}



SCHEME_TEMPLATE = """<?xml version="1.0" encoding="UTF-8"?>
<Scheme
   LastUpgradeVersion = "1500"
   version = "1.7">
   <BuildAction
      parallelizeBuildables = "YES"
      buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry
            buildForTesting = "YES"
            buildForRunning = "YES"
            buildForProfiling = "YES"
            buildForArchiving = "YES"
            buildForAnalyzing = "YES">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{app_target}"
               BuildableName = "{app_name}.app"
               BlueprintName = "{app_name}"
               ReferencedContainer = "container:{app_name}.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
         <TestableReference
            skipped = "NO">
            <BuildableReference
               BuildableIdentifier = "primary"
               BlueprintIdentifier = "{tests_target}"
               BuildableName = "{tests_name}.xctest"
               BlueprintName = "{tests_name}"
               ReferencedContainer = "container:{app_name}.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction
      buildConfiguration = "Debug"
      selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB"
      selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB"
      launchStyle = "0"
      useCustomWorkingDirectory = "NO"
      ignoresPersistentStateOnLaunch = "NO"
      debugDocumentVersioning = "YES"
      debugServiceExtension = "internal"
      allowLocationSimulation = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{app_target}"
            BuildableName = "{app_name}.app"
            BlueprintName = "{app_name}"
            ReferencedContainer = "container:{app_name}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction
      buildConfiguration = "Release"
      shouldUseLaunchSchemeArgsEnv = "YES"
      savedToolIdentifier = ""
      useCustomWorkingDirectory = "NO"
      debugDocumentVersioning = "YES">
      <BuildableProductRunnable
         runnableDebuggingMode = "0">
         <BuildableReference
            BuildableIdentifier = "primary"
            BlueprintIdentifier = "{app_target}"
            BuildableName = "{app_name}.app"
            BlueprintName = "{app_name}"
            ReferencedContainer = "container:{app_name}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction
      buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction
      buildConfiguration = "Release"
      revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
"""


def write_scheme(project_dir: Path) -> Path:
    """生成共享 scheme，保证 xcodebuild -scheme 可用。"""
    scheme_dir = project_dir / "xcshareddata" / "xcschemes"
    scheme_dir.mkdir(parents=True, exist_ok=True)
    content = SCHEME_TEMPLATE.format(
        app_name=APP_NAME,
        app_target=oid("target", APP_NAME),
        tests_name=TESTS_NAME,
        tests_target=oid("target", TESTS_NAME),
    )
    scheme_path = scheme_dir / f"{APP_NAME}.xcscheme"
    scheme_path.write_text(content, encoding="utf-8")
    return scheme_path


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--check", action="store_true", help="只校验文件清单，不写工程")
    args = parser.parse_args()

    writer = ProjectWriter()

    if not writer.app_sources:
        print("未找到 App 源码", file=sys.stderr)
        return 1

    print(f"App 源文件：{len(writer.app_sources)}")
    print(f"Widget 源文件：{len(writer.widget_sources)}（另加共享文件 {len(SHARED_FILES)}）")
    print(f"测试源文件：{len(writer.test_sources)}")

    if args.check:
        return 0

    content = writer.generate()
    project_dir = ROOT / f"{APP_NAME}.xcodeproj"
    project_dir.mkdir(parents=True, exist_ok=True)
    (project_dir / "project.pbxproj").write_text(content, encoding="utf-8")
    scheme_path = write_scheme(project_dir)
    print(f"已写入 {project_dir / 'project.pbxproj'}")
    print(f"已写入 {scheme_path}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
