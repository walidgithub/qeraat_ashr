import 'package:flutter/material.dart';
import '../models/qiraat_models.dart';
import '../repositories/qiraat_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/rawi_switcher_sheet.dart';

/// Side-by-side comparison screen to contrast any two Rawis
/// or inspect all 20 Rawis for a selected Surah.
class QiraatComparisonScreen extends StatefulWidget {
  final QiraatRepository repository;
  final String firstRawiId;
  final String secondRawiId;
  final ValueChanged<String> onFirstRawiChanged;
  final ValueChanged<String> onSecondRawiChanged;
  final ValueChanged<String> onOpenInMushaf;

  const QiraatComparisonScreen({
    super.key,
    required this.repository,
    required this.firstRawiId,
    required this.secondRawiId,
    required this.onFirstRawiChanged,
    required this.onSecondRawiChanged,
    required this.onOpenInMushaf,
  });

  @override
  State<QiraatComparisonScreen> createState() => _QiraatComparisonScreenState();
}

class _QiraatComparisonScreenState extends State<QiraatComparisonScreen> {
  int _surahIndex = 0;
  bool _onlyDifferent = true;

  Future<void> _pickRawi({required bool isFirst}) async {
    final picked = await RawiSwitcherSheet.show(
      context,
      qaris: widget.repository.getQaris(),
      selectedRawiId: isFirst ? widget.firstRawiId : widget.secondRawiId,
      title: isFirst ? 'اختر الرواية الأولى' : 'اختر الرواية الثانية',
    );
    if (picked != null) {
      if (isFirst) {
        widget.onFirstRawiChanged(picked.id);
      } else {
        widget.onSecondRawiChanged(picked.id);
      }
    }
  }

  void _swapRawis() {
    final first = widget.firstRawiId;
    final second = widget.secondRawiId;
    widget.onFirstRawiChanged(second);
    widget.onSecondRawiChanged(first);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final surahs = widget.repository.getSurahPages();
    final surah = surahs[_surahIndex];

    final firstRawi = widget.repository.getRawiById(widget.firstRawiId);
    final firstQari = widget.repository.getQariByRawiId(widget.firstRawiId);
    final secondRawi = widget.repository.getRawiById(widget.secondRawiId);
    final secondQari = widget.repository.getQariByRawiId(widget.secondRawiId);

    final items = surah.differences.where((diff) {
      if (!_onlyDifferent) return true;
      return diff.differsBetween(widget.firstRawiId, widget.secondRawiId);
    }).toList();

    return SafeArea(
      child: Column(
        children: [
          // Top comparison selector header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkMushafSurface
                  : AppColors.lightMushafSurface,
              border: Border(bottom: BorderSide(color: border)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'مقارنة الروايات والقراءات',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _RawiSelectorTile(
                        label: 'الرواية الأولى',
                        rawi: firstRawi,
                        qari: firstQari,
                        onTap: () => _pickRawi(isFirst: true),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: IconButton.filledTonal(
                        onPressed: _swapRawis,
                        icon: const Icon(Icons.swap_horiz_rounded),
                        tooltip: 'تبديل الروايتين',
                      ),
                    ),
                    Expanded(
                      child: _RawiSelectorTile(
                        label: 'الرواية الثانية',
                        rawi: secondRawi,
                        qari: secondQari,
                        onTap: () => _pickRawi(isFirst: false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ...List.generate(surahs.length, (i) {
                        return Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: ChoiceChip(
                            label: Text(surahs[i].surahName),
                            selected: i == _surahIndex,
                            onSelected: (_) => setState(() => _surahIndex = i),
                          ),
                        );
                      }),
                      const SizedBox(width: 6),
                      FilterChip(
                        label: const Text('إظهار المختلف فقط'),
                        selected: _onlyDifferent,
                        onSelected: (v) => setState(() => _onlyDifferent = v),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Comparison List
          Expanded(
            child: items.isEmpty
                ? Center(
                    child: Text(
                      'يتفق ${firstRawi.shortName} و${secondRawi.shortName} في مواضع هذه الصفحة.',
                      style: TextStyle(color: muted, fontSize: 14),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final diff = items[index];
                      final v1 = diff.variantForRawi(widget.firstRawiId);
                      final v2 = diff.variantForRawi(widget.secondRawiId);
                      final isDiff = v1.id != v2.id;

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkCard : Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDiff
                                ? diff.category.accentColor().withValues(alpha: 0.6)
                                : border,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: diff.category.backgroundColor(isDark),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    diff.category.label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white
                                          : diff.category.accentColor(),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'آية ${diff.ayahNumber}',
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                                const Spacer(),
                                Text(
                                  isDiff ? 'خلاف' : 'اتفاق',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: isDiff
                                        ? AppColors.farshColor
                                        : AppColors.emerald,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: _ComparisonSideBox(
                                    rawi: firstRawi,
                                    color: firstQari.color,
                                    variant: v1,
                                    onUseInMushaf: () =>
                                        widget.onOpenInMushaf(firstRawi.id),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _ComparisonSideBox(
                                    rawi: secondRawi,
                                    color: secondQari.color,
                                    variant: v2,
                                    onUseInMushaf: () =>
                                        widget.onOpenInMushaf(secondRawi.id),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _RawiSelectorTile extends StatelessWidget {
  final String label;
  final Rawi rawi;
  final Qari qari;
  final VoidCallback onTap;

  const _RawiSelectorTile({
    required this.label,
    required this.rawi,
    required this.qari,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: qari.color.withValues(alpha: isDark ? 0.2 : 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: qari.color.withValues(alpha: 0.45)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: isDark ? AppColors.darkMutedText : AppColors.lightMutedText,
              ),
            ),
            const SizedBox(height: 2),
            Row(
              children: [
                Expanded(
                  child: Text(
                    rawi.shortName,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Icon(Icons.keyboard_arrow_down, size: 18),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _ComparisonSideBox extends StatelessWidget {
  final Rawi rawi;
  final Color color;
  final ReadingVariant variant;
  final VoidCallback onUseInMushaf;

  const _ComparisonSideBox({
    required this.rawi,
    required this.color,
    required this.variant,
    required this.onUseInMushaf,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.14 : 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            rawi.shortName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : color,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            variant.readingText,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            variant.ruleTitle,
            style: TextStyle(fontSize: 12, color: muted),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: onUseInMushaf,
            icon: const Icon(Icons.menu_book_outlined, size: 15),
            label: const Text('فتح بالمصحف', style: TextStyle(fontSize: 11.5)),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
          ),
        ],
      ),
    );
  }
}
