# Agent PM 的 WorkBuddy 适配规则

## 分支与目录

| 内容 | 位置与用途 |
| --- | --- |
| 通用版本 | Agent PM 仓库的 `main` 和对应版本标签，提供审查流程、模板和版本基准 |
| WorkBuddy 适配源码 | 同一仓库的 `workbuddy` 分支，`SKILL.md` 和 `references/` 位于分支根目录。本机建议用同级的 `../agent-pm-workbuddy/` 工作区维护 |
| WorkBuddy 运行规则 | 分支中的 [references/workbuddy-host.md](references/workbuddy-host.md)，随技能 ZIP 交付 |
| 本地资料 | Agent PM 主工作区的 `workbuddy/`，存放平台反馈、截图、验证资料等，由主仓库 `.git/info/exclude` 忽略 |
| 交付 ZIP | Agent PM 主工作区的 `workbuddy/dist/agent-pm-workbuddy-v<版本>.zip`，按版本归档 |

适配源码与本说明由 `workbuddy` 分支维护。已纳入分支的版本按 Git 提交回查，早于分支建立的 v3.0.13 WorkBuddy 适配从历史 ZIP 回查。

## 同步通用版本

每次修改或优化前，必须完整读完[防止模型返工](防止模型返工.md)，核对需要保留的流程。

1. 在独立工作区核对 `workbuddy` 分支和要同步的主线标签，检查未提交变更。将通用版的审查规则、流程、示例和报告模板同步到适配分支，并保留 WorkBuddy 专用字段和宿主模块。版本沿用本次指定的主线版本。
2. 核对 `SKILL.md` 开头的 YAML。保留技能标识 `name: agent-pm`，填写 WorkBuddy 所需的 `display_name`、`display_name_en`、`description`、`description_zh`、`description_en`、`version` 和 `author`。`examples_zh` 与 `examples_en` 使用对应的真实审查场景。`display_name` 用于市场展示，是否可用以平台提交校验为准。[WorkBuddy 技能格式](https://open.workbuddy.cn/docs/skill)
3. 将运行时文档放在 `references/`，保留子目录及按需读取规则。核对 Markdown 相对链接能在解包后定位到目标。WorkBuddy 原生引用使用 `@references/文件名.md`，实际加载以目标宿主结果为准。
4. 在宿主模块核对文件读取、搜索、写入和执行能力。默认报告路径是被审项目的 `AGENT-PM-REVIEW.md`。获授权后保存并读回，核对完整 ReviewSpec、证据与验收条件。受阻时在对话中交付报告，说明实际文件状态。四种模式与授权边界沿用同步版本的规则。

## 打包与检查

在标准布局的 `../agent-pm-workbuddy/` 工作区中执行。其他布局应将 `archive_dir` 指向 Agent PM 主工作区的 `workbuddy/dist/`。确认 `HEAD` 对应已经核验并提交的适配版本。

```bash
set -eu
test "$(git branch --show-current)" = workbuddy
version="$(git show HEAD:VERSION | tr -d '[:space:]')"
archive_dir="../agent-pm/workbuddy/dist"
mkdir -p "$archive_dir"
output="$archive_dir/agent-pm-workbuddy-v${version#v}.zip"
test ! -e "$output"
git archive --format=zip -o "$output" HEAD -- SKILL.md references/
unzip -t "$output"
```

- 每个 ZIP 只交付 Agent PM，根目录包含 `SKILL.md` 和完整的 `references/`。说明、维护脚本、测试、仓库元数据及本地资料留在包外。
- 如需保留同版本的前一份包，换一个仍包含版本号的 ZIP 文件名。核对解包后的文件与所用提交一致，并检查 YAML、版本、模式引用及跨文件链接。
- 本地运行 `bash scripts/release_checks/metadata.sh` 和 `git diff --check`。本地包检查记录与目标 WorkBuddy 的实际导入和会话结果分别报告。
- 对照 ZIP 文件名和包内 `name: agent-pm` 选择 Agent PM 资产。提交或发布按当次授权处理。
