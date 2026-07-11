class Fornecedor {
  final int? id;
  final String nome;
  final String? telefone;
  final String? email;
  final String? observacoes;

  const Fornecedor({
    this.id,
    required this.nome,
    this.telefone,
    this.email,
    this.observacoes,
  });

  factory Fornecedor.fromJson(Map<String, dynamic> json) {
    return Fornecedor(
      id: json['id'],
      nome: json['nome'] ?? '',
      telefone: json['telefone'],
      email: json['email'],
      observacoes: json['observacoes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nome': nome,
      'telefone': telefone,
      'email': email,
      'observacoes': observacoes,
    };
  }
}
