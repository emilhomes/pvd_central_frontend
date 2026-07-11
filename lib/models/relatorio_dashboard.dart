class ProdutoCritico {
  final int id;
  final String nome;
  final int quantidadeEstoque;

  const ProdutoCritico({
    required this.id,
    required this.nome,
    required this.quantidadeEstoque,
  });

  factory ProdutoCritico.fromJson(Map<String, dynamic> json) {
    return ProdutoCritico(
      id: json['id'] ?? 0,
      nome: json['nome'] ?? '',
      quantidadeEstoque: json['quantidadeEstoque'] ?? 0,
    );
  }
}

class PontoGrafico {
  final String label;
  final double valor;

  const PontoGrafico({required this.label, required this.valor});

  factory PontoGrafico.fromJson(Map<String, dynamic> json) {
    return PontoGrafico(
      label: json['label'] ?? '',
      valor: (json['valor'] ?? 0).toDouble(),
    );
  }
}

class ProdutoMaisVendido {
  final String nome;
  final int quantidadeVendida;

  const ProdutoMaisVendido({required this.nome, required this.quantidadeVendida});

  factory ProdutoMaisVendido.fromJson(Map<String, dynamic> json) {
    return ProdutoMaisVendido(
      nome: json['nome'] ?? '',
      quantidadeVendida: json['quantidadeVendida'] ?? 0,
    );
  }
}

/// Espelha o RelatorioDashboardDTO.java retornado por GET /relatorios/dashboard.
class RelatorioDashboard {
  final double totalFiado;

  final double faturamentoHoje;
  final double faturamentoMes;
  final double faturamentoAno;

  /// Variação percentual vs. período anterior. `null` = sem base de
  /// comparação (ex.: não houve venda no período anterior).
  final double? variacaoFaturamentoHojePercentual;
  final double? variacaoLucroHojePercentual;
  final double? variacaoFaturamentoMesPercentual;

  final double lucroHoje;
  final double lucroMes;
  final double lucroAno;

  final double ticketMedioHoje;
  final int numeroVendasHoje;

  final int limiteEstoqueCritico;
  final List<ProdutoCritico> produtosEstoqueCritico;

  final List<PontoGrafico> faturamentoUltimos7Dias;
  final Map<String, double> vendasPorFormaPagamento;
  final List<ProdutoMaisVendido> produtosMaisVendidos;

  const RelatorioDashboard({
    required this.totalFiado,
    required this.faturamentoHoje,
    required this.faturamentoMes,
    required this.faturamentoAno,
    this.variacaoFaturamentoHojePercentual,
    this.variacaoLucroHojePercentual,
    this.variacaoFaturamentoMesPercentual,
    required this.lucroHoje,
    required this.lucroMes,
    required this.lucroAno,
    required this.ticketMedioHoje,
    required this.numeroVendasHoje,
    required this.limiteEstoqueCritico,
    required this.produtosEstoqueCritico,
    required this.faturamentoUltimos7Dias,
    required this.vendasPorFormaPagamento,
    required this.produtosMaisVendidos,
  });

  factory RelatorioDashboard.vazio() {
    return const RelatorioDashboard(
      totalFiado: 0,
      faturamentoHoje: 0,
      faturamentoMes: 0,
      faturamentoAno: 0,
      variacaoFaturamentoHojePercentual: null,
      variacaoLucroHojePercentual: null,
      variacaoFaturamentoMesPercentual: null,
      lucroHoje: 0,
      lucroMes: 0,
      lucroAno: 0,
      ticketMedioHoje: 0,
      numeroVendasHoje: 0,
      limiteEstoqueCritico: 5,
      produtosEstoqueCritico: [],
      faturamentoUltimos7Dias: [],
      vendasPorFormaPagamento: {},
      produtosMaisVendidos: [],
    );
  }

  factory RelatorioDashboard.fromJson(Map<String, dynamic> json) {
    return RelatorioDashboard(
      totalFiado: (json['totalFiado'] ?? 0).toDouble(),
      faturamentoHoje: (json['faturamentoHoje'] ?? 0).toDouble(),
      faturamentoMes: (json['faturamentoMes'] ?? 0).toDouble(),
      faturamentoAno: (json['faturamentoAno'] ?? 0).toDouble(),
      variacaoFaturamentoHojePercentual: json['variacaoFaturamentoHojePercentual']?.toDouble(),
      variacaoLucroHojePercentual: json['variacaoLucroHojePercentual']?.toDouble(),
      variacaoFaturamentoMesPercentual: json['variacaoFaturamentoMesPercentual']?.toDouble(),
      lucroHoje: (json['lucroHoje'] ?? 0).toDouble(),
      lucroMes: (json['lucroMes'] ?? 0).toDouble(),
      lucroAno: (json['lucroAno'] ?? 0).toDouble(),
      ticketMedioHoje: (json['ticketMedioHoje'] ?? 0).toDouble(),
      numeroVendasHoje: json['numeroVendasHoje'] ?? 0,
      limiteEstoqueCritico: json['limiteEstoqueCritico'] ?? 5,
      produtosEstoqueCritico: ((json['produtosEstoqueCritico'] ?? []) as List)
          .map((e) => ProdutoCritico.fromJson(e))
          .toList(),
      faturamentoUltimos7Dias: ((json['faturamentoUltimos7Dias'] ?? []) as List)
          .map((e) => PontoGrafico.fromJson(e))
          .toList(),
      vendasPorFormaPagamento: ((json['vendasPorFormaPagamento'] ?? {}) as Map)
          .map((key, value) => MapEntry(key.toString(), (value ?? 0).toDouble())),
      produtosMaisVendidos: ((json['produtosMaisVendidos'] ?? []) as List)
          .map((e) => ProdutoMaisVendido.fromJson(e))
          .toList(),
    );
  }
}
