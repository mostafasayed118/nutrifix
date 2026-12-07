import 'package:flutter/material.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_strings.dart';
import 'package:nutrifix/l10n/app_localizations.dart';

class ActivityStatusSection extends StatelessWidget {
  const ActivityStatusSection({
    super.key,
    required this.l10n,
    required this.stepsValue,
    required this.heartRateValue,
    required this.contentWidth,
    required this.onStepsTap,
    required this.onHeartRateTap,
  });

  final AppLocalizations l10n;
  final int? stepsValue;
  final int? heartRateValue;
  final double contentWidth;
  final VoidCallback onStepsTap;
  final VoidCallback onHeartRateTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.activityStatus,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: AppStrings.fontFamilyBody,
          ),
        ),
        SizedBox(height: contentWidth * 0.02),
        _StepsCard(
          l10n: l10n,
          stepsValue: stepsValue,
          contentWidth: contentWidth,
          onTap: onStepsTap,
        ),
        SizedBox(height: contentWidth * 0.02),
        _HeartRateCard(
          heartRateValue: heartRateValue,
          contentWidth: contentWidth,
          onTap: onHeartRateTap,
        ),
      ],
    );
  }
}

class _StepsCard extends StatelessWidget {
  const _StepsCard({
    required this.l10n,
    required this.stepsValue,
    required this.contentWidth,
    required this.onTap,
  });

  final AppLocalizations l10n;
  final int? stepsValue;
  final double contentWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('manualStepsCard'),
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: (contentWidth * 0.4).clamp(200.0, 320.0),
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: AppColor.primaryColor4.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            alignment: Alignment.topLeft,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 20,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.steps,
                      style: TextStyle(
                        color: AppColor.black,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppStrings.fontFamilyBody,
                      ),
                    ),
                    Text(
                      stepsValue?.toString() ?? '--',
                      style: TextStyle(
                        color: AppColor.primaryText,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppStrings.fontFamilyPoppins,
                      ),
                    ),
                  ],
                ),
              ),
              Center(
                child: Icon(
                  Icons.directions_walk,
                  size: 46,
                  color: AppColor.gray.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeartRateCard extends StatelessWidget {
  const _HeartRateCard({
    required this.heartRateValue,
    required this.contentWidth,
    required this.onTap,
  });

  final int? heartRateValue;
  final double contentWidth;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: const Key('manualHeartRateCard'),
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          height: (contentWidth * 0.4).clamp(200.0, 320.0),
          width: double.maxFinite,
          decoration: BoxDecoration(
            color: AppColor.primaryColor4.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Stack(
            alignment: Alignment.topLeft,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: 20,
                  horizontal: 20,
                ),
                // Keep the copy clear of the centred heart icon when
                // the system text scale is enlarged.
                child: FractionallySizedBox(
                  widthFactor: 0.68,
                  alignment: AlignmentDirectional.topStart,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppStrings.heartRate,
                        style: TextStyle(
                          color: AppColor.black,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          fontFamily: AppStrings.fontFamilyBody,
                        ),
                      ),
                      Text(
                        heartRateValue == null
                            ? '-- BPM'
                            : '$heartRateValue BPM',
                        style: TextStyle(
                          color: AppColor.primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          fontFamily: AppStrings.fontFamilyPoppins,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Center(
                child: Icon(
                  Icons.monitor_heart_outlined,
                  size: 46,
                  color: AppColor.gray.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
