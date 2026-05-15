import '../../../../core/api/api_client.dart';
import '../../domain/models/review.dart';

class ReviewRemoteDatasource {
  final ApiClient apiClient;

  ReviewRemoteDatasource({required this.apiClient});

  // GET /api/reviews/product/:productId
  // → { "reviews": [...], "stats": { "promedio": "4.1", "total": "2" } }
  Future<Map<String, dynamic>> getByProduct(int productId) async {
    final res = await apiClient.dio.get('/reviews/product/$productId');
    return res.data as Map<String, dynamic>;
  }
}
