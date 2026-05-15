import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../cubits/catalog_cubit.dart';
import '../cubits/review_cubit.dart';
import '../../domain/models/product.dart';
import '../../../../shared/widgets/star_rating.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../cart/presentation/cubits/cart_cubit.dart';

class ProductDetailScreen extends StatefulWidget {
  final int productId;
  const ProductDetailScreen({super.key, required this.productId});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  Product? _product;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProduct();
  }

  Future<void> _loadProduct() async {
    try {
      final repo = context.read<CatalogCubit>().productRepository;
      final product = await repo.getById(widget.productId);
      if (mounted) {
        setState(() {
          _product = product;
          _loading = false;
        });
        // Cargar reseñas al mismo tiempo
        context.read<ReviewCubit>().loadReviews(widget.productId);
      }
    } catch (e) {
      if (mounted) setState(() { _error = e.toString(); _loading = false; });
    }
  }

  String _formatPrice(double price) {
    return NumberFormat.currency(
      locale: 'es_CO', symbol: '\$', decimalDigits: 0,
    ).format(price) + ' COP';
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _product == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(_error ?? 'Producto no encontrado')),
      );
    }
    final product = _product!;

    // El backend actualmente devuelve una sola imagen; el PageView la maneja
    final images = [
      if (product.imageUrl != null && product.imageUrl!.isNotEmpty)
        product.imageUrl!
    ];

    return Scaffold(
      appBar: AppBar(title: Text(product.name, overflow: TextOverflow.ellipsis)),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── GT-019: Galería (PageView) ───────────────
            if (images.isNotEmpty)
              SizedBox(
                height: 280,
                child: images.length == 1
                    ? CachedNetworkImage(
                        imageUrl: images.first,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorWidget: (_, __, ___) => Container(
                          color: AppTheme.surfaceDark,
                          child: const Center(
                            child: Icon(Icons.image_not_supported_outlined,
                                size: 60, color: Colors.white38),
                          ),
                        ),
                      )
                    : PageView.builder(
                        itemCount: images.length,
                        itemBuilder: (_, i) => CachedNetworkImage(
                          imageUrl: images[i],
                          fit: BoxFit.cover,
                          errorWidget: (_, __, ___) =>
                              const Icon(Icons.image_not_supported_outlined),
                        ),
                      ),
              )
            else
              Container(
                height: 280,
                color: AppTheme.surfaceDark,
                child: const Center(
                  child: Icon(Icons.image_not_supported_outlined,
                      size: 60, color: Colors.white38),
                ),
              ),

            // ── Info del producto ──────────────────────────
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre
                  Text(product.name,
                      style: Theme.of(context)
                          .textTheme
                          .headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),

                  // Rating de reseñas (se actualiza cuando carga ReviewCubit)
                  BlocBuilder<ReviewCubit, ReviewState>(
                    builder: (_, state) {
                      if (state is ReviewLoaded) {
                        return Row(
                          children: [
                            StarRating(rating: state.stats.promedio),
                            const SizedBox(width: 8),
                            Text(
                              '${state.stats.promedio.toStringAsFixed(1)}/5 '
                              '(${state.stats.total} reseña${state.stats.total != 1 ? 's' : ''})',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        );
                      }
                      return const StarRating(rating: 0);
                    },
                  ),
                  const SizedBox(height: 12),

                  // Descripción
                  Text(product.description,
                      style: const TextStyle(color: Colors.white70, height: 1.5)),
                  const SizedBox(height: 16),

                  // Precio
                  Text(
                    _formatPrice(product.price),
                    style: const TextStyle(
                      color: AppTheme.green,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Stock
                  Text(
                    '${product.stock} unidades disponibles',
                    style: const TextStyle(color: Colors.white60),
                  ),
                  const SizedBox(height: 20),

                  // Botón Agregar al carrito
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: const Text('Agregar al carrito'),
                      onPressed: product.stock > 0
                          ? () => _addToCart(context, product)
                          : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ── Sección de reseñas ─────────────────────────
            const Divider(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text('Reseñas',
                  style: Theme.of(context).textTheme.titleLarge),
            ),
            BlocBuilder<ReviewCubit, ReviewState>(
              builder: (_, state) {
                if (state is ReviewLoading) {
                  return const Center(
                      child: Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ));
                }
                if (state is ReviewError) {
                  return Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text('Error al cargar reseñas: ${state.message}',
                        style: const TextStyle(color: Colors.red)),
                  );
                }
                if (state is ReviewLoaded) {
                  if (state.reviews.isEmpty) {
                    return const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Este producto aún no tiene reseñas.',
                          style: TextStyle(color: Colors.white60)),
                    );
                  }
                  return ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.reviews.length,
                    itemBuilder: (_, i) {
                      final r = state.reviews[i];
                      return ListTile(
                        leading: StarRating(
                            rating: r.puntuacion.toDouble(), size: 16),
                        title: Text(r.comentario ?? '(Sin comentario)',
                            style: const TextStyle(fontSize: 13)),
                        subtitle: Text(r.usuarioEmail,
                            style: const TextStyle(
                                color: Colors.white54, fontSize: 11)),
                      );
                    },
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  void _addToCart(BuildContext context, Product product) {
    // CartCubit.addItem se implementa en EPIC-4 (GT-023/GT-024)
    // Por ahora mostramos un snackbar informativo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${product.name} agregado al carrito'),
        backgroundColor: AppTheme.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
