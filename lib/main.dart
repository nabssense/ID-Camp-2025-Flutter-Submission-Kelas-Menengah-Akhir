import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sushi_noi_restaurant_app/data/api/api_services.dart';
import 'package:sushi_noi_restaurant_app/navigation.dart';
import 'package:sushi_noi_restaurant_app/provider/dark_theme_state_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/local_database_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/lunch_notification_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/lunch_notification_state_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/restaurant_detail_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/restaurant_list_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/restaurant_list_search_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/lunch_notification_preferences_provider.dart';
import 'package:sushi_noi_restaurant_app/provider/theme_preferences_provider.dart';
import 'package:sushi_noi_restaurant_app/screen/detail/detail_screen.dart';
import 'package:sushi_noi_restaurant_app/screen/favorite/favorite_screen.dart';
import 'package:sushi_noi_restaurant_app/screen/home/home_screen.dart';
import 'package:sushi_noi_restaurant_app/screen/search/search_input_screen.dart';
import 'package:sushi_noi_restaurant_app/screen/search/search_result_screen.dart';
import 'package:sushi_noi_restaurant_app/screen/settings/settings_screen.dart';
import 'package:sushi_noi_restaurant_app/services/http_service.dart';
import 'package:sushi_noi_restaurant_app/services/lunch_notification_service.dart';
import 'package:sushi_noi_restaurant_app/services/lunch_notification_preferences_service.dart';
import 'package:sushi_noi_restaurant_app/services/sqlite_service.dart';
import 'package:sushi_noi_restaurant_app/services/theme_preferences_service.dart';
import 'package:sushi_noi_restaurant_app/utils/dark_theme_state.dart';
import 'package:sushi_noi_restaurant_app/utils/lunch_notification_state.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final lunchNotificationService = LunchNotificationService();
  await lunchNotificationService.init();
  await lunchNotificationService.configureLocalTimeZone();

  runApp(
    MultiProvider(
      providers: [
        Provider(create: (context) => HttpService()),
        Provider(create: (context) => ApiServices()),
        Provider(create: (context) => lunchNotificationService),
        ChangeNotifierProvider(
          create: (context) =>
              RestaurantListProvider(context.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RestaurantDetailProvider(context.read<ApiServices>()),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              RestaurantListSearchProvider(context.read<ApiServices>()),
        ),
        Provider(create: (context) => ThemePreferencesService(prefs)),
        Provider(
          create: (context) => LunchNotificationPreferencesService(prefs),
        ),
        ChangeNotifierProvider(
          create: (context) {
            final setting = context
                .read<ThemePreferencesService>()
                .getSettingValue();
            return DarkThemeStateProvider()
              ..darkThemeState = setting.darkThemeEnable
                  ? DarkThemeState.enable
                  : DarkThemeState.disable;
          },
        ),
        ChangeNotifierProvider(
          create: (context) {
            final setting = context
                .read<LunchNotificationPreferencesService>()
                .getSettingValue();
            return LunchLunchNotificationStateProvider()
              ..notificationState = setting.notificationEnable
                  ? LunchNotificationState.enable
                  : LunchNotificationState.disable;
          },
        ),
        ChangeNotifierProvider(
          create: (context) => LunchNotificationPreferencesProvider(
            context.read<LunchNotificationPreferencesService>(),
          )..getSettingValue(),
        ),
        ChangeNotifierProvider(
          create: (context) =>
              ThemePreferencesProvider(context.read<ThemePreferencesService>())
                ..getSettingValue(),
        ),
        ChangeNotifierProvider(
          create: (context) => LunchNotificationProvider(
            context.read<LunchNotificationService>(),
          )..requestPermissions(),
        ),
        Provider(create: (context) => SqliteService()),
        ChangeNotifierProvider(
          create: (context) =>
              LocalDatabaseProvider(context.read<SqliteService>()),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final darkThemeStateProvider = context.watch<DarkThemeStateProvider>();
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        fontFamily: 'Onest',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE6000C),
          brightness: Brightness.light,
          primary: const Color.fromARGB(255, 211, 23, 32),
        ),
        useMaterial3: true,
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
          titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.normal),
          titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.normal),
          titleSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.normal),
          bodyMedium: TextStyle(fontSize: 14),
        ),
      ),
      themeMode: darkThemeStateProvider.darkThemeState.isEnable
          ? ThemeMode.dark
          : ThemeMode.light,

      darkTheme: ThemeData(
        fontFamily: 'Onest',
        colorScheme: ColorScheme.fromSeed(
          seedColor: Color(0xFFE6000C),
          brightness: Brightness.dark,
          primary: const Color.fromARGB(255, 174, 27, 34),
          onPrimary: const Color.fromARGB(255, 255, 223, 224),
        ),
        useMaterial3: true,
        textTheme: const TextTheme(
          displayLarge: TextStyle(fontSize: 72, fontWeight: FontWeight.bold),
          titleLarge: TextStyle(fontSize: 24, fontWeight: FontWeight.normal),
          titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.normal),
          titleSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.normal),
          bodyMedium: TextStyle(fontSize: 14),
        ),
      ),
      routes: {
        NavigationRoute.detailRoute.name: (context) => DetailScreen(
          id: ModalRoute.of(context)?.settings.arguments as String,
        ),
        NavigationRoute.searchInputRoute.name: (context) => SearchInputScreen(),
        NavigationRoute.searchResultRoute.name: (context) => SearchResultScreen(
          searchQuery: ModalRoute.of(context)?.settings.arguments as String,
        ),
        NavigationRoute.favoriteRoute.name: (context) => FavoriteScreen(),
        NavigationRoute.settingsRoute.name: (context) => SettingsScreen(),
        NavigationRoute.dailyRoutineRoute.name: (context) => FavoriteScreen(),
      },
      home: const HomeScreen(),
    );
  }
}
