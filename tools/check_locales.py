#!/usr/bin/env python3
"""检查本地化文件与代码里的 L[...] 引用是否一致。

检查内容:
  1. 每个语言文件的键集合必须与 enUS 完全相同 (enUS 是加载顺序里的兜底基线)
  2. 代码里引用的 L["..."] 必须在 enUS 里有定义
  3. 同名键的格式化占位符 (%s / %d / %.1f ...) 必须一致, 否则运行时会报错

用法:
  python3 tools/check_locales.py [仓库根目录]

退出码: 0 全部通过, 1 发现问题
"""

import re
import sys
from pathlib import Path

LOCALES = ["enUS", "zhCN", "zhTW", "ruRU"]
ENTRY_RE = re.compile(r'L\["([^"]+)"\]\s*=\s*(.+)$')
SPEC_RE = re.compile(r'%(?:%|[-+ #0]*\d*(?:\.\d+)?[sdifq])')


def strip_lua_comments(text):
    """去掉 Lua 的 -- 行注释与 --[[ ]] 长注释, 保留字符串字面量."""
    out = []
    i, n = 0, len(text)
    while i < n:
        chunk = text.startswith("--", i)
        if chunk:
            m = re.match(r"--\[(=*)\[", text[i:])
            if m:
                close = "]" + m.group(1) + "]"
                j = text.find(close, i + len(m.group(0)))
                i = n if j < 0 else j + len(close)
            else:
                j = text.find("\n", i)
                i = n if j < 0 else j
            out.append(" ")
            continue
        c = text[i]
        if c in "\"'":
            quote = c
            j = i + 1
            while j < n:
                if text[j] == "\\":
                    j += 2
                    continue
                if text[j] == quote:
                    j += 1
                    break
                if text[j] == "\n":
                    break
                j += 1
            out.append(text[i:j])
            i = j
            continue
        out.append(c)
        i += 1
    return "".join(out)


def parse_locale(path):
    """返回 {key: 值}, 跳过被注释掉的条目."""
    entries = {}
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        stripped = line.lstrip()
        if stripped.startswith("--"):
            continue
        m = ENTRY_RE.search(line)
        if m:
            entries[m.group(1)] = m.group(2)
    return entries


def specs(value):
    """取出格式化占位符的多重集合, 已经转义的 %% 不计入."""
    return sorted(s for s in SPEC_RE.findall(value) if s != "%%")


def main():
    root = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(__file__).resolve().parent.parent
    locale_dir = root / "Locales"

    enus = parse_locale(locale_dir / "enUS.lua")
    problems = []

    for name in LOCALES:
        path = locale_dir / (name + ".lua")
        if not path.exists():
            problems.append("[{}] 文件不存在: {}".format(name, path))
            continue
        table = parse_locale(path)
        missing = sorted(set(enus) - set(table))
        extra = sorted(set(table) - set(enus))
        for key in missing:
            problems.append("[{}] 缺少键: {}".format(name, key))
        for key in extra:
            problems.append("[{}] 多余的键 (enUS 里没有): {}".format(name, key))
        for key in sorted(set(table) & set(enus)):
            if specs(table[key]) != specs(enus[key]):
                problems.append(
                    "[{}] 占位符不一致: {} -> {} vs enUS {}".format(
                        name, key, specs(table[key]), specs(enus[key])
                    )
                )

    # 代码里引用的键必须都在 enUS 里
    used = {}
    for path in root.rglob("*.lua"):
        if "Locales" in path.parts or ".git" in path.parts:
            continue
        code = strip_lua_comments(path.read_text(encoding="utf-8-sig", errors="replace"))
        for m in re.finditer(r'L\["([^"]+)"\]', code):
            key = m.group(1)
            if key not in enus:
                used.setdefault(key, set()).add(path.relative_to(root).as_posix())
    for key in sorted(used):
        problems.append("代码引用的键在 enUS 中不存在: {} <- {}".format(key, ", ".join(sorted(used[key]))))

    if problems:
        print("本地化检查失败, 共 {} 个问题:".format(len(problems)))
        for problem in problems:
            print("  " + problem)
        return 1

    print("本地化检查通过: {} 个键, {} 个语言".format(len(enus), len(LOCALES)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
