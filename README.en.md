# Redmine Serial Number Field

[![Test](https://github.com/hwiwang/redmine_serial_number_field/actions/workflows/test.yml/badge.svg?branch=main)](https://github.com/hwiwang/redmine_serial_number_field/actions/workflows/test.yml)

[日本語](README.md) | [English](README.en.md) | [简体中文](README.zh.md)

Add a format to be serial number in the specified format as a issue custom field.

> Forked from [matsukei/redmine_serial_number_field](https://github.com/matsukei/redmine_serial_number_field) and maintained for Redmine 5.x / 6.x / 7.x (Zeitwerk, Ruby 3.x).

## Features

* "Automatic serial number" is available as a format for custom fields for issues.
  * After creating a new custom field, you can not edit the "Regular expression".
  * Every user who can create a issue has automatic number assignment authority.
* Automatically assign serial numbers in the specified format at issue registration or update (including bulk operations).
  * Without dynamic project/tracker placeholders, numbers are consecutive per custom field across all associated projects.
  * With `{project_name}` / `{project_id}` or `{tracker_name}` / `{tracker_id}`, counters are scoped independently by stable `project_id` / `tracker_id`.
  * Custom field items are displayed when viewing issues, and hidden on create/edit forms (inline scripts use Rails `javascript_tag` for CSP compatibility).
* Automatically updates existing serial numbers when a project or tracker display name is renamed (for `{project_name}` / `{tracker_name}` formats), while continuing sequence numbers without resetting to `0001`.
* Numeric overflow beyond the fixed width increments cleanly (e.g. `MCC-9999` → `MCC-10000`).
* Basic options for custom fields are also available, such as issue filter criteria and search target.
* Zero external gem dependencies (Japanese fiscal year calculation is implemented in pure Ruby).

### Notes

#### When you rename a project or tracker

* For formats containing `{project_name}` or `{tracker_name}`, renaming a project or tracker silently updates existing `custom_values` via `update_all` inside `after_update`:
  * Historical date segments and numeric sequences are preserved verbatim.
  * No journal entries are added and `updated_on` is not modified.
  * Subsequent issues continue incrementing within the same `project_id` / `tracker_id` scope instead of restarting from `0001`.
* For projects with tens of thousands of numbered issues, renaming may take several seconds as records are updated in batches of 500 inside the same transaction.

#### When you change tracker or project of numbered issue

* If the changed tracker does not have the same custom field, the serial number assigned will be deleted.
* If the tracker after change has the same custom field, the serial numbers numbered will not change.

#### When you set permissions for custom fields in workflow

* Setting a custom field for automatic number assignment to read only will not work properly.

## Usage

1. Create a new custom field for the issue.
2. Change the item "Format" to "Automatic serial number".
3. Specify the serial number format in the item "Regular expression" (e.g. `{project_name}-{tracker_name}-{0000}`).
4. If you wish to use it as a filter or search condition, please check as appropriate.
5. Specify the tracker and project you want to number automatically.
6. Done!
    * If you create a new issue it will be automatically numbered.
    * Issues already created will be numbered as they are updated.

## Screenshot

*Administration > Custom fields > Issues > Automatic serial number*

![usage.png](doc/images/usage.en.png)

*Issues*

![issues.png](doc/images/issues.png)

## Supported versions

* Redmine 5.x / 6.x / 7.x (Ruby 3.x)

## Format specifications

### Date placeholders

| Column used in year format | Year format | fiscal year (4/1 - 3/31) | e.g. Regular expression | e.g. Result (2015-03-31) |
| --- | --- | --- | --- | --- |
| `Issue#created_on` | `yyyy` | No | `{yyyy}-{0000}` | `2015-0001` |
| ^ | `yy` | No | `{yy}-{0000}` | `15-0001` |
| ^ | `YYYY` | Yes | `{YYYY}-{0000}` | `2014-0001` |
| ^ | `YY` | Yes | `{YY}-{0000}` | `14-0001` |
| ^ | `ISO` | No | `{ISO}-{0000}` | `20150331-0001` |

### Dynamic placeholders

| Placeholder | Source | Auto-sync on rename | Counter scope | Example (project `BBB` / `bbb`, tracker `Bug` / ID `1`) |
| --- | --- | :---: | --- | --- |
| `{project_name}` | `issue.project.name` | Yes | `project_id` | `{project_name}-{0000}` → `BBB-0001` |
| `{project_id}` | `issue.project.identifier` | — | `project_id` | `{project_id}-{0000}` → `bbb-0001` |
| `{tracker_name}` | `issue.tracker.name` | Yes | `tracker_id` | `{tracker_name}-{0000}` → `Bug-0001` |
| `{tracker_id}` | `issue.tracker_id` | — | `tracker_id` | `{tracker_id}-{0000}` → `1-0001` |

* OK
  * `{000000}` #=> `000001`
  * `ABC-{yy}-{00}` #=> `ABC-15-01`
  * `{project_name}-{tracker_name}-{0000}` #=> `BBB-Bug-0001`
  * `{project_name}-{tracker_name}-{yyyy}-{0000}` #=> `BBB-Bug-2026-0001`
  * `{project_id}-{tracker_id}-{0000}` #=> `bbb-1-0001`
* NG
  * When the end is not the serial number format
    * e.g. `ABC-{000}-{yy}`
  * When an invalid placeholder is included
    * e.g. `{abc}-{yy}-{000}`

## Install

1. git clone or copy an unarchived plugin to `plugins/redmine_serial_number_field` on your Redmine path.
2. This plugin has zero external gem dependencies (`Gemfile` is comment-only), so `bundle install` is generally not required.
3. Restart Redmine.

## Credits & Maintenance

* Original author: [Matsukei Co.,Ltd](http://www.matsukei.co.jp/) ([upstream repository](https://github.com/matsukei/redmine_serial_number_field))
* Fork maintainer (Redmine 5.x / 6.x / 7.x support): [@hwiwang](https://github.com/hwiwang)

## License

[The MIT License](https://opensource.org/licenses/MIT)
