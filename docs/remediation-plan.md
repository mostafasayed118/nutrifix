# Remediation Plan — Audit Close-out (HEAD 9a012de)

Source: 5-dimension read-only audit (2026-12-07), subagent reports + orchestrator spot-checks.
Gate commands: `dart format <touched files>` · `flutter analyze --no-pub` (baseline: **0 issues**) · targeted tests · full suite (baseline: recorded separately).
Rule: no commit or push without explicit GO. Every wave is one rollback unit.

## Decisions required before dependent waves

| # | Decision | Options | Recommended |
|---|----------|---------|-------------|
| D1 | Storage growth (P2-2) | (a) retention cap only, keep blob format (b) per-entry keys, backward-compatible read (c) SQLite | (a) now, (b) later |
| D2 | PII at rest (S-3) | (a) add `flutter_secure_storage`, migrate sensitive keys with fallback read (b) leave, document OS protections | (b) unless Play Data Safety requires more |
| D3 | `AppStrings` facade (M-3) | (a) generate from ARB (b) drop facade, use `AppLocalizations.of(context)` everywhere (c) keep | (a) |
| D4 | Static stores → Riverpod (A-2) | (a) full migration (b) incremental per feature (c) leave | (b) |

## Wave 0 — Governance
- [ ] This plan committed with Wave 1.
- [ ] README: add `lib/app/` to architecture tree; correct stale counts (M-9).
- [ ] `pubspec.yaml`: strip flutter-create boilerplate comments (M-9).

## Wave 1 — Safe cleanup (no behavior change)
- [ ] Delete dead `lib/widget/food_step_detail_row.dart` (0 refs in lib+test) [CQ-12].
- [ ] Delete dead `lib/widget/exercises_set_section.dart` + its only ref in `test/widget/w4_rtl_text_test.dart:31` [CQ-12, CQ-13].
- [ ] Delete 5 uncalled `CacheHelper` methods (`getDataString, removeData, containsKey, clearData, put`) + prune `test/core/cache/cache_helper_test.dart` [CQ-12].
- [ ] Collapse identical ternary `lib/widget/medicine_card.dart:138-140` [CQ-12].
- [ ] Delete empty `registerAppDependencies()` shim (`lib/app/composition/app_dependencies.dart`) + call sites `lib/main.dart:111,175` [A-12].
- [ ] Remove unused `Hind` font family (`pubspec.yaml:117-123`, 5 files / 1.33 MB, 0 refs) [P-10].
- [ ] Remove never-listened broadcast stream `lib/notification/local_notification_service.dart:22-23,40` [P-9].
- [ ] Store + cancel splash `Timer` (`lib/view/on_boarding/splash_view.dart:37`) [P-11].
- [ ] Add missing `dispose()`: `txtSearch` (`lib/view/meal_planner/meal_food_details_view.dart:39`), carousel controller (`lib/view/login_and_register/what_your_goal_view.dart:46-47`) [P-8].

## Wave 2 — Hygiene / consistency
- [ ] Login email validator → reuse `TextValidator.validateEmail` (`lib/view/login_and_register/login_view.dart:96-104` vs `lib/core/utils/validators/validators.dart:17-24`) [S-6].
- [ ] 37 silent `catch (_)`: log via `AppLogger.error` unless deliberate+commented (verified count 37) [CQ-10].
- [ ] Unify user feedback on `AppFeedback`; delete `show_snack_bar.dart` helper (31 calls) and 8 raw `ScaffoldMessenger` calls [CQ-11].
- [ ] Strengthen `analysis_options.yaml`: `directives_ordering`, one import style, then `dart fix --apply` on touched files only [CQ-16, M-8, CQ-14].
- [ ] Naming: private State classes (`HomeViewState`, `RegisterViewState`, `MainTabViewState`), `sec_btn.dart`→`secondary_button.dart`, `cam_nav.dart`→`camera_nav.dart`, `create_acc.dart`→`create_account.dart` [M-10, CQ-15].
- [ ] Rename `lib/river_*/new/` → `features/` (mechanical) [M-5].

## Wave 3 — Duplication extraction
- [ ] Generic `SavedRequestsPage<T>` replacing `saved_requests_page_meal.dart` + `saved_requests_page_workout.dart` (246/248 L, verbatim) [CQ-2].
- [ ] Shared save/delete/getSaved mixin over `SavedPlanStore` (`meal_plan_viewmodel.dart:122-172` ≡ `workout_plan_viewmodel.dart:128-178`) [CQ-3].
- [ ] `MedicineIcon(medicine)` merging the two `makeIcon` clones (`medicine_card.dart:18-65`, `medicine_details/main_section.dart:15-58`) [CQ-4].
- [ ] One `CustomInputField` with prefix slot (`custom_input_field_meal.dart` ≡ `custom_input_field_workout.dart`) [CQ-5].

## Wave 4 — Routing consolidation
- [ ] Route the 57 direct `MaterialPageRoute/PageRouteBuilder` pushes (26 files, verified count incl. routes file) through `AppRoutes`; start with the 18 identical `SelectView` one-liners via one helper [CQ-8].

## Wave 5 — Performance
- [ ] Photo grid: `CustomScrollView` + `SliverGrid.builder`, drop `shrinkWrap` (`photo_progress_view.dart:473-493`) [P-1].
- [ ] `cacheWidth` on comparison-view photos (`comparison_view.dart:233-235`) [P-3].
- [ ] Memoize `byDate`/history scans by store revision (`dashboard_stats.dart:41-46`, `meal_schedule_store.dart:45-61`, `activity_tracker_view.dart:150-154`, `home_view.dart:180-184`) [P-4].
- [ ] Hoist per-build arrays (`meal_food_details_view.dart:42-97`; chart data `workout_tracker_view.dart:130-149,502-509`, `workout_progress_card.dart:32-56`) [P-6, P-7].
- [ ] D1 storage retention cap (if approved).

## Wave 6 — God-screen splits
- [ ] `home_view.dart` 927L: extract `lastWorkoutArr`/BMI into dashboard layer; split build into section widgets [M-1].
- [ ] `profile_view.dart` 723L: split theme/locale/notification sections [M-4].
- [ ] `food_info_details_view.dart` 722L: typed model instead of `Map mObj/dObj` [M-4, CQ-6].
- [ ] `new_entry_page.dart` 573L, `meal_planner_view.dart` 571L, `workout_tracker_view.dart` 590L, `activity_tracker_view.dart` 618L: extract section widgets [CQ-1].

## Wave 7 — Architecture (staged, D4)
- [ ] Delete duplicate `riverAiServiceProvider` (`service_providers.dart:38` vs `river_ai_service.dart:18`, verified) [A-6].
- [ ] `NutritionAiService` constructor-inject `RiverAiService` (`nutrition_ai_service.dart:13`) [A-6].
- [ ] `DashboardStats.load()` → repository/Notifier; `HomeView` watches it [A-7].
- [ ] Static stores → `NotifierProvider` per feature (workout → meal → sleep → photo) [A-2].
- [ ] Auth orchestration out of `onPressed` closures → `AuthController`/`ProfileController` (`login_view.dart:172-271`, `profile_view.dart:154-220`) [A-1, A-3].
- [ ] Map-typed widget APIs → typed entry models (23 widgets) [CQ-6].
- [ ] Force-unwrap cleanup outside the l10n facade (~131 lines) [CQ-9].

## Wave 8 — Storage & security (D1, D2)
- [ ] `firestore.rules`: require `email_verified` for writes; redeploy is owner-side [S-1].
- [ ] App Check enforcement in Firebase console (owner-side) [S-2].
- [ ] PII to secure storage if D2=a [S-3].
- [ ] `fromJson` strictness for `ProgressPhoto`, `NotificationHistoryEntry` [S-7].
- [ ] Confirm GCP API-key restrictions (owner-side) [S-4].
- [ ] `LocalAuth` fallback hardening before any enable: drop legacy SHA-256 path, pin iterations, constant-time compare [S-5].

## Wave 9 — l10n facade (D3)
- [ ] Generate `AppStrings` from ARB, or drop the facade [M-3, CQ-7].

## Explicitly NOT planned (accepted / info)
- `app_routes.dart` import list (F6) — acceptable by design.
- `IndexedStack` 4 live tabs (P-12) — intentional state preservation.
- No cert pinning (I-1) — acceptable; optional later.
- CI throwaway keystore (I-2) — compile-check only; ensure production signer differs.
- `shrinkWrap` on bounded lists (P-5) — only P-1 needs action.

## Verification ledger
| Wave | analyze | full suite | commit |
|------|---------|------------|--------|
| 0-1 | 0 issues | 797 passed | 65caeaa |
| 2a | 0 issues | 797 passed | e12946c |
| 2b | 0 issues | 797 passed | 9399d75 |
| 3 | 0 issues | 797 passed | 3d8b8f4 |
| 4 | 0 issues | 797 passed | ed68494 |
| 5 | 0 issues | 805 passed | 94f92b8 |
| 6a | 0 issues | 805 passed | 928472a |
| 6b | 0 issues | 805 passed | 36ff0f4 |
| 7a | 0 issues | 805 passed | c337db4 |
| 8a | 0 issues | 814 passed | f3ccb7f |
| 9 | 0 issues | 815 passed | 0ba5683 |
| 7b-1 workout | 0 issues | 815 passed | 4f07848 |
| 7b-2 meal | 0 issues | 815 passed | 13cb54e |
| 7b-3 sleep | 0 issues | 815 passed | 278dd6f |
| 7b-4 photo | 0 issues | 815 passed | 7804489 |
| 7b-5 home/profile | 0 issues | 815 passed | ba42f3f |
| 7c auth controller | 0 issues | 825 passed | 1e41f8f |
| 7d typed widgets | 0 issues | 825 passed | 7f977eb |
| 10 storage seam | 0 issues | 827 passed | 3fdbfca |
| 11 facade flatten | 0 issues | 827 passed | ddd0d0d |
| 12 hygiene leftovers | 0 issues | 826 passed | 1068cee |
| 13 final splits | 0 issues | 826 passed | 22d63d4 |

## Remaining (not in this campaign)
- [ ] Facade removal + test migration for the 4 stores (production code is converted; tests and `account_data_registration` still use the facade).
- [ ] Network-seam test migration (A-9) and static mirrors (A-8).
- [ ] Storage-path consolidation: `AppStorage` singleton vs raw `SharedPreferences` vs `CacheHelper` (A-5).
- [ ] Model codegen adoption, e.g. json_serializable/freezed (A-11) — larger decision.
- [ ] `AppColor.isDark` global flag behind a provider (M-7).
- [ ] Remaining Map-typed widget APIs (list in the Wave 7d report) and `textTheme.*!` unwraps (CQ-6, CQ-9).
- Owner-side: deploy firestore rules, enforce App Check, confirm GCP API-key restrictions.

Baseline at 9a012de: analyze 0 issues, 803 tests (6 dead tests pruned in Wave 1).

Wave log:
- Wave 1: 8/11 done. Skipped: `registerAppDependencies` (31 test files still use it), notification broadcast stream (a test listens to it), carousel controller dispose (carousel_slider 5.1.2 has no dispose API).
- Wave 2a: 42 snackbar sites unified; 9 of 37 catches logged, 28 left (18 user-reported, 8 deliberate, 2 rethrow).
- Wave 2b: 666 mechanical fixes / 285 files; 3 file renames; `river_*/new` → `features` (test/ mirror not renamed).
- Wave 3: 4/4 extractions, net −244 lines.
- Wave 4: 33 pushes consolidated; 20 left (constructor args, custom transition, typed results).
- Wave 12: hygiene leftovers: `registerAppDependencies` shim deleted (call sites in `lib/main.dart` + 31 test files removed); never-listened notification broadcast stream removed; `test/river_calories/new` and `test/river_meal/new` renamed to `features/` (no `new/` directory existed under `test/river_workout`).
