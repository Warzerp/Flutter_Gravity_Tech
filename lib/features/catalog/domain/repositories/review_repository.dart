import '../models/review.dart';

abstract class ReviewRepository {
  Future<List<Review>> getByProduct(int productId);
  Future<ReviewStats> getStatsByProduct(int productId);
}
