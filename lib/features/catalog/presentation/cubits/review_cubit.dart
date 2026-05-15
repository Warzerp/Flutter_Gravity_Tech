import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/models/review.dart';
import '../../domain/repositories/review_repository.dart';

// ── States ────────────────────────────────────────────────

abstract class ReviewState extends Equatable {
  const ReviewState();
  @override
  List<Object?> get props => [];
}

class ReviewInitial extends ReviewState {}

class ReviewLoading extends ReviewState {}

class ReviewLoaded extends ReviewState {
  final List<Review> reviews;
  final ReviewStats stats;
  const ReviewLoaded({required this.reviews, required this.stats});

  @override
  List<Object?> get props => [reviews, stats];
}

class ReviewError extends ReviewState {
  final String message;
  const ReviewError(this.message);

  @override
  List<Object?> get props => [message];
}

// ── Cubit ─────────────────────────────────────────────────

class ReviewCubit extends Cubit<ReviewState> {
  final ReviewRepository reviewRepository;

  ReviewCubit({required this.reviewRepository}) : super(ReviewInitial());

  Future<void> loadReviews(int productId) async {
    emit(ReviewLoading());
    try {
      final results = await Future.wait([
        reviewRepository.getByProduct(productId),
        reviewRepository.getStatsByProduct(productId),
      ]);
      emit(ReviewLoaded(
        reviews: results[0] as List<Review>,
        stats:   results[1] as ReviewStats,
      ));
    } catch (e) {
      emit(ReviewError(e.toString()));
    }
  }
}
