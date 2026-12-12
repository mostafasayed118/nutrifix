import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/common/common.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/workout_tracker/models/workout_schedule_entry.dart';
import 'package:nutrifix/view/workout_tracker/providers/workout_schedule_provider.dart';
import 'package:nutrifix/widget/icon_title_next_row.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/round_textfield.dart';

class AddScheduleView extends ConsumerStatefulWidget {
  final DateTime date;

  /// When set, the form edits this entry instead of creating a new one:
  /// fields are pre-filled and saving updates it in place, preserving its
  /// id, done flag and recorded metrics.
  final WorkoutScheduleEntry? entry;
  const AddScheduleView({super.key, required this.date, this.entry});

  @override
  ConsumerState<AddScheduleView> createState() => _AddScheduleViewState();
}

class _AddScheduleViewState extends ConsumerState<AddScheduleView> {
  late DateTime _selectedDate;
  late TimeOfDay _selectedTime;
  final TextEditingController _titleController = TextEditingController();

  /// `nextId` is read outside the store, so a second tap during the first
  /// save would read the same id before the store advances it.
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final editing = widget.entry;
    if (editing != null) {
      _selectedDate = DateTime(
        editing.date.year,
        editing.date.month,
        editing.date.day,
      );
      _selectedTime = TimeOfDay(hour: editing.hour, minute: editing.minute);
      _titleController.text = editing.title;
      return;
    }
    _selectedDate = DateTime(
      widget.date.year,
      widget.date.month,
      widget.date.day,
    );
    _selectedTime = TimeOfDay.now();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  String get _timeLabel => getTime(
        _selectedTime.hour * 60 + _selectedTime.minute,
        formatStr: "h:mm a",
      );

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedDate = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null && mounted) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      showAppMessage(
        AppLocalizations.of(context).workoutTitleRequired,
        success: false,
      );
      return;
    }
    _saving = true;
    try {
      final repository = ref.read(workoutScheduleProvider);
      await repository.load();
      final editing = widget.entry;
      if (editing != null) {
        // copyWith preserves id/done/metrics/exercises; update() rolls back
        // on a failed write, so a failed edit never corrupts the entry.
        await repository.update(
          editing.copyWith(
            date: _selectedDate,
            hour: _selectedTime.hour,
            minute: _selectedTime.minute,
            title: title,
          ),
        );
      } else {
        await repository.add(
          WorkoutScheduleEntry(
            id: repository.nextId,
            date: _selectedDate,
            hour: _selectedTime.hour,
            minute: _selectedTime.minute,
            title: title,
          ),
        );
      }
      if (mounted) {
        AppRoutes.pop(context);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).errorMessage,
        success: false,
      );
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          icon: Image.asset(
            AppAssets.closeIcon,
            width: 30,
            height: 30,
            fit: BoxFit.contain,
          ),
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: context.appBarTitle(
          widget.entry != null
              ? l10n.profileEditButton
              : l10n.workoutAddSchedule,
        ),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: _pickDate,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Row(
                  children: [
                    Image.asset(
                      "assets/images/date.png",
                      width: 20,
                      height: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dateToString(_selectedDate,
                            formatStr: "E, dd MMMM yyyy"),
                        style: TextStyle(
                          color: context.appColors.gray.withValues(alpha: 0.8),
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          fontFamily: AppConstants.fontFamilyBody,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              l10n.workoutTime,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
            const SizedBox(height: 8),
            IconTitleNextRow(
              icon: AppAssets.clockIcon,
              title: l10n.workoutStartTime,
              time: _timeLabel,
              color: context.appColors.gray.withValues(alpha: 0.3),
              onPressed: _pickTime,
            ),
            const SizedBox(height: 20),
            Text(
              l10n.workoutTitleField,
              style: TextStyle(
                color: context.appColors.black,
                fontSize: 16,
                fontWeight: FontWeight.w600,
                fontFamily: AppConstants.fontFamilyPoppins,
              ),
            ),
            const SizedBox(height: 8),
            RoundTextfield(
              controller: _titleController,
              hintText: l10n.workoutTitleField,
              iconPath: AppAssets.iconActivity,
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 65, vertical: 10),
              child: NormalButton(
                textColor: context.appColors.primaryText,
                text: l10n.save,
                onPressed: _save,
                backgroundColor: context.appColors.white,
                widthSize: 200,
                heightSize: 50,
                borderColor: context.appColors.primaryText,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
