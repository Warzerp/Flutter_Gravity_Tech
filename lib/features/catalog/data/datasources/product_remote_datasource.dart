import '../../../../core/api/api_client.dart';
import '../../domain/models/product.dart';

class ProductRemoteDatasource {
  final ApiClient apiClient;

  ProductRemoteDatasource({required this.apiClient});

  // GET /api/products → { "products": [...] }
  Future<List<Product>> getAll() async {
    final res = await apiClient.dio.get('/products');
    final list = res.data['products'] as List<dynamic>;
    return list.map((e) => Product.fromJson(e as Map<String, dynamic>)).toList();
  }

  // GET /api/products/:id → { "product": {...} }
  Future<Product> getById(int id) async {
    final res = await apiClient.dio.get('/products/$id');
    return Product.fromJson(res.data['product'] as Map<String, dynamic>);
  }
}
