// Fica dentro de: lib/models/produto.dart

class Produto {
  final int id;
  final String codigo;
  final String nome;
  final String categoria;
  final double precoCusto;
  final double precoVenda;
  final int estoque;
  final String? imagemUrl;

  const Produto({
    required this.id,
    required this.codigo,
    required this.nome,
    required this.categoria,
    required this.precoCusto,
    required this.precoVenda,
    required this.estoque,
    this.imagemUrl,
  });

  bool get estoqueBaixo => estoque <= 10;

  factory Produto.fromJson(Map<String, dynamic> json) {
    return Produto(
      id: json['id'] ?? 0,
      codigo: json['codigoBarras'] ?? '#000000',
      nome: json['descricao'] ?? 'Produto Sem Nome',
      categoria: json['categoria'] ?? 'Geral',
      precoCusto: (json['custo'] ?? 0).toDouble(),
      precoVenda: (json['precoVenda'] ?? 0).toDouble(),
      estoque: json['quantidadeEstoque'] ?? 0,
      imagemUrl: null,
    );
  }
}