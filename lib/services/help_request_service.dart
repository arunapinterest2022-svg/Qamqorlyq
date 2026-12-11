import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/help_request_model.dart';

class HelpRequestService {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  final FirebaseAuth _auth = FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _requests =>
      _firestore.collection('help_requests');

  Future<Map<String, dynamic>> _getProfile() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Алдымен жүйеге кіріңіз.');
    }

    final profile = await _firestore
        .collection('users')
        .doc(user.uid)
        .get();

    if (!profile.exists || profile.data() == null) {
      throw Exception('Пайдаланушы профилі табылмады.');
    }

    return profile.data()!;
  }

  // Жаңа көмек өтінішін жасау
  Future<void> createRequest({
    required String category,
    required String description,
    required String address,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Жүйеге қайта кіріңіз.');
    }

    final profile = await _getProfile();

    if (profile['role'] != 'elderly') {
      throw Exception(
        'Өтінішті тек көмекке мұқтаж пайдаланушы бере алады.',
      );
    }

    await _requests.add({
      'ownerId': user.uid,
      'ownerName': profile['name']?.toString() ?? 'Пайдаланушы',
      'category': category,
      'description': description.trim(),
      'address': address.trim(),
      'status': 'pending',
      'acceptedBy': null,
      'acceptedByName': null,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  // Өз өтініштерін көру
  Stream<List<HelpRequestModel>> myRequestsStream() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Пайдаланушы жүйеге кірмеген.');
    }

    return _requests
        .where('ownerId', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      final result = snapshot.docs
          .map(HelpRequestModel.fromDocument)
          .toList();

      result.sort((a, b) {
        return (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000));
      });

      return result;
    });
  }

  // Қабылданбаған өтініштер
  Stream<List<HelpRequestModel>> availableRequestsStream() {
    return _requests
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .map((snapshot) {
      final result = snapshot.docs
          .map(HelpRequestModel.fromDocument)
          .toList();

      result.sort((a, b) {
        return (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000));
      });

      return result;
    });
  }

  // Өзім қабылдаған өтініштер
  Stream<List<HelpRequestModel>> acceptedRequestsStream() {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Пайдаланушы жүйеге кірмеген.');
    }

    return _requests
        .where('acceptedBy', isEqualTo: user.uid)
        .snapshots()
        .map((snapshot) {
      final result = snapshot.docs
          .map(HelpRequestModel.fromDocument)
          .toList();

      result.sort((a, b) {
        return (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000));
      });

      return result;
    });
  }

  // Өтінішті қабылдау
  Future<void> acceptRequest(String requestId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Жүйеге қайта кіріңіз.');
    }

    final profile = await _getProfile();

    if (profile['role'] != 'caregiver') {
      throw Exception('Бұл әрекет тек көмекшілерге арналған.');
    }

    final name = profile['name']?.toString() ?? 'Көмекші';

    await _firestore.runTransaction((transaction) async {
      final reference = _requests.doc(requestId);
      final document = await transaction.get(reference);

      if (!document.exists) {
        throw Exception('Өтініш табылмады.');
      }

      final data = document.data()!;

      if (data['status'] != 'pending') {
        throw Exception('Бұл өтінішті басқа адам қабылдаған болуы мүмкін.');
      }

      transaction.update(reference, {
        'status': 'accepted',
        'acceptedBy': user.uid,
        'acceptedByName': name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  // Орындалған деп белгілеу
  Future<void> completeRequest(String requestId) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('Жүйеге қайта кіріңіз.');
    }

    await _firestore.runTransaction((transaction) async {
      final reference = _requests.doc(requestId);
      final document = await transaction.get(reference);

      if (!document.exists) {
        throw Exception('Өтініш табылмады.');
      }

      final data = document.data()!;

      if (data['acceptedBy'] != user.uid ||
          data['status'] != 'accepted') {
        throw Exception('Бұл өтінішті аяқтауға рұқсатыңыз жоқ.');
      }

      transaction.update(reference, {
        'status': 'completed',
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }
}