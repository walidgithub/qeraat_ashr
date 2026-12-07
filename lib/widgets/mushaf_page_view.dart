import 'package:flutter/material.dart';
import '../models/qiraat_models.dart';
import '../theme/app_theme.dart';

/// Renders a Mushaf page with clickable highlighted Qira'at words
/// dynamically adapted to [activeRawiId].
class MushafPageView extends StatelessWidget {
  final SurahPageData surah;
  final String activeRawiId;
  final String baselineRawiId;
  final String? selectedDifferenceId;
  final DifferenceCategory? categoryFilter;
  final bool onlyDifferingFromBaseline;
  final double fontSize;
  final ValueChanged<String> onSelectDifference;

  const MushafPageView({
    super.key,
    required this.surah,
    required this.activeRawiId,
    required this.baselineRawiId,
    required this.selectedDifferenceId,
    required this.categoryFilter,
    required this.onlyDifferingFromBaseline,
    required this.fontSize,
    required this.onSelectDifference,
  });

  String _toArabicDigits(int number) {
    const western = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const eastern = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    var result = number.toString();
    for (var i = 0; i < 10; i++) {
      result = result.replaceAll(western[i], eastern[i]);
    }
    return result;
  }

  /// Extracts pure Quranic text before any parenthetical note like "(بالإمالة)".
  String _cleanReadingText(String text) {
    final idx = text.indexOf('(');
    if (idx == -1) return text;
    return text.substring(0, idx).trim();
  }

  String? _extractTag(String text) {
    final start = text.indexOf('(');
    final end = text.indexOf(')');
    if (start == -1 || end == -1 || end <= start + 1) return null;
    return text.substring(start + 1, end).trim();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final pageBg = isDark
        ? AppColors.darkMushafSurface
        : AppColors.lightMushafSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final textColor = isDark ? AppColors.darkText : AppColors.lightText;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 740),
          child: Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
            decoration: BoxDecoration(
              color: pageBg,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: border, width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.05),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Surah Ornate Header
                _SurahBanner(
                  surah: surah,
                  pageNumberText: _toArabicDigits(surah.mushafPageNumber),
                  ayahCountText: _toArabicDigits(surah.ayahCount),
                ),

                if (surah.showBasmalah) ...[
                  const SizedBox(height: 16),
                  Text(
                    'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: fontSize * 0.9,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                      height: 1.8,
                    ),
                  ),
                ],

                if (surah.basmalahNote != null) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.gold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 16,
                          color: AppColors.gold,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            surah.basmalahNote!,
                            style: TextStyle(fontSize: 12, color: muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 18),

                // Legend bar
                Wrap(
                  spacing: 12,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: [
                    _LegendItem(
                      color: AppColors.farshColor,
                      label: 'فرش الحروف',
                      muted: muted,
                    ),
                    _LegendItem(
                      color: AppColors.usulColor,
                      label: 'أصول القراءة',
                      muted: muted,
                    ),
                    Text(
                      'اضغط على الكلمة المظللة لعرضها في الهامش',
                      style: TextStyle(fontSize: 11.5, color: muted),
                    ),
                  ],
                ),

                const SizedBox(height: 16),
                Divider(color: border.withValues(alpha: 0.7)),
                const SizedBox(height: 14),

                // Flowing Quranic text
                Text.rich(
                  TextSpan(
                    style: TextStyle(
                      fontSize: fontSize,
                      height: 2.15,
                      color: textColor,
                    ),
                    children: _buildAyahSpans(context, isDark, textColor),
                  ),
                  textAlign: TextAlign.justify,
                  textDirection: TextDirection.rtl,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<InlineSpan> _buildAyahSpans(
    BuildContext context,
    bool isDark,
    Color textColor,
  ) {
    final spans = <InlineSpan>[];

    for (final ayah in surah.ayahs) {
      for (final segment in ayah.segments) {
        final diff = surah.findDifference(segment.differenceId);
        if (diff == null) {
          spans.add(TextSpan(text: segment.text));
          continue;
        }

        final activeVariant = diff.variantForRawi(activeRawiId);
        final cleanWord = _cleanReadingText(activeVariant.readingText);
        final tag = _extractTag(activeVariant.readingText);

        final matchesCategory =
            categoryFilter == null || diff.category == categoryFilter;
        final differsFromBaseline =
            diff.differsBetween(activeRawiId, baselineRawiId);
        final shouldHighlight = matchesCategory &&
            (!onlyDifferingFromBaseline || differsFromBaseline);

        if (!shouldHighlight) {
          spans.add(TextSpan(text: cleanWord));
          continue;
        }

        final isSelected = diff.id == selectedDifferenceId;
        final accent = diff.category.accentColor();
        final bg = diff.category.backgroundColor(isDark);

        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.baseline,
            baseline: TextBaseline.alphabetic,
            child: GestureDetector(
              onTap: () => onSelectDifference(diff.id),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  color: isSelected
                      ? accent.withValues(alpha: isDark ? 0.42 : 0.22)
                      : bg,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected ? accent : accent.withValues(alpha: 0.45),
                    width: isSelected ? 1.8 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      cleanWord,
                      style: TextStyle(
                        fontSize: fontSize,
                        height: 1.5,
                        fontWeight: differsFromBaseline
                            ? FontWeight.bold
                            : FontWeight.w500,
                        color: isDark ? Colors.white : textColor,
                      ),
                    ),
                    if (tag != null) ...[
                      const SizedBox(width: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 5,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          tag,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      }

      // Ayah End Ornament
      spans.add(
        TextSpan(
          text: ' ﴿${_toArabicDigits(ayah.ayahNumber)}﴾ ',
          style: TextStyle(
            fontSize: fontSize * 0.84,
            color: AppColors.gold,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return spans;
  }
}

class _SurahBanner extends StatelessWidget {
  final SurahPageData surah;
  final String pageNumberText;
  final String ayahCountText;

  const _SurahBanner({
    required this.surah,
    required this.pageNumberText,
    required this.ayahCountText,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [const Color(0xFF1A3429), const Color(0xFF233A2E)]
              : [const Color(0xFFEAF3EC), const Color(0xFFF6EFDE)],
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppColors.gold.withValues(alpha: 0.55),
          width: 1.2,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.emerald.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              surah.revelationType,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.goldSoft : AppColors.emerald,
              ),
            ),
          ),
          Expanded(
            child: Text(
              surah.surahName,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Text(
            '$ayahCountText آيات • ص $pageNumberText',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? AppColors.darkMutedText : AppColors.lightMutedText,
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final Color muted;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(fontSize: 11.5, color: muted),
        ),
      ],
    );
  }
}
