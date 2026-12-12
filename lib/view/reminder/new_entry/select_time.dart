import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_controller.dart';
import 'package:nutrifix/widget/convert_time.dart';

class SelectTime extends ConsumerStatefulWidget {
  const SelectTime({super.key, this.initialTime});

  /// Time to display as already picked when the form opens (the edit flow).
  final TimeOfDay? initialTime;

  @override
  ConsumerState<SelectTime> createState() => _SelectTimeState();
}

class _SelectTimeState extends ConsumerState<SelectTime> {
  TimeOfDay _time = const TimeOfDay(hour: 0, minute: 00);
  bool _clicked = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialTime;
    if (initial != null) {
      _time = initial;
      _clicked = true;
    }
  }

  Future<TimeOfDay> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _time,
    );

    if (picked == null || !mounted) {
      // Cancelled (or the screen went away): keep the previous selection
      // instead of dereferencing the null pick.
      return _time;
    }
    setState(() {
      _time = picked;
      _clicked = true;
    });
    ref.read(newEntryProvider.notifier).updateTime(
          convertTime(picked.hour.toString()) +
              convertTime(picked.minute.toString()),
        );
    return picked;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final double screenHeight = MediaQuery.of(context).size.height;
    final double topPadding = screenHeight * 0.02;
    // Keep at least 48dp for the button below the top padding; 49 leaves
    // a 1dp tolerance for the padding subtraction.
    final double boxHeight = screenHeight * 0.07 < 49 + topPadding
        ? 49 + topPadding
        : screenHeight * 0.07;
    return SizedBox(
      height: boxHeight,
      width: (MediaQuery.of(context).size.width * 0.5),
      child: Padding(
        padding: EdgeInsets.only(top: topPadding),
        child: Container(
          width: (MediaQuery.of(context).size.width * 0.4),
          decoration: BoxDecoration(
            color: context.appColors.white,
            boxShadow: [
              BoxShadow(color: context.appColors.primaryColor4, blurRadius: 4),
            ],
            borderRadius: BorderRadius.circular(12),
          ),
          child: TextButton(
            style: TextButton.styleFrom(
              backgroundColor: context.appColors.white,
              shadowColor: context.appColors.primaryColor4,
            ),
            onPressed: () {
              _selectTime();
            },
            child: Center(
              child: Text(
                _clicked == false
                    ? l10n.reminderSelectTime
                    : "${convertTime(_time.hour.toString())}:${convertTime(_time.minute.toString())}",
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: context.appColors.primaryColor4,
                      fontFamily: AppConstants.fontFamilyBody,
                      fontWeight: FontWeight.w700,
                      fontSize: Responsive.of(context).resolveFontSize(13),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
