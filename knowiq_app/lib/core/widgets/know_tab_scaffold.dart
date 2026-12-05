import 'package:flutter/material.dart';
import '../constants/brand_tokens.dart';
import '../../features/cognitive_engine/domain/curriculum_catalog.dart';
import 'chapter_era_background.dart';
import 'know_components.dart';
import 'know_motion.dart';

/// Shared tab page shell that gives Growth, Friends, and Me the exact same
/// scenic [ChapterEraBackground], parallax scroll feel, responsive
/// [KnowLayout.pagePadding], and [BrandTokens.maxDesktopContentWidth] framing
/// as the Home tab.
class KnowEraTabScaffold extends StatefulWidget {
  final int sessionsCompleted;
  final bool isDark;
  final List<Widget> Function(
    BuildContext context,
    double width,
    bool twoCol,
    ChapterThemeSpec chapter,
    Color unitAccent,
  ) childrenBuilder;

  const KnowEraTabScaffold({
    super.key,
    required this.sessionsCompleted,
    required this.isDark,
    required this.childrenBuilder,
  });

  @override
  State<KnowEraTabScaffold> createState() => _KnowEraTabScaffoldState();
}

class _KnowEraTabScaffoldState extends State<KnowEraTabScaffold> {
  late final ScrollController _scrollCtrl;
  final ValueNotifier<double> _scrollPx = ValueNotifier<double>(0.0);

  @override
  void initState() {
    super.initState();
    _scrollCtrl = ScrollController()
      ..addListener(() {
        if (_scrollCtrl.hasClients) _scrollPx.value = _scrollCtrl.offset;
      });
  }

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _scrollPx.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final unlockedChapter = ((widget.sessionsCompleted ~/ 100) + 1)
        .clamp(1, CurriculumCatalog.chaptersCount);
    final unlockedUnitInCurrent = (((widget.sessionsCompleted % 100) ~/ 10) + 1)
        .clamp(1, CurriculumCatalog.unitsPerChapter);
    final chapter = CurriculumCatalog.chapterAt(unlockedChapter);
    final unitAccent =
        CurriculumCatalog.unitAccent(chapter, unlockedUnitInCurrent);

    return ChapterEraBackground(
      chapter: chapter,
      unitIndex: unlockedUnitInCurrent,
      scrollOffset: _scrollPx,
      isDark: widget.isDark,
      child: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final pad = KnowLayout.pagePadding(w);
            final twoCol = w >= 860;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: BrandTokens.maxDesktopContentWidth,
                ),
                child: ListView(
                  controller: _scrollCtrl,
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: EdgeInsets.all(pad),
                  children: widget.childrenBuilder(
                    context,
                    w,
                    twoCol,
                    chapter,
                    unitAccent,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Era-themed gradient hero header matching HomeScreen's unit banner style.
class KnowEraHeroBanner extends StatelessWidget {
  final Color unitAccent;
  final String eyebrow;
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? trailing;

  const KnowEraHeroBanner({
    super.key,
    required this.unitAccent,
    required this.eyebrow,
    required this.title,
    this.subtitle,
    required this.icon,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return KnowEntrance(
      delayMs: 0,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [unitAccent, const Color(0xFF1E0B5C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.14),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      eyebrow,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10.5,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    title,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 3),
                    Text(
                      subtitle!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing!,
            ],
          ],
        ),
      ),
    );
  }
}
