import '../models/criteria.dart';
import '../models/alternative.dart';

class SmartMethod {
  static List<Map<String, dynamic>> calculate(
      List<Criteria> criteriaList, List<Alternative> alternatives) {
    List<Map<String, dynamic>> results = [];

    for (var alt in alternatives) {
      double totalScore = 0;
      for (int i = 0; i < criteriaList.length; i++) {
        final c = criteriaList[i];
        final value = alt.values[i];

        double maxValue = _max(alternatives, i);
        double minValue = _min(alternatives, i);

        double normalized = c.isBenefit ? value / maxValue : minValue / value;

        totalScore += normalized * c.weight;
      }
      results.add({'name': alt.name, 'score': totalScore});
    }

    results.sort((a, b) => b['score'].compareTo(a['score']));
    return results;
  }

  static double _max(List<Alternative> a, int index) =>
      a.map((e) => e.values[index]).reduce((a, b) => a > b ? a : b);

  static double _min(List<Alternative> a, int index) =>
      a.map((e) => e.values[index]).reduce((a, b) => a < b ? a : b);
}
