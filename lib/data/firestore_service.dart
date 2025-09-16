import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/criteria.dart';
import '../models/alternative.dart';

class FirestoreService {
  final CollectionReference users =
      FirebaseFirestore.instance.collection('user');

  Future<void> saveSmartDecision({
    required String title,
    required String description,
    required List<Criteria> criteria,
    required List<Alternative> alternatives,
    required Map<String, Map<String, double>> ratings,
    required Map<String, double> results,
  }) async {
    await users.add({
      'title': title.isNotEmpty ? title : '',
      'description': description.isNotEmpty ? description : '',
      'created_at': DateTime.now().toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
      'criteria': criteria
          .map((c) => {
                'name': c.name.isNotEmpty ? c.name : '',
                'weight': c.weight,
                'type': c.type.isNotEmpty ? c.type : '',
              })
          .toList(),
      'alternatives': alternatives
          .map((a) => {
                'name': a.name.isNotEmpty ? a.name : '',
                'values': a.values,
              })
          .toList(),
      'ratings': ratings.map((k, v) => MapEntry(k ?? '', v)),
      'results': results.map((k, v) => MapEntry(k ?? '', v)),
    });
  }

  Future<List<Map<String, dynamic>>> getAllDecisions() async {
    final snapshot = await users.orderBy('updated_at', descending: true).get();
    return snapshot.docs
        .map((doc) => {'id': doc.id, ...doc.data() as Map<String, dynamic>})
        .toList();
  }

  Future<void> deleteDecision(String decisionId) async {
    await users.doc(decisionId).delete();
  }

  Future<Map<String, dynamic>?> getCompleteSmartDecision(
      String decisionId) async {
    final doc = await users.doc(decisionId).get();
    if (!doc.exists) return null;
    final data = doc.data() as Map<String, dynamic>;
    return {'id': doc.id, ...data};
  }
}
