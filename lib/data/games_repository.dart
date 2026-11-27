import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/game.dart';

abstract class GamesRepository {
  Future<List<Game>> getGames();
  Future<void> addGame(Game game);
  Future<void> updateGame(Game game);
  Future<void> deleteGame(String id);
}

class FirestoreGamesRepository implements GamesRepository {
  FirestoreGamesRepository({FirebaseFirestore? db, FirebaseAuth? auth})
      : _col = (db ?? FirebaseFirestore.instance).collection('games'),
        _auth = auth ?? FirebaseAuth.instance;

  final CollectionReference<Map<String, dynamic>> _col;
  final FirebaseAuth _auth;

  String get _uid {
    final user = _auth.currentUser;
    if (user == null) throw StateError('User is not signed in');
    return user.uid;
  }

  Map<String, dynamic> _toMap(Game game) =>
      {...(game.toJson()..remove('id')), 'ownerId': _uid};

  @override
  Future<List<Game>> getGames() async {
    final user = _auth.currentUser;
    if (user == null) return [];
    final snap = await _col.where('ownerId', isEqualTo: user.uid).get();
    return snap.docs.map((d) => Game.fromJson({...d.data(), 'id': d.id})).toList();
  }

  @override
  Future<void> addGame(Game game) => _col.doc(game.id).set(_toMap(game));

  @override
  Future<void> updateGame(Game game) => _col.doc(game.id).update(_toMap(game));

  @override
  Future<void> deleteGame(String id) => _col.doc(id).delete();
}