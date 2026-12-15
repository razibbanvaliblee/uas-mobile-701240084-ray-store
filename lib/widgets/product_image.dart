
import 'dart:io';

import 'package:flutter/material.dart';

class ProductImage extends StatelessWidget {
  final String image;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius borderRadius;

  const ProductImage({
    super.key,
    required this.image,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius = BorderRadius.zero,
  });

  Widget _buildImage() {
    if (image.isEmpty) {
      return _buildPlaceholder();
    }

    if (image.startsWith('assets/')) {
      return Image.asset(
        image,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, _, _) => _buildPlaceholder(),
      );
    }

    return Image.file(
      File(image),
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, _, _) => _buildPlaceholder(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius,
      child: GestureDetector(
        onTap: image.isEmpty
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _FullScreenImage(image: image),
                  ),
                );
              },
        child: _buildImage(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.white10,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: Colors.white54,
        size: 36,
      ),
    );
  }
}

class _FullScreenImage extends StatelessWidget {
  final String image;

  const _FullScreenImage({required this.image});

  @override
  Widget build(BuildContext context) {
    final imageWidget = image.startsWith('assets/')
        ? Image.asset(image)
        : Image.file(File(image));

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Foto Produk'),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 0.5,
          maxScale: 5,
          child: imageWidget,
        ),
      ),
    );
  }
}
