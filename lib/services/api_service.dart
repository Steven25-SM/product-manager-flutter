import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiService {
  ApiService();

  static final ApiService instance = ApiService();

  // ====== CONFIGURACIÓN SUPABASE (pega tus datos) ======
  // Project Settings > API > Project URL
  static const String _supabaseUrl = 'https://dszipkudthqrzhviuyed.supabase.co';
  // Project Settings > API > anon public key (NUNCA la service_role)
  static const String _anonKey = 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImRzemlwa3VkdGhxcnpodml1eWVkIiwicm9sZSI6ImFub24iLCJpYXQiOjE3OTY3NDgwNTYsImV4cCI6MjExMjMyNDA1Nn0.5DXDhORJy-S1cEJeaQpCkrKthsiZ7CyHHQhhqNFGDjU';
  // =====================================================

  static const String _baseUrl = 'https://dummyjson.com';
  static const Duration _timeout = Duration(seconds: 15);

  Uri get _productsUrl => Uri.parse('$_supabaseUrl/rest/v1/products');

  Map<String, String> get _headers => {
        'apikey': _anonKey,
        'Authorization': 'Bearer $_anonKey',
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Prefer': 'return=representation',
      };

  Map<String, dynamic> _toBody(Product p) => {
        'name': p.name,
        'description': p.description,
        'price': p.price,
        'stock': p.stock,
        'category': p.category,
        'image_url': p.imageUrl,
      };

  // ---------- READ (GET) ----------
  Future<List<Product>> getAllProducts() async {
    final url = Uri.parse('$_productsUrl?select=*&order=id.desc');
    try {
      final response =
          await http.get(url, headers: _headers).timeout(_timeout);
      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
        return data
            .map((e) => Product.fromMap(e as Map<String, dynamic>))
            .toList();
      }
      throw Exception('GET ${response.statusCode}: ${response.body}');
    } catch (e) {
      throw Exception('No se pudieron obtener los productos: $e');
    }
  }

  // ---------- CREATE (POST) ----------
  Future<void> insertProduct(Product product) async {
    try {
      final response = await http
          .post(_productsUrl,
              headers: _headers, body: jsonEncode(_toBody(product)))
          .timeout(_timeout);
      if (response.statusCode != 201) {
        throw Exception('POST ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('No se pudo crear el producto: $e');
    }
  }

  // ---------- UPDATE (PATCH) ----------
  Future<void> updateProduct(Product product) async {
    if (product.id == null) {
      throw Exception('El producto no tiene id');
    }
    final url = Uri.parse('$_productsUrl?id=eq.${product.id}');
    try {
      final response = await http
          .patch(url, headers: _headers, body: jsonEncode(_toBody(product)))
          .timeout(_timeout);
      if (response.statusCode != 200) {
        throw Exception('PATCH ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('No se pudo actualizar el producto: $e');
    }
  }

  // ---------- DELETE ----------
  Future<void> deleteProduct(int id) async {
    final url = Uri.parse('$_productsUrl?id=eq.$id');
    try {
      final response =
          await http.delete(url, headers: _headers).timeout(_timeout);
      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('DELETE ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      throw Exception('No se pudo eliminar el producto: $e');
    }
  }

  // Se conserva: consulta de demostración en DummyJSON.
  Future<List<Product>> fetchProducts({int limit = 20}) async {
    final url = Uri.parse('$_baseUrl/products?limit=$limit');
    try {
      final response = await http
          .get(url, headers: {'Accept': 'application/json'})
          .timeout(_timeout);
      if (response.statusCode == 200) {
        final Map<String, dynamic> data =
            jsonDecode(response.body) as Map<String, dynamic>;
        final List<dynamic> productsJson = data['products'];
        return productsJson
            .map((json) => Product.fromApiJson(json as Map<String, dynamic>))
            .toList();
      }
      throw Exception('Error al consultar la API: ${response.statusCode}');
    } catch (e) {
      throw Exception('No se pudieron obtener los productos: $e');
    }
  }
}
