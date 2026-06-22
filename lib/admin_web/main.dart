import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_cubit.dart';
import 'core/network/mock_database.dart';

// Admin Web screens
import 'screens/admin_login_screen.dart';
import 'screens/admin_dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase with Web/Platform default options
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    debugPrint('Admin Firebase initialized successfully.');
  } catch (e) {
    debugPrint('Admin Firebase initialization failed: $e');
    debugPrint('Falling back to high-fidelity In-Memory Mock Database mode.');
  }

  // Restore session
  await MockDatabase().initSession();

  // Initialize Theme preference
  final themeCubit = ThemeCubit();
  await themeCubit.loadTheme();

  runApp(ParcelMateAdminApp(themeCubit: themeCubit));
}

class ParcelMateAdminApp extends StatelessWidget {
  final ThemeCubit themeCubit;
  const ParcelMateAdminApp({super.key, required this.themeCubit});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: themeCubit),
      ],
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, themeState) {
          return MaterialApp(
            title: 'Parcel Mate Admin',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeState.themeMode,
            initialRoute: '/login',
            routes: {
              '/login': (context) => const AdminLoginScreen(),
              '/dashboard': (context) => const AdminDashboardScreen(),
            },
          );
        },
      ),
    );
  }
}
