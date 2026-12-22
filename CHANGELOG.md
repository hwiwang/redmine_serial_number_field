## 4.1.0

- Add dynamic placeholders `{project_name}`, `{project_id}`, `{tracker_name}`, and `{tracker_id}` (@hwiwang)
- Scope sequence numbering by stable `issues.project_id` / `issues.tracker_id` when project or tracker placeholders are used, ensuring independent counters per combination and uninterrupted numbering after renames (@hwiwang)
- Automatically sync existing serial numbers silently (`update_all`) via `ProjectPatch` and `TrackerPatch` when a project or tracker display name is renamed, preserving historical date segments and sequence numbers without creating journals (@hwiwang)
- Fix sequence overflow beyond fixed digit width (e.g. `MCC-9999` -> `MCC-10000` instead of `MCD-0000`) by incrementing numerically (@hwiwang)
- Update custom field format partial hints with dynamic placeholder examples (@hwiwang)
- Replace inline `<script>` tags with Rails `javascript_tag` for CSP compatibility (@hwiwang)
- Remove remaining test gem declarations from `Gemfile` for zero gem dependencies (@hwiwang)

## 4.0.0

- Support Redmine 5.x / 6.x / 7.x (Ruby 3.x) and drop Redmine 4.x support (@hwiwang)
- Refactor plugin structure for Zeitwerk autoloading and remove deprecated `require_dependency` (@hwiwang)
- Remove `fiscali` gem dependency (pure Ruby Japanese fiscal year calculation) (@hwiwang)
- Optimize max serial number lookup with SQL `LIKE` filtering and escaped regex matching (@hwiwang)
- Replace jQuery usage in views with vanilla JavaScript (@hwiwang)
- Replace deprecated `update_attributes(!)` calls with `update(!)` (@hwiwang)
- Add Simplified Chinese (`zh`) locale (@hwiwang)

## 3.0.0

- Added ISO format #8 (@rambowm)
- Dropped Redmine 4.0 support
- Redmine 4.1 support
- Fixed automatic serial number when copying issue
  - チケットコピー時に自動採番されない #6 (@subaru019)
  - [Review comments for this plugin on redmine.org](https://www.redmine.org/plugins/redmine_serial_number_field) (Jorge Garcia, Quan VN, qn wang)

## 2.0.0

- Support Redmine 4.0 (@nanego)
- Support French locale (@nanego)
- Drop support Redmine version 3.4 lower (@maeda-m)

## 1.0.0

- Changed the range to count sequential numbers from project unit to whole sharing as custom field unit #4 (@neocosmic2)

## 0.9.0

- Support Turkish locale #3 (@atopcu)
- Allow only sequence numbers #2 (@y-arai)
- Drop support Redmine versions 2.6 and 3.1 (@maeda-m)
