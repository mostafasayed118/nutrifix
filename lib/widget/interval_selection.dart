import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/reminder/new_entry/new_entry_controller.dart';

class IntervalSelection extends ConsumerStatefulWidget {
  const IntervalSelection({super.key, this.initialInterval});

  /// Interval to show selected when the form opens (the edit flow). Values
  /// outside the offered intervals keep the empty hint.
  final int? initialInterval;

  @override
  ConsumerState<IntervalSelection> createState() => _IntervalSelectionState();
}

class _IntervalSelectionState extends ConsumerState<IntervalSelection> {
  final _intervals = [6, 8, 12, 24];
  var _selected = 0;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialInterval;
    if (initial != null && _intervals.contains(initial)) {
      _selected = initial;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding:
          EdgeInsets.only(top: (MediaQuery.of(context).size.height * 0.01)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l10n.reminderIntervalPrompt,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: context.appColors.gray,
                  fontFamily: AppConstants.fontFamilyBody,
                  fontWeight: FontWeight.w600,
                  fontSize: Responsive.of(context).resolveFontSize(12),
                ),
          ),
          DropdownButton(
            iconEnabledColor: context.appColors.primaryText,
            dropdownColor: context.appColors.white,
            itemHeight: MediaQuery.of(context).size.height * 0.08 < 48
                ? 48
                : MediaQuery.of(context).size.height * 0.08,
            hint: _selected == 0
                ? Text(
                    l10n.reminderIntervalHint,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontFamily: AppConstants.fontFamilyBody,
                          fontWeight: FontWeight.w500,
                          fontSize: Responsive.of(context).resolveFontSize(11),
                          color: context.appColors.primaryColor4,
                        ),
                  )
                : null,
            elevation: 4,
            value: _selected == 0 ? null : _selected,
            items: _intervals.map((int value) {
              return DropdownMenuItem<int>(
                value: value,
                child: Text(
                  value.toString(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: context.appColors.primaryText,
                        fontFamily: AppConstants.fontFamilyBody,
                        fontWeight: FontWeight.w700,
                        fontSize: Responsive.of(context).resolveFontSize(12),
                      ),
                ),
              );
            }).toList(),
            onChanged: (newVal) {
              if (newVal == null) {
                return;
              }
              setState(() {
                _selected = newVal;
                ref.read(newEntryProvider.notifier).updateInterval(newVal);
              });
            },
          ),
          Text(
            _selected == 1
                ? l10n.reminderIntervalHour
                : l10n.reminderIntervalHours,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: context.appColors.gray,
                  fontFamily: AppConstants.fontFamilyBody,
                  fontWeight: FontWeight.w700,
                  fontSize: Responsive.of(context).resolveFontSize(12),
                ),
          ),
        ],
      ),
    );
  }
}
