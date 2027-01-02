import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/photo.dart';
import '../services/services.dart';

class FormPhotoPage extends StatefulWidget {
  final Photo? photo; // null = mode Tambah, terisi = mode Edit

  const FormPhotoPage({super.key, this.photo});

  @override
  State<FormPhotoPage> createState() => _FormPhotoPageState();
}

class _FormPhotoPageState extends State<FormPhotoPage> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  XFile? _pickedImage;
  Uint8List? _imageBytes;
  bool _isSaving = false;

  bool get _isEdit => widget.photo != null;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.photo?.title ?? '');
    _descriptionController =
        TextEditingController(text: widget.photo?.description ?? '');
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pilihGambar(ImageSource source) async {
    if (_isSaving) return;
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

  Future<void> _simpanFoto() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    if (!_isEdit && _pickedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan pilih foto terlebih dahulu')),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      if (_isEdit) {
        await photoService.updatePhoto(
          photo: widget.photo!,
          title: _titleController.text,
          description: _descriptionController.text,
          newImage: _pickedImage,
        );
      } else {
        await photoService.createPhoto(
          title: _titleController.text,
          description: _descriptionController.text,
          image: _pickedImage!,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit ? 'Foto berhasil diperbarui' : 'Foto berhasil ditambahkan',
          ),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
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
        child: Form(
          key: _formKey,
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
                      onPressed: _isSaving
                          ? null
                          : () => _pilihGambar(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: const Text('Galeri'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isSaving
                          ? null
                          : () => _pilihGambar(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined),
                      label: const Text('Kamera'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _titleController,
                enabled: !_isSaving,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Judul Foto',
                  hintText: 'Masukkan judul foto',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul foto wajib diisi';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descriptionController,
                enabled: !_isSaving,
                maxLines: 3,
                textInputAction: TextInputAction.newline,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi (Opsional)',
                  hintText: 'Tambahkan catatan atau deskripsi foto',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _isSaving ? null : _simpanFoto,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: _isSaving
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
                    : Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Foto'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}