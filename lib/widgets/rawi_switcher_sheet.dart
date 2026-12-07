import 'package:flutter/material.dart';
import '../models/qiraat_models.dart';
import '../theme/app_theme.dart';

/// Fast modal switcher to jump between any of the 10 Qaris and 20 Rawis.
class RawiSwitcherSheet extends StatefulWidget {
  final List<Qari> qaris;
  final String selectedRawiId;
  final String title;
  final String? subtitle;

  const RawiSwitcherSheet({
    super.key,
    required this.qaris,
    required this.selectedRawiId,
    this.title = 'اختر القارئ أو الراوي',
    this.subtitle,
  });

  static Future<Rawi?> show(
    BuildContext context, {
    required List<Qari> qaris,
    required String selectedRawiId,
    String title = 'اختر القارئ أو الراوي',
    String? subtitle,
  }) {
    return showModalBottomSheet<Rawi>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (context) => RawiSwitcherSheet(
        qaris: qaris,
        selectedRawiId: selectedRawiId,
        title: title,
        subtitle: subtitle,
      ),
    );
  }

  @override
  State<RawiSwitcherSheet> createState() => _RawiSwitcherSheetState();
}

class _RawiSwitcherSheetState extends State<RawiSwitcherSheet> {
  String _query = '';
  QiraatPathway? _pathwayFilter;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surface = isDark ? AppColors.darkMushafSurface : AppColors.lightMushafSurface;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    final filteredQaris = widget.qaris.where((qari) {
      if (_pathwayFilter != null && qari.pathway != _pathwayFilter) {
        return false;
      }
      if (_query.trim().isEmpty) return true;
      final q = _query.trim();
      final qariMatch = qari.name.contains(q) ||
          qari.city.contains(q) ||
          qari.ramz.contains(q);
      final rawiMatch = qari.rawis.any(
        (r) =>
            r.name.contains(q) ||
            r.shortName.contains(q) ||
            r.ramz.contains(q) ||
            r.description.contains(q),
      );
      return qariMatch || rawiMatch;
    }).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.82,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            border: Border.all(color: border),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 42,
                height: 4,
                decoration: BoxDecoration(
                  color: border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (widget.subtitle != null) ...[
                            const SizedBox(height: 2),
                            Text(
                              widget.subtitle!,
                              style: TextStyle(fontSize: 13, color: muted),
                            ),
                          ],
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      tooltip: 'إغلاق',
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: TextField(
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'ابحث باسم القارئ أو الراوي أو الرمز (مثل: ورش، السوسي)...',
                    prefixIcon: const Icon(Icons.search, size: 20),
                    isDense: true,
                    filled: true,
                    fillColor: isDark ? AppColors.darkCard : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: border),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(color: border),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  children: [
                    ChoiceChip(
                      label: const Text('العشر الصغرى (الكل)'),
                      selected: _pathwayFilter == null,
                      onSelected: (_) => setState(() => _pathwayFilter = null),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('طريق الشاطبية (السبع)'),
                      selected: _pathwayFilter == QiraatPathway.shatibiyyah,
                      onSelected: (_) => setState(
                        () => _pathwayFilter = QiraatPathway.shatibiyyah,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: const Text('طريق الدرة (الثلاث)'),
                      selected: _pathwayFilter == QiraatPathway.durrah,
                      onSelected: (_) => setState(
                        () => _pathwayFilter = QiraatPathway.durrah,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filteredQaris.isEmpty
                    ? Center(
                        child: Text(
                          'لا توجد نتائج مطابقة للبحث',
                          style: TextStyle(color: muted),
                        ),
                      )
                    : ListView.separated(
                        controller: scrollController,
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                        itemCount: filteredQaris.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final qari = filteredQaris[index];
                          return _QariGroupCard(
                            qari: qari,
                            selectedRawiId: widget.selectedRawiId,
                            onSelectRawi: (rawi) => Navigator.pop(context, rawi),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _QariGroupCard extends StatelessWidget {
  final Qari qari;
  final String selectedRawiId;
  final ValueChanged<Rawi> onSelectRawi;

  const _QariGroupCard({
    required this.qari,
    required this.selectedRawiId,
    required this.onSelectRawi,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.darkCard : Colors.white;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: qari.color.withValues(alpha: isDark ? 0.18 : 0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: qari.color,
                  child: Text(
                    '${qari.order}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        qari.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        '${qari.city} • الرمز: ${qari.ramz}',
                        style: TextStyle(fontSize: 12, color: muted),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: qari.pathway.badgeColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    qari.pathway.shortLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.goldSoft
                          : qari.pathway.badgeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              children: qari.rawis.map((rawi) {
                final isSelected = rawi.id == selectedRawiId;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => onSelectRawi(rawi),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: isSelected
                            ? qari.color.withValues(alpha: isDark ? 0.25 : 0.1)
                            : Colors.transparent,
                        border: Border.all(
                          color: isSelected ? qari.color : border.withValues(alpha: 0.7),
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: qari.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              rawi.ramz,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : qari.color,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  rawi.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  rawi.description,
                                  style: TextStyle(fontSize: 12, color: muted),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isSelected
                                ? Icons.check_circle
                                : Icons.arrow_back_ios_new,
                            size: isSelected ? 20 : 14,
                            color: isSelected ? qari.color : muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }
}
