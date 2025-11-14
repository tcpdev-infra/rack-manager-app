class Rack {
  final int? id;
  final String codigo;
  final String localizacao;
  final int alturaU;
  final String status;
  final String? fotoBase64;
  final String? createdAt;

  Rack({
    this.id,
    required this.codigo,
    required this.localizacao,
    required this.alturaU,
    required this.status,
    this.fotoBase64,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'codigo': codigo,
      'localizacao': localizacao,
      'altura_u': alturaU,
      'status': status,
      'foto_base64': fotoBase64,
      'created_at': createdAt,
    };
  }

  factory Rack.fromMap(Map<String, dynamic> map) {
    return Rack(
      id: map['id'] as int?,
      codigo: map['codigo'] as String,
      localizacao: map['localizacao'] as String,
      alturaU: map['altura_u'] as int,
      status: map['status'] as String,
      fotoBase64: map['foto_base64'] as String?,
      createdAt: map['created_at'] as String?,
    );
  }

  Rack copyWith({
    int? id,
    String? codigo,
    String? localizacao,
    int? alturaU,
    String? status,
    String? fotoBase64,
    String? createdAt,
  }) {
    return Rack(
      id: id ?? this.id,
      codigo: codigo ?? this.codigo,
      localizacao: localizacao ?? this.localizacao,
      alturaU: alturaU ?? this.alturaU,
      status: status ?? this.status,
      fotoBase64: fotoBase64 ?? this.fotoBase64,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
