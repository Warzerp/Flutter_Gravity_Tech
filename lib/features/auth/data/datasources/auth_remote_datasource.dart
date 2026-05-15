import '../../../../core/api/api_client.dart';

class AuthRemoteDatasource {
  final ApiClient apiClient;
  AuthRemoteDatasource({required this.apiClient});

  Future<Map<String, dynamic>> login(String email, String password) async {
    final res = await apiClient.dio.post(
      '/auth/login',
      data: {'email': email, 'password': password},
    );
    return res.data as Map<String, dynamic>;
  }

  Future<Map<String, dynamic>> register(
      String name, String email, String password) async {
    final res = await apiClient.dio.post(
      '/auth/register',
      data: {'name': name, 'email': email, 'password': password},
    );
    return res.data as Map<String, dynamic>;
  }

  // GET /api/auth/me — verifica el JWT activo y devuelve el usuario real con su rol
  Future<Map<String, dynamic>> me() async {
    final res = await apiClient.dio.get('/auth/me');
    return res.data as Map<String, dynamic>;
  }
}
