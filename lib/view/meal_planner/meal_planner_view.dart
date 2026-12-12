import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/core/utils/responsive.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/view/meal_planner/meal_food_details_view.dart';
import 'package:nutrifix/view/meal_planner/meal_schedule_form_view.dart';
import 'package:nutrifix/view/meal_planner/models/meal_catalog_item.dart';
import 'package:nutrifix/view/meal_planner/models/meal_schedule_entry.dart';
import 'package:nutrifix/view/meal_planner/providers/meal_schedule_provider.dart';
import 'package:nutrifix/view/meal_planner/widgets/meal_planner_find_eat_section.dart';
import 'package:nutrifix/view/meal_planner/widgets/meal_planner_plan_generator_section.dart';
import 'package:nutrifix/view/meal_planner/widgets/meal_planner_sections.dart';

class MealPlannerView extends ConsumerStatefulWidget {
  const MealPlannerView({super.key});

  @override
  ConsumerState<MealPlannerView> createState() => _MealPlannerViewState();
}

class _MealPlannerViewState extends ConsumerState<MealPlannerView> {
  static const int _mealFoodCatalogCount = 4;

  final TextEditingController _searchController = TextEditingController();
  String _selectedMealType = 'All';
  String _searchQuery = '';

  List<MealCatalogItem> get findEatArr {
    final l10n = AppLocalizations.of(context);
    return [
      MealCatalogItem(
        name: l10n.mealTypeBreakfast,
        image: 'assets/images/m_3.png',
        number: l10n.mealPlannerFoodsCount(_mealFoodCatalogCount),
      ),
      MealCatalogItem(
        name: l10n.mealTypeLunch,
        image: 'assets/images/m_4.png',
        number: l10n.mealPlannerFoodsCount(_mealFoodCatalogCount),
      ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadEntries() async {
    await ref.read(mealScheduleProvider).load();
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _openMealFoodDetails(MealCatalogItem fObj) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealFoodDetailsView(eObj: fObj),
      ),
    );
    await _loadEntries();
  }

  List<MealScheduleEntry> get _visibleEntries {
    final entries = ref.watch(mealScheduleProvider).byDate(DateTime.now());
    final query = _searchQuery.trim().toLowerCase();
    return entries.where((entry) {
      final matchesType =
          _selectedMealType == 'All' || entry.mealType == _selectedMealType;
      final matchesQuery =
          query.isEmpty || entry.foodName.toLowerCase().contains(query);
      return matchesType && matchesQuery;
    }).toList();
  }

  Future<void> _toggleDone(MealScheduleEntry entry) async {
    try {
      await ref
          .read(mealScheduleProvider)
          .update(entry.copyWith(done: !entry.done));
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).errorMessage,
        success: false,
      );
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  Future<void> _editEntry(MealScheduleEntry entry) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MealScheduleFormView(entry: entry),
      ),
    );
    await _loadEntries();
  }

  Future<void> _deleteEntry(MealScheduleEntry entry) async {
    try {
      await ref.read(mealScheduleProvider).remove(entry.id);
    } catch (_) {
      if (!mounted) {
        return;
      }
      showAppMessage(
        AppLocalizations.of(context).errorMessage,
        success: false,
      );
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    var media = MediaQuery.of(context).size;
    // Sizes below are proportional to the readable column, not the raw panel:
    // on a tablet the shell caps the page at 720/960, so using the screen width
    // stretched the find-eat strip to ~480dp tall.
    final double cap = Responsive.of(context).contentMaxWidth;
    final double contentWidth =
        cap.isFinite && media.width > cap ? cap : media.width;
    // Even inside the capped column the strips grew with the width, which left
    // a tall card with its content pinned to the top on a tablet.
    final double findEatStripBase = (contentWidth * 0.6).clamp(200.0, 320.0);
    final double planGeneratorBase = (contentWidth * 0.37).clamp(160.0, 240.0);
    final l10n = AppLocalizations.of(context);
    final visibleEntries = _visibleEntries;
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0) - 1;

    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          semanticLabel: l10n.back,
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.mealPlanner,
            fontFamily: AppConstants.fontFamilyKhand),
        actions: [
          appBarMoreButton(
            semanticLabel: l10n.mealPlannerMoreOptions,
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MealPlannerNutritionCard(
                    l10n: l10n,
                    mediaWidth: media.width,
                  ),
                  SizedBox(height: media.width * 0.05),
                  MealPlannerScheduleCard(
                    l10n: l10n,
                    onOpenSchedule: () {
                      AppRoutes.navigate(context, AppRoutes.mealSchedule);
                    },
                  ),
                  SizedBox(height: media.width * 0.05),
                  MealPlannerTodayMealsSection(
                    l10n: l10n,
                    mediaWidth: media.width,
                    selectedMealType: _selectedMealType,
                    onMealTypeChanged: (value) {
                      setState(() {
                        _selectedMealType = value;
                      });
                    },
                    searchController: _searchController,
                    onSearchChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    entries: visibleEntries,
                    onToggleDone: _toggleDone,
                    onEdit: _editEntry,
                    onDelete: _deleteEntry,
                  ),
                ],
              ),
            ),
            MealPlannerFindEatSection(
              l10n: l10n,
              items: findEatArr,
              stripHeight: findEatStripBase + textScale.clamp(0.0, 1.0) * 72,
              onOpen: _openMealFoodDetails,
            ),
            SizedBox(height: media.width * 0.05),
            MealPlannerPlanGeneratorSection(
              l10n: l10n,
              height: planGeneratorBase + textScale.clamp(0.0, 1.0) * 82,
              onPressed: () {
                AppRoutes.navigate(context, AppRoutes.mealHomePage);
              },
            ),
            SizedBox(height: media.width * 0.05),
          ],
        ),
      ),
    );
  }
}
