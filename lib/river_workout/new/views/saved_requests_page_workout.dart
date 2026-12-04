import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/app_routes.dart';
import '../../../core/ui/app_feedback.dart';
import '../../../core/utils/app_assets.dart';
import '../../../core/utils/app_colors.dart';
import '../../../core/utils/app_strings.dart';
import '../../../l10n/app_localizations.dart';
import '../../../widget/normal_button.dart';
import '../viewmodels/workout_plan_viewmodel.dart';

class SavedRequestsWorkoutPage extends ConsumerStatefulWidget {
  const SavedRequestsWorkoutPage({super.key});

  @override
  ConsumerState<SavedRequestsWorkoutPage> createState() =>
      _SavedRequestsWorkoutPageState();
}

class _SavedRequestsWorkoutPageState
    extends ConsumerState<SavedRequestsWorkoutPage> {
  /// Above this drawn width the page becomes a two-pane list-detail; the tab
  /// shell caps the page at 720/960, so the threshold is on the column, not on
  /// the raw panel.
  static const double _twoPaneBreakpoint = 700;

  WorkoutPlanViewModel get viewModelWorkout =>
      ref.read(workoutPlanProvider.notifier);

  /// The view model is not reactive, so the list lives in state: deleting the
  /// last plan now flips the page to its empty state immediately.
  late var savedPlans = viewModelWorkout.getSavedWorkoutPlans();

  int? _selectedIndex;

  void _reload() {
    setState(() => savedPlans = viewModelWorkout.getSavedWorkoutPlans());
  }

  bool _isTwoPane(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= _twoPaneBreakpoint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            AppRoutes.pop(context);
          },
          child: Container(
            margin: const EdgeInsets.all(8),
            height: 40,
            width: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              // color: TColor.lightGray,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Image.asset(
              AppAssets.leftArrowIcon,
              width: 30,
              height: 30,
              fit: BoxFit.contain,
            ),
          ),
        ),
        title: Text(
          l10n.aiSavedRequestsButton,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyPoppins,
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
            child: Container(
              margin: const EdgeInsets.all(8),
              height: 40,
              width: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                // color: TColor.lightGray,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Image.asset(
                AppAssets.twoDotsIcon,
                width: 30,
                height: 30,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
      backgroundColor: AppColor.backgroundColor,
      body: savedPlans.isEmpty
          ? Center(
              child: Text(
                l10n.aiNoSavedWorkoutPlans,
                style: TextStyle(
                  color: AppColor.gray,
                  fontSize: 14,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
            )
          : _isTwoPane(context)
              ? Row(
                  children: [
                    SizedBox(
                      width: 300,
                      child: ListView.builder(
                        itemCount: savedPlans.length,
                        itemBuilder: (context, index) =>
                            _buildTile(context, index, twoPane: true),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: _buildDetail(context)),
                  ],
                )
              : ListView.builder(
                  itemCount: savedPlans.length,
                  itemBuilder: (context, index) =>
                      _buildTile(context, index, twoPane: false),
                ),
    );
  }

  Widget _buildTile(
    BuildContext context,
    int index, {
    required bool twoPane,
  }) {
    final plan = savedPlans[index];
    return ListTile(
      selected: twoPane && (_selectedIndex ?? 0) == index,
      selectedTileColor: AppColor.primaryColor4.withValues(alpha: 0.12),
      title: Text(
        plan.title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: AppStrings.fontFamilyBody,
          color: AppColor.primaryColor4,
        ),
      ),
      subtitle: Text(
        plan.subtitle,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          fontFamily: AppStrings.fontFamilyBody,
          color: AppColor.primaryText,
        ),
      ),
      trailing: IconButton(
        // tooltip: 'Delete',
        icon: Icon(Icons.delete, color: AppColor.dangerText, size: 30),
        onPressed: () async {
          final deleted = await viewModelWorkout.deleteWorkoutPlan(index);
          if (!deleted || !mounted) {
            return;
          }
          _reload();
        },
      ),
      onTap: () {
        if (twoPane) {
          setState(() => _selectedIndex = index);
          return;
        }
        _showPlanDialog(context, index);
      },
    );
  }

  /// Wide layout: the detail of the highlighted plan. The first plan is shown
  /// by default so the pane is never blank.
  Widget _buildDetail(BuildContext context) {
    final int index = (_selectedIndex ?? 0).clamp(0, savedPlans.length - 1);
    final plan = savedPlans[index];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            plan.title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFamily: AppStrings.fontFamilyBody,
              color: AppColor.primaryColor4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            plan.subtitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: AppStrings.fontFamilyBody,
              color: AppColor.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            plan.description,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppColor.black,
              fontFamily: AppStrings.fontFamilyBody,
            ),
          ),
        ],
      ),
    );
  }

  /// Narrow layout keeps the dialog so a phone never loses the detail view.
  void _showPlanDialog(BuildContext context, int index) {
    final l10n = AppLocalizations.of(context);
    final plan = savedPlans[index];
    showAppDialog(
      AlertDialog(
        backgroundColor: AppColor.backgroundColor,
        title: Text(
          plan.title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: AppStrings.fontFamilyBody,
            color: AppColor.primaryColor4,
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                plan.subtitle,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  fontFamily: AppStrings.fontFamilyBody,
                  color: AppColor.primaryText,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                plan.description,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: AppColor.black,
                  fontFamily: AppStrings.fontFamilyBody,
                ),
              ),
            ],
          ),
        ),
        actions: [
          NormalButton(
            textColor: AppColor.primaryText,
            text: l10n.close,
            onPressed: () => Navigator.of(context).pop(),
            backgroundColor: AppColor.white,
            widthSize: 60,
            heightSize: 20,
            borderColor: AppColor.primaryText,
            fontSize: 18,
          ),
        ],
      ),
    );
  }
}
