import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:intl/intl.dart';
import '../../domain/models/product.dart';
import '../../../../core/theme/app_theme.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onTap;

  const ProductCard({super.key, required this.product, required this.onTap});

  // Formatea el precio en COP: $499.000 COP
  String _formatPrice(double price) {
    final formatter = NumberFormat.currency(
      locale: 'es_CO',
      symbol: '\$',
      decimalDigits: 0,
    );
    return '${formatter.format(price)} COP';
  }

  Color _stockColor(int stock) {
    if (stock < 5)  return Colors.red;
    if (stock < 20) return Colors.orange;
    return AppTheme.green;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Imagen ──────────────────────────────────
            AspectRatio(
              aspectRatio: 4 / 3,
              child: CachedNetworkImage(
                imageUrl: product.imageUrl ?? '',
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                  color: AppTheme.surfaceDark,
                  child: const Center(
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
                errorWidget: (_, __, ___) => Container(
                  color: AppTheme.surfaceDark,
                  child: const Center(
                    child: Icon(Icons.image_not_supported_outlined,
                        size: 40, color: Colors.white38),
                  ),
                ),
              ),
            ),

            // ── Info ─────────────────────────────────────
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre
                  Text(
                    product.name,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),

                  // Badges: categoría + stock
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (product.category != null)
                        _Badge(
                          label: product.category!,
                          color: AppTheme.cyan,
                          textColor: const Color(0xFF001A22),
                        ),
                      _Badge(
                        label: '${product.stock} disponibles',
                        color: _stockColor(product.stock).withOpacity(0.2),
                        textColor: _stockColor(product.stock),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Precio
                  Text(
                    _formatPrice(product.price),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppTheme.green,
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;

  const _Badge({
    required this.label,
    required this.color,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}
