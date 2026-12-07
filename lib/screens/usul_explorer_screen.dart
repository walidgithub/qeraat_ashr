import 'package:flutter/material.dart';
import '../models/qiraat_models.dart';
import '../repositories/qiraat_repository.dart';
import '../theme/app_theme.dart';

/// Quick reference guide for the major Usul (الأصول) across the Ten Imams.
class UsulExplorerScreen extends StatefulWidget {
  final QiraatRepository repository;

  const UsulExplorerScreen({super.key, required this.repository});

  @override
  State<UsulExplorerScreen> createState() => _UsulExplorerScreenState();
}

class _UsulExplorerScreenState extends State<UsulExplorerScreen> {
  String _selectedQariFilter = 'الكل';

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final topics = widget.repository.getUsulTopics();
    final qaris = widget.repository.getQaris();

    return SafeArea(
      child: Column(
        children: [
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
                  'أصول القراءات العشر (الشاطبية والدرة)',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'استعرض القواعد الكلية المطّردة وقارن مذهب كل إمام بسرعة',
                  style: TextStyle(fontSize: 12.5, color: muted),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      ChoiceChip(
                        label: const Text('جميع الأئمة العشرة'),
                        selected: _selectedQariFilter == 'الكل',
                        onSelected: (_) =>
                            setState(() => _selectedQariFilter = 'الكل'),
                      ),
                      const SizedBox(width: 6),
                      ...qaris.map(
                        (q) => Padding(
                          padding: const EdgeInsets.only(left: 6),
                          child: ChoiceChip(
                            label: Text(q.shortName),
                            selected: _selectedQariFilter == q.shortName,
                            onSelected: (_) => setState(
                              () => _selectedQariFilter = q.shortName,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: topics.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final topic = topics[index];
                return _UsulTopicCard(
                  topic: topic,
                  selectedQariFilter: _selectedQariFilter,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _UsulTopicCard extends StatelessWidget {
  final UsulTopicGuide topic;
  final String selectedQariFilter;

  const _UsulTopicCard({
    required this.topic,
    required this.selectedQariFilter,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    final entries = topic.qariRules.entries.where((e) {
      if (selectedQariFilter == 'الكل') return true;
      return e.key == selectedQariFilter;
    }).toList();

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: ExpansionTile(
        initiallyExpanded: selectedQariFilter != 'الكل',
        tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        title: Text(
          topic.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${topic.subtitle} • مثال: ${topic.exampleWord}',
            style: TextStyle(fontSize: 12.5, color: muted),
          ),
        ),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.usulColor.withValues(alpha: isDark ? 0.2 : 0.08),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              topic.summary,
              style: const TextStyle(fontSize: 13, height: 1.55),
            ),
          ),
          const SizedBox(height: 10),
          ...entries.map(
            (entry) => Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkMushafSurface
                    : AppColors.lightBackground.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: border.withValues(alpha: 0.7)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 84,
                    child: Text(
                      entry.key,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isDark ? AppColors.goldSoft : AppColors.emerald,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: const TextStyle(fontSize: 13, height: 1.45),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
