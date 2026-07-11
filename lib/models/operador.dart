class Operador {
  final int? id;
  final String nome;
  final String login;
  final String papel; // 'ADMIN' ou 'OPERADOR'
  final bool ativo;

  const Operador({
    this.id,
    required this.nome,
    required this.login,
    required this.papel,
    this.ativo = true,
  });

  bool get isAdmin => papel == 'ADMIN';

  factory Operador.fromJson(Map<String, dynamic> json) {
    return Operador(
      id: json['id'],
      nome: json['nome'] ?? '',
      login: json['login'] ?? '',
      papel: json['papel'] ?? 'OPERADOR',
      ativo: json['ativo'] ?? true,
    );
  }
}
