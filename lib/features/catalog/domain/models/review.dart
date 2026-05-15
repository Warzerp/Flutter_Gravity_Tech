class Review {
  final int id;
  final String usuarioEmail;
  final String? comentario;
  final int puntuacion;

  Review({
    required this.id,
    required this.usuarioEmail,
    this.comentario,
    required this.puntuacion,
  });

  factory Review.fromJson(Map<String, dynamic> json) {
    return Review(
      id:            json['id_resena'] as int,
      usuarioEmail:  json['usuario_email'] as String? ?? '',
      comentario:    json['comentario'] as String?,
      puntuacion:    (json['puntuacion'] as num).toInt(),
    );
  }
}

class ReviewStats {
  final double promedio;
  final int total;

  ReviewStats({required this.promedio, required this.total});

  factory ReviewStats.fromJson(Map<String, dynamic> json) {
    return ReviewStats(
      // PostgreSQL ROUND devuelve String via pg
      promedio: double.parse(json['promedio']?.toString() ?? '0'),
      total:    int.parse(json['total']?.toString() ?? '0'),
    );
  }
}
