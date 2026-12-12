import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/today_target_cell.dart';

class ActivityTargetCard extends StatelessWidget {
  const ActivityTargetCard({
    super.key,
    required this.waterLiters,
    required this.steps,
    required this.onAddTarget,
  });

  final String waterLiters;
  final String steps;
  final VoidCallback onAddTarget;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 25,
        horizontal: 15,
      ),
      decoration: BoxDecoration(
        color: context.appColors.primaryColor4.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context).todayTarget,
                style: TextStyle(
                  color: context.appColors.black,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
              SizedBox(
                key: const ValueKey('activity-target-add-hit'),
                width: 48,
                height: 48,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onAddTarget,
                  child: Center(
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: Container(
                        decoration: BoxDecoration(
                          color: context.appColors.primarySurface,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: MaterialButton(
                          onPressed: onAddTarget,
                          padding: EdgeInsets.zero,
                          height: 30,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                          textColor: context.appColors.primaryText,
                          minWidth: double.maxFinite,
                          elevation: 0,
                          color: Colors.transparent,
                          child: Icon(
                            Icons.add,
                            color: context.appColors.onPrimary,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: TodayTargetCell(
                  icon: AppAssets.glassIcon,
                  value: waterLiters,
                  title: AppLocalizations.of(context).waterIntake,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: TodayTargetCell(
                  icon: AppAssets.footIcon,
                  // Manual steps are the only step source; show a
                  // placeholder instead of an invented number.
                  value: steps,
                  title: AppLocalizations.of(context).footSteps,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
