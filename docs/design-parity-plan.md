# NutriFix design parity plan

Last updated: 2026-12-01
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

## Screen parity matrix

All 54 design screens have an app counterpart. "MATCH" means a route and a
widget exist with the design's purpose; it does not by itself prove pixel
fidelity, which needs the on-device visual pass in the backlog.

| Design | App file | Status |
|---|---|---|
| N01 Splash | `lib/view/on_boarding/splash_view.dart` | MATCH |
| N02 Started | `lib/view/on_boarding/started_view.dart` | MATCH |
| N03 Onboarding | `lib/view/on_boarding/on_boarding_view.dart` | MATCH |
| N04 Create Account | `lib/view/login_and_register/create_account.dart` | MATCH |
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
| N30 Learn More | `lib/view/sleep_tracker/learn_more_sleep_view.dart` | MATCH |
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
| N43 Camera Nav | `lib/view/calorie_estimation/cam_nav.dart` | MATCH |
| N44 AI Calorie Scanner Home | `lib/river_calories/new/views/home_view.dart` | MATCH |
| N45 Nutrition Result | `lib/river_calories/new/views/nutrition_view.dart` | MATCH |
| N46 Saved Calorie Requests | `lib/river_calories/new/views/saved_requests_view.dart` | MATCH |
| N47 AI Meal Plan Home | `lib/river_meal/new/views/home_page_meal.dart` | MATCH |
| N48 Meal Plan Form | `lib/river_meal/new/views/meal_plan_form.dart` | MATCH |
| N49 Meal Plan Result | `lib/river_meal/new/views/meal_plan_result.dart` | MATCH |
| N50 Saved Meal Plans | `lib/river_meal/new/views/saved_requests_page_meal.dart` | MATCH |
| N51 AI Workout Plan Home | `lib/river_workout/new/views/home_page_workout.dart` | MATCH |
| N52 Workout Plan Form | `lib/river_workout/new/views/workout_plan_form.dart` | MATCH |
| N53 Workout Plan Result | `lib/river_workout/new/views/workout_plan_result.dart` | MATCH |
| N54 Saved Workout Plans | `lib/river_workout/new/views/saved_requests_page_workout.dart` | MATCH |

## Remaining backlog (priority order)

1. **On-device visual pass (P1, blocked: no device).** Compare every N-screen to
   the live app at light/dark and 1.0/2.0 text scale, then fix spacing, radii and
   component sizing. This is the only way to prove pixel fidelity.
2. **Typography decision (P2, owner).** DS00 specifies Poppins for every text
   role. The app keeps Hind for Arabic body copy because Poppins has no Arabic
   glyphs. Decide: Poppins for Latin headings + Hind for Arabic (current), or add
   an Arabic Poppins-compatible family.
3. **Font token cleanup (P3, safe).** Replace hardcoded `'Khand'`/`'Hind'`
   strings with `AppStrings` constants so a future typography change is one edit.
4. **Radius and spacing tokens (P4, owner).** DS00 roundness is 8px; the app uses
   16px cards and 30px pill buttons. Aligning these changes the look of every
   screen, so it needs a visual decision.
5. **State sweep (P5).** Loading, error and empty states are present for
   notifications, photo progress and achievements; verify the AI scanner, meal
   and workout flows have the same coverage on device.
6. **Canvas labels (P6, optional).** Add section header text nodes on the canvas
   for an even clearer read. Positions are already gridded.

## Evidence

- Palette: `55eeec6 feat(theme): adopt the DS00 teal palette so the brand matches the Stitch design system`.
- Verify email: `ab84d4b feat(auth): turn the verify-email dialog into the full N11 screen and route`.
- Full suite after both: 713 passed, 0 failed; coverage 81.40%.
- `flutter analyze`: 0 issues; `dart format` gate: 0 changed.
- Canvas: 122 instances, 8 hidden duplicates, 114 visible, 0 overlaps.
