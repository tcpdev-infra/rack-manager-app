class Equipment {
  final int? id;
  final int rackId;
  final String tipo;
  final String? fabricante;
  final String? modelo;
  final String? numeroSerie;
  final int posicaoU;
  final int quantidadeU;
  final String status;
  final String? fotoBase64;
  final String? createdAt;

  Equipment({
    this.id,
    required this.rackId,
    required this.tipo,
    this.fabricante,
    this.modelo,
    this.numeroSerie,
    required this.posicaoU,
    required this.quantidadeU,
    required this.status,
    this.fotoBase64,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'rack_id': rackId,
      'tipo': tipo,
      'fabricante': fabricante,
      'modelo': modelo,
      'numero_serie': numeroSerie,
      'posicao_u': posicaoU,
      'quantidade_u': quantidadeU,
      'status': status,
      'foto_base64': fotoBase64,
      'created_at': createdAt,
    };
  }

  factory Equipment.fromMap(Map<String, dynamic> map) {
    return Equipment(
      id: map['id'] as int?,
      rackId: map['rack_id'] as int,
      tipo: map['tipo'] as String,
      fabricante: map['fabricante'] as String?,
      modelo: map['modelo'] as String?,
      numeroSerie: map['numero_serie'] as String?,
      posicaoU: map['posicao_u'] as int,
      quantidadeU: map['quantidade_u'] as int,
      status: map['status'] as String,
      fotoBase64: map['foto_base64'] as String?,
      createdAt: map['created_at'] as String?,
    );
  }

  Equipment copyWith({
    int? id,
    int? rackId,
    String? tipo,
    String? fabricante,
    String? modelo,
    String? numeroSerie,
    int? posicaoU,
    int? quantidadeU,
    String? status,
    String? fotoBase64,
    String? createdAt,
  }) {
    return Equipment(
      id: id ?? this.id,
      rackId: rackId ?? this.rackId,
      tipo: tipo ?? this.tipo,
      fabricante: fabricante ?? this.fabricante,
      modelo: modelo ?? this.modelo,
      numeroSerie: numeroSerie ?? this.numeroSerie,
      posicaoU: posicaoU ?? this.posicaoU,
      quantidadeU: quantidadeU ?? this.quantidadeU,
      status: status ?? this.status,
      fotoBase64: fotoBase64 ?? this.fotoBase64,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
