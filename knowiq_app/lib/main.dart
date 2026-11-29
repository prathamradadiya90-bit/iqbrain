import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/constants/brand_tokens.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/know_components.dart';
import 'features/app_state/app_controller.dart';
import 'features/growth/presentation/growth_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/monetization/domain/ad_policy_guard.dart';
import 'features/onboarding/presentation/age_gate_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/train/presentation/train_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // MobileAds is NEVER initialized here — runs strictly after Neutral Age Gate & UMP Consent.
  runApp(const ProviderScope(child: KnowIQApp()));
}

class KnowIQApp extends ConsumerWidget {
  const KnowIQApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);

    return MaterialApp(
      title: 'KnowIQ?',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(
        brightness: Brightness.light,
        comfortMode: state.comfortMode,
      ),
      darkTheme: AppTheme.build(
        brightness: Brightness.dark,
        comfortMode: state.comfortMode,
      ),
      themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
      home: _RootRouter(state: state),
    );
  }
}

class _RootRouter extends StatelessWidget {
  final AppState state;
  const _RootRouter({required this.state});

  @override
  Widget build(BuildContext context) {
    if (!state.isHydrated) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: const Padding(
                padding: EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    KnowSkeletonBox(height: 56, width: 56, radius: 16),
                    SizedBox(height: 18),
                    KnowSkeletonBox(height: 28, width: 220),
                    SizedBox(height: 12),
                    KnowSkeletonBox(height: 140),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }
    if (state.ageBand == AgeBand.unknown) {
      return const AgeGateScreen();
    }
    if (!state.hasCompletedBaseline) {
      return const BaselineIntroAndResultScreen();
    }
    return const MainTabShell();
  }
}

class MainTabShell extends ConsumerStatefulWidget {
  const MainTabShell({super.key});

  @override
  ConsumerState<MainTabShell> createState() => _MainTabShellState();
}

class _MainTabShellState extends ConsumerState<MainTabShell> {
  int _tabIndex = 0;

  static const _destinations = [
    (
      label: 'Home',
      icon: Icons.home_outlined,
      activeIcon: Icons.home_rounded,
    ),
    (
      label: 'Skills',
      icon: Icons.grid_view_outlined,
      activeIcon: Icons.grid_view_rounded,
    ),
    (
      label: 'Progress',
      icon: Icons.show_chart_outlined,
      activeIcon: Icons.show_chart_rounded,
    ),
    (
      label: 'Settings',
      icon: Icons.settings_outlined,
      activeIcon: Icons.settings_rounded,
    ),
  ];

  static const _screens = [
    HomeScreen(),
    TrainScreen(),
    GrowthScreen(),
    ProfileScreen(),
  ];

  void _selectTab(int idx) {
    if (_tabIndex == idx) return;
    HapticFeedback.selectionClick();
    setState(() => _tabIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final controller = ref.read(appControllerProvider.notifier);
    final reduceMotion = MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isCompact = KnowLayout.isCompact(width);
        final isExpanded = KnowLayout.isExpanded(width);

        final bodyContent = AnimatedSwitcher(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 200),
          switchInCurve: Curves.easeOutCubic,
          child: KeyedSubtree(
            key: ValueKey(_tabIndex),
            child: _screens[_tabIndex],
          ),
        );

        if (isCompact) {
          return Scaffold(
            body: bodyContent,
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                color: c.surface,
                border: Border(top: BorderSide(color: c.border)),
              ),
              child: SafeArea(
                top: false,
                child: NavigationBar(
                  height: 64,
                  selectedIndex: _tabIndex,
                  onDestinationSelected: _selectTab,
                  destinations: [
                    for (final d in _destinations)
                      NavigationDestination(
                        icon: Icon(d.icon),
                        selectedIcon: Icon(d.activeIcon),
                        label: d.label,
                      ),
                  ],
                ),
              ),
            ),
          );
        }

        // Tablet (640-1023px) NavigationRail & Desktop (1024px+) Sidebar
        return Scaffold(
          body: Row(
            children: [
              if (isExpanded)
                _DesktopSidebar(
                  selectedIndex: _tabIndex,
                  destinations: _destinations,
                  onSelect: _selectTab,
                  state: state,
                  onToggleTheme: () => controller.toggleDarkMode(!state.darkMode),
                )
              else
                Container(
                  decoration: BoxDecoration(
                    color: c.surface,
                    border: Border(right: BorderSide(color: c.border)),
                  ),
                  child: SafeArea(
                    child: NavigationRail(
                      selectedIndex: _tabIndex,
                      onDestinationSelected: _selectTab,
                      labelType: NavigationRailLabelType.all,
                      backgroundColor: Colors.transparent,
                      indicatorColor: c.primarySoft,
                      leading: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.asset(
                            BrandTokens.primaryLogoAsset,
                            width: 36,
                            height: 36,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) =>
                                Icon(Icons.psychology_rounded, color: c.primary),
                          ),
                        ),
                      ),
                      destinations: [
                        for (final d in _destinations)
                          NavigationRailDestination(
                            icon: Icon(d.icon),
                            selectedIcon: Icon(d.activeIcon),
                            label: Text(d.label),
                          ),
                      ],
                    ),
                  ),
                ),
              Expanded(child: bodyContent),
            ],
          ),
        );
      },
    );
  }
}

class _DesktopSidebar extends StatelessWidget {
  final int selectedIndex;
  final List<({String label, IconData icon, IconData activeIcon})> destinations;
  final ValueChanged<int> onSelect;
  final AppState state;
  final VoidCallback onToggleTheme;

  const _DesktopSidebar({
    required this.selectedIndex,
    required this.destinations,
    required this.onSelect,
    required this.state,
    required this.onToggleTheme,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);

    return Container(
      width: 248,
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(right: BorderSide(color: c.border)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.asset(
                      state.useAlternateIcon
                          ? BrandTokens.altLogoAsset
                          : BrandTokens.primaryLogoAsset,
                      width: 38,
                      height: 38,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) =>
                          Icon(Icons.psychology_rounded, color: c.primary),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('KnowIQ?', style: theme.textTheme.titleMedium),
                        Text(
                          state.ageBand.label,
                          style: theme.textTheme.bodyMedium
                              ?.copyWith(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              for (var i = 0; i < destinations.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: KnowInteractiveSurface(
                    onTap: () => onSelect(i),
                    color: selectedIndex == i ? c.primarySoft : Colors.transparent,
                    hoverColor: c.surfaceSubtle,
                    border: Border.all(
                      color: selectedIndex == i
                          ? c.primary.withValues(alpha: 0.35)
                          : Colors.transparent,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 11,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          selectedIndex == i
                              ? destinations[i].activeIcon
                              : destinations[i].icon,
                          size: 20,
                          color: selectedIndex == i
                              ? c.primary
                              : c.textSecondary,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          destinations[i].label,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: selectedIndex == i
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: selectedIndex == i
                                ? c.primary
                                : c.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.surfaceSubtle,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: c.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        alignment: WrapAlignment.spaceBetween,
                        children: [
                          Text(
                            '${state.streakDays}d streak',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: c.amber,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            '${state.totalXp} pts',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: c.primary,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(8),
                      onTap: onToggleTheme,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Icon(
                              state.darkMode
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              size: 18,
                              color: c.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              state.darkMode ? 'Light mode' : 'Dark mode',
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(fontSize: 14.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
