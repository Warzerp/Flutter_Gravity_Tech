import '../../domain/models/review.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_remote_datasource.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDatasource remoteDatasource;

  ReviewRepositoryImpl({required this.remoteDatasource});

  @override
  Future<List<Review>> getByProduct(int productId) async {
    final data = await remoteDatasource.getByProduct(productId);
    final list = data['reviews'] as List<dynamic>;
    return list.map((e) => Review.fromJson(e as Map<String, dynamic>)).toList();
  }

  @override
  Future<ReviewStats> getStatsByProduct(int productId) async {
    final data = await remoteDatasource.getByProduct(productId);
    return ReviewStats.fromJson(data['stats'] as Map<String, dynamic>);
  }
}
