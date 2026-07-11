class Produto {
  final int? id; // <- Alterado para aceitar nulo (na hora de cadastrar produto novo)
  final String codigo;
  final String nome;
  final String categoria;
  final double precoCusto;
  final double precoVenda;
  final int estoque;
  final String? imagemUrl;

  const Produto({
    this.id, // <- Tiramos o required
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
      id: json['id'], // <- Já não forçamos o 0, aceitamos o nulo
      codigo: json['codigoBarras'] ?? '',
      nome: json['descricao'] ?? 'Produto Sem Nome',
      categoria: json['categoria'] ?? 'Geral',
      precoCusto: (json['custo'] ?? 0).toDouble(),
      precoVenda: (json['precoVenda'] ?? 0).toDouble(),
      estoque: json['quantidadeEstoque'] ?? 0,
      imagemUrl: json['imagemUrl'],
    );
  }

  // <- A MÁGICA NOVA: Empacota para enviar ao Java (Spring Boot)
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'codigoBarras': codigo, // Usa as mesmas chaves do seu Spring Boot
      'descricao': nome,
      'categoria': categoria,
      'custo': precoCusto,
      'precoVenda': precoVenda,
      'quantidadeEstoque': estoque,
      'imagemUrl': imagemUrl,
    };
  }
}