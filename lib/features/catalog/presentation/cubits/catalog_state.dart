part of 'catalog_cubit.dart';

abstract class CatalogState extends Equatable {
  const CatalogState();

  @override
  List<Object?> get props => [];
}

class CatalogInitial extends CatalogState {}

class CatalogLoading extends CatalogState {}

class CatalogLoaded extends CatalogState {
  final List<Product> products;  // lista filtrada que se muestra
  final List<Product> all;       // lista completa sin filtrar

  const CatalogLoaded({required this.products, required this.all});

  @override
  List<Object?> get props => [products, all];
}

class CatalogError extends CatalogState {
  final String message;
  const CatalogError(this.message);

  @override
  List<Object?> get props => [message];
}
