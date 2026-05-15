import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/cart_repository.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final CartRepository cartRepository;
  CartCubit({required this.cartRepository}) : super(const CartInitial());

  Future<void> loadCart() async {
    emit(const CartLoading());
    try {
      final items = await cartRepository.getCart();
      final total = 0.0; // calcular desde items
      emit(CartLoaded(items: items, total: total, itemCount: items.length));
    } catch (e) {
      emit(CartError(e.toString()));
    }
  }
}
