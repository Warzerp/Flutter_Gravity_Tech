import 'package:dio/dio.dart';
import '../storage/auth_storage.dart';
import '../errors/app_exceptions.dart';

class ApiClient {
  late final Dio dio;
  final AuthStorage authStorage;

  ApiClient({required this.authStorage}) {
    dio = Dio(
      BaseOptions(
        // URL del backend en Render (repositorio de referencia)
        baseUrl: 'https://techstore-backend-a4e2.onrender.com/api',
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        headers: {
          'Content-Type': 'application/json',
          'Accept':        'application/json',
        },
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await authStorage.getToken();
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          return handler.next(options);
        },
        onError: (DioException e, handler) {
          return handler.next(_handleDioError(e));
        },
      ),
    );
  }

  DioException _handleDioError(DioException e) {
    AppException appException;

    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        appException = NetworkException('No se pudo conectar con el servidor.');
        break;
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        // El backend devuelve { "success": false, "error": "mensaje" }
        final serverMessage = e.response?.data is Map
            ? (e.response!.data as Map)['error'] as String?
            : null;
        if (statusCode == 401 || statusCode == 403) {
          appException = UnauthorizedException(
              serverMessage ?? 'No autorizado. Por favor, inicie sesión.');
        } else if (statusCode == 404) {
          appException = NotFoundException(
              serverMessage ?? 'Recurso no encontrado.');
        } else if (statusCode == 409) {
          appException = UnknownException(
              serverMessage ?? 'Ya existe un registro con esos datos.');
        } else if (statusCode != null && statusCode >= 500) {
          appException = ServerException(
              serverMessage ?? 'Error interno del servidor.');
        } else {
          appException = UnknownException(
              serverMessage ?? 'Error HTTP: $statusCode');
        }
        break;
      default:
        appException = UnknownException(e.message ?? 'Error desconocido');
        break;
    }

    return DioException(
      requestOptions: e.requestOptions,
      response:       e.response,
      type:           e.type,
      error:          appException,
    );
  }
}
