class AppException implements Exception {
  final String message;
  final String? prefix;

  AppException([this.message = '', this.prefix]);

  @override
  String toString() {
    return '${prefix ?? 'Error'}: $message';
  }
}

class NetworkException extends AppException {
  NetworkException([String message = 'Error de conexión a internet.'])
      : super(message, 'NetworkException');
}

class UnauthorizedException extends AppException {
  UnauthorizedException([String message = 'No autorizado. Por favor, inicie sesión.'])
      : super(message, 'UnauthorizedException');
}

class ServerException extends AppException {
  ServerException([String message = 'Error interno del servidor.'])
      : super(message, 'ServerException');
}

class NotFoundException extends AppException {
  NotFoundException([String message = 'Recurso no encontrado.'])
      : super(message, 'NotFoundException');
}

class UnknownException extends AppException {
  UnknownException([String message = 'Ocurrió un error inesperado.'])
      : super(message, 'UnknownException');
}
