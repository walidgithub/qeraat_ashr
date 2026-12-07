import '../data/sample_qiraat_data.dart';
import '../models/qiraat_models.dart';

/// Abstraction layer so local SQLite/JSON datasets and audio services
/// can replace the UI prototype data without modifying UI widgets.
abstract class QiraatRepository {
  List<Qari> getQaris();
  List<Rawi> getAllRawis();
  Rawi getRawiById(String rawiId);
  Qari getQariByRawiId(String rawiId);
  List<SurahPageData> getSurahPages();
  List<UsulTopicGuide> getUsulTopics();
}

class MockQiraatRepository implements QiraatRepository {
  const MockQiraatRepository();

  @override
  List<Qari> getQaris() => SampleQiraatData.qaris;

  @override
  List<Rawi> getAllRawis() => SampleQiraatData.allRawis;

  @override
  Rawi getRawiById(String rawiId) => SampleQiraatData.findRawi(rawiId);

  @override
  Qari getQariByRawiId(String rawiId) => SampleQiraatData.findQariForRawi(rawiId);

  @override
  List<SurahPageData> getSurahPages() => SampleQiraatData.sampleSurahs;

  @override
  List<UsulTopicGuide> getUsulTopics() => SampleQiraatData.usulTopics;
}
