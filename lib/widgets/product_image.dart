import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../models/product.dart';

class ProductImage extends StatelessWidget {
  final Product product;
  final double height;
  final BoxFit fit;

  const ProductImage({
    super.key,
    required this.product,
    required this.height,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    final String? cachedImage = product.cachedImageBase64;

    if (cachedImage != null && cachedImage.isNotEmpty) {
      try {
        final Uint8List bytes = base64Decode(cachedImage);

        return Image.memory(
          bytes,
          height: height,
          width: double.infinity,
          fit: fit,
        );
      } catch (_) {
        return _placeholder();
      }
    }

    return Image.network(
      product.imageUrl,
      height: height,
      width: double.infinity,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        return _placeholder();
      },
    );
  }

  Widget _placeholder() {
    return SizedBox(
      height: height,
      child: const Center(
        child: Icon(
          Icons.devices_rounded,
          color: Colors.grey,
          size: 46,
        ),
      ),
    );
  }
}