import 'package:flutter/material.dart';
import '../models/qiraat_models.dart';
import '../repositories/qiraat_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/mushaf_page_view.dart';
import '../widgets/rawi_switcher_sheet.dart';
import '../widgets/side_margin_panel.dart';

class MushafMarginScreen extends StatefulWidget {
  final QiraatRepository repository;
  final String activeRawiId;
  final String baselineRawiId;
  final ValueChanged<String> onActiveRawiChanged;
  final ValueChanged<String> onBaselineRawiChanged;
  final VoidCallback onToggleTheme;

  const MushafMarginScreen({
    super.key,
    required this.repository,
    required this.activeRawiId,
    required this.baselineRawiId,
    required this.onActiveRawiChanged,
    required this.onBaselineRawiChanged,
    required this.onToggleTheme,
  });

  @override
  State<MushafMarginScreen> createState() => _MushafMarginScreenState();
}

class _MushafMarginScreenState extends State<MushafMarginScreen> {
  static const List<String> _quickRawiIds = [
    'hafs',
    'qaloon',
    'warsh',
    'bazzi',
    'qunbul',
    'susi',
    'khalaf_hamzah',
    'ibn_wardan',
    'ruways',
  ];

  int _surahIndex = 0;
  String? _selectedDifferenceId;
  DifferenceCategory? _categoryFilter;
  bool _onlyDifferingFromBaseline = false;
  bool _isSideMarginOpen = true;
  bool _forceMobileSplit = false;
  double _fontSize = 24;

  List<SurahPageData> get _surahs => widget.repository.getSurahPages();
  SurahPageData get _currentSurah => _surahs[_surahIndex];

  List<QiraatDifference> get _visibleDifferences {
    return _currentSurah.differences.where((diff) {
      if (_categoryFilter != null && diff.category != _categoryFilter) {
        return false;
      }
      if (_onlyDifferingFromBaseline &&
          !diff.differsBetween(widget.activeRawiId, widget.baselineRawiId)) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> _pickActiveRawi() async {
    final picked = await RawiSwitcherSheet.show(
      context,
      qaris: widget.repository.getQaris(),
      selectedRawiId: widget.activeRawiId,
      title: 'اختر القراءة المعروضة في المصحف',
      subtitle: 'سيتحدث نص المصحف ومواضع الخلاف فوراً عند اختيار أي راوٍ',
    );
    if (picked != null) {
      widget.onActiveRawiChanged(picked.id);
    }
  }

  Future<void> _pickBaselineRawi() async {
    final picked = await RawiSwitcherSheet.show(
      context,
      qaris: widget.repository.getQaris(),
      selectedRawiId: widget.baselineRawiId,
      title: 'اختر رواية المقارنة المرجعية',
      subtitle: 'تُستخدم لإبراز الكلمات التي خالفت فيها القراءةُ الحاليةُ هذه الرواية',
    );
    if (picked != null) {
      widget.onBaselineRawiChanged(picked.id);
    }
  }

  void _selectDifference(String diffId, {required bool openMarginIfMobile}) {
    setState(() {
      _selectedDifferenceId = diffId;
      if (openMarginIfMobile) {
        _isSideMarginOpen = true;
      }
    });
  }

  void _showAudioPreviewFeedback(ReadingVariant variant) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          content: Text(
            'واجهة الصوت جاهزة للربط: "${variant.readingText}" (${variant.ruleTitle})',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeRawi = widget.repository.getRawiById(widget.activeRawiId);
    final activeQari = widget.repository.getQariByRawiId(widget.activeRawiId);
    final baselineRawi = widget.repository.getRawiById(widget.baselineRawiId);
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final headerBg = isDark
        ? AppColors.darkMushafSurface
        : AppColors.lightMushafSurface;
    final visibleDiffs = _visibleDifferences;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 780;
        final useSideBySide = isWide || _forceMobileSplit;

        return Column(
          children: [
            // Top App Header + Quick Qira'at Switcher
            Container(
              decoration: BoxDecoration(
                color: headerBg,
                border: Border(bottom: BorderSide(color: border)),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // Primary row: Brand + Active Qari/Rawi + Actions
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
                      child: Row(
                        children: [
                          // Active Rawi Picker Button
                          Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: _pickActiveRawi,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: activeQari.color.withValues(
                                    alpha: isDark ? 0.24 : 0.1,
                                  ),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: activeQari.color.withValues(alpha: 0.5),
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: activeQari.color,
                                        borderRadius: BorderRadius.circular(7),
                                      ),
                                      child: Text(
                                        activeRawi.ramz,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            activeRawi.name,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            'مقارنة بـ: ${baselineRawi.shortName} • اضغط للتبديل',
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark
                                                  ? AppColors.darkMutedText
                                                  : AppColors.lightMutedText,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.swap_horiz_rounded,
                                      size: 20,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Compare Baseline Button
                          IconButton.outlined(
                            onPressed: _pickBaselineRawi,
                            icon: const Icon(Icons.compare_arrows_rounded, size: 20),
                            tooltip: 'تغيير رواية المقارنة (${baselineRawi.shortName})',
                          ),
                          // Font size buttons
                          IconButton(
                            onPressed: () => setState(() {
                              if (_fontSize > 18) _fontSize -= 2;
                            }),
                            icon: const Icon(Icons.text_decrease_rounded, size: 19),
                            tooltip: 'تصغير الخط',
                          ),
                          IconButton(
                            onPressed: () => setState(() {
                              if (_fontSize < 34) _fontSize += 2;
                            }),
                            icon: const Icon(Icons.text_increase_rounded, size: 19),
                            tooltip: 'تكبير الخط',
                          ),
                          IconButton(
                            onPressed: widget.onToggleTheme,
                            icon: Icon(
                              isDark
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              size: 20,
                            ),
                            tooltip: isDark ? 'الوضع النهاري' : 'الوضع الليلي',
                          ),
                        ],
                      ),
                    ),

                    // Quick 1-Tap Rawi Switch Strip + Surah Chips + Margin Toggle
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
                      child: Row(
                        children: [
                          // Side Margin toggle chip
                          ActionChip(
                            avatar: Icon(
                              _isSideMarginOpen
                                  ? Icons.view_sidebar
                                  : Icons.view_sidebar_outlined,
                              size: 16,
                              color: _isSideMarginOpen
                                  ? AppColors.emerald
                                  : null,
                            ),
                            label: Text(
                              _isSideMarginOpen
                                  ? 'الهامش (${visibleDiffs.length})'
                                  : 'فتح الهامش (${visibleDiffs.length})',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: _isSideMarginOpen
                                    ? (isDark
                                        ? AppColors.goldSoft
                                        : AppColors.emerald)
                                    : null,
                              ),
                            ),
                            onPressed: () => setState(
                              () => _isSideMarginOpen = !_isSideMarginOpen,
                            ),
                          ),
                          if (!isWide) ...[
                            const SizedBox(width: 6),
                            FilterChip(
                              label: const Text(
                                'تقسيم جانبي',
                                style: TextStyle(fontSize: 11.5),
                              ),
                              selected: _forceMobileSplit,
                              onSelected: (value) => setState(() {
                                _forceMobileSplit = value;
                                if (value) _isSideMarginOpen = true;
                              }),
                            ),
                          ],
                          const SizedBox(width: 10),
                          Container(width: 1, height: 22, color: border),
                          const SizedBox(width: 10),

                          // Quick Surah switcher
                          ...List.generate(_surahs.length, (i) {
                            final surah = _surahs[i];
                            final selected = i == _surahIndex;
                            return Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: ChoiceChip(
                                label: Text(
                                  surah.surahName,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                selected: selected,
                                onSelected: (_) => setState(() {
                                  _surahIndex = i;
                                  _selectedDifferenceId = null;
                                }),
                              ),
                            );
                          }),
                          const SizedBox(width: 6),
                          Container(width: 1, height: 22, color: border),
                          const SizedBox(width: 10),

                          // Quick-jump Rawis
                          ..._quickRawiIds.map((rawiId) {
                            final rawi = widget.repository.getRawiById(rawiId);
                            final qari = widget.repository.getQariByRawiId(rawiId);
                            final selected = rawiId == widget.activeRawiId;
                            return Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: ChoiceChip(
                                label: Text(
                                  rawi.shortName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: selected
                                        ? FontWeight.bold
                                        : FontWeight.normal,
                                  ),
                                ),
                                selected: selected,
                                selectedColor: qari.color.withValues(alpha: 0.2),
                                onSelected: (_) =>
                                    widget.onActiveRawiChanged(rawiId),
                              ),
                            );
                          }),
                          ActionChip(
                            label: const Text(
                              'كل الرواة (٢٠)',
                              style: TextStyle(fontSize: 12),
                            ),
                            onPressed: _pickActiveRawi,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Body: Mushaf + Side Margin
            Expanded(
              child: useSideBySide
                  ? Row(
                      children: [
                        // Mushaf Reading Pane (right side in RTL)
                        Expanded(
                          flex: isWide ? 62 : 55,
                          child: MushafPageView(
                            surah: _currentSurah,
                            activeRawiId: widget.activeRawiId,
                            baselineRawiId: widget.baselineRawiId,
                            selectedDifferenceId: _selectedDifferenceId,
                            categoryFilter: _categoryFilter,
                            onlyDifferingFromBaseline:
                                _onlyDifferingFromBaseline,
                            fontSize: _fontSize,
                            onSelectDifference: (id) => _selectDifference(
                              id,
                              openMarginIfMobile: true,
                            ),
                          ),
                        ),
                        // Docked Side Margin Panel (left side in RTL)
                        if (_isSideMarginOpen)
                          SizedBox(
                            width: isWide
                                ? (constraints.maxWidth * 0.37).clamp(320, 440)
                                : constraints.maxWidth * 0.45,
                            child: SideMarginPanel(
                              surah: _currentSurah,
                              visibleDifferences: visibleDiffs,
                              activeRawiId: widget.activeRawiId,
                              baselineRawiId: widget.baselineRawiId,
                              selectedDifferenceId: _selectedDifferenceId,
                              categoryFilter: _categoryFilter,
                              onlyDifferingFromBaseline:
                                  _onlyDifferingFromBaseline,
                              allRawis: widget.repository.getAllRawis(),
                              onCategoryFilterChanged: (c) =>
                                  setState(() => _categoryFilter = c),
                              onOnlyDifferingChanged: (v) => setState(
                                () => _onlyDifferingFromBaseline = v,
                              ),
                              onSelectDifference: (id) => _selectDifference(
                                id,
                                openMarginIfMobile: false,
                              ),
                              onSwitchRawi: widget.onActiveRawiChanged,
                              onPlayAudioPreview: _showAudioPreviewFeedback,
                              onClosePanel: () =>
                                  setState(() => _isSideMarginOpen = false),
                              isCompact: !isWide,
                            ),
                          ),
                      ],
                    )
                  : Stack(
                      children: [
                        // Full-width Mushaf
                        Positioned.fill(
                          child: MushafPageView(
                            surah: _currentSurah,
                            activeRawiId: widget.activeRawiId,
                            baselineRawiId: widget.baselineRawiId,
                            selectedDifferenceId: _selectedDifferenceId,
                            categoryFilter: _categoryFilter,
                            onlyDifferingFromBaseline:
                                _onlyDifferingFromBaseline,
                            fontSize: _fontSize,
                            onSelectDifference: (id) => _selectDifference(
                              id,
                              openMarginIfMobile: true,
                            ),
                          ),
                        ),

                        // Persistent Side Edge Tab on Mobile when margin is closed
                        if (!_isSideMarginOpen)
                          Positioned(
                            left: 0,
                            top: 28,
                            child: Material(
                              elevation: 4,
                              color: AppColors.emerald,
                              borderRadius: const BorderRadius.horizontal(
                                right: Radius.circular(14),
                              ),
                              child: InkWell(
                                borderRadius: const BorderRadius.horizontal(
                                  right: Radius.circular(14),
                                ),
                                onTap: () =>
                                    setState(() => _isSideMarginOpen = true),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 14,
                                  ),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.menu_book_outlined,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      const SizedBox(height: 6),
                                      const Text(
                                        'الهامش',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white.withValues(
                                            alpha: 0.2,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: Text(
                                          '${visibleDiffs.length}',
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Scrim behind mobile slide-over Side Margin
                        if (_isSideMarginOpen)
                          Positioned.fill(
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => _isSideMarginOpen = false),
                              child: Container(
                                color: Colors.black.withValues(alpha: 0.35),
                              ),
                            ),
                          ),

                        // Slide-over Side Margin Panel on Mobile (docked left in RTL)
                        AnimatedPositioned(
                          duration: const Duration(milliseconds: 240),
                          curve: Curves.easeOutCubic,
                          top: 0,
                          bottom: 0,
                          left: _isSideMarginOpen
                              ? 0
                              : -(constraints.maxWidth * 0.86),
                          width: (constraints.maxWidth * 0.84).clamp(280, 390),
                          child: Material(
                            elevation: 10,
                            child: SideMarginPanel(
                              surah: _currentSurah,
                              visibleDifferences: visibleDiffs,
                              activeRawiId: widget.activeRawiId,
                              baselineRawiId: widget.baselineRawiId,
                              selectedDifferenceId: _selectedDifferenceId,
                              categoryFilter: _categoryFilter,
                              onlyDifferingFromBaseline:
                                  _onlyDifferingFromBaseline,
                              allRawis: widget.repository.getAllRawis(),
                              onCategoryFilterChanged: (c) =>
                                  setState(() => _categoryFilter = c),
                              onOnlyDifferingChanged: (v) => setState(
                                () => _onlyDifferingFromBaseline = v,
                              ),
                              onSelectDifference: (id) => _selectDifference(
                                id,
                                openMarginIfMobile: true,
                              ),
                              onSwitchRawi: widget.onActiveRawiChanged,
                              onPlayAudioPreview: _showAudioPreviewFeedback,
                              onClosePanel: () =>
                                  setState(() => _isSideMarginOpen = false),
                              isCompact: true,
                            ),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}
