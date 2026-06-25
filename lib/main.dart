import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:parcel_mate/firebase_options.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/theme/theme_cubit.dart';
import 'package:parcel_mate/core/services/notification_service.dart';
import 'package:parcel_mate/core/network/mock_database.dart';
import 'package:parcel_mate/core/services/cities_service.dart';
import 'package:parcel_mate/core/services/referrer_service.dart';

// Repositories
import 'package:parcel_mate/features/auth/domain/repositories/auth_repository.dart';
import 'package:parcel_mate/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:parcel_mate/features/trip/domain/repositories/trip_repository.dart';
import 'package:parcel_mate/features/trip/data/repositories/trip_repository_impl.dart';
import 'package:parcel_mate/features/booking/domain/repositories/booking_repository.dart';
import 'package:parcel_mate/features/booking/data/repositories/booking_repository_impl.dart';
import 'package:parcel_mate/features/chat/domain/repositories/chat_repository.dart';
import 'package:parcel_mate/features/chat/data/repositories/chat_repository_impl.dart';

// Blocs
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/trip/presentation/blocs/trip_cubit.dart';
import 'package:parcel_mate/features/booking/presentation/blocs/booking_cubit.dart';
import 'package:parcel_mate/features/chat/presentation/blocs/chat_cubit.dart';

// Screens
import 'package:parcel_mate/features/auth/presentation/screens/splash_screen.dart';
import 'package:parcel_mate/features/auth/presentation/screens/login_screen.dart';
import 'package:parcel_mate/features/shared/screens/main_shell.dart';
import 'package:parcel_mate/features/booking/presentation/screens/my_bookings_screen.dart';
import 'package:parcel_mate/features/booking/presentation/screens/tracking_screen.dart';
import 'package:parcel_mate/features/trip/presentation/screens/trip_detail_screen.dart';
import 'package:parcel_mate/features/profile/presentation/screens/payments_hub_screen.dart';
import 'package:parcel_mate/core/services/version_check_service.dart';
import 'package:parcel_mate/features/shared/screens/maintenance_screen.dart';
import 'package:parcel_mate/features/shared/screens/update_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Gracefully initialize Firebase if configuration files are connected.
  // Otherwise it prints status logs and runs in fallback mock mode.
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Firebase initialized successfully.');
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
    debugPrint('Falling back to high-fidelity In-Memory Mock Database mode.');
  }

  // Restore mock user session if available
  await MockDatabase().initSession();

  // Initialize notifications
  final notificationService = NotificationService();
  await notificationService.initialize();

  // Fetch Play Install Referrer to capture UTM source details on Android
  await ReferrerService.initializeReferrer();

  // Load persisted theme preference before app starts
  final themeCubit = ThemeCubit();
  await themeCubit.loadTheme();

  // Initialize CitiesService
  final citiesService = CitiesService();
  await citiesService.initialize();

  runApp(ParcelMateApp(themeCubit: themeCubit));
}

class ParcelMateApp extends StatelessWidget {
  final ThemeCubit themeCubit;
  const ParcelMateApp({super.key, required this.themeCubit});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(
          create: (context) => AuthRepositoryImpl(),
        ),
        RepositoryProvider<TripRepository>(
          create: (context) => TripRepositoryImpl(),
        ),
        RepositoryProvider<BookingRepository>(
          create: (context) => BookingRepositoryImpl(),
        ),
        RepositoryProvider<ChatRepository>(
          create: (context) => ChatRepositoryImpl(),
        ),
        RepositoryProvider<VersionCheckService>(
          create: (context) => VersionCheckService(),
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>.value(value: themeCubit),
          BlocProvider<AuthCubit>(
            create: (context) => AuthCubit(context.read<AuthRepository>()),
          ),
          BlocProvider<TripCubit>(
            create: (context) => TripCubit(context.read<TripRepository>()),
          ),
          BlocProvider<BookingCubit>(
            create: (context) => BookingCubit(context.read<BookingRepository>()),
          ),
          BlocProvider<ChatCubit>(
            create: (context) => ChatCubit(context.read<ChatRepository>()),
          ),
        ],
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, themeState) {
            return MaterialApp(
              title: 'Parcel Mate',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeState.themeMode, // ThemeMode.system by default; overridden by Settings toggle
              initialRoute: '/',
              routes: {
                '/': (context) => const SplashScreen(),
                '/login': (context) => const LoginScreen(),
                '/shell': (context) => const MainShell(),
                '/my-bookings': (context) => const MyBookingsScreen(),
                '/update': (context) {
                  final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>? ?? {};
                  return UpdateScreen(
                    isForceUpdate: args['isForceUpdate'] as bool? ?? false,
                    latestVersion: args['latestVersion'] as String? ?? '38.2.1',
                    minimumVersion: args['minimumVersion'] as String? ?? '37.0.0',
                  );
                },
                '/maintenance': (context) => MaintenanceScreen(
                  versionCheckService: context.read<VersionCheckService>(),
                ),
              },
              onGenerateRoute: (settings) {
                final name = settings.name;
                if (name == null || name.isEmpty) return null;

                final uri = Uri.tryParse(name);
                if (uri == null) return null;

                final host = uri.host;
                final pathSegments = uri.pathSegments;

                // Deep Link for Bookings: parcelmate://booking/{bookingId} or /booking/{bookingId}
                if (host == 'booking' || (pathSegments.isNotEmpty && pathSegments[0] == 'booking')) {
                  final bookingId = host == 'booking'
                      ? (pathSegments.isNotEmpty ? pathSegments[0] : '')
                      : (pathSegments.length > 1 ? pathSegments[1] : '');
                  if (bookingId.isNotEmpty) {
                    return MaterialPageRoute(
                      settings: settings,
                      builder: (context) => TrackingScreen(bookingId: bookingId),
                    );
                  }
                }

                // Deep Link for Trips: parcelmate://trip/{tripId} or /trip/{tripId}
                if (host == 'trip' || (pathSegments.isNotEmpty && pathSegments[0] == 'trip')) {
                  final tripId = host == 'trip'
                      ? (pathSegments.isNotEmpty ? pathSegments[0] : '')
                      : (pathSegments.length > 1 ? pathSegments[1] : '');
                  if (tripId.isNotEmpty) {
                    return MaterialPageRoute(
                      settings: settings,
                      builder: (context) => TripDetailScreen(tripId: tripId),
                    );
                  }
                }

                // Deep Link for Payments: parcelmate://payments or /payments
                if (host == 'payments' || (pathSegments.isNotEmpty && pathSegments[0] == 'payments')) {
                  return MaterialPageRoute(
                    settings: settings,
                    builder: (context) => const PaymentsHubScreen(),
                  );
                }

                return null;
              },
            );
          },
        ),
      ),
    );
  }
}
