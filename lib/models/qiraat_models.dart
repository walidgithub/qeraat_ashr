import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Pathway in the Ten Minor Qira'at (العشر الصغرى).
enum QiraatPathway {
  shatibiyyah,
  durrah;

  String get label => switch (this) {
    QiraatPathway.shatibiyyah => 'الشاطبية (السبع)',
    QiraatPathway.durrah => 'الدرة (الثلاث المتممة)',
  };

  String get shortLabel => switch (this) {
    QiraatPathway.shatibiyyah => 'الشاطبية',
    QiraatPathway.durrah => 'الدرة',
  };

  Color get badgeColor => switch (this) {
    QiraatPathway.shatibiyyah => AppColors.shatibiyyahBadge,
    QiraatPathway.durrah => AppColors.durrahBadge,
  };
}

/// Type of Qira'at difference displayed in the Mushaf and side margin.
enum DifferenceCategory {
  farsh,
  usul,
  both;

  String get label => switch (this) {
    DifferenceCategory.farsh => 'فرش الحروف',
    DifferenceCategory.usul => 'أصول القراءة',
    DifferenceCategory.both => 'أصل وفرش',
  };

  String get shortLabel => switch (this) {
    DifferenceCategory.farsh => 'فرش',
    DifferenceCategory.usul => 'أصل',
    DifferenceCategory.both => 'أصل + فرش',
  };

  Color accentColor() => switch (this) {
    DifferenceCategory.farsh => AppColors.farshColor,
    DifferenceCategory.usul => AppColors.usulColor,
    DifferenceCategory.both => AppColors.bothColor,
  };

  Color backgroundColor(bool isDark) => switch (this) {
    DifferenceCategory.farsh =>
      isDark ? AppColors.farshBgDark : AppColors.farshBgLight,
    DifferenceCategory.usul =>
      isDark ? AppColors.usulBgDark : AppColors.usulBgLight,
    DifferenceCategory.both =>
      isDark ? AppColors.bothBgDark : AppColors.bothBgLight,
  };
}

/// One of the 20 canonical Rawis (الرواة العشرون).
class Rawi {
  final String id;
  final String qariId;
  final String name;
  final String shortName;
  final String ramz;
  final String description;

  const Rawi({
    required this.id,
    required this.qariId,
    required this.name,
    required this.shortName,
    required this.ramz,
    required this.description,
  });
}

/// One of the 10 canonical Imams (القراء العشرة).
class Qari {
  final String id;
  final int order;
  final String name;
  final String shortName;
  final String city;
  final String ramz;
  final QiraatPathway pathway;
  final Color color;
  final List<Rawi> rawis;

  const Qari({
    required this.id,
    required this.order,
    required this.name,
    required this.shortName,
    required this.city,
    required this.ramz,
    required this.pathway,
    required this.color,
    required this.rawis,
  });
}

/// A single reading variant for a word/phrase across one or more Rawis.
class ReadingVariant {
  final String id;
  final String readingText;
  final String ruleTitle;
  final String ramzSummary;
  final String notes;
  final List<String> rawiIds;
  final bool isDefaultHafs;
  final bool hasAudioSample;

  const ReadingVariant({
    required this.id,
    required this.readingText,
    required this.ruleTitle,
    required this.ramzSummary,
    required this.notes,
    required this.rawiIds,
    this.isDefaultHafs = false,
    this.hasAudioSample = true,
  });

  bool includesRawi(String rawiId) => rawiIds.contains(rawiId);
}

/// A highlighted word/phrase in an Ayah that has Qira'at differences.
class QiraatDifference {
  final String id;
  final int surahNumber;
  final int ayahNumber;
  final String referenceWord;
  final DifferenceCategory category;
  final String? usulTopic;
  final String? matnReference;
  final List<ReadingVariant> variants;

  const QiraatDifference({
    required this.id,
    required this.surahNumber,
    required this.ayahNumber,
    required this.referenceWord,
    required this.category,
    required this.variants,
    this.usulTopic,
    this.matnReference,
  });

  /// The variant [rawiId] reads at this difference.
  ///
  /// Throws a [StateError] when the data maps no variant to [rawiId]. A missing
  /// mapping is a data bug, and falling back to another variant would show one
  /// rawi's reading as another's, which is never acceptable for Quranic text.
  /// Every difference must map all twenty rawis; that is enforced by
  /// test/data/sample_qiraat_data_test.dart.
  ReadingVariant variantForRawi(String rawiId) {
    for (final variant in variants) {
      if (variant.includesRawi(rawiId)) {
        return variant;
      }
    }
    throw StateError(
      'QiraatDifference "$id" (surah $surahNumber, ayah $ayahNumber, '
      'word "$referenceWord") has no reading variant for rawi "$rawiId". '
      'Every difference must map all twenty rawis.',
    );
  }

  /// True when [rawiId] reads differently from [baselineRawiId].
  bool differsBetween(String rawiId, String baselineRawiId) {
    return variantForRawi(rawiId).id != variantForRawi(baselineRawiId).id;
  }
}

/// A token inside an Ayah; optionally linked to a [QiraatDifference].
class AyahSegment {
  final String text;
  final String? differenceId;

  const AyahSegment({required this.text, this.differenceId});
}

/// One Ayah containing ordered segments.
class AyahData {
  final int surahNumber;
  final int ayahNumber;
  final List<AyahSegment> segments;

  const AyahData({
    required this.surahNumber,
    required this.ayahNumber,
    required this.segments,
  });
}

/// A Surah sample page displayed in the Mushaf reader.
class SurahPageData {
  final int surahNumber;
  final String surahName;
  final String revelationType;
  final int ayahCount;
  final int mushafPageNumber;
  final bool showBasmalah;
  final String? basmalahNote;
  final List<AyahData> ayahs;
  final List<QiraatDifference> differences;

  const SurahPageData({
    required this.surahNumber,
    required this.surahName,
    required this.revelationType,
    required this.ayahCount,
    required this.mushafPageNumber,
    required this.showBasmalah,
    this.basmalahNote,
    required this.ayahs,
    required this.differences,
  });

  QiraatDifference? findDifference(String? differenceId) {
    if (differenceId == null) return null;
    for (final diff in differences) {
      if (diff.id == differenceId) return diff;
    }
    return null;
  }
}

/// Summary card for Usul (أصول القراءات) explorer screen.
class UsulTopicGuide {
  final String id;
  final String title;
  final String subtitle;
  final String exampleWord;
  final String summary;
  final Map<String, String> qariRules;

  const UsulTopicGuide({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.exampleWord,
    required this.summary,
    required this.qariRules,
  });
}
