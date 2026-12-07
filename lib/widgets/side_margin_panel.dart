import 'package:flutter/material.dart';
import '../models/qiraat_models.dart';
import '../theme/app_theme.dart';

/// Interactive Side Margin (الهامش الجانبي) displaying Qira'at differences
/// synchronized with the Mushaf page and active Rawi.
class SideMarginPanel extends StatelessWidget {
  final SurahPageData surah;
  final List<QiraatDifference> visibleDifferences;
  final String activeRawiId;
  final String baselineRawiId;
  final String? selectedDifferenceId;
  final DifferenceCategory? categoryFilter;
  final bool onlyDifferingFromBaseline;
  final List<Rawi> allRawis;
  final ValueChanged<DifferenceCategory?> onCategoryFilterChanged;
  final ValueChanged<bool> onOnlyDifferingChanged;
  final ValueChanged<String> onSelectDifference;
  final ValueChanged<String> onSwitchRawi;
  final ValueChanged<ReadingVariant> onPlayAudioPreview;
  final VoidCallback? onClosePanel;
  final bool isCompact;

  const SideMarginPanel({
    super.key,
    required this.surah,
    required this.visibleDifferences,
    required this.activeRawiId,
    required this.baselineRawiId,
    required this.selectedDifferenceId,
    required this.categoryFilter,
    required this.onlyDifferingFromBaseline,
    required this.allRawis,
    required this.onCategoryFilterChanged,
    required this.onOnlyDifferingChanged,
    required this.onSelectDifference,
    required this.onSwitchRawi,
    required this.onPlayAudioPreview,
    this.onClosePanel,
    this.isCompact = false,
  });

  String _rawiName(String rawiId) {
    for (final rawi in allRawis) {
      if (rawi.id == rawiId) return rawi.shortName;
    }
    return rawiId;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final marginBg = isDark
        ? AppColors.darkMarginSurface
        : AppColors.lightMarginSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    return Container(
      decoration: BoxDecoration(
        color: marginBg,
        border: Border(
          right: BorderSide(color: border),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Side Margin Header
          Container(
            padding: EdgeInsets.fromLTRB(
              14,
              isCompact ? 10 : 14,
              14,
              10,
            ),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkMushafSurface
                  : AppColors.lightMushafSurface,
              border: Border(bottom: BorderSide(color: border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.menu_book_outlined,
                      size: 18,
                      color: isDark ? AppColors.gold : AppColors.emerald,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'هامش القراءات',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${visibleDifferences.length} مواضع',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.goldSoft
                              : AppColors.emerald,
                        ),
                      ),
                    ),
                    if (onClosePanel != null) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        onPressed: onClosePanel,
                        icon: const Icon(Icons.close, size: 18),
                        visualDensity: VisualDensity.compact,
                        tooltip: 'طي الهامش',
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 8),
                // Category filter chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _FilterPill(
                        label: 'الكل',
                        selected: categoryFilter == null,
                        color: AppColors.emerald,
                        onTap: () => onCategoryFilterChanged(null),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        label: 'الفرش',
                        selected: categoryFilter == DifferenceCategory.farsh,
                        color: AppColors.farshColor,
                        onTap: () => onCategoryFilterChanged(
                          DifferenceCategory.farsh,
                        ),
                      ),
                      const SizedBox(width: 6),
                      _FilterPill(
                        label: 'الأصول',
                        selected: categoryFilter == DifferenceCategory.usul,
                        color: AppColors.usulColor,
                        onTap: () => onCategoryFilterChanged(
                          DifferenceCategory.usul,
                        ),
                      ),
                      const SizedBox(width: 6),
                      FilterChip(
                        label: Text(
                          'مخالف لـ ${_rawiName(baselineRawiId)} فقط',
                          style: const TextStyle(fontSize: 11),
                        ),
                        selected: onlyDifferingFromBaseline,
                        visualDensity: VisualDensity.compact,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onSelected: onOnlyDifferingChanged,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Margin Cards List
          Expanded(
            child: visibleDifferences.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.auto_stories_outlined,
                            size: 36,
                            color: muted,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            onlyDifferingFromBaseline
                                ? 'لا توجد خلافات بين القراءة الحالية و${_rawiName(baselineRawiId)} وفق الفلتر المختار.'
                                : 'لا توجد مواضع خلاف مطابقة للفلتر في هذه الصفحة.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 13, color: muted),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: visibleDifferences.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final diff = visibleDifferences[index];
                      return _MarginDifferenceCard(
                        difference: diff,
                        activeRawiId: activeRawiId,
                        baselineRawiId: baselineRawiId,
                        isSelected: diff.id == selectedDifferenceId,
                        allRawis: allRawis,
                        onTapCard: () => onSelectDifference(diff.id),
                        onSwitchRawi: onSwitchRawi,
                        onPlayAudio: onPlayAudioPreview,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _FilterPill extends StatelessWidget {
  final String label;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  const _FilterPill({
    required this.label,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: isDark ? 0.28 : 0.14)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? color
                : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.bold : FontWeight.w500,
            color: selected
                ? (isDark ? Colors.white : color)
                : (isDark ? AppColors.darkMutedText : AppColors.lightMutedText),
          ),
        ),
      ),
    );
  }
}

class _MarginDifferenceCard extends StatefulWidget {
  final QiraatDifference difference;
  final String activeRawiId;
  final String baselineRawiId;
  final bool isSelected;
  final List<Rawi> allRawis;
  final VoidCallback onTapCard;
  final ValueChanged<String> onSwitchRawi;
  final ValueChanged<ReadingVariant> onPlayAudio;

  const _MarginDifferenceCard({
    required this.difference,
    required this.activeRawiId,
    required this.baselineRawiId,
    required this.isSelected,
    required this.allRawis,
    required this.onTapCard,
    required this.onSwitchRawi,
    required this.onPlayAudio,
  });

  @override
  State<_MarginDifferenceCard> createState() => _MarginDifferenceCardState();
}

class _MarginDifferenceCardState extends State<_MarginDifferenceCard> {
  bool _showDetails = false;

  Rawi? _findRawi(String id) {
    for (final r in widget.allRawis) {
      if (r.id == id) return r;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final accent = widget.difference.category.accentColor();
    final differsFromBase = widget.difference.differsBetween(
      widget.activeRawiId,
      widget.baselineRawiId,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: widget.isSelected ? accent : border,
          width: widget.isSelected ? 1.8 : 1,
        ),
        boxShadow: widget.isSelected
            ? [
                BoxShadow(
                  color: accent.withValues(alpha: 0.14),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: widget.onTapCard,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Card top header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: widget.difference.category.backgroundColor(isDark),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.difference.category.shortLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : accent,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'آية ${widget.difference.ayahNumber}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? AppColors.goldSoft : const Color(0xFF7B5714),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (differsFromBase)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emerald.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'موضع خلاف',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isDark
                              ? AppColors.goldSoft
                              : AppColors.emerald,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Reference Word & Usul topic
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Text(
                      widget.difference.referenceWord,
                      style: const TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                        height: 1.5,
                      ),
                    ),
                  ),
                  if (widget.difference.usulTopic != null)
                    Text(
                      widget.difference.usulTopic!,
                      style: TextStyle(
                        fontSize: 11,
                        color: muted,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 8),

              // Variants list
              ...widget.difference.variants.map((variant) {
                final isCurrent = variant.includesRawi(widget.activeRawiId);
                final isBaseline = variant.includesRawi(widget.baselineRawiId);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isCurrent
                        ? AppColors.emerald.withValues(
                            alpha: isDark ? 0.2 : 0.08,
                          )
                        : (isDark
                            ? AppColors.darkMushafSurface
                            : AppColors.lightBackground.withValues(alpha: 0.7)),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isCurrent
                          ? AppColors.emerald
                          : border.withValues(alpha: 0.8),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  variant.readingText,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: isCurrent
                                        ? (isDark
                                            ? AppColors.goldSoft
                                            : AppColors.emerald)
                                        : null,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  variant.ruleTitle,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => widget.onPlayAudio(variant),
                            icon: const Icon(Icons.volume_up_outlined, size: 18),
                            visualDensity: VisualDensity.compact,
                            tooltip: 'معاينة صوتية للوجه',
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        variant.ramzSummary,
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                      if (isCurrent || isBaseline) ...[
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 6,
                          runSpacing: 4,
                          children: [
                            if (isCurrent)
                              const _MiniBadge(
                                text: 'القراءة النشطة',
                                color: AppColors.emerald,
                              ),
                            if (isBaseline &&
                                widget.activeRawiId != widget.baselineRawiId)
                              const _MiniBadge(
                                text: 'قراءة المقارنة',
                                color: AppColors.gold,
                              ),
                          ],
                        ),
                      ],
                      // Quick Rawi Jump Pills (when card is selected or expanded)
                      if (widget.isSelected || _showDetails) ...[
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 5,
                          runSpacing: 5,
                          children: variant.rawiIds.take(8).map((rawiId) {
                            final rawi = _findRawi(rawiId);
                            if (rawi == null) return const SizedBox.shrink();
                            final active = rawiId == widget.activeRawiId;
                            return InkWell(
                              borderRadius: BorderRadius.circular(8),
                              onTap: () => widget.onSwitchRawi(rawiId),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.emerald
                                      : (isDark
                                          ? AppColors.darkCard
                                          : Colors.white),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: active ? AppColors.emerald : border,
                                  ),
                                ),
                                child: Text(
                                  rawi.shortName,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: active ? Colors.white : null,
                                    fontWeight: active
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ],
                  ),
                );
              }),

              // Matn & Tawjih toggle
              InkWell(
                onTap: () => setState(() => _showDetails = !_showDetails),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(
                        _showDetails
                            ? Icons.keyboard_arrow_up
                            : Icons.keyboard_arrow_down,
                        size: 16,
                        color: muted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          _showDetails
                              ? 'إخفاء الشاهد والتوجيه'
                              : 'عرض الشاهد من الشاطبية/الدرة والانتقال السريع',
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11.5,
                            color: isDark
                                ? AppColors.goldSoft
                                : AppColors.emerald,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_showDetails) ...[
                const SizedBox(height: 6),
                if (widget.difference.matnReference != null)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.difference.matnReference!,
                      style: const TextStyle(fontSize: 12, height: 1.5),
                    ),
                  ),
                const SizedBox(height: 6),
                ...widget.difference.variants.map(
                  (v) => Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '• ${v.readingText}: ${v.notes}',
                      style: TextStyle(fontSize: 12, color: muted, height: 1.45),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String text;
  final Color color;

  const _MiniBadge({required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
