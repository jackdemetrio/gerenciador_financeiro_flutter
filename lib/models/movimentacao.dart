class Movimentacao {
  final int? id;
  final String descricao;
  final double valor;
  final String tipo;
  final String categoria;
  final DateTime data;

  Movimentacao({
    this.id,
    required this.descricao,
    required this.valor,
    required this.tipo,
    required this.categoria,
    required this.data,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'descricao': descricao,
      'valor': valor,
      'tipo': tipo,
      'categoria': categoria,
      'data': data.toIso8601String(),
    };
  }

  factory Movimentacao.fromMap(Map<String, dynamic> map) {
    return Movimentacao(
      id: map['id'],
      descricao: map['descricao'],
      valor: (map['valor'] as num).toDouble(),
      tipo: map['tipo'],
      categoria: map['categoria'],
      data: DateTime.parse(map['data']),
    );
  }
}