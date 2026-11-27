import 'dart:io';
import 'package:flutter/material.dart';
import '../data/auth_repository.dart';
import '../data/storage_repository.dart';

class StorageProvider extends ChangeNotifier {
  StorageProvider(this._storage, this._auth);
  final StorageRepository _storage;
  final AuthRepository _auth;

  bool isUploading = false;
  String? error;

  Future<bool> uploadAvatar(String uid, File file) async {
    isUploading = true;
    error = null;
    notifyListeners();
    try {
      final url = await _storage.uploadAvatar(uid: uid, file: file);
      await _auth.updatePhotoUrl(url);
      return true;
    } on AuthException catch (e) {
      error = e.message;
      return false;
    } catch (e) {
      error = e.toString(); // Покаже точну помилку замість загальної фрази
      debugPrint('REAL ERROR: $e');
      notifyListeners();
      return false;
    } finally {
      isUploading = false;
      notifyListeners();
    }
  }
}