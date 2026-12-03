# 100% Responsive & Adaptive Retrofit Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Status:** implemented; the checkboxes below are the original execution script
and are left as written. Results and device evidence live in
`docs/design-parity-plan.md`.

**Goal:** Replace the app's three competing fixed-size systems with one central `Responsive` core so the app renders without overflow at 360×800, 800×1280, 1280×800 × textScale 1.0/1.5 in EN/AR, portrait and landscape.

**Architecture:** Keep `lib/core/utils/responsive.dart` as the single source of truth (compact <600, medium 600–1023, expanded ≥1024, `contentMaxWidth` 720/960, clamped textScale), keep the `Sizer` wrapper in `main.dart` only until migration ends, and migrate call-sites in risk-ordered waves: core → critical overflows → 12 `isSmallScreen` widgets → wide/adaptive layouts → RTL/text → Sizer cleanup.

**Tech Stack:** Flutter/Dart SDK `>=3.3.3 <4.0.0`, `sizer` (transitional, removed in final task), `flutter_test`, `analyzer` (`dart analyze`). No new dependency.

**Spec:** `docs/superpowers/specs/2026-11-07-responsive-adaptive-design.md`

## Global Constraints

- Breakpoints are exactly `600/1024`; `contentMaxWidth` is `720` (medium) / `960` (expanded) / uncapped (compact). Copied from spec §8.
- Text clamp is exactly `0.85–1.3` for `resolveFontSize`; `TextScaler.linear(1.0)` locks are forbidden. Copied from spec §3.1/§8.
- Orientation: portrait lock is compact-only/conditional; medium/expanded/web allow landscape. Copied from spec §3.2.
- No new pub dependency; keep `lib/core/utils/responsive.dart` path stable. Copied from spec §2/§3.1.
- Per-wave gates: `dart analyze` clean (no new warnings) + widget pumps at `360×800`, `800×1280`, `1280×800` × textScale `1.0/1.5` + existing 98-file suite stays green. Copied from spec §6.
- TDD, DRY, YAGNI: every code change lands with a failing-then-passing test in the same task; no speculative helpers.

## Review Focus

The five inputs most likely to break a real user (spec implies them; tests below pin them):

1. **Arabic (long-string) text in any `Row` cell** — expect wrapping/scrolling, never silent clipping or horizontal overflow. Pinned in Tasks 3 and 6 (helper: single-line = `ellipsis`, multi-line = wrap + `Expanded`).
2. **Compact width (360dp) × textScale 1.5** — fixed-height widgets (`RoundTextfield 0.07h`, `NormalButton`, tab icons) must not overflow. Pinned in Tasks 1 and 3.
3. **Landscape medium/expanded** (800×1280 / 1280×800) — layout must not collapse to a vertical phone column. Pinned in Tasks 2 and 5.
4. **Keyboard open on forms** (login/register/meal/workout forms) — inputs remain tappable above keyboard. Pinned in Task 5.
5. **Sudden window shrink** (foldable / split-screen → compact) — `CenteredContent` collapses without a crash. Pinned in Task 5.

---
## File structure (locked before tasks)

| File | Responsibility | Task |
|------|----------------|------|
| `lib/core/utils/responsive.dart` | **Create** core `SizeClass` + `Responsive` + `CenteredContent`/`ResponsivePadding`; keep legacy `num.height/.width` only as deprecated shim until Task 7 | T1, T7 |
| `test/core/utils/responsive_test.dart` | **Create** tests: edges 599/600/1023/1024, portrait/landscape flags, textScale clamp, `contentMaxWidth` | T1 |
| `lib/main.dart` | **Modify**: conditional `setPreferredOrientations` (compact-only portrait; landscape allowed on medium/expanded/web); remove `Sizer` wrapper in T7 | T2, T7 |
| `test/main_orientation_test.dart` | **Create** orientation-policy test (verify orientation list per class) | T2 |
| `lib/view/workout_tracker/workout_schedule_view.dart`, `lib/widget/find_eat_cell.dart`, `lib/widget/meal_recommend_cell.dart`, `lib/widget/round_textfield.dart`, `lib/widget/normal_button.dart`, `lib/widget/tab_button.dart`, `lib/view/main_tab/select_view.dart` | **Modify** in W1: remove arithmetic `*1.5`/`0.07h`/double-scale; use core + flexible constraints | T3 |
| 12 `isSmallScreen` widgets (list in spec §3.3/W2) | **Modify** in W2: ad-hoc ternary → core getters (`iconSize/fontSize/buttonSize`) | T4 |
| `lib/view/home/home_view.dart`, `lib/view/profile/profile_view.dart`, `lib/view/workout_tracker/workout_tracker_view.dart`, form/result screens | **Modify** in W3: wrap in `CenteredContent`, `FractionallySizedBox`, landscape splits, 2-col grids | T5 |
| W4 files (RTL sweep + `exercises_set_section.dart:36` lock removal) | **Modify** in W4: directional insets, `ellipsis/maxLines`, `Distance` of `TextScaler(1.0)` | T6 |

Naming follows the repo (`lib/core/utils/`, `lib/widget/`, `lib/view/`, `test/`).

---
### Task 1: W0 — Central `Responsive` core

**Files:**
- Modify: `lib/core/utils/responsive.dart`
- Test: `test/core/utils/responsive_test.dart`

**Interfaces:**
- Consumes: nothing.
- Produces: `enum SizeClass { compact, medium, expanded }`, `SizeClass sizeClassForWidth(double width)`, `class Responsive { Responsive({required double width, required double height, required double textScale}); static Responsive of(BuildContext ctx); double width; double height; double textScale; bool isPortrait; bool isLandscape; SizeClass sizeClass; bool get isCompact/isMedium/isExpanded; double get contentMaxWidth; double resolveFontSize(double base); }` (`isPortrait` = `height >= width`; `sizeClass` derives from `width`; test-only constructor + `of` factory share one implementation), `class CenteredContent extends StatelessWidget { CenteredContent({required Widget child, double? maxWidth}); }`, `class ResponsivePadding extends StatelessWidget { ... }`. Later tasks import exactly these names.

- [ ] **Step 1: Write the failing test**

```dart
test('size class edges + text clamp + maxWidth', () {
  expect(sizeClassForWidth(599), SizeClass.compact);
  expect(sizeClassForWidth(600), SizeClass.medium);
  expect(sizeClassForWidth(1023), SizeClass.medium);
  expect(sizeClassForWidth(1024), SizeClass.expanded);
  // resolveFontSize(16) @ textScale 2.0 => 16 * 1.3 = 20.8
  expect(Responsive(width: 360, height: 800, textScale: 2.0).resolveFontSize(16), 20.8);
  expect(Responsive(width: 800, height: 1280, textScale: 1.0).contentMaxWidth, 720);
  expect(Responsive(width: 1280, height: 800, textScale: 1.0).contentMaxWidth, 960);
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/core/utils/responsive_test.dart -v`
Expected: FAIL (symbol `sizeClassForWidth` not defined / wrong `contentMaxWidth`).

- [ ] **Step 3: Implement core in `lib/core/utils/responsive.dart`**

Keep the old `num.height/.width` extension only as a `@Deprecated` shim forwarding to `Device.* / 100` so W1–W4 call-sites still compile; mark it for removal in Task 7. Implement `sizeClassForWidth`, `Responsive` (from `MediaQuery.of(ctx)`), `resolveFontSize` (clamp `0.85–1.3`), `contentMaxWidth`, `CenteredContent` (`SafeArea → Center → ConstrainedBox`), `ResponsivePadding`. No `Sizer` import here.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/core/utils/responsive_test.dart -v`
Expected: PASS.

- [ ] **Step 5: Commit**

```bash
git add lib/core/utils/responsive.dart test/core/utils/responsive_test.dart
git commit -m "feat(responsive): add central SizeClass/Responsive core (W0)"
```

---
### Task 2: Orientation policy in `main.dart`

**Files:**
- Modify: `lib/main.dart` (`SystemChrome.setPreferredOrientations`, lines ~97–100 region)
- Test: `test/main_orientation_test.dart`

**Interfaces:**
- Consumes: `sizeClassForWidth` from Task 1.
- Produces: `List<DeviceOrientation> orientationsFor({required bool isWeb, required SizeClass sizeClass})` (testable pure function living in `main.dart` or `lib/core/utils/responsive.dart` — pick one and keep the name).

- [ ] **Step 1: Write the failing test**

```dart
test('orientation policy', () {
  expect(orientationsFor(isWeb: false, sizeClass: SizeClass.compact), [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  expect(orientationsFor(isWeb: false, sizeClass: SizeClass.medium), contains(DeviceOrientation.landscapeLeft));
  expect(orientationsFor(isWeb: true, sizeClass: SizeClass.expanded), contains(DeviceOrientation.landscapeLeft));
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/main_orientation_test.dart -v`
Expected: FAIL (function undefined).

- [ ] **Step 3: Implement `orientationsFor` + wire `SystemChrome` call**

Implement the pure `orientationsFor` function in `lib/main.dart` (compact non-web → portrait only; otherwise portrait + landscape), and call `SystemChrome.setPreferredOrientations(orientationsFor(...))` from inside `MyApp.build` via `WidgetsBinding.instance.addPostFrameCallback` (guard with a cached last-list so it runs once per size-class change, not on every build).

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/main_orientation_test.dart -v`
Expected: PASS. Also run `dart analyze` — expect no new warnings.

- [ ] **Step 5: Commit**

```bash
git add lib/main.dart test/main_orientation_test.dart
git commit -m "fix(orientation): conditional portrait lock, landscape on wider screens (W0)"
```

---
### Task 3: W1 — Critical overflow fixes

**Files:**
- Modify: `lib/view/workout_tracker/workout_schedule_view.dart` (`media.width*1.5` → `SingleChildScrollView horizontal` or `GridView` 2-col on medium+), `lib/widget/find_eat_cell.dart` / `meal_recommend_cell.dart` (fixed `100×35` → `IntrinsicWidth`/`Flexible`), `lib/widget/round_textfield.dart` (`0.07h` → `constraints: minHeight: 56`), `lib/widget/normal_button.dart:37` (kill `textScaleFactor*fontSize`, use `Responsive.of(ctx).resolveFontSize(fontSize)`), `lib/widget/tab_button.dart`, `lib/view/main_tab/select_view.dart` (`0.8w×0.07h` → `CenteredContent` + flexible).
- Test: extend `test/core/utils/responsive_test.dart` or add `test/widget/w1_overflow_test.dart` pumping one widget at `360×800 × textScale 1.5` and `1280×800 × 1.5`, asserting no overflow exception and `tester.tap(find.text(...))` succeeds.

**Interfaces:**
- Consumes: `Responsive.of(ctx)`, `resolveFontSize`, `CenteredContent` (T1).
- Produces: all listed files compile without `media.width*` arithmetic; no file references `textScaleFactor` (deprecated).

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('W1 widgets do not overflow at 360x800 @1.5', (t) async {
  t.binding.window.physicalSizeTestValue = const Size(360, 800);
  t.binding.window.devicePixelRatioTestValue = 1.0;
  t.binding.window.textScaleFactorTestValue = 1.5;
  addTearDown(t.binding.window.clearAllTestValues);
  await t.pumpWidget(const MaterialApp(home: Scaffold(body: RoundTextfield(hitText: 't', iconPath: 'i'))));
  expect(t.takeException(), isNull);
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/widget/w1_overflow_test.dart -v`
Expected: FAIL (overflow at 1.5 or `textScaleFactor` deprecation crash on current `RoundTextfield` fixed height).

- [ ] **Step 3: Implement minimal fixes (one file per commit-sized hunk)**

Per file above: replace arithmetic with `Responsive` getters / `Flexible` / `SingleChildScrollView`. Keep public widget APIs (`widthSize`, `heightSize` params stay, but clamp internally via `resolveFontSize` and flexible constraints).

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/widget/w1_overflow_test.dart -v` + `dart analyze`
Expected: PASS / no new warnings. Run the full suite once here: `flutter test` — existing 98-file suite must stay green (any red here stops the train).

- [ ] **Step 5: Commit**

```bash
git add lib/view/workout_tracker/workout_schedule_view.dart lib/widget/ lib/view/main_tab/select_view.dart test/widget/w1_overflow_test.dart
git commit -m "fix(responsive): W1 critical overflow (schedule *1.5, find_eat, round_textfield, normal_button)"
```

---
### Task 4: W2 — Migrate 12 `isSmallScreen` widgets

**Files:**
- Modify: `lib/widget/what_train_row.dart`, `generate_plans.dart`, `food_step_detail_row.dart`, `step_detail_row.dart`, `latest_activity_row.dart`, `setting_row.dart` (fix inverted `50:48`), `icon_title_next_row.dart`, `notification_row.dart`, `popular_meal_row.dart`, `tab_button.dart`, `today_sleep_schedule_row.dart`, `today_target_cell.dart` (+ `sleep_schedule_view.dart` if it still holds `<600`).
- Test: `test/widget/w2_sizes_test.dart` — for each widget, pump at 360 and 1024, expect `finder` icon size ≤ threshold at compact and ≥ threshold at expanded (one representative per widget; don't write 12 identical tests — parametrized cases).

**Interfaces:**
- Consumes: `Responsive.of(ctx).sizeClass` + getters from T1 (add `iconSize`/`fontSize` helpers if T1 didn't — keep in `responsive.dart`, same names).
- Produces: zero remaining `width < 600` literals in `lib/` (grep must return nothing):

```bash
rg "width < 600" lib/
```

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('small-screen ternaries use core', (t) async {
  // grep guard: no ad-hoc breakpoint left
  final src = File('lib/widget/setting_row.dart').readAsStringSync();
  expect(src.contains('width < 600'), isFalse);
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/widget/w2_sizes_test.dart -v`
Expected: FAIL (`width < 600` still present).

- [ ] **Step 3: Replace each `isSmallScreen ? a : b` with `Responsive` helpers**

Preserve the old values where sane; fix the two bugs (`90:90` → keep `90` compact / `110` expanded per sibling `generate_plans.dart:26`; `setting_row` height swap). No visual change on compact.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/widget/w2_sizes_test.dart -v` + `rg "width < 600" lib/`
Expected: PASS / no matches. `flutter test` green.

- [ ] **Step 5: Commit**

```bash
git add lib/widget/ test/widget/w2_sizes_test.dart
git commit -m "refactor(responsive): migrate 12 isSmallScreen widgets to core (W2)"
```

---
### Task 5: W3 — Wide + landscape adaptive layouts

**Files:**
- Modify: `lib/view/home/home_view.dart`, `lib/view/profile/profile_view.dart`, `lib/view/workout_tracker/workout_tracker_view.dart`, form/result screens under `lib/view/login_and_register/`, `lib/river_meal/new/views/`, `lib/river_calories/new/views/` (wrap body in `CenteredContent`; `media.width*X` → `FractionallySizedBox`/`Expanded`).
- Test: `test/widget/w3_wide_test.dart` — pump `HomeView` body at `1280×800`, expect `CenteredContent`'s `ConstrainedBox` maxWidth `960` and no overflow; pump a form at `800×1280` with `KeyboardSize` simulated (assert a field is visible).

**Interfaces:**
- Consumes: `CenteredContent`, `contentMaxWidth`, orientation from T1–T2.
- Produces: all view bodies respect `contentMaxWidth`; landscape shows side-by-side or 2-col where the screen has two actions/cards.

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('wide layout centers + caps width', (t) async {
  t.binding.window.physicalSizeTestValue = const Size(1280, 800);
  t.binding.window.devicePixelRatioTestValue = 1.0;
  addTearDown(t.binding.window.clearAllTestValues);
  await t.pumpWidget(const MaterialApp(home: CenteredContent(child: Placeholder())));
  final box = t.widget<ConstrainedBox>(find.byType(ConstrainedBox));
  expect(box.constraints.maxWidth, 960);
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/widget/w3_wide_test.dart -v`
Expected: FAIL (no `CenteredContent` wrapping; view still stretches full width).

- [ ] **Step 3: Wrap + reflow per file**

`body: SingleChildScrollView → SafeArea → CenteredContent` (preserve `SafeArea` outermost ordering). For lists with ≥2 equal cards, `GridView.builder(crossAxisCount: expanded ? 2 : 1)`. Forms: `Column` stays, but cap width via `CenteredContent`. Keep `resizeToAvoidBottomInset: true`.

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/widget/w3_wide_test.dart -v` + `flutter test`
Expected: PASS / suite green.

- [ ] **Step 5: Commit**

```bash
git add lib/view/ lib/river_meal/ lib/river_calories/ test/widget/w3_wide_test.dart
git commit -m "feat(responsive): wide/landscape adaptive layouts + centered maxWidth (W3)"
```

---
### Task 6: W4 — RTL + text discipline

**Files:**
- Modify: `lib/widget/exercises_set_section.dart` (delete `copyWith(textScaler: TextScaler.linear(1.0))` wrapper, keep `MediaQuery` pass-through), `rg "EdgeInsets.only\(.*left|BorderRadius.only\(.*left|Align\(.*left"` hits under `lib/widget/` + `lib/view/` → `EdgeInsetsDirectional`/`BorderRadiusDirectional`/`AlignmentDirectional`, `Row` text cells in `setting_row.dart`, `normal_button.dart`, `notification_row.dart`, `latest_activity_row.dart`, `popular_meal_row.dart`, `icon_title_next_row.dart` → `Expanded(child: Text(..., maxLines: 1, overflow: TextOverflow.ellipsis))`.
- Test: `test/widget/w4_rtl_text_test.dart` — pump `SettingRow`-like text at `360×800 @1.5` with `Directionality.rtl` (Arabic fixture string), assert no overflow and `ellipsis`/`wrap` present.

**Interfaces:**
- Consumes: `resolveFontSize` (T1) for remaining fixed-height text.
- Produces: zero `TextScaler.linear(1.0)` in `lib/`; zero `left:`-based layout insets in touched rows (grep-guard in test).

- [ ] **Step 1: Write the failing test**

```dart
testWidgets('rtl + large text no overflow', (t) async {
  t.binding.window.physicalSizeTestValue = const Size(360, 800);
  t.binding.window.textScaleFactorTestValue = 1.5;
  addTearDown(t.binding.window.clearAllTestValues);
  await t.pumpWidget(const MaterialApp(home: Directionality(textDirection: TextDirection.rtl, child: Scaffold(body: ExercisesSetSection(sObj: {'name': 'مجموعة (طويلة)', 'set': []}, onPressed: (_) => Placeholder())))));
  expect(t.takeException(), isNull);
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/widget/w4_rtl_text_test.dart -v`
Expected: FAIL (text lock or RTL overflow on current widgets).

- [ ] **Step 3: Fix text lock + directional sweep**

Remove the `MediaQuery(...).copyWith(textScaler: ...)` block (keep the `ListView`); swap insets/alignment per file; wrap `Row` labels in `Expanded` + `ellipsis` (single-line) or `Flexible` + wrap (multi-line).

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/widget/w4_rtl_text_test.dart -v` + `rg "TextScaler.linear\(1.0\)" lib/`
Expected: PASS / no matches. `dart analyze` clean.

- [ ] **Step 5: Commit**

```bash
git add lib/widget/ lib/view/ test/widget/w4_rtl_text_test.dart
git commit -m "fix(rtl/text): remove text lock, directional insets, ellipsis discipline (W4)"
```

---
### Task 7: Sizer cleanup (removal)

**Files:**
- Modify: `lib/main.dart` (remove `Sizer` wrapper), `lib/core/utils/responsive.dart` (remove legacy `num.height/.width` shim), `pubspec.yaml` (remove `sizer: ^3.1.3`), `.sp` sites (`medicine_card`, `top_container`, etc. — replace with `Responsive.resolveFontSize`).
- Test: `test/sizer_cleanup_test.dart` — grep-guards: `rg "package:sizer|Device\.height|Device\.width|\.sp\b" lib/` returns nothing; app still pumps at `360×800`.

**Interfaces:**
- Consumes: everything above.
- Produces: no `sizer` import in `lib/`; `Sizer` gone from `main.dart`.

- [ ] **Step 1: Write the failing test**

```dart
test('sizer removed', () {
  final src = Directory('lib').listSync(recursive: true).whereType<File>()
      .map((f) => f.readAsStringSync()).join();
  expect(src.contains('package:sizer'), isFalse);
  expect(RegExp(r'\.sp\b').hasMatch(src), isFalse);
});
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/sizer_cleanup_test.dart -v`
Expected: FAIL (`package:sizer` still imported).

- [ ] **Step 3: Migrate `.sp` call-sites, drop wrapper + dep**

Replace each `fontSize: N.sp` with `Responsive.of(ctx).resolveFontSize(N)`. Run `flutter pub remove sizer` (or hand-edit `pubspec.yaml` + `flutter pub get`).

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/sizer_cleanup_test.dart -v` + `flutter test` + `dart analyze`
Expected: PASS / suite green / no new warnings. Pump at `800×1280` once as smoke (already covered by T5).

- [ ] **Step 5: Commit**

```bash
git add lib/ pubspec.yaml pubspec.lock test/sizer_cleanup_test.dart
git commit -m "refactor(responsive): remove sizer dep, finalize single core"
```

---
### Task 8: Final verification gates

**Files:** none (read-only), unless a red test needs a W1–W4 fix (then fix in the owning task's commit, not here).

- [ ] **Step 1: Run the three gates**

```bash
dart analyze
flutter test
rg -n "width < 600|TextScaler.linear\(1.0\)|media.width \* 1.5|package:sizer|\.sp\b" lib/   # expect no output
```

- [ ] **Step 2: Manual screenshot pass**

Run the app at `360×800`, `800×1280`, `1280×800`, EN + AR, textScale 1.0 and 1.5; check home/profile/workout/form screens for overflow, mirrored RTL rows, and capped wide width. Fix-and-rerun any hit in its wave task's pattern.

- [ ] **Step 3: No commit (verification only) — record SHA + counts**

Paste `git log --oneline -7` and the `flutter test` tail (`+N` passing, 0 failing) into the close-out. The plan is done only when all three gates pass on the same SHA.

