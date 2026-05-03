import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/alert_model.dart';

class FirebaseService {
  FirebaseFirestore get _db {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception('Firebase not initialized');
    }
  }

  // Stream of active alerts
  Stream<List<AlertModel>> streamAlerts() {
    return _db
        .collection('alerts')
        .where('expiresAt', isGreaterThan: DateTime.now())
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => AlertModel.fromFirestore(doc.data(), doc.id))
            .where((alert) => alert.isActive)
            .toList());
  }

  // Create a new alert
  Future<void> addAlert(AlertModel alert) async {
    await _db.collection('alerts').add(alert.toMap());
  }

  // Vote on an alert (trust increase/decrease)
  Future<void> voteAlert(String alertId, bool isPositive) async {
    final docRef = _db.collection('alerts').doc(alertId);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(docRef);
      if (!snapshot.exists) return;

      int currentUpvotes = snapshot.data()?['upvotes'] ?? 0;
      int currentDownvotes = snapshot.data()?['downvotes'] ?? 0;

      if (isPositive) {
        transaction.update(docRef, {'upvotes': currentUpvotes + 1});
      } else {
        transaction.update(docRef, {'downvotes': currentDownvotes + 1});
      }
    });
  }

  // Remove alert (if cleared)
  Future<void> clearAlert(String alertId) async {
    await _db.collection('alerts').doc(alertId).update({
      'isActive': false,
      'clearedAt': DateTime.now(),
    });
  }
}
