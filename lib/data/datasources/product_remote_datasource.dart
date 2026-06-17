import '../../core/network/http_client.dart';
import '../models/product_model.dart';

/// Fonte de dados remota para buscar produtos da API DummyJSON.
class ProductRemoteDatasource {
  final HttpClient _httpClient;

  /// URL base para a API DummyJSON.
  static const String _baseUrl = 'https://dummyjson.com';

  /// Cria um ProductRemoteDatasource com o HttpClient informado.
  ProductRemoteDatasource({required HttpClient httpClient})
    : _httpClient = httpClient;

  /// Busca a lista de produtos via GET /products.
  /// O DummyJSON encapsula os itens na chave "products".
  /// Retorna uma lista de [ProductModel].
  Future<List<ProductModel>> getProducts() async {
    final response = await _httpClient.get('$_baseUrl/products?limit=30');

    if (response is Map<String, dynamic> && response['products'] is List) {
      final items = response['products'] as List;
      return items
          .map((json) => ProductModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Invalid response format');
    }
  }

  /// Busca um único produto via GET /products/{id}.
  /// Retorna o [ProductModel] correspondente.
  Future<ProductModel> getProductById(int id) async {
    final response = await _httpClient.get('$_baseUrl/products/$id');

    if (response is Map<String, dynamic>) {
      return ProductModel.fromJson(response);
    } else {
      throw Exception('Invalid response format');
    }
  }
}
