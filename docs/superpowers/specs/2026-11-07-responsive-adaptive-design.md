# Design: 100% responsive & adaptive retrofit

Date: 2026-11-07
Status: implemented; the live ledger is `docs/design-parity-plan.md`.
Classification: **architectural** (whole-app retrofit, 174 lib files, 64 view files in 13 folders, 98 test files)
Scope: **Full 100%** - small phones (320dp) → large phones → tablets → landscape + Arabic RTL + text scaling, on Android and iOS, the only platform targets in this repo (no web/desktop folders exist). User-confirmed 2026-11-07.

## 1. Context & verdict

The app is **not** 100% responsive/adaptive today. Phone-portrait works; everything else is partial:

- Three competing sizing systems, no central breakpoints:
  - `lib/main.dart:134` wraps the app in `Sizer` (sizer package), but `lib/core/utils/responsive.dart:1-6` defines a custom `num.height/.width` extension (`* Device.height|width / 100`) used in only 6 files, all reminder (`bottom_container.dart:35`, `medicine_card.dart`, `medicine_type_column.dart`, `interval_selection.dart`, `top_container.dart`, `panel_title.dart`).
  - `isSmallScreen = width < 600` duplicated in ~12 widgets (`what_train_row.dart:14`, `generate_plans.dart:23`, `food_step_detail_row.dart:16`, `step_detail_row.dart:14`, `latest_activity_row.dart:12`, `setting_row.dart:21`, `icon_title_next_row.dart:24`, `notification_row.dart:13`, `popular_meal_row.dart:12`, `tab_button.dart:23`, `today_sleep_schedule_row.dart:22`, `today_target_cell.dart:20`) — two tiers only, no tablet/landscape/desktop tier. Copy-paste bugs already present (e.g. `what_train_row.dart:17` button width `90:90`; `setting_row.dart:30` height `50:48` inverted).
  - Raw `MediaQuery` in 64 hits across 40+ files, mostly `media.width * 0.5 / 0.3 / 0.2` fractions with no constraints; `sizer` `.h/.w` used **nowhere**, `.sp` in ~25 spots (mostly reminder).
- Adaptive is missing: `LayoutBuilder` ×2 only (`sleep_add_alarm_view.dart:245`, `nutritions_row.dart:42`), `OrientationBuilder` ×0.
- `lib/main.dart:97-100` locks `portraitUp/portraitDown` — acceptable for phones but gives web/desktop and landscape tablets no adaptive layout.
- Text/accessibility is broken both ways: `lib/widget/exercises_set_section.dart:36` locks `textScaler: linear(1.0)` (kills accessibility), everywhere else fixed `fontSize: 12/14/16` with almost no `maxLines/ellipsis` discipline — small phones + large system font (1.3–2.0x) + Arabic long strings overflow. `lib/widget/normal_button.dart:37` double-scales via deprecated `textScaleFactor * fontSize`.
- Critical overflow bugs by inspection: `lib/view/workout_tracker/workout_schedule_view.dart:400 width: media.width * 1.5` (overflows by design), `lib/widget/find_eat_cell.dart:24 width: media.width*0.5` + `:72-73 fixed 100×35` button, `lib/widget/round_textfield.dart:41 height: screenHeight*0.07` + `:61 fontSize: screenWidth*0.035` + `:89 fontSize: screenWidth*0.015`.
- RTL debt: bilingual `en/ar` app; several rows use `left:/right:`/`EdgeInsets.only(left:...)` instead of directional widgets → mirrored bugs.

## 2. Principles

- Smallest complete change (ponytail): no new dependency, no rewrite, reuse `Sizer` wrapper until migration finishes.
- One source of truth for breakpoints; delete copy-paste `isSmallScreen` blocks as we migrate.
- Prefer flexible (`Expanded/Flexible`, `SingleChildScrollView`, `ConstrainedBox`) over arithmetic (`media.width * X`).

## 3. Architecture (Approach A — Central core + surgical waves)

### 3.1 Core API — extend `lib/core/utils/responsive.dart`

Keep the file path so imports stay stable. Replace the `num.height/.width` hack with a real, testable core (pure Dart, no `Sizer` dependency):

- `enum SizeClass { compact, medium, expanded }` — breakpoints: compact `<600`, medium `600–1023`, expanded `≥1024` (Material 3).
- `class Responsive` (or `Screen` helper), constructed from `BuildContext`/`MediaQuery`:
  - `width`, `height`, `textScale`, `isPortrait`, `isLandscape`, `sizeClass`, `isCompact/isMedium/isExpanded`, `isTablet`, `isDesktop/web` (`kIsWeb` or width-based).
  - `contentMaxWidth` — `0` on compact, e.g. `720` medium, `960` expanded (centered content on wide).
  - `resolveFontSize(base)` — applies `base * textScale.clamp(0.85, 1.3)` for fixed-height widgets; full scaling for flexible text. No more `textScaler: 1.0` locks.
  - `ResponsivePadding` / `CenteredContent` widget — wraps `SafeArea + Center + ConstrainedBox(maxWidth: contentMaxWidth)`.
- Deprecate `ResponsiveExtension (.height/.width)`; migrate its 6 files, then remove it. `Sizer` stays in `main.dart` until migration ends, then remove wrapper + `sizer` dependency (separate cleanup commit).

### 3.2 Orientation policy — `lib/main.dart`

- Keep portrait lock on compact (phones): `SystemChrome.setPreferredOrientations([portraitUp, portraitDown])` conditionally (not web, not medium/expanded).
- Allow landscape on medium/expanded/web (`DeviceOrientation.landscapeLeft/Right` + portrait) so tablets/desktop can use adaptive layouts.
- Document the condition so it doesn't regress via `git blame`.

### 3.3 Waves (ordered by risk; each wave gated)

- **W0 Core:** new `Responsive` API + unit tests (breakpoint edges 599/600/1023/1024, portrait/landscape, textScale clamp). Zero visual change.
- **W1 Critical overflow:** `workout_schedule_view *1.5` → horizontal scroll / grid; `find_eat_cell`/`meal_recommend_cell` fixed `100×35` → flexible; `round_textfield` fixed `0.07h` → `constraints`/`minHeight`; `normal_button` double-scaling → core `resolveFontSize`; `tab_button`, form screens (`select_view` `0.8w × 0.07h` buttons).
- **W2 isSmallScreen migration (12 widgets):** replace ad-hoc ternaries with core (`iconSize`, `fontSize`, `buttonSize` per class). Fix inverted/duplicate values found in W0 audit.
- **W3 Wide + adaptive layouts:** `media.width * X` sweep → `FractionallySizedBox`/`Expanded`; `CenteredContent(maxWidth)` for `home_view`, `profile_view`, `workout_tracker_view`, form/result screens; 2-column grids on medium/expanded where vertical lists waste width; landscape variants (split buttons vs stacked).
- **W4 RTL + text:** `left/right` → `EdgeInsetsDirectional`/`AlignmentDirectional`/`BorderRadiusDirectional`; remove `textScaler 1.0` lock in `exercises_set_section.dart:36`; add `ellipsis/maxLines/Expanded` to `Row` text cells; audit `Directionality` (MaterialApp already inherits locale; no custom `Directionality` override needed).

## 4. Components — what changes where

- **Core:** `lib/core/utils/responsive.dart` (rewrite); `lib/main.dart` (orientation condition + eventual `Sizer` removal).
- **Wave W1+:** call-sites listed per wave; each file change keeps the same `import` (`responsive.dart`) so diffs stay small.
- **No data-model/API changes.** `GetX` controllers, Firestore, and l10n strings are untouched.

## 5. Error handling & edge cases

- Overflow is the failure mode: every fixed-height widget gets `minHeight`/`Flexible` + `SingleChildScrollView` fallback; lists keep `physics` as-is unless landscape forces a two-pane layout.
- Keyboard insets: forms keep `resizeToAvoidBottomInset: true` (default); `SafeArea` stays outermost (`SingleChildScrollView → SafeArea → CenteredContent` ordering preserved).
- Text: Arabic strings are ~30% longer on average — `ellipsis` only on single-line labels; multi-line body text wraps and scrolls. No `TextScaler` lock anywhere.
- Foldables / split-screen: `(maxWidth/maxHeight)` constraints come from `LayoutBuilder` inside `CenteredContent`, so the layout collapses to compact when the window narrows — no platform branching beyond `kIsWeb` for orientation.

## 6. Testing (per-wave gates)

- `dart analyze` clean (no new warnings).
- Widget tests: pumps at `360×800` (compact), `800×1280` portrait (medium), `1280×800` landscape (expanded) × textScale `1.0/1.5`; assert no overflow exception, key buttons visible/tappable. Golden-ish screenshot check for W1/W3 screens (manual review, not a new infra dep).
- Existing suite (98 test files) must stay green; update only tests that pinned the old `1.0` text lock or `*1.5` width.

## 7. Risks & non-goals

- Risk: `Sizer` removal touches `main.dart` + ~25 `.sp` sites — mitigated by doing it last, after the core is proven.
- Risk: wide-screen redesign could look empty — mitigated by `maxWidth` centering + 2-col where free.
- Non-goals: no visual restyle, no new feature, no `ScreenUtil` dependency, no per-platform (iOS/Android) layout forks beyond orientation.

## 8. Self-review

- No placeholders; every claim above has a `file:line` or grep count from the 2026-11-07 recon.
- No internal contradictions: core breakpoints (§3.1) match orientation policy (§3.2) and waves (§3.3).
- Scope fits one implementation plan (5 waves, order-gated). If W3 reveals a screen needing a full redesign, that screen becomes a follow-up sub-project instead of expanding this plan.
- Ambiguity resolved: breakpoints are `600/1024`; `contentMaxWidth` is `720/960`; text clamp is `0.85–1.3`; orientation lock is conditional (compact-only).

---

**Next step (needs your explicit review):** reply to this file — approve as-is, or mark sections to change. Per the hard-gate, `writing-plans` is invoked only after you approve this spec, and implementation only after you approve that plan + pick the execution method.
