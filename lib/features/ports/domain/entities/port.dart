class Port {
  final int? id;
  final int equipmentId;
  final int numeroPorta;
  final String tipoPorta;
  final String status;
  final String? velocidade;
  final String? conexaoDestino;
  final String? createdAt;

  Port({
    this.id,
    required this.equipmentId,
    required this.numeroPorta,
    required this.tipoPorta,
    required this.status,
    this.velocidade,
    this.conexaoDestino,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'equipamento_id': equipmentId,
      'numero_porta': numeroPorta,
      'tipo_porta': tipoPorta,
      'status': status,
      'velocidade': velocidade,
      'conexao_destino': conexaoDestino,
      'created_at': createdAt,
    };
  }

  factory Port.fromMap(Map<String, dynamic> map) {
    return Port(
      id: map['id'] as int?,
      equipmentId: map['equipamento_id'] as int,
      numeroPorta: map['numero_porta'] as int,
      tipoPorta: map['tipo_porta'] as String,
      status: map['status'] as String,
      velocidade: map['velocidade'] as String?,
      conexaoDestino: map['conexao_destino'] as String?,
      createdAt: map['created_at'] as String?,
    );
  }

  Port copyWith({
    int? id,
    int? equipmentId,
    int? numeroPorta,
    String? tipoPorta,
    String? status,
    String? velocidade,
    String? conexaoDestino,
    String? createdAt,
  }) {
    return Port(
      id: id ?? this.id,
      equipmentId: equipmentId ?? this.equipmentId,
      numeroPorta: numeroPorta ?? this.numeroPorta,
      tipoPorta: tipoPorta ?? this.tipoPorta,
      status: status ?? this.status,
      velocidade: velocidade ?? this.velocidade,
      conexaoDestino: conexaoDestino ?? this.conexaoDestino,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
