/// Riverpod-backed GoRouter configuration with Splash, 3-card Onboarding, and
/// 4-tab StatefulShellRoute (Home, Journey, Cards, Profile) using NoorTheme.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/cards/cards_screen.dart';
import '../features/home/home_redesign_preview.dart';
import '../features/home/home_screen.dart';
import '../features/home/quick_day_screen.dart';
import '../features/journey/journey_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/onboarding/splash_screen.dart';
import '../features/profile/profile_screen.dart';
import '../features/reports/reports_screen.dart';
import '../theme/noor_theme_barrel.dart';
import 'providers.dart';

/// Named route paths for Halal Reminders.
abstract final class AppRoutes {
  static const String splash = '/splash';
  static const String onboarding = '/onboarding';
  static const String home = '/home';
  static const String journey = '/journey';
  static const String reports = '/reports';
  static const String cards = '/cards';
  static const String profile = '/profile';
  static const String preview = '/preview';
  static const String quickDay = '/quick-day';
}

class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(Ref ref) {
    ref.listen<bool>(splashCompletedProvider, (_, __) => notifyListeners());
    ref.listen<bool>(onboardingCompletedProvider, (_, __) => notifyListeners());
  }
}

/// Provides the application [GoRouter] driven by Riverpod state.
final goRouterProvider = Provider<GoRouter>((ref) {
  final refreshNotifier = _RouterRefreshNotifier(ref);
  ref.onDispose(refreshNotifier.dispose);

  return GoRouter(
    initialLocation: AppRoutes.splash,
    refreshListenable: refreshNotifier,
    redirect: (context, state) {
      final splashDone = ref.read(splashCompletedProvider);
      final onboardingDone = ref.read(onboardingCompletedProvider);
      final location = state.matchedLocation;

      if (!splashDone) {
        return location == AppRoutes.splash ? null : AppRoutes.splash;
      }
      if (!onboardingDone) {
        return location == AppRoutes.onboarding ? null : AppRoutes.onboarding;
      }
      if (location == AppRoutes.splash || location == AppRoutes.onboarding) {
        return AppRoutes.home;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const SplashScreen(),
        ),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const OnboardingScreen(),
        ),
      ),
      StatefulShellRoute(
        navigatorContainerBuilder: (context, navigationShell, children) {
          return _AnimatedTabBranchContainer(
            currentIndex: navigationShell.currentIndex,
            children: children,
          );
        },
        builder: (context, state, navigationShell) {
          return _NoorShellScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.home,
                pageBuilder: (context, state) => _buildTransitionPage(
                  state: state,
                  child: const HomeScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.journey,
                pageBuilder: (context, state) => _buildTransitionPage(
                  state: state,
                  child: JourneyScreen(
                    initialHabitId: state.uri.queryParameters['habit'],
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.reports,
                pageBuilder: (context, state) => _buildTransitionPage(
                  state: state,
                  child: const ReportsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.cards,
                pageBuilder: (context, state) => _buildTransitionPage(
                  state: state,
                  child: const CardsScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.profile,
                pageBuilder: (context, state) => _buildTransitionPage(
                  state: state,
                  child: const ProfileScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.preview,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: const HomeRedesignPreview(),
        ),
      ),
      GoRoute(
        path: AppRoutes.quickDay,
        pageBuilder: (context, state) => _buildTransitionPage(
          state: state,
          child: QuickDayScreen(
            prayerDayKey: state.uri.queryParameters['day'],
          ),
        ),
      ),
    ],
  );
});

CustomTransitionPage<void> _buildTransitionPage({
  required GoRouterState state,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 220),
    reverseTransitionDuration: const Duration(milliseconds: 180),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.04, 0),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

class _AnimatedTabBranchContainer extends StatefulWidget {
  const _AnimatedTabBranchContainer({
    required this.currentIndex,
    required this.children,
  });

  final int currentIndex;
  final List<Widget> children;

  @override
  State<_AnimatedTabBranchContainer> createState() =>
      _AnimatedTabBranchContainerState();
}

class _AnimatedTabBranchContainerState extends State<_AnimatedTabBranchContainer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
    value: 1.0,
  );

  late final Animation<double> _fade = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  late final Animation<Offset> _slide = Tween<Offset>(
    begin: const Offset(0.025, 0),
    end: Offset.zero,
  ).animate(_fade);

  @override
  void didUpdateWidget(covariant _AnimatedTabBranchContainer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.currentIndex != widget.currentIndex) {
      _controller.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: IndexedStack(
          index: widget.currentIndex,
          children: widget.children,
        ),
      ),
    );
  }
}

class _NoorShellScaffold extends StatelessWidget {
  const _NoorShellScaffold({required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _tabs = [
    ('Home', Icons.home_rounded),
    ('Sunnah', Icons.auto_awesome_rounded),
    ('Reports', Icons.bar_chart_rounded),
    ('Cards', Icons.style_rounded),
    ('Profile', Icons.person_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: NoorColors.surfaceCanvas,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment(0.0, 0.38),
            colors: [
              Color(0xFFE4F2C4),
              Color(0xFFF3F7E6),
              NoorColors.surfaceCanvas,
            ],
          ),
        ),
        child: navigationShell,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            NoorSpacing.s16,
            NoorSpacing.s4,
            NoorSpacing.s16,
            NoorSpacing.s12,
          ),
          child: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: NoorColors.surfaceInverse,
              borderRadius: NoorRadii.pill,
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1F1B2118),
                  blurRadius: 16,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: _PillTabButton(
                      label: _tabs[i].$1,
                      icon: _tabs[i].$2,
                      selected: navigationShell.currentIndex == i,
                      onTap: () => navigationShell.goBranch(
                        i,
                        initialLocation: i == navigationShell.currentIndex,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PillTabButton extends StatelessWidget {
  const _PillTabButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return NoorPressScale(
      child: InkWell(
        borderRadius: NoorRadii.pill,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.symmetric(
            horizontal: NoorSpacing.s4,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: selected ? NoorColors.navigationActive : Colors.transparent,
            borderRadius: NoorRadii.pill,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: selected
                    ? NoorColors.textOnActive
                    : NoorColors.textInverseMuted,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: NoorTypography.labelTab.copyWith(
                  fontSize: 11,
                  color: selected
                      ? NoorColors.textOnActive
                      : NoorColors.textInverseMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
