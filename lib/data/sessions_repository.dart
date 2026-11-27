import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/game_session.dart';

abstract class SessionsRepository {
  Future<List<GameSession>> getSessions();
  Future<void> addSession(GameSession session);
  Future<void> updateSession(GameSession session);
  Future<void> deleteSession(String id);
}

class FirestoreSessionsRepository implements SessionsRepository {
  FirestoreSessionsRepository({FirebaseFirestore? db, FirebaseAuth? auth})
      : _col = (db ?? FirebaseFirestore.instance).collection('sessions'),
        _auth = auth ?? FirebaseAuth.instance;

  final CollectionReference<Map<String, dynamic>> _col;
  final FirebaseAuth _auth;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw StateError('User is not signed in');
    return user.uid;
  }

  Map<String, dynamic> _toMap(GameSession s) =>
      {...(s.toJson()..remove('id')), 'ownerId': _uid};

  @override
  Future<List<GameSession>> getSessions() async {
    final user = _auth.currentUser;
    if (user == null) return [];
    final snap = await _col.where('ownerId', isEqualTo: user.uid).get();
    return snap.docs
        .map((d) => GameSession.fromJson({...d.data(), 'id': d.id}))
        .toList();
  }

  @override
  Future<void> addSession(GameSession s) => _col.doc(s.id).set(_toMap(s));

  @override
  Future<void> updateSession(GameSession s) => _col.doc(s.id).update(_toMap(s));

  @override
  Future<void> deleteSession(String id) => _col.doc(id).delete();
}