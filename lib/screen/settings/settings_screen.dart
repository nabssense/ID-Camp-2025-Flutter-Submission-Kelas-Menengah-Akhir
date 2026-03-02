import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import 'package:sushi_noi_restaurant_app/data/model/setting.dart';
import 'package:sushi_noi_restaurant_app/provider/dark_theme_state_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/lunch_notification_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/lunch_notification_state_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/lunch_notification_preferences_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/theme_preferences_provider.dart';
import 'package:sushi_noi_restaurant_app/utils/dark_theme_state.dart';
import 'package:sushi_noi_restaurant_app/utils/lunch_notification_state.dart';
import 'package:sushi_noi_restaurant_app/widget/app_bar_custom.dart';
import 'package:sushi_noi_restaurant_app/widget/switch_settings.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void saveAction() async {
    final notificationStateProvider = context
        .read<LunchLunchNotificationStateProvider>();

    final isNotificationEnable =
        notificationStateProvider.notificationState.isEnable;

    final Setting setting = Setting(notificationEnable: isNotificationEnable);

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final lunchNotificationPreferencesProvider = context
        .read<LunchNotificationPreferencesProvider>();
    await lunchNotificationPreferencesProvider.saveSettingValue(setting);
    if (!mounted) return;

    if (isNotificationEnable) {
      _scheduleDailyTenAMNotification();
    } else {
      context.read<LunchNotificationProvider>().cancelAll();
    }

    scaffoldMessenger.showSnackBar(
      SnackBar(content: Text(lunchNotificationPreferencesProvider.message)),
    );
  }

  void saveActionTheme() async {
    final darkThemeStateProvider = context.read<DarkThemeStateProvider>();

    final isDarkThemeEnable = darkThemeStateProvider.darkThemeState.isEnable;

    final SettingTheme setting = SettingTheme(
      darkThemeEnable: isDarkThemeEnable,
    );

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final themePreferencesProvider = context.read<ThemePreferencesProvider>();
    await themePreferencesProvider.saveSettingValue(setting);

    scaffoldMessenger.showSnackBar(
      SnackBar(content: Text(themePreferencesProvider.message)),
    );
  }

  Future<void> _scheduleDailyTenAMNotification() async {
    context.read<LunchNotificationProvider>().scheduleDailyTenAMNotification();
  }

  Future<void> _checkPendingNotificationRequests() async {
    final lunchNotificationProvider = context.read<LunchNotificationProvider>();
    await lunchNotificationProvider.checkPendingNotificationRequests(context);

    if (!mounted) {
      return;
    }

    return showDialog(
      context: context,
      builder: (BuildContext context) {
        final pendingData = context.select(
          (LunchNotificationProvider provider) =>
              provider.pendingNotificationRequests,
        );
        return AlertDialog(
          title: Text(
            '${pendingData.length} pending notification requests',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          content: SizedBox(
            height: 300,
            width: 300,
            child: ListView.builder(
              itemCount: pendingData.length,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                final item = pendingData[index];
                return ListTile(
                  title: Text(
                    item.title ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    item.body ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  contentPadding: EdgeInsets.zero,
                  trailing: IconButton(
                    onPressed: () {
                      lunchNotificationProvider
                        ..cancelNotification(item.id)
                        ..checkPendingNotificationRequests(context);
                    },
                    icon: const Icon(Icons.delete_outline),
                  ),
                );
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final darkThemeStateProvider = context.watch<DarkThemeStateProvider>();
    final notificationStateProvider = context
        .watch<LunchLunchNotificationStateProvider>();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppBarCustom(
              title: 'Pengaturan',
              titleShow: true,
              searchBarShow: false,
              favoriteShow: false,
              settingsShow: false,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    spacing: 32,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text(
                            'Pengaturan Tema',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  fontWeight: FontWeight.w300,
                                ),
                          ),
                          Consumer<DarkThemeStateProvider>(
                            builder: (_, provider, __) {
                              return SwitchSettings(
                                isToggled: darkThemeStateProvider
                                    .darkThemeState
                                    .isEnable,
                                icon: PhosphorIcons.moonStars(
                                  PhosphorIconsStyle.duotone,
                                ),
                                title: 'Tema Gelap',
                                onChanged: (value) {
                                  provider.darkThemeState = value
                                      ? DarkThemeState.enable
                                      : DarkThemeState.disable;
                                  saveActionTheme();
                                },
                              );
                            },
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 4,
                        children: [
                          Text(
                            'Pengingat',
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface,
                                  fontWeight: FontWeight.w300,
                                ),
                          ),
                          Consumer<LunchLunchNotificationStateProvider>(
                            builder: (_, provider, __) {
                              return SwitchSettings(
                                isToggled: notificationStateProvider
                                    .notificationState
                                    .isEnable,
                                icon: PhosphorIcons.timer(
                                  PhosphorIconsStyle.duotone,
                                ),
                                title: 'Pengingat Makan Siang',
                                onChanged: (value) {
                                  provider.notificationState = value
                                      ? LunchNotificationState.enable
                                      : LunchNotificationState.disable;
                                  saveAction();
                                },
                              );
                            },
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              'Pengingat akan aktif setiap jam 11 siang',
                              style: Theme.of(context).textTheme.bodyLarge
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurface,
                                    fontWeight: FontWeight.w300,
                                  ),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Theme.of(
                            context,
                          ).colorScheme.primary,
                          foregroundColor: Theme.of(
                            context,
                          ).colorScheme.onPrimary,
                          padding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        onPressed: () async {
                          await _checkPendingNotificationRequests();
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                'Lihat Jadwal Aktif',
                                style: Theme.of(context).textTheme.titleMedium
                                    ?.copyWith(
                                      fontWeight: FontWeight.w600,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimary,
                                    ),
                              ),
                            ),
                            Icon(PhosphorIconsFill.calendar, size: 32),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
