import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/know_brand_widgets.dart';
import '../../../core/widgets/know_components.dart';
import '../../../core/widgets/know_motion.dart';
import '../../app_state/app_controller.dart';
import '../domain/collectibles_catalog.dart';

/// Dedicated Collection Gallery for Chapter Crests, Avatar Frames,
/// and Unlockable Chapter Accent Themes across all 10 Chapters.
class CollectionScreen extends ConsumerStatefulWidget {
  const CollectionScreen({super.key});

  @override
  ConsumerState<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends ConsumerState<CollectionScreen> {
  CollectibleKind? _kindFilter;
  bool _onlyOwned = false;
  int? _chapterFilter;

  @override
  Widget build(BuildContext context) {
    final c = context.kc;
    final theme = Theme.of(context);
    final state = ref.watch(appControllerProvider);
    final ctrl = ref.read(appControllerProvider.notifier);

    final all = CollectiblesCatalog.allItems;
    final ownedCount = all
        .where((item) => CollectiblesCatalog.isUnlocked(
              item: item,
              highestChapterReached: state.highestUnlockedChapter,
              streakDays: state.streakDays,
              sessionsCompleted: state.sessionsCompleted,
            ))
        .length;

    final filtered = all.where((item) {
      if (_kindFilter != null && item.kind != _kindFilter) return false;
      if (_chapterFilter != null && item.chapterIndex != _chapterFilter) {
        return false;
      }
      final unlocked = CollectiblesCatalog.isUnlocked(
        item: item,
        highestChapterReached: state.highestUnlockedChapter,
        streakDays: state.streakDays,
        sessionsCompleted: state.sessionsCompleted,
      );
      if (_onlyOwned && !unlocked) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Collectibles & Themes'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            KnowSurfaceCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  KnowAvatar(
                    config: state.avatarConfig,
                    displayName: state.userName ?? 'Explorer',
                    photoBase64: state.activePhotoBase64,
                    size: 56,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$ownedCount / ${all.length} Collected',
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: 4),
                        KnowAnimatedProgressBar(
                          value: (ownedCount / all.length).clamp(0.0, 1.0),
                          height: 7,
                          backgroundColor: c.surfaceSubtle,
                          color: c.primary,
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Active Theme: ${CollectiblesCatalog.byId(state.equippedThemeId)?.name ?? 'Default KnowIQ'}',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('All'),
                  selected: _kindFilter == null,
                  onSelected: (_) => setState(() => _kindFilter = null),
                ),
                ChoiceChip(
                  label: const Text('Frames'),
                  selected: _kindFilter == CollectibleKind.avatarFrame,
                  onSelected: (_) => setState(
                      () => _kindFilter = CollectibleKind.avatarFrame),
                ),
                ChoiceChip(
                  label: const Text('Crests'),
                  selected: _kindFilter == CollectibleKind.crest,
                  onSelected: (_) =>
                      setState(() => _kindFilter = CollectibleKind.crest),
                ),
                ChoiceChip(
                  label: const Text('Themes'),
                  selected: _kindFilter == CollectibleKind.theme,
                  onSelected: (_) =>
                      setState(() => _kindFilter = CollectibleKind.theme),
                ),
                FilterChip(
                  label: const Text('Owned Only'),
                  selected: _onlyOwned,
                  onSelected: (v) => setState(() => _onlyOwned = v),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  ChoiceChip(
                    label: const Text('All Chapters'),
                    selected: _chapterFilter == null,
                    onSelected: (_) => setState(() => _chapterFilter = null),
                  ),
                  for (var ch = 1; ch <= 10; ch++) ...[
                    const SizedBox(width: 6),
                    ChoiceChip(
                      label: Text('Ch.$ch'),
                      selected: _chapterFilter == ch,
                      onSelected: (_) => setState(() => _chapterFilter = ch),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 14),
            for (final item in filtered) ...[
              Builder(builder: (_) {
                final unlocked = CollectiblesCatalog.isUnlocked(
                  item: item,
                  highestChapterReached: state.highestUnlockedChapter,
                  streakDays: state.streakDays,
                  sessionsCompleted: state.sessionsCompleted,
                );
                final isEquippedFrame = item.kind == CollectibleKind.avatarFrame &&
                    item.frameIndex != null &&
                    (state.avatarConfig.photoTintIndex %
                            KnowAvatarConfig.frameSpecs.length) ==
                        item.frameIndex;
                final isEquippedTheme = item.kind == CollectibleKind.theme &&
                    state.equippedThemeId == item.id;
                final isEquipped = isEquippedFrame || isEquippedTheme;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: KnowSurfaceCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: unlocked
                                ? item.accentColor.withValues(alpha: 0.16)
                                : c.surfaceSubtle,
                            border: Border.all(
                              color: unlocked ? item.accentColor : c.border,
                            ),
                          ),
                          child: Icon(
                            unlocked ? item.icon : Icons.lock_outline_rounded,
                            color: unlocked ? item.accentColor : c.textSecondary,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 7, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: item.rarity.color
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      item.rarity.label,
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        color: item.rarity.color,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                unlocked
                                    ? item.description
                                    : item.unlockRequirement,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: c.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (!unlocked)
                          const Icon(Icons.lock_outline_rounded, size: 18)
                        else if (item.kind == CollectibleKind.avatarFrame &&
                            item.frameIndex != null)
                          FilledButton.tonal(
                            onPressed: isEquippedFrame
                                ? null
                                : () => ctrl.selectAvatarFrame(item.frameIndex!),
                            child: Text(isEquipped ? 'Equipped' : 'Equip'),
                          )
                        else if (item.kind == CollectibleKind.theme)
                          FilledButton.tonal(
                            onPressed: () => ctrl.selectTheme(
                                isEquippedTheme ? '' : item.id),
                            child: Text(isEquippedTheme ? 'Unequip' : 'Equip'),
                          )
                        else
                          Icon(Icons.verified_rounded, color: c.emerald),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ],
        ),
      ),
    );
  }
}
