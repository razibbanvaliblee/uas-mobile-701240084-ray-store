
import 'package:flutter/material.dart';

import '../main.dart';
import '../models/product.dart';
import '../services/product_service.dart';
import 'add_product_screen.dart';

class AdminProductScreen extends StatefulWidget {
  const AdminProductScreen({super.key});

  @override
  State<AdminProductScreen> createState() => _AdminProductScreenState();
}

class _AdminProductScreenState extends State<AdminProductScreen> {
  final ProductService _productService = ProductService();

  List<Product> _products = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _productService.getProducts();

      if (!mounted) return;

      setState(() {
        _products = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = 'Gagal mengambil data produk.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: bgColor,
        foregroundColor: textWhite,
        title: const Text('Kelola Produk'),
        actions: [
          IconButton(
            onPressed: _loadProducts,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(),
     floatingActionButton: FloatingActionButton(
  backgroundColor: primaryBlue,
  foregroundColor: Colors.white,
  onPressed: () async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddProductScreen(),
      ),
    );

    if (result == true) {
      _loadProducts();
    }
  },
  
  child: const Icon(Icons.add),
),
    );
  }

Future<void> _editProduct(Product product) async {
  final result = await Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => AddProductScreen(product: product),
    ),
  );

  if (result == true) {
    _loadProducts();
  }
}
  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: primaryBlue),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Text(
          _errorMessage!,
          style: const TextStyle(color: Colors.redAccent),
        ),
      );
    }

    if (_products.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 65,
              color: mutedText,
            ),
            SizedBox(height: 15),
            Text(
              'Belum ada produk.',
              style: TextStyle(
                color: textWhite,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Tekan tombol + untuk menambahkan produk.',
              style: TextStyle(color: mutedText),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadProducts,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _products.length,
        itemBuilder: (context, index) {
          final product = _products[index];

          return Card(
            color: cardColor,
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: primaryBlue,
                child: Icon(
                  Icons.gamepad,
                  color: Colors.white,
                ),
              ),
              title: Text(
                product.name,
                style: const TextStyle(
                  color: textWhite,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                '${product.category}\nRp ${product.price}',
                style: const TextStyle(color: mutedText),
              ),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(
                 Icons.edit_outlined,
                 color: primaryBlue,
               ),
               tooltip: 'Edit Produk',
               onPressed: () => _editProduct(product),
              ),  
            ),
          );
        },
      ),
    );
  }
}
