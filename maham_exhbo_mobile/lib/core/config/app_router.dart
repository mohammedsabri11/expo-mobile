import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/pages/onboarding/onboarding_page.dart';
import '../../presentation/pages/auth/login_page.dart';
import '../../presentation/pages/auth/register_page.dart';
import '../../presentation/pages/auth/forgot_password_page.dart';
import '../../presentation/pages/home/home_page.dart';
import '../../presentation/pages/events/events_page.dart';
import '../../presentation/pages/events/event_details_page.dart';
import '../../presentation/pages/listings/listing_details_page.dart';
import '../../presentation/pages/listings/zone_listings_page.dart';
import '../../presentation/pages/bookings/my_bookings_page.dart';
import '../../presentation/pages/profile/profile_page.dart';
import '../../presentation/pages/investor/investor_dashboard_page.dart';
import '../../presentation/pages/investor/investor_listings_page.dart';
import '../../presentation/pages/investor/investor_earnings_page.dart';
import '../../presentation/pages/admin/admin_dashboard_page.dart';
import '../../presentation/pages/admin/admin_users_page.dart';
import '../../presentation/pages/admin/admin_events_page.dart';
import '../../presentation/pages/admin/admin_bookings_page.dart';
import '../../presentation/pages/admin/admin_listings_page.dart';
import '../../presentation/pages/admin/admin_audit_logs_page.dart';
import '../../presentation/pages/admin/admin_reports_page.dart';
import '../../presentation/pages/admin/admin_permits_page.dart';
import '../services/storage_service.dart';

class AppRouter {
  static final _rootNavigatorKey = GlobalKey<NavigatorState>();
  static final _shellNavigatorKey = GlobalKey<NavigatorState>();

  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/onboarding',
    redirect: (context, state) async {
      final onboardingCompleted = StorageService.getBool('onboarding_completed') ?? false;
      final isOnboarding = state.matchedLocation == '/onboarding';
      final isAuth = state.matchedLocation == '/login' ||
                     state.matchedLocation.startsWith('/register') ||
                     state.matchedLocation == '/forgot-password';

      // If onboarding not completed and not on onboarding page, redirect to onboarding
      if (!onboardingCompleted && !isOnboarding) {
        return '/onboarding';
      }

      // If onboarding completed and on onboarding page, redirect to login
      if (onboardingCompleted && isOnboarding) {
        return '/login';
      }

      return null;
    },
    routes: [
      // Onboarding Route
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingPage(),
      ),

      // Auth Routes
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => RegisterPage(
          initialRole: state.uri.queryParameters['role'],
        ),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordPage(),
      ),

      // Shell Route for Bottom Navigation
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: '/events',
            builder: (context, state) => const EventsPage(),
            routes: [
              GoRoute(
                path: ':id',
                builder: (context, state) => EventDetailsPage(
                  eventId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: '/bookings',
            builder: (context, state) => const MyBookingsPage(),
          ),
          GoRoute(
            path: '/profile',
            builder: (context, state) => const ProfilePage(),
          ),
        ],
      ),

      // Zone Listings (outside shell)
      GoRoute(
        path: '/zone/:id/listings',
        builder: (context, state) => ZoneListingsPage(
          zoneId: state.pathParameters['id']!,
        ),
      ),

      // Listing Details (outside shell)
      GoRoute(
        path: '/listing/:id',
        builder: (context, state) => ListingDetailsPage(
          listingId: state.pathParameters['id']!,
        ),
      ),

      // Investor Dashboard Routes
      GoRoute(
        path: '/investor',
        builder: (context, state) => const InvestorDashboardPage(),
      ),
      GoRoute(
        path: '/investor/listings',
        builder: (context, state) => const InvestorListingsPage(),
      ),
      GoRoute(
        path: '/investor/earnings',
        builder: (context, state) => const InvestorEarningsPage(),
      ),

      // Admin Dashboard Routes
      GoRoute(
        path: '/admin',
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: '/admin/users',
        builder: (context, state) => const AdminUsersPage(),
      ),
      GoRoute(
        path: '/admin/events',
        builder: (context, state) => const AdminEventsPage(),
      ),
      GoRoute(
        path: '/admin/bookings',
        builder: (context, state) => const AdminBookingsPage(),
      ),
      GoRoute(
        path: '/admin/listings',
        builder: (context, state) => const AdminListingsPage(),
      ),
      GoRoute(
        path: '/admin/audit-logs',
        builder: (context, state) => const AdminAuditLogsPage(),
      ),
      GoRoute(
        path: '/admin/reports',
        builder: (context, state) => const AdminReportsPage(),
      ),
      GoRoute(
        path: '/admin/permits',
        builder: (context, state) => const AdminPermitsPage(),
      ),
    ],
  );
}

class MainShell extends StatefulWidget {
  final Widget child;
  const MainShell({super.key, required this.child});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: widget.child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _currentIndex,
          onDestinationSelected: (index) {
            setState(() => _currentIndex = index);
            switch (index) {
              case 0:
                context.go('/home');
                break;
              case 1:
                context.go('/events');
                break;
              case 2:
                context.go('/bookings');
                break;
              case 3:
                context.go('/profile');
                break;
            }
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home),
              label: 'الرئيسية',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event),
              label: 'الفعاليات',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmark_outline),
              selectedIcon: Icon(Icons.bookmark),
              label: 'حجوزاتي',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline),
              selectedIcon: Icon(Icons.person),
              label: 'حسابي',
            ),
          ],
        ),
      ),
    );
  }
}
