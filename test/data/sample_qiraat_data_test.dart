import 'package:flutter_test/flutter_test.dart';
import 'package:qiraat_ashr_app/data/sample_qiraat_data.dart';
import 'package:qiraat_ashr_app/models/qiraat_models.dart';

/// Guards the hand-authored reading data in [SampleQiraatData].
///
/// A data bug here does not crash the app: it quietly shows one rawi's reading
/// as another's, which is never acceptable for Quranic text. These tests make
/// that impossible to ship unnoticed.
void main() {
  final qaris = SampleQiraatData.qaris;
  final rawis = SampleQiraatData.allRawis;
  final rawiIds = rawis.map((rawi) => rawi.id).toSet();
  final qariIds = qaris.map((qari) => qari.id).toSet();
  final qariShortNames = qaris.map((qari) => qari.shortName).toSet();
  final surahs = SampleQiraatData.sampleSurahs;
  final topics = SampleQiraatData.usulTopics;

  /// Mirrors MushafPageView._cleanReadingText: the text drawn inside the Mushaf
  /// page is everything before the first '('.
  String inlineText(String readingText) {
    final index = readingText.indexOf('(');
    return index == -1 ? readingText : readingText.substring(0, index).trim();
  }

  /// Mirrors MushafPageView._extractTag: the badge is what sits between the
  /// first '(' and the first ')'.
  String? badgeTag(String readingText) {
    final start = readingText.indexOf('(');
    final end = readingText.indexOf(')');
    if (start == -1 || end == -1 || end <= start + 1) return null;
    return readingText.substring(start + 1, end).trim();
  }

  group('qaris and rawis', () {
    test('ten qaris, two rawis each, twenty rawis in total', () {
      expect(qaris, hasLength(10));
      expect(rawis, hasLength(20));
      for (final qari in qaris) {
        expect(
          qari.rawis,
          hasLength(2),
          reason: '${qari.name} should have exactly two rawis',
        );
      }
    });

    test('ids are unique and every rawi belongs to its qari', () {
      expect(qariIds, hasLength(qaris.length));
      expect(rawiIds, hasLength(rawis.length));
      for (final rawi in rawis) {
        expect(
          qariIds,
          contains(rawi.qariId),
          reason: 'rawi ${rawi.id} points at an unknown qari',
        );
        final qari = qaris.firstWhere((qari) => qari.id == rawi.qariId);
        expect(
          qari.rawis.map((candidate) => candidate.id),
          contains(rawi.id),
          reason: 'rawi ${rawi.id} is not listed under ${qari.name}',
        );
        expect(rawi.name.trim(), isNotEmpty);
        expect(rawi.shortName.trim(), isNotEmpty);
        expect(rawi.ramz.trim(), isNotEmpty);
        expect(rawi.description.trim(), isNotEmpty);
      }
    });

    test('qaris are ordered one to ten: the seven, then the three', () {
      expect(
        qaris.map((qari) => qari.order).toList(),
        List<int>.generate(10, (index) => index + 1),
      );
      for (final qari in qaris) {
        final expected = qari.order <= 7
            ? QiraatPathway.shatibiyyah
            : QiraatPathway.durrah;
        expect(
          qari.pathway,
          expected,
          reason: '${qari.name} is in the wrong pathway for its order',
        );
      }
    });

    test('lookups resolve every rawi to its qari', () {
      for (final rawi in rawis) {
        expect(SampleQiraatData.findRawi(rawi.id).id, rawi.id);
        expect(SampleQiraatData.findQariForRawi(rawi.id).id, rawi.qariId);
      }
    });

    test('exceptRawis returns exactly the complement of what it is given', () {
      expect(SampleQiraatData.exceptRawis(const []), hasLength(20));
      final withoutHafs = SampleQiraatData.exceptRawis(const ['hafs']);
      expect(withoutHafs, hasLength(19));
      expect(withoutHafs, isNot(contains('hafs')));
      expect(
        withoutHafs.toSet().difference(rawiIds),
        isEmpty,
        reason: 'exceptRawis invented an id that is not one of the twenty',
      );
    });
  });

  group('surahs and differences', () {
    test('every surah has ayahs and differences', () {
      expect(surahs, isNotEmpty);
      for (final surah in surahs) {
        expect(surah.surahName.trim(), isNotEmpty);
        expect(surah.revelationType.trim(), isNotEmpty);
        expect(
          surah.ayahs,
          isNotEmpty,
          reason: '${surah.surahName} has no ayahs',
        );
        expect(
          surah.differences,
          isNotEmpty,
          reason: '${surah.surahName} has no differences',
        );
        for (final ayah in surah.ayahs) {
          expect(ayah.surahNumber, surah.surahNumber);
          expect(ayah.segments, isNotEmpty);
        }
      }
    });

    test('ayah numbers are unique and increasing inside a surah', () {
      for (final surah in surahs) {
        final numbers = surah.ayahs.map((ayah) => ayah.ayahNumber).toList();
        expect(
          numbers.toSet(),
          hasLength(numbers.length),
          reason: '${surah.surahName} repeats an ayah number',
        );
        final sorted = [...numbers]..sort();
        expect(
          numbers,
          sorted,
          reason: '${surah.surahName} lists its ayahs out of order',
        );
      }
    });

    test('every segment with a differenceId resolves to a defined difference',
        () {
      for (final surah in surahs) {
        for (final ayah in surah.ayahs) {
          for (final segment in ayah.segments) {
            expect(segment.text, isNotEmpty);
            final differenceId = segment.differenceId;
            if (differenceId == null) continue;
            expect(
              surah.findDifference(differenceId),
              isNotNull,
              reason: 'ayah ${ayah.ayahNumber} in ${surah.surahName} points at '
                  'missing difference "$differenceId"',
            );
          }
        }
      }
    });

    test('difference ids are unique and match their surah and ayah', () {
      final seen = <String>{};
      for (final surah in surahs) {
        final ayahNumbers =
            surah.ayahs.map((ayah) => ayah.ayahNumber).toSet();
        for (final difference in surah.differences) {
          expect(
            seen.add(difference.id),
            isTrue,
            reason: 'duplicate difference id "${difference.id}"',
          );
          expect(
            difference.surahNumber,
            surah.surahNumber,
            reason: '${difference.id} carries the wrong surah number',
          );
          expect(
            ayahNumbers,
            contains(difference.ayahNumber),
            reason: '${difference.id} points at an ayah that is not shown',
          );
          expect(difference.referenceWord.trim(), isNotEmpty);
          expect(
            difference.matnReference?.trim() ?? '',
            isNotEmpty,
            reason: '${difference.id} has no matn reference',
          );
        }
      }
    });

    test('every difference is reachable from an ayah segment', () {
      for (final surah in surahs) {
        final referenced = <String>{};
        for (final ayah in surah.ayahs) {
          for (final segment in ayah.segments) {
            final differenceId = segment.differenceId;
            if (differenceId != null) referenced.add(differenceId);
          }
        }
        for (final difference in surah.differences) {
          expect(
            referenced,
            contains(difference.id),
            reason: '${difference.id} is defined but no ayah segment shows it',
          );
        }
      }
    });
  });

  group('reading variants', () {
    test('every difference maps all twenty rawis to exactly one variant', () {
      for (final surah in surahs) {
        for (final difference in surah.differences) {
          for (final rawiId in rawiIds) {
            final matches = difference.variants
                .where((variant) => variant.includesRawi(rawiId))
                .toList();
            expect(
              matches,
              hasLength(1),
              reason: '${difference.id}: rawi "$rawiId" matches '
                  '${matches.length} variants, expected exactly one',
            );
          }
        }
      }
    });

    test('variant rawiIds only name real rawis', () {
      for (final surah in surahs) {
        for (final difference in surah.differences) {
          for (final variant in difference.variants) {
            expect(
              variant.rawiIds,
              isNotEmpty,
              reason: '${difference.id}/${variant.id} maps no rawi at all',
            );
            expect(
              variant.rawiIds.toSet().difference(rawiIds),
              isEmpty,
              reason: '${difference.id}/${variant.id} names an unknown rawi',
            );
          }
        }
      }
    });

    test('variant ids are unique inside a difference', () {
      // differsBetween compares variant ids, so a repeated id would make two
      // genuinely different readings look like the same one.
      for (final surah in surahs) {
        for (final difference in surah.differences) {
          final ids = difference.variants.map((variant) => variant.id).toList();
          expect(
            ids.toSet(),
            hasLength(ids.length),
            reason: '${difference.id} repeats a variant id',
          );
        }
      }
    });

    test('variantForRawi resolves every one of the twenty rawis', () {
      for (final surah in surahs) {
        for (final difference in surah.differences) {
          for (final rawiId in rawiIds) {
            expect(
              () => difference.variantForRawi(rawiId),
              returnsNormally,
              reason: '${difference.id} cannot resolve rawi "$rawiId"',
            );
          }
        }
      }
    });

    test('an unmapped rawi fails loudly instead of borrowing a reading', () {
      for (final surah in surahs) {
        for (final difference in surah.differences) {
          expect(
            () => difference.variantForRawi('no_such_rawi'),
            throwsA(isA<StateError>()),
            reason: '${difference.id} fell back silently for an unmapped rawi',
          );
        }
      }
    });

    test('differsBetween reports no difference for a rawi against itself', () {
      for (final surah in surahs) {
        for (final difference in surah.differences) {
          for (final rawiId in rawiIds) {
            expect(
              difference.differsBetween(rawiId, rawiId),
              isFalse,
              reason: '${difference.id} says "$rawiId" differs from itself',
            );
          }
        }
      }
    });
  });

  group('reading text conventions', () {
    test('readingText and ruleTitle are never empty', () {
      for (final surah in surahs) {
        for (final difference in surah.differences) {
          for (final variant in difference.variants) {
            expect(
              variant.readingText.trim(),
              isNotEmpty,
              reason: '${difference.id}/${variant.id} has no reading text',
            );
            expect(
              variant.ruleTitle.trim(),
              isNotEmpty,
              reason: '${difference.id}/${variant.id} has no rule title',
            );
            expect(
              inlineText(variant.readingText),
              isNotEmpty,
              reason: '${difference.id}/${variant.id} has a badge but no word '
                  'before it',
            );
          }
        }
      }
    });

    test('every parenthesis in readingText is one complete trailing badge',
        () {
      for (final surah in surahs) {
        for (final difference in surah.differences) {
          for (final variant in difference.variants) {
            final text = variant.readingText;
            final opens = RegExp(r'\(').allMatches(text).length;
            final closes = RegExp(r'\)').allMatches(text).length;
            expect(
              opens,
              closes,
              reason: '${difference.id}/${variant.id} has an unclosed or '
                  'unopened parenthesis',
            );
            if (opens == 0) continue;
            expect(
              opens,
              1,
              reason: '${difference.id}/${variant.id} has more than one badge; '
                  'only the first one is drawn',
            );
            expect(
              badgeTag(text),
              isNotNull,
              reason: '${difference.id}/${variant.id} has an empty badge',
            );
            expect(
              text.substring(text.indexOf(')') + 1).trim(),
              isEmpty,
              reason: '${difference.id}/${variant.id} has text after the badge '
                  'that the Mushaf page never draws',
            );
          }
        }
      }
    });
  });

  group('usul topics', () {
    test('every topic has a summary, an example and rules for all ten qaris',
        () {
      expect(topics, isNotEmpty);
      final ids = topics.map((topic) => topic.id).toList();
      expect(ids.toSet(), hasLength(ids.length));
      for (final topic in topics) {
        expect(topic.title.trim(), isNotEmpty);
        expect(topic.summary.trim(), isNotEmpty);
        expect(topic.exampleWord.trim(), isNotEmpty);
        expect(
          topic.qariRules.keys.toSet(),
          qariShortNames,
          reason: '${topic.id} rules must be keyed by qari shortName, exactly '
              'the ten imams the Usul screen filters by',
        );
        for (final rule in topic.qariRules.values) {
          expect(rule.trim(), isNotEmpty, reason: '${topic.id} has an empty rule');
        }
      }
    });
  });
}
