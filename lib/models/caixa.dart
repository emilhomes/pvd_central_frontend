class Caixa {
  final int? id;
  final DateTime dataAbertura;
  final DateTime? dataFechamento;
  final double saldoInicial;
  final double? saldoFinal;
  final String status; // "ABERTO" ou "FECHADO"

  const Caixa({
    this.id,
    required this.dataAbertura,
    this.dataFechamento,
    required this.saldoInicial,
    this.saldoFinal,
    required this.status,
  });

  bool get estaAberto => status == 'ABERTO';

  factory Caixa.fromJson(Map<String, dynamic> json) {
    return Caixa(
      id: json['id'],
      dataAbertura: DateTime.parse(json['dataAbertura']),
      dataFechamento: json['dataFechamento'] != null ? DateTime.parse(json['dataFechamento']) : null,
      saldoInicial: (json['saldoInicial'] ?? 0).toDouble(),
      saldoFinal: json['saldoFinal'] != null ? (json['saldoFinal']).toDouble() : null,
      status: json['status'] ?? 'FECHADO',
    );
  }
}