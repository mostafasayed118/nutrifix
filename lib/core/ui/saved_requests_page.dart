import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/ai/saved_plan_actions.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/ui/app_feedback.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/widget/normal_button.dart';

/// The text one saved plan shows in the list tile, detail pane and dialog.
typedef SavedPlanFields = ({
  String title,
  String subtitle,
  String description,
});

/// List-detail page shared by the saved meal and workout plans.
///
/// The page owns the layout and the in-memory copy of the list; the callbacks
/// connect it to one pipeline's view model and copy.
class SavedRequestsPage<T> extends ConsumerStatefulWidget {
  const SavedRequestsPage({
    super.key,
    required this.controllerOf,
    required this.fieldsOf,
    required this.emptyMessage,
  });

  /// The view model that loads and deletes the saved plans.
  final SavedPlanActions<T> Function(WidgetRef ref) controllerOf;

  /// The text a plan shows in the list, detail pane and dialog.
  final SavedPlanFields Function(T plan) fieldsOf;

  /// Empty-state copy for the current locale.
  final String Function(AppLocalizations l10n) emptyMessage;

  @override
  ConsumerState<SavedRequestsPage<T>> createState() =>
      _SavedRequestsPageState<T>();
}

class _SavedRequestsPageState<T> extends ConsumerState<SavedRequestsPage<T>> {
  /// Above this drawn width the page becomes a two-pane list-detail; the tab
  /// shell caps the page at 720/960, so the threshold is on the column, not on
  /// the raw panel.
  static const double _twoPaneBreakpoint = 700;

  /// The view model is not reactive, so the list lives in state: deleting the
  /// last plan now flips the page to its empty state immediately.
  late var _plans = widget.controllerOf(ref).getSavedPlans();

  int? _selectedIndex;

  void _reload() {
    setState(() => _plans = widget.controllerOf(ref).getSavedPlans());
  }

  bool _isTwoPane(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= _twoPaneBreakpoint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          onTap: () {
            AppRoutes.pop(context);
          },
        ),
        title: context.appBarTitle(l10n.aiSavedRequestsButton),
        actions: [
          appBarMoreButton(
            onTap: () {
              AppRoutes.navigate(context, AppRoutes.selectView);
            },
          ),
        ],
      ),
      backgroundColor: context.appColors.backgroundColor,
      body: _plans.isEmpty
          ? Center(
              child: Text(
                widget.emptyMessage(l10n),
                style: TextStyle(
                  color: context.appColors.gray,
                  fontSize: 14,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            )
          : _isTwoPane(context)
              ? Row(
                  children: [
                    SizedBox(
                      width: 300,
                      child: ListView.builder(
                        itemCount: _plans.length,
                        itemBuilder: (context, index) =>
                            _buildTile(context, index, twoPane: true),
                      ),
                    ),
                    const VerticalDivider(width: 1),
                    Expanded(child: _buildDetail(context)),
                  ],
                )
              : ListView.builder(
                  itemCount: _plans.length,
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
    final plan = widget.fieldsOf(_plans[index]);
    return ListTile(
      selected: twoPane && (_selectedIndex ?? 0) == index,
      selectedTileColor:
          context.appColors.primaryColor4.withValues(alpha: 0.12),
      title: Text(
        plan.title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          fontFamily: AppConstants.fontFamilyBody,
          color: context.appColors.primaryColor4,
        ),
      ),
      subtitle: Text(
        plan.subtitle,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          fontFamily: AppConstants.fontFamilyBody,
          color: context.appColors.primaryText,
        ),
      ),
      trailing: IconButton(
        icon: Icon(Icons.delete, color: context.appColors.dangerText, size: 30),
        onPressed: () async {
          final deleted = await widget.controllerOf(ref).deletePlan(index);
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
    final int index = (_selectedIndex ?? 0).clamp(0, _plans.length - 1);
    final plan = widget.fieldsOf(_plans[index]);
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
              fontFamily: AppConstants.fontFamilyBody,
              color: context.appColors.primaryColor4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            plan.subtitle,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              fontFamily: AppConstants.fontFamilyBody,
              color: context.appColors.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            plan.description,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: context.appColors.black,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
        ],
      ),
    );
  }

  /// Narrow layout keeps the dialog so a phone never loses the detail view.
  void _showPlanDialog(BuildContext context, int index) {
    final l10n = AppLocalizations.of(context);
    final plan = widget.fieldsOf(_plans[index]);
    showAppDialog(
      AlertDialog(
        backgroundColor: context.appColors.backgroundColor,
        title: Text(
          plan.title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: AppConstants.fontFamilyBody,
            color: context.appColors.primaryColor4,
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
                  fontFamily: AppConstants.fontFamilyBody,
                  color: context.appColors.primaryText,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                plan.description,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: context.appColors.black,
                  fontFamily: AppConstants.fontFamilyBody,
                ),
              ),
            ],
          ),
        ),
        actions: [
          NormalButton(
            textColor: context.appColors.primaryText,
            text: l10n.close,
            onPressed: () => Navigator.of(context).pop(),
            backgroundColor: context.appColors.white,
            widthSize: 120,
            heightSize: 48,
            borderColor: context.appColors.primaryText,
            fontSize: 18,
          ),
        ],
      ),
    );
  }
}
