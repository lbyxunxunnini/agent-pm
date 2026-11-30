#!/bin/bash
# 版本一致性校验：VERSION、SKILL.md、.skillhub.json、README、CHANGELOG 五处必须一致
set -euo pipefail

RED="[0;31m"
GREEN="[0;32m"
NC="[0m"

fail() { echo -e "${RED}FAIL${NC}: $1"; exit 1; }
info() { echo -e "${GREEN}PASS${NC}: $1"; }

# 1. 读取 VERSION
if [[ ! -f VERSION ]]; then
  fail "VERSION file not found"
fi
version="$(tr -d '[:space:]' < VERSION)"
[[ -n "$version" ]] || fail "VERSION file is empty"

# 2. 检查 SKILL.md 顶层 frontmatter 的 version 字段
[[ -f SKILL.md ]] || fail "SKILL.md not found"
if ! skill_version="$(python3 - <<'PY'
from pathlib import Path
import re

lines = Path("SKILL.md").read_text(encoding="utf-8").splitlines()
if not lines or lines[0] != "---" or "---" not in lines[1:]:
    raise SystemExit("SKILL.md has no complete frontmatter")

frontmatter = lines[1:lines.index("---", 1)]
mapping_entry = re.compile(r"""^(?P<quote>['\"]?)(?P<key>[\w.-]+)(?P=quote)[ \t]*:(?:[ \t]+|$)(?P<value>.*)$""")
fields = []
for line in frontmatter:
    if not line or line.startswith((" ", "\t", "#")):
        continue
    entry = mapping_entry.fullmatch(line)
    if not entry:
        raise SystemExit("SKILL.md has content outside its frontmatter mapping before the closing delimiter")
    if entry["key"] == "version":
        fields.append(entry["value"])

if len(fields) != 1:
    raise SystemExit("SKILL.md frontmatter must have exactly one top-level version")

value = re.split(r"[ \t]+#", fields[0], maxsplit=1)[0].strip()
match = re.fullmatch(r"""(?P<quote>['\"]?)(?P<version>[^\s'\"]+)(?P=quote)""", value)
if not match:
    raise SystemExit("SKILL.md frontmatter version must be a nonempty scalar")
print(match["version"])
PY
)"; then
  fail "unable to read SKILL.md version"
fi
[[ "${version#v}" == "$skill_version" ]] || fail "VERSION ($version) != SKILL.md ($skill_version)"

# 3. 读取 .skillhub.json
if [[ -f .skillhub.json ]]; then
  skillhub_version="$(python3 -c 'import json,sys; print(json.load(open(".skillhub.json",encoding="utf-8"))["version"])')"
  [[ "${version#v}" == "${skillhub_version#v}" ]] || fail "VERSION ($version) != .skillhub.json ($skillhub_version)"
else
  fail ".skillhub.json not found"
fi

# 4. 检查 README 版本标记
if [[ -f README.md ]]; then
  readme_versions="$(python3 -c '
import re, sys
text = open("README.md", encoding="utf-8").read()
matches = re.findall(r"(?:当前版本|Version)[：:]\s*[`*]*(v?[\d][\w.\-]*)[`*]*", text)
for m in matches:
    print(m)
')"
  if [[ -n "$readme_versions" ]]; then
    while IFS= read -r readme_version; do
      readme_version="$(echo "$readme_version" | tr -d '[:space:]')"
      [[ "${version#v}" == "${readme_version#v}" ]] || fail "VERSION ($version) != README ($readme_version)"
    done <<< "$readme_versions"
  else
    fail "README.md has no version marker"
  fi
else
  fail "README.md not found"
fi

# 5. 检查 CHANGELOG 最新版本章节
if [[ -f CHANGELOG.md ]]; then
  changelog_version="$(awk '/^[[:blank:]]{0,3}##[[:blank:]]+v?[0-9]+\.[0-9]+\.[0-9]+([-+][[:alnum:].+-]+)?([[:space:](]|$)/ {
    version = $2
    sub(/[[:space:](].*/, "", version)
    print version
    exit
  }' CHANGELOG.md)"
  [[ -n "$changelog_version" ]] || fail "CHANGELOG.md has no version heading"
  [[ "${version#v}" == "${changelog_version#v}" ]] || fail "VERSION ($version) != CHANGELOG.md ($changelog_version)"
else
  fail "CHANGELOG.md not found"
fi

info "version metadata is consistent: $version"

