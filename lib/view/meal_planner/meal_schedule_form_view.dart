import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/common/common.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_type_labels.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:nutrifix/view/meal_planner/providers/meal_schedule_provider.dart';
import 'package:nutrifix/widget/normal_button.dart';
import 'package:nutrifix/widget/round_textfield.dart';

/// Edit form for an existing [MealScheduleEntry]. There is no manual
/// creation form (meals are added from the food catalog), so this form is
/// edit-only: it pre-fills from the entry and saves via `update`, preserving
/// the entry's id and done flag.
class MealScheduleFormView extends ConsumerStatefulWidget {
  final MealScheduleEntry entry;
  const MealScheduleFormView({super.key, required this.entry});

  @override
  ConsumerState<MealScheduleFormView> createState() =>
      _MealScheduleFormViewState();
}

class _MealScheduleFormViewState extends ConsumerState<MealScheduleFormView> {
  late final TextEditingController _foodController;
  late final TextEditingController _caloriesController;
  late DateTime _date;
  late String _mealType;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _foodController = TextEditingController(text: widget.entry.foodName);
    _caloriesController =
        TextEditingController(text: widget.entry.calories.toString());
    _date = DateTime(
      widget.entry.date.year,
      widget.entry.date.month,
      widget.entry.date.day,
    );
    _mealType = MealScheduleEntry.mealTypes.contains(widget.entry.mealType)
        ? widget.entry.mealType
        : MealScheduleEntry.mealTypes.first;
  }

  @override
  void dispose() {
    _foodController.dispose();
    _caloriesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        _date = DateTime(picked.year, picked.month, picked.day);
      });
    }
  }

  Future<void> _save() async {
    if (_saving) {
      return;
    }
    final foodName = _foodController.text.trim();
    final l10n = AppLocalizations.of(context);
    if (foodName.isEmpty) {
      showAppMessage(l10n.workoutTitleRequired, success: false);
      return;
    }
    final calories = int.tryParse(_caloriesController.text.trim());
    if (calories == null || calories < 0) {
      showAppMessage(l10n.errorMessage, success: false);
      return;
    }
    _saving = true;
    try {
      await ref.read(mealScheduleProvider).load();
      // copyWith preserves id/done and any recorded detail fields.
      await ref.read(mealScheduleProvider).update(
            widget.entry.copyWith(
              foodName: foodName,
              mealType: _mealType,
              calories: calories,
              date: _date,
            ),
          );
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppMessage(l10n.errorMessage, success: false);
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
          onTap: () => Navigator.pop(context),
        ),
        title: context.appBarTitle(l10n.profileEditButton),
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
                    Image.asset("assets/images/date.png",
                        width: 20, height: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        dateToString(_date, formatStr: "E, dd MMMM yyyy"),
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
            RoundTextfield(
              controller: _foodController,
              hintText: l10n.mealFieldFoodName,
              iconPath: AppAssets.iconActivity,
            ),
            const SizedBox(height: 12),
            RoundTextfield(
              controller: _caloriesController,
              hintText: l10n.mealFieldCalories,
              iconPath: AppAssets.iconActivity,
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _mealType,
              decoration: InputDecoration(
                labelText: mealTypeLabel(l10n, _mealType),
                border: const OutlineInputBorder(),
              ),
              items: [
                for (final type in MealScheduleEntry.mealTypes)
                  DropdownMenuItem(
                    value: type,
                    child: Text(mealTypeLabel(l10n, type)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _mealType = value);
                }
              },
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
          ],
        ),
      ),
    );
  }
}
