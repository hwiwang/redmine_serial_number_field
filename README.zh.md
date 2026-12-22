# Redmine Serial Number Field

[![Test](https://github.com/hwiwang/redmine_serial_number_field/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/hwiwang/redmine_serial_number_field/actions/workflows/test.yml)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh.md)

为 Redmine 问题（Issue）自定义字段提供按指定格式自动生成流水号的功能。

> 本仓库 fork 自 [matsukei/redmine_serial_number_field](https://github.com/matsukei/redmine_serial_number_field)，并持续维护对 Redmine 5.x / 6.x / 7.x（Zeitwerk、Ruby 3.x）的支持。

## 功能特性

* 在问题自定义字段中提供“自动流水号”格式。
  * 自定义字段创建后，不可再编辑“正则表达式”格式定义。
  * 所有有权创建问题的用户均具备自动编号权限。
* 在新建或更新问题（包括批量操作）时，按指定格式自动分配流水号。
  * 未使用动态项目/跟踪占位符时，按自定义字段维度在所有关联项目中连续编号。
  * 使用 `{project_name}` / `{project_id}` 或 `{tracker_name}` / `{tracker_id}` 时，按稳定的数据库 `project_id` / `tracker_id` 独立连续递增。
  * 仅在查看问题详情时显示流水号字段；新建或编辑表单中会自动隐藏该输入框（视图内联脚本已使用 Rails `javascript_tag`，兼容 CSP 策略）。
* 重命名项目或跟踪标签时自动同步历史编号（适用于使用 `{project_name}` / `{tracker_name}` 的格式），且新问题继续沿用原有最大序号递增。
* 流水号超过固定位数后按数字正常进位（例如 `MCC-9999` → `MCC-10000`）。
* 支持自定义字段的基础功能，如问题筛选条件和全文搜索。
* 零额外 Gem 依赖，纯 Ruby 实现日本财年计算。

### 注意事项

#### 重命名项目或跟踪标签时

* 当格式包含 `{project_name}` 或 `{tracker_name}` 且在后台修改了项目名称或跟踪名称后，插件会在保存后的回调中通过 `update_all` 静默更新关联问题的旧流水号：
  * 保留原有的历史日期段与流水号数字不变。
  * 不会生成大量的修改记录（Journal），也不影响问题的 `updated_on`。
  * 后续新建问题仍按数据库 `project_id` / `tracker_id` 作用域顺延递增，不会重置回 `0001`。
* 若项目下已有数万条已编号问题，重命名保存操作可能会产生数秒延迟（同一事务内批量回写，每批 500 条）。

#### 修改已编号问题的跟踪标签或项目时

* 如果目标跟踪标签或项目未关联该自定义字段，已分配的流水号将被删除。
* 如果目标跟踪标签或项目关联了同一个自定义字段，已分配的流水号保持不变。

#### 在工作流中设置自定义字段权限时

* 将自动流水号自定义字段设为“只读”会导致自动编号无法正常工作。

## 使用方法

1. 新建一个问题自定义字段。
2. 将“格式”设置为“自动流水号”。
3. 在“正则表达式”中填写流水号格式（如 `{project_name}-{tracker_name}-{0000}`）。
4. 如需用作筛选条件或搜索目标，请勾选对应选项。
5. 选择要启用自动编号的跟踪标签和项目。
6. 完成！
    * 新建问题时将自动分配流水号。
    * 已有问题在下次更新时将自动分配流水号。

## 截图

*管理 > 自定义字段 > 问题 > 自动流水号*

![usage.png](doc/images/usage.en.png)

*问题列表*

![issues.png](doc/images/issues.png)

## 支持版本

* Redmine 5.x / 6.x / 7.x (Ruby 3.x)

## 格式说明

### 日期占位符

| 日期来源 | 年份格式 | 财年 (4/1 - 3/31) | 正则表达式示例 | 生成结果示例 (2015-03-31) |
| --- | --- | --- | --- | --- |
| `Issue#created_on` | `yyyy` | 否 | `{yyyy}-{0000}` | `2015-0001` |
| ^ | `yy` | 否 | `{yy}-{0000}` | `15-0001` |
| ^ | `YYYY` | 是 | `{YYYY}-{0000}` | `2014-0001` |
| ^ | `YY` | 是 | `{YY}-{0000}` | `14-0001` |
| ^ | `ISO` | 否 | `{ISO}-{0000}` | `20150331-0001` |

### 动态占位符

| 占位符 | 取值来源 | 改名自动回写 | 计数作用域 | 示例 (项目 `BBB` / `bbb`, 跟踪 `Bug` / ID `1`) |
| --- | --- | :---: | --- | --- |
| `{project_name}` | `issue.project.name` | 是 | `project_id` | `{project_name}-{0000}` → `BBB-0001` |
| `{project_id}` | `issue.project.identifier` | — | `project_id` | `{project_id}-{0000}` → `bbb-0001` |
| `{tracker_name}` | `issue.tracker.name` | 是 | `tracker_id` | `{tracker_name}-{0000}` → `Bug-0001` |
| `{tracker_id}` | `issue.tracker_id` | — | `tracker_id` | `{tracker_id}-{0000}` → `1-0001` |

* 合法示例
  * `{000000}` #=> `000001`
  * `ABC-{yy}-{00}` #=> `ABC-15-01`
  * `{project_name}-{tracker_name}-{0000}` #=> `BBB-Bug-0001`
  * `{project_name}-{tracker_name}-{yyyy}-{0000}` #=> `BBB-Bug-2026-0001`
  * `{project_id}-{tracker_id}-{0000}` #=> `bbb-1-0001`
* 非法示例
  * 结尾不是流水号数字格式
    * e.g. `ABC-{000}-{yy}`
  * 包含无效占位符
    * e.g. `{abc}-{yy}-{000}`

## 安装

1. 将插件克隆或解压到 Redmine 目录下的 `plugins/redmine_serial_number_field`。
2. 本插件零外部 Gem 依赖（`Gemfile` 仅含注释），通常无需执行 `bundle install` 即可直接挂载使用。
3. 重启 Redmine。

## 致谢与维护

* 原作者：[Matsukei Co.,Ltd](http://www.matsukei.co.jp/)（[上游仓库](https://github.com/matsukei/redmine_serial_number_field)）
* Fork 维护者（Redmine 5.x / 6.x / 7.x 适配）：[@hwiwang](https://github.com/hwiwang)

## 许可证

[The MIT License](https://opensource.org/licenses/MIT)
