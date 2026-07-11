// 1. Adicionamos as opções de status aqui
enum StatusCliente { emDia, limiteExcedido }

class Cliente {
  final int? id;
  final String nome;
  final String telefone;
  final double limiteCredito;
  final double saldoDevedor;

  Cliente({
    this.id,
    required this.nome,
    required this.telefone,
    required this.limiteCredito,
    this.saldoDevedor = 0.0,
  });

  // 2. A Mágica: O Flutter calcula o status sozinho toda vez que a tela pedir!
  StatusCliente get status {
    if (limiteCredito > 0 && saldoDevedor >= limiteCredito) {
      return StatusCliente.limiteExcedido;
    }
    return StatusCliente.emDia;
  }

  factory Cliente.fromJson(Map<String, dynamic> json) {
    return Cliente(
      id: json['id'],
      nome: json['nome'] ?? '',
      telefone: json['telefone'] ?? '',
      limiteCredito: (json['limiteCredito'] ?? 0).toDouble(),
      saldoDevedor: (json['saldoDevedor'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id, // O Java gosta de receber o ID para saber quem atualizar
      'nome': nome,
      'telefone': telefone,
      'limiteCredito': limiteCredito,
      'saldoDevedor': saldoDevedor, // <-- AGORA ENVIAMOS A DÍVIDA!
    };
  }
}