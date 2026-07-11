class Transacao {
  final DateTime data;
  final bool isDebito;
  final String observacao;
  final double valor;

  const Transacao({
    required this.data,
    required this.isDebito,
    required this.observacao,
    required this.valor,
  });

  factory Transacao.fromJson(Map<String, dynamic> json) {
    return Transacao(
      data: DateTime.parse(json['data']),
      isDebito: json['isDebito'] ?? true,
      observacao: json['observacao'] ?? '',
      valor: (json['valor'] ?? 0).toDouble(),
    );
  }
}