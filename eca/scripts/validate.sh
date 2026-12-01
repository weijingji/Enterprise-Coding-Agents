#!/usr/bin/env bash
# ECA 发布资产校验脚本：改动 plugins/eca/ 下资产后运行。
# 四项校验：
#   一、frontmatter YAML 可解析（agents/*.md + skills/**/SKILL.md + commands/*.md）
#   二、版本三处一致（.zcode-plugin/plugin.json、.claude-plugin/plugin.json 若存在、../marketplace.json 的 eca 条目）
#   三、全树零具体模型名（名称词表 + 形如 N.M 的孤立版本号数字，协议章节号白名单放行）
#   四、全树零本机路径
# 全部通过 → 打印 PASS 汇总并以 0 退出；任一失败 → 打印 FAIL 明细并以 1 退出。
# 用法：scripts/validate.sh [插件根目录]（缺省为本脚本所在目录的上一级；参数供本脚本自身测试注入用）
# 依赖：python3 与 PyYAML（pip install pyyaml）。
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="${1:-$(cd "$SCRIPT_DIR/.." && pwd)}"

pass=0
fail=0

record() {
  # 参数一为校验项名称，参数二为该函数入口处已判定的结果（0 通过 / 非 0 失败）
  if [ "$2" -eq 0 ]; then
    echo "PASS: $1"
    pass=$((pass + 1))
  else
    echo "FAIL: $1"
    fail=$((fail + 1))
  fi
}

echo "== ECA 发布资产校验（根目录：$ROOT）=="

# ---------- 校验一：frontmatter YAML 可解析 ----------
check_frontmatter() {
  local files
  files="$(
    {
      find "$ROOT/agents" -maxdepth 1 -name '*.md' -type f 2>/dev/null || true
      find "$ROOT/skills" -name 'SKILL.md' -type f 2>/dev/null || true
      find "$ROOT/commands" -maxdepth 1 -name '*.md' -type f 2>/dev/null || true
    } | sort
  )"
  [ -n "$files" ] || { echo "  未找到任何待校验文件（agents / skills / commands）"; return 1; }
  local -a arr=()
  mapfile -t arr <<< "$files"
  python3 - "$ROOT" "${arr[@]}" <<'PY'
import os
import sys
import yaml

root, files = sys.argv[1], sys.argv[2:]
bad = 0
for p in files:
    rel = os.path.relpath(p, root)
    try:
        text = open(p, encoding="utf-8").read()
        if not text.startswith("---"):
            raise ValueError("缺少起始 '---' 行")
        end = text.find("\n---", 3)
        if end < 0:
            raise ValueError("缺少结束 '---' 行")
        data = yaml.safe_load(text[3:end])
        if not isinstance(data, dict) or not data:
            raise ValueError("frontmatter 需为非空映射")
    except Exception as e:
        bad += 1
        print("  %s: %s" % (rel, e))
if bad:
    print("  %d/%d 个文件 frontmatter 不可解析" % (bad, len(files)))
    sys.exit(1)
print("  %d 个文件 frontmatter 均可解析" % len(files))
sys.exit(0)
PY
}

# ---------- 校验二：版本三处一致 ----------
check_versions() {
  python3 - "$ROOT" <<'PY'
import json
import os
import sys

root = sys.argv[1]
entries = []

# 必备两处：zcode 插件清单与上级 marketplace 的 eca 条目
for label, path in (
    (".zcode-plugin/plugin.json", os.path.join(root, ".zcode-plugin", "plugin.json")),
    ("../marketplace.json 的 eca 条目", os.path.join(root, os.pardir, "marketplace.json")),
):
    if not os.path.isfile(path):
        entries.append((label, None))
        continue
    try:
        with open(path, encoding="utf-8") as f:
            data = json.load(f)
        if label.startswith("../"):
            entry = next(
                (p for p in data.get("plugins", []) if p.get("name") == "eca"), None
            )
            entries.append((label, entry.get("version") if entry else None))
        else:
            entries.append((label, data.get("version")))
    except Exception as e:
        entries.append((label, None))
        print("  读取失败 %s: %s" % (label, e))

# 可选一处：claude 宿主清单（若存在则参与一致性比对，不存在则跳过）
claude_path = os.path.join(root, ".claude-plugin", "plugin.json")
if os.path.isfile(claude_path):
    try:
        with open(claude_path, encoding="utf-8") as f:
            entries.append((".claude-plugin/plugin.json", json.load(f).get("version")))
    except Exception as e:
        entries.append((".claude-plugin/plugin.json", None))
        print("  读取失败 .claude-plugin/plugin.json: %s" % e)

versions = [v for _, v in entries]
ok = all(isinstance(v, str) and v for v in versions) and len(set(versions)) == 1
if ok:
    print("  一致版本：%s（%s）" % (versions[0], "、".join(label for label, _ in entries)))
    sys.exit(0)
for label, v in entries:
    print("  %s -> %s" % (label, v if v else "缺失/无效"))
sys.exit(1)
PY
}

# ---------- 校验三/四共用扫描程序 ----------
read -r -d '' SCAN_PY <<'PY' || true
import os
import re
import sys

root, mode = sys.argv[1], sys.argv[2]

# 禁词经拼接构造：本脚本自身也在全树扫描范围内，直接写出字面量会自命中
MODEL_NAMES = (
    "GL" + "M", "Son" + "net", "Op" + "us", "Ha" + "iku",
    "GP" + "T", "Gem" + "ini", "Deep" + "Seek", "Qw" + "en", "Fl" + "ash",
)
LOCAL_PATHS = ("/med" + "ia/", "/ho" + "me/", "lirui" + "dev", "Work" + "Dir")

# 章节号白名单：SKILL.md 实际章节号（正文引用如 §10.2、协议 10.5 属合法 N.M 数字，放行）
section_nums = set()
skills_dir = os.path.join(root, "skills")
if os.path.isdir(skills_dir):
    for dirpath, _, filenames in os.walk(skills_dir):
        for fn in filenames:
            if fn == "SKILL.md":
                with open(os.path.join(dirpath, fn), encoding="utf-8") as f:
                    for line in f:
                        m = re.match(r"#{1,6}\s+(\d+(?:\.\d+)*)", line)
                        if m:
                            section_nums.add(m.group(1))

DECIMAL = re.compile(r"(?<![\d.])\d{1,3}\.\d{1,3}(?![\d.])")
# 版本清单文件的 version 字段本身即合法版本号，其数字形态归校验二专属管辖
VERSION_FILES = {
    os.path.join(".zcode-plugin", "plugin.json"),
    os.path.join(".claude-plugin", "plugin.json"),
}

name_re = re.compile("|".join(re.escape(n) for n in MODEL_NAMES), re.IGNORECASE)
path_re = re.compile("|".join(re.escape(p) for p in LOCAL_PATHS))

hits = []
scanned = 0
for dirpath, dirnames, filenames in os.walk(root):
    dirnames[:] = [d for d in dirnames if d != ".git"]
    for fn in sorted(filenames):
        p = os.path.join(dirpath, fn)
        rel = os.path.relpath(p, root)
        try:
            with open(p, encoding="utf-8", errors="replace") as f:
                text = f.read()
        except OSError:
            continue
        scanned += 1
        if mode == "models":
            for m in name_re.finditer(text):
                hits.append((rel, text.count("\n", 0, m.start()) + 1, "模型名命中: " + m.group(0)))
            if rel not in VERSION_FILES:
                for m in DECIMAL.finditer(text):
                    tok = m.group(0)
                    if tok not in section_nums:
                        hits.append((rel, text.count("\n", 0, m.start()) + 1, "版本号样数字: " + tok))
        elif mode == "paths":
            for m in path_re.finditer(text):
                hits.append((rel, text.count("\n", 0, m.start()) + 1, "本机路径命中: " + m.group(0)))

if hits:
    for rel, ln, desc in hits[:20]:
        print("  %s:%d %s" % (rel, ln, desc))
    if len(hits) > 20:
        print("  ……另有 %d 处未列出" % (len(hits) - 20))
    print("  共命中 %d 处（扫描文件 %d 个）" % (len(hits), scanned))
    sys.exit(1)
print("  扫描文件 %d 个，零命中" % scanned)
sys.exit(0)
PY

check_models() {
  python3 - "$ROOT" models <<< "$SCAN_PY"
}

check_paths() {
  python3 - "$ROOT" paths <<< "$SCAN_PY"
}

# ---------- 执行并汇总 ----------
if check_frontmatter; then record "一、frontmatter YAML 可解析" 0; else record "一、frontmatter YAML 可解析" 1; fi
if check_versions; then record "二、版本三处一致" 0; else record "二、版本三处一致" 1; fi
if check_models; then record "三、全树零具体模型名" 0; else record "三、全树零具体模型名" 1; fi
if check_paths; then record "四、全树零本机路径" 0; else record "四、全树零本机路径" 1; fi

echo "== 汇总：PASS $pass / FAIL $fail =="
[ "$fail" -eq 0 ]
