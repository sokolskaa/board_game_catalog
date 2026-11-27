import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';

abstract class StorageRepository {
  Future<String> uploadAvatar({required String uid, required File file});
}

class SupabaseStorageRepository implements StorageRepository {
  static const _bucket = 'avatars';
  final _storage = Supabase.instance.client.storage;

  @override
  Future<String> uploadAvatar({required String uid, required File file}) async {
    final ext = file.path.split('.').last.toLowerCase();

    if (ext != 'png' && ext != 'jpg' && ext != 'jpeg' && ext != 'webp') {
      throw Exception('Непідтримуваний формат файлу: .$ext');
    }

    final contentType = switch (ext) {
      'png' => 'image/png',
      'webp' => 'image/webp',
      _ => 'image/jpeg',
    };

    final path = '$uid/avatar_${DateTime.now().millisecondsSinceEpoch}.$ext';

    await _storage
        .from(_bucket)
        .upload(path, file, fileOptions: FileOptions(contentType: contentType));

    return _storage.from(_bucket).getPublicUrl(path);
  }
}