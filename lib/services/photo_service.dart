import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/photo.dart';

class PhotoService {
  PhotoService({SupabaseClient? client})
      : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  // Sesuaikan dengan supabase/setup.sql milik Dyki jika berbeda
  static const String _table = 'photos';
  static const String _bucket = 'photos';

  Stream<List<Photo>> streamPhotos() {
    return _client
        .from(_table)
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map<Photo>(_fromMap).toList());
  }

  Future<List<Photo>> getPhotos({String? keyword}) async {
    try {
      var query = _client.from(_table).select();
      final trimmed = keyword?.trim();
      if (trimmed != null && trimmed.isNotEmpty) {
        query = query.ilike('title', '%$trimmed%');
      }
      final rows = await query.order('created_at', ascending: false);
      return rows.map<Photo>(_fromMap).toList();
    } catch (e) {
      throw Exception('Gagal mengambil daftar foto: $e');
    }
  }

  Future<Photo> createPhoto({
    required String title,
    String? description,
    required XFile image,
  }) async {
    String? uploadedPath;
    try {
      final uploaded = await _uploadImage(image);
      uploadedPath = uploaded.path;

      final cleanDescription = description?.trim();
      final row = await _client
          .from(_table)
          .insert({
        'title': title.trim(),
        'description':
        (cleanDescription == null || cleanDescription.isEmpty)
            ? null
            : cleanDescription,
        'image_url': uploaded.url,
        'image_path': uploaded.path,
      })
          .select()
          .single();

      return _fromMap(row);
    } catch (e) {
      if (uploadedPath != null) {
        await _removeFileSafely(uploadedPath);
      }
      throw Exception('Gagal menambah foto: $e');
    }
  }

  Future<Photo> updatePhoto({
    required Photo photo,
    required String title,
    String? description,
    XFile? newImage,
  }) async {
    String? newUploadedPath;
    try {
      var imageUrl = photo.imageUrl;
      var imagePath = photo.imagePath;

      if (newImage != null) {
        final uploaded = await _uploadImage(newImage);
        newUploadedPath = uploaded.path;
        imageUrl = uploaded.url;
        imagePath = uploaded.path;
      }

      final cleanDescription = description?.trim();
      final row = await _client
          .from(_table)
          .update({
        'title': title.trim(),
        'description':
        (cleanDescription == null || cleanDescription.isEmpty)
            ? null
            : cleanDescription,
        'image_url': imageUrl,
        'image_path': imagePath,
      })
          .eq('id', photo.id)
          .select()
          .single();

      if (newUploadedPath != null &&
          photo.imagePath.isNotEmpty &&
          photo.imagePath != newUploadedPath) {
        await _removeFileSafely(photo.imagePath);
      }

      return _fromMap(row);
    } catch (e) {
      if (newUploadedPath != null) {
        await _removeFileSafely(newUploadedPath);
      }
      throw Exception('Gagal memperbarui foto: $e');
    }
  }

  Future<void> deletePhoto(Photo photo) async {
    try {
      if (photo.imagePath.isNotEmpty) {
        await _client.storage.from(_bucket).remove([photo.imagePath]);
      }
      await _client.from(_table).delete().eq('id', photo.id);
    } catch (e) {
      throw Exception('Gagal menghapus foto: $e');
    }
  }

  Future<({String path, String url})> _uploadImage(XFile image) async {
    final bytes = await image.readAsBytes();
    final ext = _extractExtension(image);
    final path = '${DateTime.now().microsecondsSinceEpoch}.$ext';

    await _client.storage.from(_bucket).uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: _contentTypeFor(image, ext)),
    );

    final url = _client.storage.from(_bucket).getPublicUrl(path);
    return (path: path, url: url);
  }

  Future<void> _removeFileSafely(String path) async {
    try {
      await _client.storage.from(_bucket).remove([path]);
    } catch (_) {
      // Abaikan error pembersihan file agar error utama tetap terlihat.
    }
  }

  String _extractExtension(XFile image) {
    final candidate = image.name.isNotEmpty ? image.name : image.path;
    final dotIndex = candidate.lastIndexOf('.');
    if (dotIndex != -1 && dotIndex < candidate.length - 1) {
      final raw = candidate.substring(dotIndex + 1).toLowerCase();
      if (raw == 'jpg' || raw == 'jpeg' || raw == 'png' || raw == 'webp' || raw == 'gif') {
        return raw == 'jpeg' ? 'jpg' : raw;
      }
    }
    return 'jpg';
  }

  String _contentTypeFor(XFile image, String ext) {
    if (image.mimeType != null && image.mimeType!.isNotEmpty) {
      return image.mimeType!;
    }
    switch (ext) {
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }

  Photo _fromMap(Map<String, dynamic> map) {
    return Photo(
      id: (map['id'] as num).toInt(),
      title: (map['title'] ?? '').toString(),
      description: map['description'] as String?,
      imageUrl: (map['image_url'] ?? '').toString(),
      imagePath: (map['image_path'] ?? '').toString(),
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'].toString()).toLocal()
          : DateTime.now(),
    );
  }
}