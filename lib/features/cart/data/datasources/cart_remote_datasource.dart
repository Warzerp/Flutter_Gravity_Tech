import '../../../../core/api/api_client.dart';

class CartRemoteDatasource {
  final ApiClient apiClient;
  CartRemoteDatasource({required this.apiClient});
  Future<List<dynamic>> getCart() async {
    final res = await apiClient.dio.get('/cart');
    return (res.data['items'] as List?) ?? [];
  }
}
