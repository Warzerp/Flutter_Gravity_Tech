import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../storage/auth_storage.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/catalog/presentation/screens/product_list_screen.dart';
import '../../features/catalog/presentation/screens/product_detail_screen.dart';
import '../../features/catalog/presentation/cubits/review_cubit.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/checkout/presentation/screens/checkout_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/profile/profile/presentation/screens/profile_screen.dart';
import '../../shared/widgets/main_scaffold.dart';

class AppRouter {
  final AuthStorage authStorage;

  AppRouter({required this.authStorage});

  late final router = GoRouter(
    initialLocation: '/splash',
    redirect: (BuildContext context, GoRouterState state) async {
      final isGoingToSplash = state.matchedLocation == '/splash';
      if (isGoingToSplash) return null;

      final token = await authStorage.getToken();
      final isLoggedIn = token != null;

      final isGoingToLogin    = state.matchedLocation == '/login';
      final isGoingToRegister = state.matchedLocation == '/register';

      if (!isLoggedIn && !isGoingToLogin && !isGoingToRegister) {
        return '/login';
      }
      if (isLoggedIn && (isGoingToLogin || isGoingToRegister)) {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (_, __) => const RegisterScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) =>
            MainScaffold(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (_, __) => const ProductListScreen(),
          ),
          GoRoute(
            path: '/product/:id',
            builder: (context, state) {
              final id = int.tryParse(state.pathParameters['id'] ?? '') ?? 0;
              // ReviewCubit se provee aquí para que ProductDetailScreen lo use
              return BlocProvider(
                create: (_) => ReviewCubit(
                  reviewRepository:
                      context.read<ReviewCubit>().reviewRepository,
                ),
                child: ProductDetailScreen(productId: id),
              );
            },
          ),
          GoRoute(
            path: '/cart',
            builder: (_, __) => const CartScreen(),
          ),
          GoRoute(
            path: '/checkout',
            builder: (_, __) => const CheckoutScreen(),
          ),
          GoRoute(
            path: '/orders',
            builder: (_, __) => const OrdersScreen(),
          ),
          GoRoute(
            path: '/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
          GoRoute(
            path: '/admin',
            builder: (_, __) => const Scaffold(
              body: Center(child: Text('Admin Dashboard')),
            ),
          ),
        ],
      ),
    ],
  );
}
