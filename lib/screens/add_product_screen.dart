
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../main.dart';
import '../models/product.dart';
import '../services/product_service.dart';

class AddProductScreen extends StatefulWidget {
  final Product? product;

  const AddProductScreen({
    super.key,
    this.product,
  });

  @override
  State<AddProductScreen> createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final ProductService _productService = ProductService();
  final ImagePicker _picker = ImagePicker();

  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();

  static const int _maxImages = 5;

  final List<String> _imagePaths = [];

  bool _isSaving = false;
  bool _isPickingImage = false;
  bool _isLoadingImages = false;

  @override
  void initState() {
    super.initState();

    final product = widget.product;

    if (product != null) {
      _nameController.text = product.name;
      _categoryController.text = product.category;
      _descriptionController.text = product.description;
      _priceController.text = product.price.toString();

      _loadExistingImages(product);
    }
  }

  // Memuat foto produk ketika mengedit.
  Future<void> _loadExistingImages(Product product) async {
    setState(() => _isLoadingImages = true);

    try {
      List<String> images;

      if (product.id != null) {
        images = await _productService.getProductImages(product.id!);
      } else {
        images = [];
      }

      // Produk lama mungkin belum memiliki data di tabel foto.
      if (images.isEmpty && product.image.isNotEmpty) {
        images = [product.image];
      }

      if (!mounted) return;

      setState(() {
        _imagePaths.addAll(images.take(_maxImages));
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Gagal memuat foto produk.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoadingImages = false);
      }
    }
  }

  // Memilih beberapa foto sekaligus dari galeri.
  Future<void> _pickImages() async {
    if (_imagePaths.length >= _maxImages) {
      _showMessage('Maksimal 5 foto untuk setiap produk.');
      return;
    }

    try {
      setState(() => _isPickingImage = true);

      final selectedImages = await _picker.pickMultiImage(
        imageQuality: 85,
      );

      if (selectedImages.isEmpty) return;

      final remainingSlots = _maxImages - _imagePaths.length;

      if (selectedImages.length > remainingSlots) {
        _showMessage(
          'Hanya $remainingSlots foto yang dapat ditambahkan.',
        );
      }

      final imagesToSave = selectedImages.take(remainingSlots);

      final appDirectory = await getApplicationDocumentsDirectory();

      final imageDirectory = Directory(
        '${appDirectory.path}/product_images',
      );

      if (!await imageDirectory.exists()) {
        await imageDirectory.create(recursive: true);
      }

      final newPaths = <String>[];

      for (final selectedImage in imagesToSave) {
        final fileName =
            'product_${DateTime.now().microsecondsSinceEpoch}_${newPaths.length}.jpg';

        final savedImage = await File(selectedImage.path).copy(
          '${imageDirectory.path}/$fileName',
        );

        newPaths.add(savedImage.path);
      }

      if (!mounted) return;

      setState(() {
        _imagePaths.addAll(newPaths);
      });
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal memilih gambar. Silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _isPickingImage = false);
      }
    }
  }

  // Menghapus foto dari daftar pilihan.
  void _removeImage(int index) {
    setState(() {
      _imagePaths.removeAt(index);
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  // Menyimpan produk dan seluruh fotonya.
  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    if (_imagePaths.isEmpty) {
      _showMessage('Silakan pilih minimal 1 foto produk.');
      return;
    }

    if (_imagePaths.length > _maxImages) {
      _showMessage('Maksimal 5 foto untuk setiap produk.');
      return;
    }

    setState(() => _isSaving = true);

    try {
      final product = Product(
        id: widget.product?.id,
        name: _nameController.text.trim(),
        category: _categoryController.text.trim(),
        description: _descriptionController.text.trim(),
        image: _imagePaths.first,
        images: List<String>.from(_imagePaths),
        price: int.parse(_priceController.text.trim()),
        createdAt: widget.product?.createdAt,
      );

      if (widget.product == null) {
        await _productService.addProduct(product);
      } else {
        await _productService.updateProduct(product);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.product == null
                ? 'Produk berhasil ditambahkan.'
                : 'Produk berhasil diperbarui.',
          ),
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _showMessage('Gagal menyimpan produk. Silakan coba lagi.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String message,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboardType,
        style: const TextStyle(color: textWhite),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.white70),
          filled: true,
          fillColor: cardColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Colors.white12),
          ),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return message;
          }

          if (keyboardType == TextInputType.number) {
            final price = int.tryParse(value.trim());

            if (price == null || price < 0) {
              return 'Masukkan harga berupa angka yang valid.';
            }
          }

          return null;
        },
      ),
    );
  }

  // Menampilkan pratinjau seluruh foto produk.
  Widget _buildImagePicker() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Foto Produk',
            style: TextStyle(
              color: textWhite,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Tambahkan maksimal $_maxImages foto. '
            'Foto pertama menjadi foto utama.',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),

          if (_isLoadingImages)
            const Center(
              child: CircularProgressIndicator(),
            )
          else if (_imagePaths.isEmpty)
            Container(
              width: double.infinity,
              height: 150,
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.image_outlined,
                    color: Colors.white54,
                    size: 50,
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Belum ada foto dipilih',
                    style: TextStyle(color: Colors.white54),
                  ),
                ],
              ),
            )
          else
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: List.generate(
                _imagePaths.length,
                (index) {
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        width: 100,
                        height: 110,
                        decoration: BoxDecoration(
                          color: cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: index == 0
                                ? primaryBlue
                                : Colors.white12,
                            width: index == 0 ? 2 : 1,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.file(
                            File(_imagePaths[index]),
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.broken_image,
                              color: Colors.white54,
                            ),
                          ),
                        ),
                      ),
                      if (index == 0)
                        Positioned(
                          bottom: 5,
                          left: 5,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: primaryBlue,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text(
                              'Utama',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                      Positioned(
                        top: -8,
                        right: -8,
                        child: IconButton(
                          onPressed: () => _removeImage(index),
                          icon: const Icon(
                            Icons.cancel,
                            color: Colors.redAccent,
                          ),
                          iconSize: 24,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _isPickingImage ||
                      _isLoadingImages ||
                      _imagePaths.length >= _maxImages
                  ? null
                  : _pickImages,
              icon: _isPickingImage
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(Icons.photo_library_outlined),
              label: Text(
                _isPickingImage
                    ? 'Memilih gambar...'
                    : 'Pilih Foto dari Galeri '
                        '(${_imagePaths.length}/$_maxImages)',
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: textWhite,
                padding: const EdgeInsets.symmetric(vertical: 14),
                side: const BorderSide(color: primaryBlue),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _categoryController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: textWhite,
        title: Text(
          widget.product == null ? 'Tambah Produk' : 'Edit Produk',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              _buildImagePicker(),
              _buildTextField(
                label: 'Nama Produk',
                controller: _nameController,
                message: 'Nama produk wajib diisi.',
              ),
              _buildTextField(
                label: 'Kategori Game',
                controller: _categoryController,
                message: 'Kategori game wajib diisi.',
              ),
              _buildTextField(
                label: 'Deskripsi',
                controller: _descriptionController,
                message: 'Deskripsi wajib diisi.',
                maxLines: 3,
              ),
              _buildTextField(
                label: 'Harga (Rp)',
                controller: _priceController,
                message: 'Harga wajib diisi.',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSaving || _isPickingImage ||
                          _isLoadingImages
                      ? null
                      : _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: _isSaving
                      ? const CircularProgressIndicator(
                          color: Colors.white,
                        )
                      : Text(
                          widget.product == null
                              ? 'Simpan Produk'
                              : 'Simpan Perubahan',
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
