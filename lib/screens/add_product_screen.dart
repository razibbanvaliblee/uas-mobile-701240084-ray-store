
import 'package:flutter/material.dart';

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

  final _nameController = TextEditingController();
  final _categoryController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _imageController = TextEditingController();
  final _priceController = TextEditingController();

  bool _isSaving = false;

  @override
void initState() {
  super.initState();

  final product = widget.product;

  if (product != null) {
    _nameController.text = product.name;
    _categoryController.text = product.category;
    _descriptionController.text = product.description;
    _imageController.text = product.image;
    _priceController.text = product.price.toString();
  }
}

  Future<void> _saveProduct() async {
  if (!_formKey.currentState!.validate()) return;

  setState(() => _isSaving = true);

  try {
    final product = Product(
      id: widget.product?.id,
      name: _nameController.text.trim(),
      category: _categoryController.text.trim(),
      description: _descriptionController.text.trim(),
      image: _imageController.text.trim(),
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

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Gagal menyimpan produk.')),
    );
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
            borderSide: BorderSide(color: Colors.white12),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: textWhite,
        title: Text(widget.product == null ? 'Tambah Produk' : 'Edit Produk'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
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
                label: 'Path Gambar',
                controller: _imageController,
                message: 'Path gambar wajib diisi.',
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
                  onPressed: _isSaving ? null : _saveProduct,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                 child: _isSaving
    ? const CircularProgressIndicator(color: Colors.white)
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
