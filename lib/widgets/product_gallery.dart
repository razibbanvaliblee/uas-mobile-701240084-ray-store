
import 'dart:io';
import 'package:flutter/material.dart';

import '../models/product.dart';
import '../main.dart';

class ProductGallery extends StatefulWidget {
  final Product product;

  const ProductGallery({
    super.key,
    required this.product,
  });

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  late final List<String> _images;
  late final PageController _pageController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _images = widget.product.allImages;
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Widget _buildImage(
    String path, {
    BoxFit fit = BoxFit.contain,
  }) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: fit,
        errorBuilder: (_, _, _) => _placeholder(),
      );
    }

    return Image.file(
      File(path),
      fit: fit,
      errorBuilder: (_, _, _) => _placeholder(),
    );
  }

  Widget _placeholder() {
    return Container(
      color: cardColor,
      alignment: Alignment.center,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: mutedText,
        size: 40,
      ),
    );
  }

  void _openFullScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FullScreenProductGallery(
          images: _images,
          initialIndex: _selectedIndex,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_images.isEmpty) {
      return SizedBox(
        height: 250,
        width: double.infinity,
        child: _placeholder(),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: _openFullScreen,
          child: SizedBox(
            height: 270,
            width: double.infinity,
            child: PageView.builder(
              controller: _pageController,
              itemCount: _images.length,
              onPageChanged: (index) {
                setState(() {
                  _selectedIndex = index;
                });
              },
              itemBuilder: (context, index) {
                return _buildImage(
                  _images[index],
                  fit: BoxFit.contain,
                );
              },
            ),
          ),
        ),

        if (_images.length > 1) ...[
          const SizedBox(height: 12),

          SizedBox(
            height: 76,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _images.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: 10),
              itemBuilder: (context, index) {
                final isSelected = index == _selectedIndex;

                return GestureDetector(
                  onTap: () {
                    _pageController.animateToPage(
                      index,
                      duration:
                          const Duration(milliseconds: 250),
                      curve: Curves.easeInOut,
                    );
                  },
                  child: Container(
                    width: 76,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isSelected
                            ? primaryBlue
                            : Colors.white24,
                        width: isSelected ? 2.5 : 1,
                      ),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: _buildImage(
                        _images[index],
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          Center(
            child: Text(
              'Foto ${_selectedIndex + 1} dari ${_images.length}',
              style: const TextStyle(
                color: mutedText,
                fontSize: 12,
              ),
            ),
          ),
        ] else
          const SizedBox(height: 12),
      ],
    );
  }
}

class FullScreenProductGallery extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const FullScreenProductGallery({
    super.key,
    required this.images,
    required this.initialIndex,
  });

  @override
  State<FullScreenProductGallery> createState() =>
      _FullScreenProductGalleryState();
}

class _FullScreenProductGalleryState
    extends State<FullScreenProductGallery> {
  late final PageController _controller;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _controller = PageController(
      initialPage: widget.initialIndex,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _buildFullImage(String path) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.contain,
      );
    }

    return Image.file(
      File(path),
      fit: BoxFit.contain,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          '${_currentIndex + 1} / ${widget.images.length}',
        ),
      ),
      body: PageView.builder(
        controller: _controller,
        itemCount: widget.images.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        itemBuilder: (context, index) {
          return Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 5,
              child: _buildFullImage(widget.images[index]),
            ),
          );
        },
      ),
    );
  }
}
