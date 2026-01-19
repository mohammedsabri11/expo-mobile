import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/config/app_theme.dart';
import 'core/config/app_router.dart';
import 'core/services/api_service.dart';
import 'core/services/storage_service.dart';
import 'presentation/bloc/auth/auth_bloc.dart';
import 'presentation/bloc/events/events_bloc.dart';
import 'presentation/bloc/events/events_event.dart';
import 'presentation/bloc/listings/listings_bloc.dart';
import 'presentation/bloc/bookings/bookings_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set preferred orientations
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Initialize services
  await StorageService.init();

  runApp(const MahamExhboApp());
}

class MahamExhboApp extends StatelessWidget {
  const MahamExhboApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService();

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthBloc(apiService: apiService)..add(AuthCheckRequested()),
        ),
        BlocProvider(
          create: (_) => EventsBloc(apiService: apiService)
            ..add(const FeaturedEventsFetchRequested())
            ..add(const EventsFetchRequested()),
        ),
        BlocProvider(
          create: (_) => ListingsBloc(apiService: apiService),
        ),
        BlocProvider(
          create: (_) => BookingsBloc(apiService: apiService),
        ),
      ],
      child: MaterialApp.router(
        title: 'Maham Exhbo',
        debugShowCheckedModeBanner: false,

        // Theme
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,

        // Localization
        locale: const Locale('ar'),
        supportedLocales: const [
          Locale('ar'),
          Locale('en'),
        ],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],

        // Router
        routerConfig: AppRouter.router,
      ),
    );
  }
}
