import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'core/api/api_client.dart';
import 'core/router/app_router.dart';
import 'core/storage/auth_storage.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/presentation/cubits/auth_cubit.dart';
import 'features/cart/data/datasources/cart_remote_datasource.dart';
import 'features/cart/data/repositories/cart_repository_impl.dart';
import 'features/cart/presentation/cubits/cart_cubit.dart';
import 'features/catalog/data/datasources/product_remote_datasource.dart';
import 'features/catalog/data/datasources/review_remote_datasource.dart';
import 'features/catalog/data/repositories/product_repository_impl.dart';
import 'features/catalog/data/repositories/review_repository_impl.dart';
import 'features/catalog/presentation/cubits/catalog_cubit.dart';
import 'features/catalog/presentation/cubits/review_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ── Dependencias base ──────────────────────────────────
  final authStorage = AuthStorage();
  final apiClient   = ApiClient(authStorage: authStorage);

  // ── Repositories ───────────────────────────────────────
  final authRepo = AuthRepositoryImpl(
    remoteDatasource: AuthRemoteDatasource(apiClient: apiClient),
    authStorage: authStorage,
  );
  final cartRepo = CartRepositoryImpl(
    remoteDatasource: CartRemoteDatasource(apiClient: apiClient),
  );
  final productRepo = ProductRepositoryImpl(
    remoteDatasource: ProductRemoteDatasource(apiClient: apiClient),
  );
  final reviewRepo = ReviewRepositoryImpl(
    remoteDatasource: ReviewRemoteDatasource(apiClient: apiClient),
  );

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => AuthCubit(authRepository: authRepo)..checkSession(),
        ),
        BlocProvider(
          create: (_) => CartCubit(cartRepository: cartRepo),
        ),
        BlocProvider(
          create: (_) => CatalogCubit(productRepository: productRepo),
        ),
        // ReviewCubit base en el árbol; se sobreescribe por producto en el router
        BlocProvider(
          create: (_) => ReviewCubit(reviewRepository: reviewRepo),
        ),
      ],
      child: GravityTechApp(authStorage: authStorage),
    ),
  );
}

class GravityTechApp extends StatefulWidget {
  final AuthStorage authStorage;
  const GravityTechApp({super.key, required this.authStorage});

  @override
  State<GravityTechApp> createState() => _GravityTechAppState();
}

class _GravityTechAppState extends State<GravityTechApp> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter(authStorage: widget.authStorage);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Gravity Tech',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      routerConfig: _appRouter.router,
    );
  }
}
