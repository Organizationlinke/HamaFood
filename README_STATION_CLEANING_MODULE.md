# HF_Team – Station Cleaning & Handover

## Included
- Daily station-wide checklist (one report per calendar date).
- Each checklist item is evaluated independently for Line 1 and Line 2.
- A new report snapshots every active item and defaults both line states to `true`.
- Historical reports preserve the location and item names as they existed when the report was created.
- Location hierarchy supports main and child locations; items can be attached to either level.
- Period dashboard calculates weighted cleanliness from total clean checks / total checks.
- Repeated non-compliance view groups failures by checklist item and production line.
- Existing HF_Team `profiles` and `user_permissions` authorization is reused.

## Files added/changed
- `database/HF_Team_STATION_CLEANING_MODULE.sql` – schema, RLS, report RPCs, views, and initial Excel catalog import.
- `lib/screens/cleaning_screen.dart` – daily reports, report editor, period indicators, repeated failures, location/item setup.
- `lib/main.dart` – routes `/cleaning`, `/cleaning/report/:id`, `/cleaning/admin`.
- `lib/screens/permissions_screen.dart` – three cleaning permission keys.
- `lib/widgets/app_scaffold.dart` – navigation entry.

## Deployment
1. Back up the Supabase database.
2. Run `database/HF_Team_STATION_CLEANING_MODULE.sql` once in Supabase SQL Editor.
3. Deploy the updated Flutter project.
4. In the existing Permissions screen, enable the required keys for users:
   - `cleaning.view` – view cleaning reports and analytics.
   - `cleaning.manage_items` – manage locations and checklist items.
   - `cleaning.edit_report` – create reports and save status changes.
5. General Manager (`profiles.role = 'gm'`) automatically has all permissions.

## Imported Excel catalog
The attached workbook has 103 checklist item rows across 25 distinct main locations. The seed import preserves the item wording, removes repeated location headings embedded at the start of the first item in each section, and deliberately does not import the workbook's historical `True`/`False` values into the catalog. Every newly generated daily report starts with both lines set to `true`.

## Calculation
`overall_percent = clean_checks / total_checks * 100`.
Line 1 and Line 2 percentages are calculated separately. Period cleanliness is weighted by the total number of checks across all selected reports, not the arithmetic mean of daily percentages.

## Important notes
- The SQL migration assumes the existing HF_Team tables `profiles(id, role)` and `user_permissions(user_id, permission_key, enabled)` as found in the supplied project source.
- Report creation is idempotent for a date. If that date already has a report, the same report ID is returned; no second report is created.
- The current Flutter screen saves edited states using the `update_cleaning_status` RPC when the user presses Save.
- The code bundle was prepared against the supplied source archive. Flutter/Dart SDK was not present in this execution environment, so `flutter analyze` / compilation could not be run here. Run `flutter pub get` and `flutter analyze` in your local development environment before release.
