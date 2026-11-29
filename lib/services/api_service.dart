
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiService {
  static const String _baseUrl = 'https://dummyjson.com';

  // Obtener productos desde DummyJSON.
  Future<List<Product>> fetchProducts({
    int limit = 20,
  }) async {
    final url = Uri.parse('$_baseUrl/products?limit=$limit');

    try {
      final response = await http
          .get(
            url,
            headers: {
              'Accept': 'application/json',
            },
          )
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body) as Map<String, dynamic>;

        final List<dynamic> productsJson = data['products'];

        return productsJson
            .map(
              (json) => Product.fromApiJson(
                json as Map<String, dynamic>,
              ),
            )
            .toList();
      } else {
        throw Exception(
          'Error al consultar la API: ${response.statusCode}',
        );
      }
    } catch (e) {
      throw Exception('No se pudieron obtener los productos: $e');
    }
  }
}
