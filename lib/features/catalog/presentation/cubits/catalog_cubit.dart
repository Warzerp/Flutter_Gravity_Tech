import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/models/product.dart';
import '../../domain/repositories/product_repository.dart';

part 'catalog_state.dart';

class CatalogCubit extends Cubit<CatalogState> {
  final ProductRepository productRepository;

  // Cache local para filtrado sin llamadas extra al backend
  List<Product> _allProducts = [];

  // Filtros activos
  String _searchQuery = '';
  String _categoryFilter = '';
  String _priceFilter = ''; // 'low' | 'mid' | 'high' | ''

  CatalogCubit({required this.productRepository}) : super(CatalogInitial());

  Future<void> loadProducts() async {
    emit(CatalogLoading());
    try {
      _allProducts = await productRepository.getAll();
      _searchQuery = '';
      _categoryFilter = '';
      _priceFilter = '';
      emit(CatalogLoaded(products: _allProducts, all: _allProducts));
    } catch (e) {
      emit(CatalogError(e.toString()));
    }
  }

  void search(String query) {
    _searchQuery = query.trim().toLowerCase();
    _applyFilters();
  }

  void filterByCategory(String category) {
    _categoryFilter = category;
    _applyFilters();
  }

  // priceFilter: 'low' (<1_000_000), 'mid' (1M-3M), 'high' (>3M), '' = todos
  void filterByPrice(String priceRange) {
    _priceFilter = priceRange;
    _applyFilters();
  }

  void clearFilters() {
    _searchQuery = '';
    _categoryFilter = '';
    _priceFilter = '';
    _applyFilters();
  }

  void _applyFilters() {
    List<Product> filtered = List.from(_allProducts);

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((p) {
        return p.name.toLowerCase().contains(_searchQuery) ||
            p.description.toLowerCase().contains(_searchQuery);
      }).toList();
    }

    if (_categoryFilter.isNotEmpty) {
      filtered = filtered
          .where((p) =>
              (p.category ?? '').toLowerCase() ==
              _categoryFilter.toLowerCase())
          .toList();
    }

    switch (_priceFilter) {
      case 'low':
        filtered = filtered.where((p) => p.price < 1000000).toList();
        break;
      case 'mid':
        filtered = filtered
            .where((p) => p.price >= 1000000 && p.price <= 3000000)
            .toList();
        break;
      case 'high':
        filtered = filtered.where((p) => p.price > 3000000).toList();
        break;
    }

    emit(CatalogLoaded(products: filtered, all: _allProducts));
  }
}
