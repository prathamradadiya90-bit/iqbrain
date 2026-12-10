import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/l10n/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/sound_fx_service.dart';
import 'core/widgets/know_brand_widgets.dart';
import 'core/widgets/know_components.dart';
import 'core/widgets/know_motion.dart';
import 'features/app_state/app_controller.dart';
import 'features/friends/presentation/friends_screen.dart';
import 'features/gamification/domain/collectibles_catalog.dart';
import 'features/growth/presentation/growth_screen.dart';
import 'features/home/presentation/home_screen.dart';
import 'features/onboarding/presentation/age_gate_screen.dart';
import 'features/profile/presentation/profile_screen.dart';
import 'features/session/presentation/question_canvas_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  // Disable runtime CDN font fetching for offline & child-privacy safety.
  GoogleFonts.config.allowRuntimeFetching = false;
  // MobileAds is NEVER initialized here — runs strictly after Neutral Age Gate & UMP Consent.
  runApp(const ProviderScope(child: KnowIQApp()));
}

class KnowIQApp extends ConsumerWidget {
  const KnowIQApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(appControllerProvider);
    SoundFxService.hapticsEnabled = state.hapticsEnabled;

    final activeAccent =
        CollectiblesCatalog.byId(state.equippedThemeId)?.accentColor;

    return MaterialApp(
      title: 'KnowIQ?',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const KnowBouncingScrollBehavior(),
      theme: AppTheme.build(
        brightness: Brightness.light,
        comfortMode: state.comfortMode,
        highContrast: state.highContrast,
        ageTier: state.ageTier,
        languageCode: state.interfaceLang,
        accentOverride: activeAccent,
      ),
      darkTheme: AppTheme.build(
        brightness: Brightness.dark,
        comfortMode: state.comfortMode,
        highContrast: state.highContrast,
        ageTier: state.ageTier,
        languageCode: state.interfaceLang,
        accentOverride: activeAccent,
      ),
      themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
      builder: (ctx, child) {
        final mq = MediaQuery.of(ctx);
        final baseScale = mq.textScaler.scale(1.0);
        final effectiveScaler = state.comfortMode
            ? TextScaler.linear((baseScale * 1.18).clamp(1.18, 1.5))
            : mq.textScaler;
        return Directionality(
          textDirection: AppStrings.isRtl(state.interfaceLang)
              ? TextDirection.rtl
              : TextDirection.ltr,
          child: MediaQuery(
            data: mq.copyWith(
              textScaler: effectiveScaler,
              disableAnimations: state.reducedMotion || mq.disableAnimations,
            ),
            child: child ?? const SizedBox.shrink(),
          ),
        );
      },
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
                    KnowLogo(size: 56, variant: KnowLogoVariant.iconOnly),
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
    if (!state.hasCompletedOnboarding) {
      return const AgeGateScreen();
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _launchPendingPlacementQuizIfNeeded();
    });
  }

  void _launchPendingPlacementQuizIfNeeded() {
    if (!mounted) return;
    final state = ref.read(appControllerProvider);
    if (!state.pendingPlacementQuiz) return;
    ref.read(appControllerProvider.notifier).setPendingPlacementQuiz(false);
    final items = ref.read(itemRepositoryProvider).buildPlacementQuiz(
          sessionSeed: DateTime.now().millisecondsSinceEpoch,
        );
    Navigator.of(context).push(
      KnowPageRoute(
        builder: (_) => QuestionCanvasScreen(
          items: items,
          isBaseline: true,
          countsAsTry: false,
          sessionTitle: 'Multi-Domain Practice Check (9 Domains)',
          untimed: true,
        ),
      ),
    );
  }

  static const _screens = [
    HomeScreen(),
    GrowthScreen(),
    FriendsScreen(),
    ProfileScreen(),
  ];

  List<({String label, IconData icon, IconData activeIcon})> _destinationsFor(
      String lang) => [
        (
          label: AppStrings.navHome(lang),
          icon: Icons.home_outlined,
          activeIcon: Icons.home_rounded,
        ),
        (
          label: AppStrings.navGrowth(lang),
          icon: Icons.show_chart_outlined,
          activeIcon: Icons.show_chart_rounded,
        ),
        (
          label: AppStrings.navFriends(lang),
          icon: Icons.group_outlined,
          activeIcon: Icons.group_rounded,
        ),
        (
          label: AppStrings.navMe(lang),
          icon: Icons.person_outline_rounded,
          activeIcon: Icons.person_rounded,
        ),
      ];

  void _selectTab(int idx) {
    if (_tabIndex == idx) return;
    if (ref.read(appControllerProvider).hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
    setState(() => _tabIndex = idx);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final state = ref.watch(appControllerProvider);
    final controller = ref.read(appControllerProvider.notifier);
    final destinations = _destinationsFor(state.interfaceLang);
    final reduceMotion =
        state.reducedMotion || (MediaQuery.maybeOf(context)?.disableAnimations ?? false);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isCompact = KnowLayout.isCompact(width);
        final isExpanded = KnowLayout.isExpanded(width);

        final bodyContent = AnimatedSwitcher(
          duration:
              reduceMotion ? Duration.zero : const Duration(milliseconds: 190),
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
                    for (final d in destinations)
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

        return Scaffold(
          body: Row(
            children: [
              if (isExpanded)
                _DesktopSidebar(
                  selectedIndex: _tabIndex,
                  destinations: destinations,
                  onSelect: _selectTab,
                  state: state,
                  onToggleTheme: () =>
                      controller.toggleDarkMode(!state.darkMode),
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
                      leading: const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: KnowLogo(
                          size: 36,
                          variant: KnowLogoVariant.iconOnly,
                        ),
                      ),
                      destinations: [
                        for (final d in destinations)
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
              const KnowLogo(size: 34, variant: KnowLogoVariant.compact),
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  state.ageTier.title,
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                ),
              ),
              const SizedBox(height: 20),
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
                            fontSize: 15,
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${state.streakDays}d streak',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: c.coral,
                            fontSize: 13.5,
                          ),
                        ),
                        Text(
                          '${state.totalXp} XP',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: c.primary,
                            fontSize: 13.5,
                          ),
                        ),
                      ],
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
                              style: theme.textTheme.bodyMedium,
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
