# Redmine Serial Number Field

[![Test](https://github.com/hwiwang/redmine_serial_number_field/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/hwiwang/redmine_serial_number_field/actions/workflows/test.yml)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh.md)

Redmine に自動で連番を付加するカスタムフィールドを提供するプラグインです。

> 本リポジトリは [matsukei/redmine_serial_number_field](https://github.com/matsukei/redmine_serial_number_field) をフォークし、Redmine 5.x / 6.x / 7.x（Zeitwerk・Ruby 3.x）対応としてメンテナンスしています。

## Features

* チケットに対するカスタムフィールドの書式として「自動採番」が利用可能になります。
  * カスタムフィールドの新規作成後は、正規表現を編集することは、できません。
  * チケットが登録できる、全てのユーザーは、自動採番の権限があります。
* 指定した正規表現に基づいて、チケット登録や更新時（一括操作も含む）に自動的に採番します。
  * 動的なプロジェクト/トラッカープレースホルダーを使用しない場合は、カスタムフィールド単位で関連プロジェクトを通して連続採番されます。
  * `{project_name}` / `{project_id}` または `{tracker_name}` / `{tracker_id}` を使用する場合は、安定した `project_id` / `tracker_id` 単位で独立して連続採番されます。
  * カスタムフィールド項目は、チケットの閲覧時には表示し、登録および更新時には表示しません（インラインスクリプトは CSP 対応のため Rails の `javascript_tag` を使用しています）。
* プロジェクトやトラッカーの表示名を変更した場合、既存の採番値を自動で新しい名称に同期し、新規チケットも `0001` にリセットせず連番を継続します（`{project_name}` / `{tracker_name}` 使用時）。
* 桁数上限を超えた場合も数値として繰り上がります（例: `MCC-9999` → `MCC-10000`）。
* チケットのフィルタ条件、検索対象など、カスタムフィールドの基本的なオプションも利用可能です。
* 外部 Gem 依存ゼロ（日本の年度計算は純 Ruby で実装）。

### Notes

#### プロジェクト名やトラッカー名を変更した場合

* `{project_name}` または `{tracker_name}` を含むフォーマットでは、プロジェクトまたはトラッカーの表示名を変更すると `after_update` 内で `update_all` により既存 `custom_values` を自動更新します。
  * 過去の日付部分および連番部分はそのまま保持されます。
  * 履歴（Journal）は追加されず、`updated_on` も変更されません。
  * 以降の新規チケットも `project_id` / `tracker_id` スコープ内で連番を継続します。
* 採番済みチケットが数万件あるプロジェクトでは、同一トランザクション内で 500 件ずつバッチ更新するため、保存時に数秒かかる場合があります。

#### 採番済みチケットのトラッカーやプロジェクトを変更した場合

* 変更後のトラッカーが同じカスタムフィールドを持っていない場合、採番された連番は削除されます。
* 変更後のトラッカーが同じカスタムフィールドを持っている場合、採番された連番は変化しません。

#### ワークフローのカスタムフィールドに対する権限を設定した場合

* 自動採番のカスタムフィールドを読み取り専用に設定すると動作がおかしくなる場合があります。

## Usage

1. チケットの新しいカスタムフィールドを作成します。
2. 項目「書式」を自動採番に変更します。
3. 項目「正規表現」に書式を指定します（例: `{project_name}-{tracker_name}-{0000}`）。
4. フィルタや検索条件として使いたい場合は、適宜チェックを入れます。
5. 自動採番をしたいトラッカーとプロジェクトを指定します。
6. 完了です。
    * 新たにチケットを作成すれば自動で採番されます。
    * 既に作成されたチケットは何かしら更新すれば採番されます。

## Screenshot

*Administration > Custom fields > Issues > 自動採番*

![usage.png](doc/images/usage.png)

*Issues*

![issues.png](doc/images/issues.png)

## Supported versions

* Redmine 5.x / 6.x / 7.x (Ruby 3.x)

## Format specifications

### 日付プレースホルダー

| 採番対象の日付 | 年表記書式 | 年度(4/1 - 3/31) | 例: 正規表現 | 例: 結果(2015-03-31) |
| --- | --- | --- | --- | --- |
| `Issue#created_on` | `yyyy` | No | `{yyyy}-{0000}` | `2015-0001` |
| ^ | `yy` | No | `{yy}-{0000}` | `15-0001` |
| ^ | `YYYY` | Yes | `{YYYY}-{0000}` | `2014-0001` |
| ^ | `YY` | Yes | `{YY}-{0000}` | `14-0001` |
| ^ | `ISO` | No | `{ISO}-{0000}` | `20150331-0001` |

### 動的プレースホルダー

| プレースホルダー | 取得元 | 名称変更時の自動同期 | 採番スコープ | 例（プロジェクト `BBB` / `bbb`, トラッカー `Bug` / ID `1`） |
| --- | --- | :---: | --- | --- |
| `{project_name}` | `issue.project.name` | あり | `project_id` | `{project_name}-{0000}` → `BBB-0001` |
| `{project_id}` | `issue.project.identifier` | — | `project_id` | `{project_id}-{0000}` → `bbb-0001` |
| `{tracker_name}` | `issue.tracker.name` | あり | `tracker_id` | `{tracker_name}-{0000}` → `Bug-0001` |
| `{tracker_id}` | `issue.tracker_id` | — | `tracker_id` | `{tracker_id}-{0000}` → `1-0001` |

* OK
  * `{000000}` #=> `000001`
  * `ABC-{yy}-{00}` #=> `ABC-15-01`
  * `{project_name}-{tracker_name}-{0000}` #=> `BBB-Bug-0001`
  * `{project_name}-{tracker_name}-{yyyy}-{0000}` #=> `BBB-Bug-2026-0001`
  * `{project_id}-{tracker_id}-{0000}` #=> `bbb-1-0001`
* NG
  * 末尾が連番書式でない場合
    * e.g. `ABC-{000}-{yy}`
  * 無効なプレースホルダーが含まれる場合
    * e.g. `{abc}-{yy}-{000}`

## Install

1. `your_redmine_path/plugins/redmine_serial_number_field/` に clone もしくはダウンロードしたソースを配置します
2. 外部 Gem 依存がないため（`Gemfile` はコメントのみ）、通常は `bundle install` なしでそのまま利用できます
3. Redmine を再起動してください

## Credits & Maintenance

* Original author: [Matsukei Co.,Ltd](http://www.matsukei.co.jp/) ([upstream repository](https://github.com/matsukei/redmine_serial_number_field))
* Fork maintainer (Redmine 5.x / 6.x / 7.x support): [@hwiwang](https://github.com/hwiwang)

## License

[The MIT License](https://opensource.org/licenses/MIT)
