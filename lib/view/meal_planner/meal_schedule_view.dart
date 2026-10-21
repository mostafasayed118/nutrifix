import 'package:calendar_agenda/calendar_agenda.dart';
import 'package:fitness_workout_app_1/core/utils/app_assets.dart';
import 'package:fitness_workout_app_1/core/utils/app_strings.dart';
import 'package:fitness_workout_app_1/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import '../../core/utils/app_colors.dart';
import '../../widget/meal_food_schedule_row.dart';
import '../../widget/nutritions_row.dart';
import '../main_tab/select_view.dart';
import 'meal_schedule_store.dart';
import 'models/meal_schedule_entry.dart';

class MealScheduleView extends StatefulWidget {
  const MealScheduleView({super.key});

  @override
  State<MealScheduleView> createState() => _MealScheduleViewState();
}

class _MealScheduleViewState extends State<MealScheduleView> {
  final CalendarAgendaController _calendarAgendaControllerAppBar =
      CalendarAgendaController();

  List<_MealSection> get _sections {
    final l10n = AppLocalizations.of(context);
    return [
      _MealSection(
        title: l10n.mealScheduleBreakfastTitle,
        mealType: 'Breakfast',
        image: 'assets/images/honey_pan.png',
      ),
      _MealSection(
        title: l10n.mealTypeLunch,
        mealType: 'Lunch',
        image: 'assets/images/chicken.png',
      ),
      _MealSection(
        title: l10n.mealScheduleSnacksTitle,
        mealType: 'Snack',
        image: 'assets/images/orange.png',
      ),
      _MealSection(
        title: l10n.mealTypeDinner,
        mealType: 'Dinner',
        image: 'assets/images/salad.png',
      ),
    ];
  }

  List<MealScheduleEntry> _entries = const <MealScheduleEntry>[];

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    await MealScheduleStore.load();
    if (!mounted) {
      return;
    }
    setState(() {
      _entries = MealScheduleStore.byDate(DateTime.now());
    });
  }

  List<MealScheduleEntry> _entriesFor(_MealSection section) {
    return _entries
        .where(
          (entry) =>
              entry.mealType.toLowerCase() == section.mealType.toLowerCase(),
        )
        .toList();
  }

  Map<String, String> get _nutritionObj {
    final l10n = AppLocalizations.of(context);
    final total = _entries.fold<int>(0, (sum, entry) => sum + entry.calories);
    return {
      'title': l10n.calories,
      'image': 'assets/images/burn.png',
      'unit_name': l10n.mealKcalUnit,
      'value': '$total',
      'max_value': '${total > 2000 ? total : 2000}',
    };
  }

  List<Widget> _buildSection(_MealSection section) {
    final l10n = AppLocalizations.of(context);
    final entries = _entriesFor(section);
    final calories = entries.fold<int>(0, (sum, entry) => sum + entry.calories);

    return [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              section.title,
              style: TextStyle(
                color: AppColor.black,
                fontSize: 18,
                fontWeight: FontWeight.w600,
                fontFamily: AppStrings.fontFamilyPoppins,
              ),
            ),
            Text(
              l10n.mealScheduleItemsCalories(entries.length, calories),
              style: TextStyle(
                color: AppColor.gray,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
      if (entries.isEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
          child: Text(
            l10n.mealScheduleNoMeals,
            style: TextStyle(
              color: AppColor.gray,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        )
      else
        ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 15),
          physics: const NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemCount: entries.length,
          itemBuilder: (context, index) {
            final entry = entries[index];
            return MealFoodScheduleRow(
              mObj: {
                'name': entry.foodName,
                'time': l10n.mealScheduleEntryCalories(entry.calories),
                'image': section.image,
              },
              index: index,
            );
          },
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.backgroundColor,
        centerTitle: true,
        elevation: 0,
        leading: InkWell(
          onTap: () {
            Navigator.pop(context);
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
          l10n.mealScheduleTitle,
          style: TextStyle(
            color: AppColor.black,
            fontSize: 20,
            fontWeight: FontWeight.w700,
            fontFamily: 'Khand',
          ),
        ),
        actions: [
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const SelectView()),
              );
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
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CalendarAgenda(
            controller: _calendarAgendaControllerAppBar,
            appbar: false,
            selectedDayPosition: SelectedDayPosition.center,
            weekDay: WeekDay.short,
            backgroundColor: Colors.transparent,
            fullCalendarScroll: FullCalendarScroll.horizontal,
            fullCalendarDay: WeekDay.short,
            selectedDateColor: AppColor.onPrimary,
            dateColor: AppColor.black,
            locale: 'en',
            initialDate: DateTime.now(),
            calendarEventColor: AppColor.primaryColor4.withValues(alpha: 0.7),
            firstDate: DateTime.now().subtract(const Duration(days: 140)),
            lastDate: DateTime.now().add(const Duration(days: 60)),
            onDateSelected: (date) {},
          ),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final section in _sections) ..._buildSection(section),
                  SizedBox(height: media.width * 0.05),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          l10n.mealScheduleTodayNutrition,
                          style: TextStyle(
                            color: AppColor.black,
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            fontFamily: AppStrings.fontFamilyPoppins,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    child: NutritionRow(nObj: _nutritionObj),
                  ),
                  SizedBox(height: media.width * 0.05),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealSection {
  const _MealSection({
    required this.title,
    required this.mealType,
    required this.image,
  });

  final String title;
  final String mealType;
  final String image;
}
