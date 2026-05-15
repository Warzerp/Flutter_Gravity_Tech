import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../cubits/catalog_cubit.dart';
import '../widgets/product_card.dart';
import '../../../../core/theme/app_theme.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  final _searchController = TextEditingController();
  Timer? _debounce;

  // Categorías reales del backend (tabla ecommerce.categoria)
  static const _categories = [
    '',
    'Tecnología',
    'Calzado',
    'Ropa',
    'Deportes',
    'Hogar',
    'Accesorios',
    'Libros',
  ];

  String _selectedCategory = '';

  @override
  void initState() {
    super.initState();
    // Cargar productos si aún no se han cargado
    final state = context.read<CatalogCubit>().state;
    if (state is CatalogInitial) {
      context.read<CatalogCubit>().loadProducts();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  // GT-018: debounce 300ms para la búsqueda
  void _onSearchChanged(String query) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<CatalogCubit>().search(query);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Gravity Tech')),
      body: Column(
        children: [
          _SearchBar(
            controller: _searchController,
            onChanged: _onSearchChanged,
            categories: _categories,
            selectedCategory: _selectedCategory,
            onCategoryChanged: (cat) {
              setState(() => _selectedCategory = cat ?? '');
              context.read<CatalogCubit>().filterByCategory(cat ?? '');
            },
            onClear: () {
              _searchController.clear();
              setState(() => _selectedCategory = '');
              context.read<CatalogCubit>().clearFilters();
            },
          ),
          Expanded(
            child: BlocBuilder<CatalogCubit, CatalogState>(
              builder: (context, state) {
                if (state is CatalogLoading || state is CatalogInitial) {
                  return _ShimmerGrid();
                }
                if (state is CatalogError) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(state.message, textAlign: TextAlign.center),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () =>
                              context.read<CatalogCubit>().loadProducts(),
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                }
                if (state is CatalogLoaded) {
                  if (state.products.isEmpty) {
                    return const Center(
                      child: Text('No se encontraron productos.'),
                    );
                  }
                  // GT-036: Pull-to-refresh
                  return RefreshIndicator(
                    onRefresh: () =>
                        context.read<CatalogCubit>().loadProducts(),
                    child: GridView.builder(
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.65,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount: state.products.length,
                      itemBuilder: (context, index) {
                        final product = state.products[index];
                        return ProductCard(
                          product: product,
                          onTap: () =>
                              context.go('/product/${product.id}'),
                        );
                      },
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── GT-018: Barra de búsqueda y filtros ───────────────────

class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String?> onCategoryChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.onChanged,
    required this.categories,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.surfaceDark,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Column(
        children: [
          // Input de búsqueda
          TextField(
            controller: controller,
            onChanged: onChanged,
            decoration: InputDecoration(
              hintText: 'Buscar artículo...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: controller.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: onClear,
                    )
                  : null,
              filled: true,
              fillColor: AppTheme.backgroundDark,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(vertical: 0),
            ),
          ),
          const SizedBox(height: 8),
          // Filtro de categoría
          Row(
            children: [
              const Text('Categoría: ',
                  style: TextStyle(
                      color: AppTheme.cyan, fontWeight: FontWeight.w600)),
              Expanded(
                child: DropdownButton<String>(
                  value: selectedCategory,
                  isExpanded: true,
                  underline: const SizedBox.shrink(),
                  items: categories.map((cat) {
                    return DropdownMenuItem(
                      value: cat,
                      child: Text(cat.isEmpty ? 'Todas' : cat),
                    );
                  }).toList(),
                  onChanged: onCategoryChanged,
                ),
              ),
              const SizedBox(width: 8),
              // Botón limpiar filtros
              TextButton.icon(
                onPressed: onClear,
                icon: const Icon(Icons.filter_alt_off, size: 16),
                label: const Text('Limpiar'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ── GT-016: Skeleton shimmer de 6 tarjetas ─────────────────

class _ShimmerGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppTheme.surfaceDark,
      highlightColor: const Color(0xFF2D3748),
      child: GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
        ),
        itemCount: 6,
        itemBuilder: (_, __) => Card(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Container(
                    color: Colors.white, width: double.infinity),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(height: 14, color: Colors.white,
                          width: double.infinity),
                      const SizedBox(height: 8),
                      Container(height: 12, color: Colors.white, width: 80),
                      const Spacer(),
                      Container(height: 16, color: Colors.white, width: 100),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
