import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ProductApiService {
  static const String apiUrl = 'https://dummyjson.com/products?limit=12';

  Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse(apiUrl),
        headers: {
          'Accept': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 5),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final List productsJson = data['products'];

        final List<Product> products = productsJson
            .map((item) => Product.fromJson(item as Map<String, dynamic>))
            .toList();

        final List<Product> productsWithImages = [];

        for (final product in products) {
          final imageBase64 = await _downloadImageAsBase64(product.imageUrl);

          productsWithImages.add(
            product.copyWith(
              cachedImageBase64: imageBase64,
            ),
          );
        }

        return productsWithImages;
      } else if (response.statusCode == 404) {
        throw Exception('Products not found');
      } else if (response.statusCode == 401) {
        throw Exception('Unauthorized request');
      } else if (response.statusCode == 500) {
        throw Exception('Server error, please try again later');
      } else {
        throw Exception('Failed to load products');
      }
    } on SocketException {
      throw Exception('No internet connection');
    } on TimeoutException {
      throw Exception('Request timeout, please try again');
    } on FormatException {
      throw Exception('Invalid data format');
    } catch (e) {
      throw Exception(e.toString());
    }
  }

  Future<String?> _downloadImageAsBase64(String imageUrl) async {
    if (imageUrl.isEmpty) return null;

    try {
      final response = await http.get(
        Uri.parse(imageUrl),
        headers: {
          'Accept': 'image/*',
        },
      ).timeout(
        const Duration(seconds: 5),
      );

      if (response.statusCode == 200) {
        return base64Encode(response.bodyBytes);
      }

      return null;
    } catch (_) {
      return null;
    }
  }
}