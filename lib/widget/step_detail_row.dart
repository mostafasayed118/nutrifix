import 'package:dotted_dashed_line/dotted_dashed_line.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';

/// One numbered "how to do it" step.
class ExerciseStep {
  const ExerciseStep({
    required this.number,
    required this.title,
    required this.detail,
  });

  final String number;
  final String title;
  final String detail;
}

class StepDetailRow extends StatelessWidget {
  final ExerciseStep step;
  final bool isLast;
  const StepDetailRow({super.key, required this.step, this.isLast = false});

  @override
  Widget build(BuildContext context) {
    final bool isSmallScreen = Responsive.of(context).isCompact;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: isSmallScreen ? 20 : 25,
          child: Text(
            step.number,
            style: TextStyle(
              color: context.appColors.primaryText,
              fontSize: isSmallScreen ? 14 : 16,
            ),
          ),
        ),
        Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: isSmallScreen ? 16 : 20,
              height: isSmallScreen ? 16 : 20,
              decoration: BoxDecoration(
                color: context.appColors.primaryColor1,
                borderRadius: BorderRadius.circular(isSmallScreen ? 8 : 10),
              ),
              alignment: Alignment.center,
              child: Container(
                width: isSmallScreen ? 14 : 18,
                height: isSmallScreen ? 14 : 18,
                decoration: BoxDecoration(
                  border: Border.all(color: context.appColors.white, width: 2),
                  borderRadius: BorderRadius.circular(isSmallScreen ? 7 : 9),
                ),
              ),
            ),
            if (!isLast)
              DottedDashedLine(
                height: isSmallScreen ? 60 : 80,
                width: 0,
                dashColor: context.appColors.primaryColor1,
                axis: Axis.vertical,
              ),
          ],
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.title,
                style: TextStyle(
                  color: context.appColors.black,
                  fontSize: isSmallScreen ? 14 : 16,
                  fontFamily: AppConstants.fontFamilyPoppins,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                step.detail,
                style: TextStyle(
                  color: context.appColors.gray,
                  fontSize: isSmallScreen ? 11 : 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
