import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/photo.dart';

class FormPhotoPage extends StatefulWidget {
  final Photo? photo; // null = mode Tambah, terisi = mode Edit

  const FormPhotoPage({super.key, this.photo});

  @override
  State<FormPhotoPage> createState() => _FormPhotoPageState();
}

class _FormPhotoPageState extends State<FormPhotoPage> {
  final ImagePicker _picker = ImagePicker();

  XFile? _pickedImage;
  Uint8List? _imageBytes;

  bool get _isEdit => widget.photo != null;

  Future<void> _pilihGambar(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        maxWidth: 1600,
        imageQuality: 80,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      if (!mounted) return;

      setState(() {
        _pickedImage = picked;
        _imageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memilih gambar: $e')),
      );
    }
  }

  Widget _buildPreview() {
    final imageBytes = _imageBytes;
    final existingPhoto = widget.photo;

    Widget content;
    if (imageBytes != null) {
      content = Image.memory(
        imageBytes,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 220,
      );
    } else if (existingPhoto != null && existingPhoto.imageUrl.isNotEmpty) {
      content = Image.network(
        existingPhoto.imageUrl,
        fit: BoxFit.cover,
        width: double.infinity,
        height: 220,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(child: CircularProgressIndicator());
        },
        errorBuilder: (context, error, stackTrace) {
          return const Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.broken_image_outlined, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text('Gagal memuat foto lama'),
              ],
            ),
          );
        },
      );
    } else {
      content = Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.image_outlined, size: 56, color: Colors.grey.shade600),
          const SizedBox(height: 8),
          Text(
            'Belum ada foto dipilih',
            style: TextStyle(color: Colors.grey.shade700),
          ),
        ],
      );
    }

    return Container(
      height: 220,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade400),
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }

  @override
  Widget build(BuildContext context) {
    final pickedImage = _pickedImage;

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Foto' : 'Tambah Foto'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildPreview(),
            if (pickedImage != null) ...[
              const SizedBox(height: 8),
              Text(
                'File dipilih: ${pickedImage.name}',
                style: Theme.of(context).textTheme.bodySmall,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pilihGambar(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Galeri'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _pilihGambar(ImageSource.camera),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Kamera'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}