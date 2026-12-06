#!/usr/bin/env python3
"""生成 Assets.xcassets 与 App 图标。

背景：本机没有 Xcode、也没有 Pillow，图标用纯 Python 写 PNG（zlib + struct），
保证在任意环境可重复生成，避免把二进制资源当成不可追溯的产物塞进仓库。

图标设计说明（不涉及任何医疗图形）：
  - 底色为品牌三段渐变，与 App 顶部渐变一致：#D9CDEF → #F7C7CE → #F8D3B8；
  - 前景是白色进度环，取 72% 弧度，呼应「孕周推进」这一唯一视觉母题；
  - 无文字、无人体轮廓，避免任何可能被读作医学指示的符号。

输出：
  PregnancyDesk/Resources/Assets.xcassets/
    ├── Contents.json
    ├── AppIcon.appiconset/{Contents.json, AppIcon.png}
    └── AccentColor.colorset/Contents.json

用法：python scripts/make_appicon.py
"""

from __future__ import annotations

import json
import math
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "PregnancyDesk" / "Resources" / "Assets.xcassets"
ICONSET = ASSETS / "AppIcon.appiconset"
ACCENT = ASSETS / "AccentColor.colorset"

SIZE = 1024
CENTER = (SIZE - 1) / 2

# 与 PregnancyAccent 的三个锚点保持一致。
ANCHORS = (
    (0xD9, 0xCD, 0xEF),
    (0xF7, 0xC7, 0xCE),
    (0xF8, 0xD3, 0xB8),
)

RING_RADIUS = 300.0
RING_STROKE = 44.0
RING_PROGRESS = 0.72


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def gradient(t: float) -> tuple[float, float, float]:
    """三段线性渐变，t ∈ [0, 1]。"""
    t = min(max(t, 0.0), 1.0)
    if t <= 0.5:
        local = t / 0.5
        left, right = ANCHORS[0], ANCHORS[1]
    else:
        local = (t - 0.5) / 0.5
        left, right = ANCHORS[1], ANCHORS[2]
    return (
        lerp(left[0], right[0], local),
        lerp(left[1], right[1], local),
        lerp(left[2], right[2], local),
    )


def clamp01(value: float) -> float:
    return 0.0 if value < 0.0 else (1.0 if value > 1.0 else value)


def render() -> bytes:
    """返回 RGB 像素流，每行前带一个 filter 字节（0 = None）。

    弧段：屏幕坐标下 0° 指向右、90° 向下，因此角度递增即顺时针。
    间隙对称居中于左侧（180°），两端用圆头收口。
    """
    half_stroke = RING_STROKE / 2
    gap = 360.0 * (1.0 - RING_PROGRESS)
    start_angle = 180.0 + gap / 2  # 间隙右边界 → 顺时针扫过整段弧
    sweep = 360.0 - gap

    start_point = (
        CENTER + RING_RADIUS * math.cos(math.radians(start_angle)),
        CENTER + RING_RADIUS * math.sin(math.radians(start_angle)),
    )
    end_angle = start_angle + sweep
    end_point = (
        CENTER + RING_RADIUS * math.cos(math.radians(end_angle)),
        CENTER + RING_RADIUS * math.sin(math.radians(end_angle)),
    )

    arc_px_per_degree = math.pi / 180.0 * RING_RADIUS

    rows = bytearray()
    for y in range(SIZE):
        rows.append(0)
        for x in range(SIZE):
            # 对角线渐变：45° 方向
            base_r, base_g, base_b = gradient((x + y) / (2.0 * (SIZE - 1)))

            dx = x - CENTER
            dy = y - CENTER
            distance = math.hypot(dx, dy)

            # 白色覆盖度（0~1），用距离场做 1px 抗锯齿
            coverage = 0.0
            edge = half_stroke + 0.5 - abs(distance - RING_RADIUS)
            if edge > 0.0:
                angle = math.degrees(math.atan2(dy, dx))
                delta = (angle - start_angle) % 360.0
                if delta <= sweep:
                    # 两端各留 1px 羽化，配合圆头消除生硬断口
                    head = clamp01(delta * arc_px_per_degree + 0.5)
                    tail = clamp01((sweep - delta) * arc_px_per_degree + 0.5)
                    coverage = clamp01(edge) * head * tail

            # 两端圆头
            for cap_x, cap_y in (start_point, end_point):
                cap_edge = half_stroke + 0.5 - math.hypot(x - cap_x, y - cap_y)
                if cap_edge > 0.0:
                    coverage = max(coverage, clamp01(cap_edge))

            if coverage > 0.0:
                white = 255.0 * coverage
                red = lerp(base_r, white, coverage)
                green = lerp(base_g, white, coverage)
                blue = lerp(base_b, white, coverage)
            else:
                red, green, blue = base_r, base_g, base_b

            rows += bytes((int(round(red)), int(round(green)), int(round(blue))))
    return bytes(rows)


def chunk(tag: bytes, data: bytes) -> bytes:
    return (
        struct.pack(">I", len(data))
        + tag
        + data
        + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF)
    )


def write_png(path: Path, raw: bytes) -> None:
    ihdr = struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0)  # 8 位 RGB，无 alpha
    png = (
        b"\x89PNG\r\n\x1a\n"
        + chunk(b"IHDR", ihdr)
        + chunk(b"IDAT", zlib.compress(raw, 9))
        + chunk(b"IEND", b"")
    )
    path.write_bytes(png)


def write_json(path: Path, payload: dict) -> None:
    path.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )


def main() -> int:
    ICONSET.mkdir(parents=True, exist_ok=True)
    ACCENT.mkdir(parents=True, exist_ok=True)

    write_json(ASSETS / "Contents.json", {"info": {"author": "xcode", "version": 1}})

    write_json(
        ICONSET / "Contents.json",
        {
            "images": [
                {
                    "filename": "AppIcon.png",
                    "idiom": "universal",
                    "platform": "ios",
                    "size": "1024x1024",
                }
            ],
            "info": {"author": "xcode", "version": 1},
        },
    )

    # 强调色取品牌粉；深色下略加深，保证在 #1C1A19 上的对比度。
    write_json(
        ACCENT / "Contents.json",
        {
            "colors": [
                {
                    "color": {
                        "color-space": "srgb",
                        "components": {
                            "alpha": "1.000",
                            "blue": "0.808",
                            "green": "0.780",
                            "red": "0.969",
                        },
                    },
                    "idiom": "universal",
                },
                {
                    "appearances": [{"appearance": "luminosity", "value": "dark"}],
                    "color": {
                        "color-space": "srgb",
                        "components": {
                            "alpha": "1.000",
                            "blue": "0.698",
                            "green": "0.651",
                            "red": "0.878",
                        },
                    },
                    "idiom": "universal",
                },
            ],
            "info": {"author": "xcode", "version": 1},
        },
    )

    icon_path = ICONSET / "AppIcon.png"
    write_png(icon_path, render())
    print(f"已写入 {icon_path.relative_to(ROOT)}（{icon_path.stat().st_size // 1024} KB）")
    print("已写入 Assets.xcassets 的 Contents.json 与 AccentColor.colorset")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
