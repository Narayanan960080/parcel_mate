import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:parcel_mate/core/theme/app_theme.dart';
import 'package:parcel_mate/core/widgets/bottom_nav.dart';
import 'package:parcel_mate/features/auth/presentation/blocs/auth_cubit.dart';
import 'package:parcel_mate/features/trip/presentation/screens/home_screen.dart';
import 'package:parcel_mate/features/trip/presentation/screens/my_trips_screen.dart';
import 'package:parcel_mate/features/trip/presentation/screens/post_trip_screen.dart';
import 'package:parcel_mate/features/booking/presentation/screens/my_bookings_screen.dart';
import 'package:parcel_mate/features/profile/presentation/screens/profile_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        if (state is AuthUnauthenticated) {
          Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
        }
      },
      child: BlocBuilder<AuthCubit, AuthState>(
        builder: (context, state) {
          if (state is! AuthAuthenticated) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: AppTheme.accentGold),
              ),
            );
          }

          // Tabs pages list
          final List<Widget> screens = [
            const HomeScreen(),
            const MyTripsScreen(),
            const PostTripScreen(isTab: true),
            const MyBookingsScreen(),
            const ProfileScreen(),
          ];

          return Scaffold(
            body: IndexedStack(
              index: _currentIndex,
              children: screens,
            ),
            bottomNavigationBar: CustomBottomNav(
              currentIndex: _currentIndex,
              onTap: (index) {
                setState(() => _currentIndex = index);
              },
            ),
          );
        },
      ),
    );
  }
}
