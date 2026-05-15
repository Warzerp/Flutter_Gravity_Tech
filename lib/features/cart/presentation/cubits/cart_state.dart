import 'package:equatable/equatable.dart';

sealed class CartState extends Equatable {
  const CartState();
  @override
  List<Object?> get props => [];
}

class CartInitial extends CartState { const CartInitial(); }
class CartLoading extends CartState { const CartLoading(); }
class CartLoaded extends CartState {
  final List<dynamic> items;
  final double total;
  final int itemCount;
  const CartLoaded({required this.items, required this.total, required this.itemCount});
  @override
  List<Object?> get props => [items, total, itemCount];
}
class CartError extends CartState {
  final String message;
  const CartError(this.message);
  @override
  List<Object?> get props => [message];
}
