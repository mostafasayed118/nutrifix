# NutriFix design parity plan

Last updated: 2026-12-07
Stitch project: `3574148189311197579` (NutriFix)
Design system: DS00, primary teal `#005055`, secondary green `#146d24`, Poppins.

## Canvas state

- 122 screen instances total.
- 8 duplicate or broken instances hidden (the API exposes `hidden`, not delete):
  N34 Light/Dark 390px, N36 Light/Dark 390px, N35 Light/Dark 390px,
  N37 Light/Dark old set.
- 114 visible instances on one grid (`x = 0, 454, 908, ...`), Light before Dark,
  zero overlaps, zero missing coordinates.
- Header holds DS00, the design-system instance, and the two illustration assets.
- Rows: Splash/Onboarding, Account, Profile Setup, Access & Shell, Home & Explore,
  Activity, Workout, Meal, Sleep & Food Info, Wellness, Profile & Achievements,
  Reminder, Health & Scanners, AI Meal, AI Workout, Saved Plans.

## Decisions taken

- Palette B adopted: DS00 teal primary, green secondary, rose-tinted surfaces.
  Implemented in `lib/core/utils/app_colors.dart` (commit `55eeec6`).
- N11 Verify Email promoted from a dialog to a full screen with the N11 copy and
  its own route (`/verifyEmail`), commit `ab84d4b`.
- P2 typography: **Poppins + Cairo** (option C). Cairo is bundled locally and
  applied as the Arabic fallback through the theme; Poppins stays the Latin
  family.
- P4 radius: **hybrid 12px** (option C). Cards and inputs use 12px, buttons use
  14px, chips stay pills. Implemented in the shared widgets and the screen
  containers.
- Brand icons recolored from the old green to DS00 teal so the back buttons,
  chevrons and active tab icons follow the new primary.
- Notification reliability: upgraded `flutter_local_notifications` to 21.0.0,
  `timezone` to 0.11.0 and `desugar_jdk_libs` to 2.1.4. On the Infinix X6882,
  the old plugin saved the medicine but registered zero OS alarms; the upgrade
  registers the expected `ScheduledNotificationReceiver` alarms. The phone was
  also added to the deviceidle whitelist for background delivery.
- AI flow parity: the river calorie/meal/workout screens now navigate through
  `AppRoutes` (tab nested navigators) instead of pushing a root `SelectView`,
  and the three saved-list screens show an empty state when storage is empty.

## Visual pass (initial, on device)

Device: Infinix X6882, Android 14, 1080x2460. Debug APK. Captured at:
`01-launch`, `02-home`, `03-selectview`, `04-profile`, `06-home-fixed`,
`07-home-ring`, `08-profile-fixed`, `10-profile-teal`, `11-selectview-teal`,
`12-profile-arabic`, `14-home-arabic`, `17-profile-dark-arabic`,
`18-home-dark2`, `20-home-dark-arabic`, `21-home-dark-final`.

Verified:
- Poppins on Latin headings/body; Cairo on Arabic headings/body; RTL layout
  correct on Home, SelectView and Profile.
- 12px cards and inputs, 14px buttons; no clipped button labels after the
  NormalButton padding fix.
- Teal chevrons, back/ellipsis buttons and active tab icons; white-on-teal
  buttons; dark theme uses deep teal surfaces and a deep-blue BMI hero.
- BMI ring center is a clean white circle with the teal value, readable on both
  pie sections.
- The manual steps dialog renders correctly in Arabic (W5 flow).

Still to do on device:

- None for layout. Every screen the app exposes has been swept at 1.0 and 2.0
  (see the responsive audit below), including the AI scanner, meal and workout
  flows. The auth/onboarding screens cannot be reached without signing out, so
  `test/a11y/auth_text_scale_test.dart` pins them at 2.0 on 360x640 and 320x568
  instead.
- `FLAG_SECURE` is confirmed from the artifact, not run-time: `MainActivity.kt`
  adds the flag whenever the APK is not debuggable. The release APK built on
  2026-12-03 (`com.nutrifix.app` 1.0.0, 69.7 MB) carries no `debuggable`
  attribute, while the debug APK declares `debuggable=true`. Installing the
  release APK would need an uninstall first (signature mismatch) and would
  wipe the QA install and the test medicines, so that run was deliberately not
  done.


## Screen parity matrix

All 54 design screens have an app counterpart. "MATCH" means a route and a
widget exist with the design's purpose; it does not by itself prove pixel
fidelity, which needs the on-device visual pass in the backlog.

| Design | App file | Status |
|---|---|---|
| N01 Splash | `lib/view/on_boarding/splash_view.dart` | MATCH |
| N02 Started | `lib/view/on_boarding/started_view.dart` | MATCH |
| N03 Onboarding | `lib/view/on_boarding/on_boarding_view.dart` | MATCH |
| N04 Create Account | `lib/view/on_boarding/create_account.dart` | MATCH |
| N05 Login | `lib/view/login_and_register/login_view.dart` | MATCH |
| N06 Register | `lib/view/login_and_register/register_view.dart` | MATCH |
| N07 Complete Profile | `lib/view/login_and_register/complete_profile_view.dart` | MATCH |
| N08 What Is Your Goal | `lib/view/login_and_register/what_your_goal_view.dart` | MATCH |
| N09 Welcome | `lib/view/login_and_register/welcome_view.dart` | MATCH |
| N10 Forgot Password | `lib/forget_password/password_forget_page_one.dart` | MATCH |
| N11 Verify Email | `lib/view/login_and_register/verify_email_view.dart` | MATCH (new) |
| N12 Main Tab Shell | `lib/view/main_tab/main_tab_view.dart` | MATCH |
| N13 SelectView | `lib/view/main_tab/select_view.dart` | MATCH |
| N14 Home | `lib/view/home/home_view.dart` | MATCH |
| N15 Activity Tracker | `lib/view/home/activity_tracker_view.dart` | MATCH |
| N16 Finished Workout | `lib/view/home/finished_workout_view.dart` | MATCH |
| N17 Notifications | `lib/view/home/notification_view.dart` | MATCH (empty state) |
| N18 Workout Tracker | `lib/view/workout_tracker/workout_tracker_view.dart` | MATCH |
| N19 Workout Schedule | `lib/view/workout_tracker/workout_schedule_view.dart` | MATCH |
| N20 Add Schedule | `lib/view/workout_tracker/add_schedule_view.dart` | MATCH |
| N21 Workout Detail | `lib/view/workout_tracker/workout_detail_view.dart` | MATCH |
| N22 Exercises Step Details | `lib/view/workout_tracker/exercises_step_details.dart` | MATCH |
| N23 Meal Planner | `lib/view/meal_planner/meal_planner_view.dart` | MATCH |
| N24 Meal Schedule | `lib/view/meal_planner/meal_schedule_view.dart` | MATCH |
| N25 Meal Food Details | `lib/view/meal_planner/meal_food_details_view.dart` | MATCH |
| N26 Food Info Details | `lib/view/meal_planner/food_info_details_view.dart` | MATCH |
| N27 Sleep Tracker | `lib/view/sleep_tracker/sleep_tracker_view.dart` | MATCH |
| N28 Sleep Schedule | `lib/view/sleep_tracker/sleep_schedule_view.dart` | MATCH |
| N29 Add Alarm | `lib/view/sleep_tracker/sleep_add_alarm_view.dart` | MATCH |
| N30 Learn More | `lib/view/sleep_tracker/learn_more.dart` | MATCH |
| N31 Water Tracker | `lib/view/water_tracker/water_tracker_view.dart` | MATCH |
| N32 BMI Home | `lib/view/bmi/home_page_bmi.dart` | MATCH |
| N33 BMI Result | `lib/view/bmi/result_page.dart` | MATCH |
| N34 Photo Progress | `lib/view/photo_progress/photo_progress_view.dart` | MATCH |
| N35 Comparison | `lib/view/photo_progress/comparison_view.dart` | MATCH |
| N36 Profile | `lib/view/profile/profile_view.dart` | MATCH |
| N37 Achievements | `lib/view/profile/achievements_view.dart` | MATCH |
| N38 Privacy Policy | `lib/view/profile/privacy_policy_view.dart` | MATCH |
| N39 Reminder Home | `lib/view/reminder/home_page_reminder.dart` | MATCH |
| N40 New Entry | `lib/view/reminder/new_entry/new_entry_page.dart` | MATCH |
| N41 Success | `lib/view/reminder/success_screen/success_screen.dart` | MATCH |
| N42 Medicine Details | `lib/view/reminder/medicine_details/medicine_details.dart` | MATCH |
| N43 Camera Nav | `lib/view/calorie_estimation/camera_nav.dart` | MATCH |
| N44 AI Calorie Scanner Home | `lib/river_calories/features/views/home_view.dart` | MATCH |
| N45 Nutrition Result | `lib/river_calories/features/views/nutrition_view.dart` | MATCH |
| N46 Saved Calorie Requests | `lib/river_calories/features/views/saved_requests_view.dart` | MATCH |
| N47 AI Meal Plan Home | `lib/river_meal/features/views/home_page_meal.dart` | MATCH |
| N48 Meal Plan Form | `lib/river_meal/features/views/meal_plan_form.dart` | MATCH |
| N49 Meal Plan Result | `lib/river_meal/features/views/meal_plan_result.dart` | MATCH |
| N50 Saved Meal Plans | `lib/core/ui/saved_requests_page.dart` (route `/mealSavedRequests`, `lib/app/app_routes.dart:238-249`) | MATCH |
| N51 AI Workout Plan Home | `lib/river_workout/features/views/home_page_workout.dart` | MATCH |
| N52 Workout Plan Form | `lib/river_workout/features/views/workout_plan_form.dart` | MATCH |
| N53 Workout Plan Result | `lib/river_workout/features/views/workout_plan_result.dart` | MATCH |
| N54 Saved Workout Plans | `lib/core/ui/saved_requests_page.dart` (route `/workoutSavedRequests`, `lib/app/app_routes.dart:253-264`) | MATCH |

## Remaining backlog (priority order)

1. **On-device visual sweep (P1, done).** Every screen the app exposes has now
   been seen in dark and light (Arabic) at 1.0 and 2.0: Home, Explore, Profile,
   Meal planner, Sleep, Workout, BMI, Photo progress, Achievements, the calorie
   scanner, the AI workout home/form, the AI meal home/form and the photo
   capture sheet. Fixed along the way: five Home overflows, the 2.0 nav-bar
   labels, the BMI age card (78px) and its gender label, the meal planner's
   daily-schedule row and its two fixed-height sections, the Explore cards'
   2px clip, the button-label fit, the AI back buttons (root-navigator pop),
   the theme toggle's restart requirement, the light dialog indigo, the sleep
   gradient contrast and the achievements back icon.
2. **Typography follow-up (P2, decided: Poppins + Cairo).** Done. Keep the
   Arabic fallback in the theme for every new screen.
3. **Font token cleanup (P3, done).** Hardcoded `'Khand'`/`'Hind'` strings now
   come from `AppStrings`.
4. **Radius and spacing (P4, decided: hybrid 12px).** Done for shared widgets
   and the common containers. A per-screen sweep can catch stragglers.
5. **State sweep (P5, mostly done).** Notifications (delivery confirmed on
   device), photo progress, achievements and the three AI saved lists have empty
   states, and the two saved lists now refresh in place instead of rebuilding the
   route. The AI forms have loading and error surfaces.
6. **Canvas labels (P6, optional).** Add section header text nodes on the canvas
   for an even clearer read. Positions are already gridded.

## Light-mode findings (resolved in this wave)

- **Theme toggle needed a restart.** `MaterialApp` re-themed itself, but the
  routes that read `AppColor` directly never became dirty. `ThemeController`
  now sets `AppColor.isDark`, updates the Riverpod `ThemeState`, and schedules
  `reassembleUi()` on the next frame so the directly-reading routes repaint too
  (`lib/core/settings/theme_controller.dart:64-91`). Verified on device:
  flipping either way repaints
  immediately (`#FFF8F7`/`#FFFFFF` light, `#101014`/`#1C1C22` dark).
- **Dialog actions rendered Material indigo.** `_lightTheme()` had no
  `colorScheme`, so every default control fell back to the Material purple;
  it now mirrors the dark scheme with the teal primary.
- **Sleep hero contrast.** The gradient ended on a pale blue under white copy;
  it now uses `primaryG1` (both stops dark).
- **Achievements app bar.** Swapped the Material arrow for the shared
  `leftArrowIcon` inside a labelled `Semantics` wrapper.
- **Checked and dismissed.** The AI workout form icons look mixed in
  screenshots, but every asset is the same brand blue `#007CB1`.
- **The 4x2px overflow was the Explore cards, not the meal planner.** The
  four N13 cards stayed alive under the pushed meal route and clipped their
  description by 2px at 2.0; the description now takes the leftover height
  (`Flexible`) and the cards are clean. `NormalButton` also scales its label
  down (`FittedBox`) instead of clipping it when the text outgrows the button.
  Confirmed on device: zero overflows on Explore and the meal planner at 2.0.

## Notification test evidence

- Before the upgrade: one medicine persisted with four notification IDs and a
  plugin cache with four schedules, but `dumpsys alarm` showed zero
  `com.nutrifix.app` alarms; no notification was posted.
- After the upgrade: eight alarms for two medicines appear under
  `com.nutrifix.app/com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver`,
  and NutriFix is in the deviceidle whitelist.
- Delivery confirmed on device (Infinix X6882, Android 14): a medicine saved for
  22:50 produced `RTC_WAKEUP origWhen=2026-12-01 22:50:00` and the shade showed
  `تذكير: FgTest غرب` / `حان وقت تناول دوائك حسب الجدول` at 10:50 PM, backed by
  `NotificationRecord(pkg=com.nutrifix.app, channel=repeatDailyAtTime channel id)`.
- Device caveat: Transsion `Hiber/sceneManager` froze the app four seconds after
  it went to the background in one run, and the 22:44 alarm was deferred until
  the app resumed (the notification landed at 22:45:56). Battery whitelisting
  alone does not stop Hiber; a user-facing note is warranted.



## Responsive & adaptive audit

Measured on device at 320x640, 393x873, 734x320 (landscape) and 800x1280 dp,
each at textScale 1.0 and 2.0. The foundation is `lib/core/utils/responsive.dart`
(breakpoints 600/1024, content cap 720/960) and the orientation policy in
`main.dart` (compact locks portrait, medium/expanded allow both).

Runtime result before the wave: zero overflows at every viewport, but the app
was a single stretched column above 600dp.

Landed in this wave:

- **Tab shell caps every tab page** at 720/960 through `CenteredContent`
  (`main_tab_view.dart`), so the phone layout no longer stretches across a
  tablet; pages that already capped themselves are unaffected.
- **Meal planner proportions follow the capped column** instead of the raw
  panel width (`contentWidth`), so the find-eat strip is no longer ~480dp tall
  on an 800dp screen.
- **Photo grid columns by width**: 3 / 4 / 6 (`photo_progress_view.dart`).
- **Bottom sheets cap at 640dp** instead of spanning a tablet.
- **Insets**: the onboarding controls sit in a `SafeArea`, and the workout tab
  root (no app bar) now owns the status-bar inset via `viewPadding`. The tab bar
  was already inset-safe because `BottomAppBar` wraps its child in `SafeArea`.

Second pass:

- **`CenteredContent` now reports the capped width to its subtree** (a
  `MediaQuery` override). Every `MediaQuery.size.width` below it — the 230
  width-derived expressions — becomes proportional to the 720/960 column
  instead of the raw panel, so no per-page conversion was needed. On compact the
  cap is infinite and the override is skipped, which makes the phone rendering
  byte-identical.
- **Edge-to-edge is closed by construction**: `extendBody` is used nowhere, so
  tab pages are always laid out above the `BottomAppBar` (which owns the bottom
  inset via its internal `SafeArea`), and every route that can live on the root
  navigator (splash, onboarding, login, register, complete profile, forgot
  password) already carries a `SafeArea`. An Android 15 run is still worth
  doing, but there is no known gap left.

Third pass:

- **`NavigationRail` at >=1024** replaces the bottom bar: same four
  destinations, RTL-correct side, localized labels, teal selection indicator.
  Verified on device at 1024x1366; below that width the bottom bar is untouched,
  and the rail only mounts one tab stack (the navigators keep their global
  keys).

Fourth pass:

- **Two-pane list-detail at >=700dp** for the saved AI plans: the list stays in
  the left pane and the tapped plan opens beside it instead of pushing a route.
  Below 700 it is still one pane, so the phone flow is unchanged.

Fifth pass — text-scale overflow sweep (device, font_scale 2.0):

Every screen was re-probed on the Infinix X6882 at 1080x2460 with
`settings put system font_scale 2.0` and the real device log read for
`overflowed by` after each navigation. Twelve files had a fixed width or height
that clipped their content:

- `week_date_strip.dart` — strip height was a constant; now scales with the
  text scaler.
- `sleep_schedule_view.dart` — hero card had a fixed height with a `Spacer`;
  now `mainAxisSize.min` with a fixed gap.
- `workout_tracker_view.dart` — daily-workout `Row` overflowed horizontally;
  the trailing text is now `Expanded`, and the top inset uses `viewPadding`.
- `add_schedule_view.dart` — date `Row` now gives the weekday label `Expanded`.
- `home_page_bmi.dart` — the BMI form is scrollable instead of a fixed column.
- `result_page.dart` — the BMI summary `Row` lets the value flex.
- `bottom_container.dart` — the medicine grid derives its aspect ratio from the
  text scale instead of a hard-coded one, which also un-clips the reminder-list
  card (`medicine_card.dart`).
- `medicine_details.dart` — the body scrolls.
- `welcome_view.dart` / `login_view.dart` — the full-screen `height:` became a
  `minHeight:` constraint under the existing `SingleChildScrollView`.
- `login_view.dart` / `register_view.dart` — the "no account / register" and
  "already have an account / login" pairs became `Wrap`s, and the
  forgot-password link is an `Align`ed text instead of a `Row`.
- `what_your_goal_view.dart` — header and CTA are anchored to the top and
  bottom edges (`Align`) instead of sharing one full-height `Column` with a
  `Spacer`.

`test/a11y/auth_text_scale_test.dart` pins the onboarding/auth screens at
textScale 2.0, with Poppins loaded so the test measures the real font metrics.

Sixth pass — the screens the device sweep could not reach:

The onboarding pages are first-run only, so the device sweep never saw them.
A 320x568 canvas at 2.0 (the smallest target phone) exposed the real defect:
`OnBoardingPage` clipped its copy, 74px on the first page and up to 427px on
the taller art of the later pages. The page body is now a
`SingleChildScrollView` with bottom padding that clears the floating skip/next
controls, so the copy scrolls and the art stays full-bleed. The goal picker was
probed at the same canvas and passes unchanged, so it was left alone.

The same test file also covers the goal picker at 320x568 and the forgot
password screen, and it now walks all four onboarding pages by swiping the
`PageView`. Ten cases total, all at 2.0.

Seventh pass — the Transsion reminder warning:

Transsion builds (Infinix/Tecno/itel) freeze background apps through
Hiber/sceneManager, so a scheduled reminder can land only when the app is
opened again. The app reads `Build.MANUFACTURER` over a two-method channel
(`com.nutrifix.app/device`) instead of adding a plugin dependency, and the
notification screen shows a dismissible note only on those brands. The note
has an action that opens the app's system settings page; dismissing it is
stored in `AppStorage` under the `hiberNoteDismissed` key
(`lib/view/home/notification_view.dart:17,39,53`), so it never comes back.

Twelve widget tests cover it: the note appears for the three brands, stays
hidden for other manufacturers and when the manufacturer cannot be read,
dismissal survives a rebuild, the settings action reaches the platform, and
the note plus the received history fit a 360x640 canvas at 1.0 and 2.0 with
Poppins loaded so the measurement uses the real font metrics.

Closed (product decision, not a defect):

- The meal planner keeps one pane at wide sizes. Its body is a single
  `SingleChildScrollView` column (`meal_planner_view.dart:221`) with no
  master-detail pair, so a split would have to invent a second pane rather
  than expose one. Revisit only if tablet usage or tablet-facing marketing
  makes that redesign worth it.

## Evidence

- Text-scale fixes: `8b9479a fix(a11y): stop screens clipping at 2.0 text scale`.
  Full suite 722 passed, 0 failed; `flutter analyze --fatal-infos`: 0 issues;
  `dart format`: 0 changed.
- Device re-probe at `font_scale 2.0` after the fixes: 0 overflows on Home,
  Explore, workout tracker, add schedule, sleep tracker, sleep schedule, meal
  planner, meal schedule, BMI calculator, BMI result, reminder list, medicine
  details, water tracker, activity tracker, notifications, profile details,
  privacy policy and the step-entry dialog.
- Onboarding: `98f546f fix(a11y): let the onboarding copy scroll at 2.0 text
  scale`. Full suite 726 passed, 0 failed; `flutter analyze --fatal-infos`: 0
  issues; `dart format`: 0 changed.
- Hiber note: `f52fc90 feat(settings): warn Transsion users when reminders can
  be deferred`. Full suite 733 passed, 0 failed; `flutter analyze --fatal-infos`:
  0 issues; `dart format`: 0 changed.
- Hiber note on device (Infinix X6882, Arabic, 1080x2460): the banner appears
  from the platform `Build.MANUFACTURER` read, "افتح الإعدادات" opens
  `com.android.settings/.applications.InstalledAppDetails`, and the screen logs
  0 `overflowed by` at `font_scale` 1.0 and 2.0. The device was restored to
  `font_scale 1.0`, 1080x2460, density 480 afterwards.
- Hiber note dismissal, on device: "إخفاء" removes the banner, a cold restart
  keeps it gone, and the dismissal flag was then cleared so the real app still
  shows the note to the device owner.
- Review: debate-review of `3d0f003..4aeddbc` returned P0=0, P1=0, P2=1. The
  P2 (the 2.0 case measured the note over the empty state, not over a received
  row) is closed by `2450437`, which seeds the row at 2.0 too.
- CI hygiene: `3d0f003 ci: move the workflow off the deprecated Node 20
  runtimes` bumps `actions/checkout` and `actions/upload-artifact` to v7. CI run
  46987792483 passed with 0 annotations and no Node 20 deprecation warnings.
- Palette: `55eeec6 feat(theme): adopt the DS00 teal palette so the brand matches the Stitch design system`.
- Verify email: `ab84d4b feat(auth): turn the verify-email dialog into the full N11 screen and route`.
- Full suite after both: 713 passed, 0 failed; coverage 81.40%.
- `flutter analyze`: 0 issues; `dart format` gate: 0 changed.
- Canvas: 122 instances, 8 hidden duplicates, 114 visible, 0 overlaps.
