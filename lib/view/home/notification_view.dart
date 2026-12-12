import 'package:material_ui/material_ui.dart';
import 'package:nutrifix/app/app_routes.dart';
import 'package:nutrifix/core/services/device_profile.dart';
import 'package:nutrifix/core/storage/app_storage.dart';
import 'package:nutrifix/core/ui/app_bar.dart';
import 'package:nutrifix/core/utils/app_assets.dart';
import 'package:nutrifix/core/utils/app_colors.dart';
import 'package:nutrifix/core/utils/app_constants.dart';
import 'package:nutrifix/l10n/app_localizations.dart';
import 'package:nutrifix/notification/notification_history_store.dart';
import 'package:nutrifix/widget/notification_row.dart';

class NotificationView extends StatefulWidget {
  const NotificationView({super.key});

  /// Set once the warning is dismissed; it never comes back after that.
  static const hiberNoteKey = 'hiberNoteDismissed';

  @override
  State<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends State<NotificationView> {
  bool _showHiberNote = false;

  @override
  void initState() {
    super.initState();
    NotificationHistoryStore.load();
    _loadHiberNote();
  }

  /// Transsion builds (Infinix/Tecno/itel) freeze background apps, so a
  /// scheduled reminder can land only when the app is opened again. Tell the
  /// user how to lift that restriction instead of letting the reminder fail
  /// silently.
  Future<void> _loadHiberNote() async {
    final dismissed =
        AppStorage().read<bool>(NotificationView.hiberNoteKey) ?? false;
    if (dismissed) {
      return;
    }

    final manufacturer = await DeviceProfile.manufacturer();
    if (!mounted || !DeviceProfile.isTranssion(manufacturer)) {
      return;
    }
    setState(() => _showHiberNote = true);
  }

  Future<void> _dismissHiberNote() async {
    setState(() => _showHiberNote = false);
    await AppStorage().write(NotificationView.hiberNoteKey, true);
  }

  String _receivedLabel(BuildContext context, DateTime time) {
    final material = MaterialLocalizations.of(context);
    final clock = material.formatTimeOfDay(TimeOfDay.fromDateTime(time));
    return '${material.formatShortDate(time)} $clock';
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;
    final double screenHeight = MediaQuery.of(context).size.height;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: context.appBar(
        leading: appBarBackButton(
          margin: const EdgeInsets.all(10),
          screenWidth: screenWidth,
          onTap: () {
            Navigator.pop(context);
          },
        ),
        title: context.appBarTitle(AppLocalizations.of(context).notification,
            fontSize: screenWidth * 0.05),
        actions: [
          appBarMoreButton(
            screenWidth: screenWidth,
            onTap: () {
              AppRoutes.navigateToSelectView(context);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (_showHiberNote)
            _HiberNote(
              onOpenSettings: DeviceProfile.openAppSettings,
              onDismiss: _dismissHiberNote,
            ),
          Expanded(
            child: ValueListenableBuilder<List<NotificationHistoryEntry>>(
              valueListenable: NotificationHistoryStore.history,
              builder: (context, entries, _) {
                if (entries.isEmpty) {
                  return Center(
                    child: Padding(
                      padding:
                          EdgeInsets.symmetric(horizontal: screenWidth * 0.1),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.notifications_none,
                            size: screenWidth * 0.15,
                            color: context.appColors.gray,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            l10n.notificationsEmpty,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.appColors.gray,
                              fontSize: 14,
                              fontFamily: AppConstants.fontFamilyBody,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.separated(
                  padding: EdgeInsets.symmetric(
                    vertical: screenHeight * 0.02,
                    horizontal: screenWidth * 0.05,
                  ),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    final title = entry.title?.trim();
                    final body = entry.body?.trim();
                    return NotificationRow(
                      nObj: NotificationRowData(
                        image: AppAssets.notificationActiveIcon,
                        // Real recorded title when the tap carried one;
                        // otherwise the generic label, never invented text.
                        title: (title != null && title.isNotEmpty)
                            ? title
                            : l10n.notifications,
                        body: (body != null && body.isNotEmpty) ? body : '',
                        time: _receivedLabel(context, entry.receivedAt),
                      ),
                    );
                  },
                  separatorBuilder: (context, index) {
                    return Divider(color: context.appColors.divider, height: 1);
                  },
                  itemCount: entries.length,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HiberNote extends StatelessWidget {
  const _HiberNote({required this.onOpenSettings, required this.onDismiss});

  final Future<void> Function() onOpenSettings;
  final Future<void> Function() onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 0),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      decoration: BoxDecoration(
        color: context.appColors.primaryColor4.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Icon(
                  Icons.battery_alert,
                  size: 20,
                  color: context.appColors.primaryColor4,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.hiberNoteTitle,
                  style: TextStyle(
                    color: context.appColors.black,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppConstants.fontFamilyPoppins,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.hiberNoteBody,
            style: TextStyle(
              color: context.appColors.primaryText,
              fontSize: 13,
              fontWeight: FontWeight.w500,
              fontFamily: AppConstants.fontFamilyBody,
            ),
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 4,
            children: [
              TextButton(
                // Pin the label to the themed foreground: the default
                // `colorScheme.primary` is too close to this tinted surface.
                style: TextButton.styleFrom(
                    foregroundColor: context.appColors.black),
                onPressed: () => onOpenSettings(),
                child: Text(l10n.hiberNoteOpenSettings),
              ),
              TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: context.appColors.black),
                onPressed: () => onDismiss(),
                child: Text(l10n.hiberNoteDismiss),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
