// lib/services/operador_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'sessao_atual.dart';
import '../models/operador.dart';

class OperadorService {
  final String baseUrl = '${ApiConfig.baseUrl}/operadores';

  Future<List<Operador>> getOperadores() async {
    final response = await http.get(Uri.parse(baseUrl), headers: SessaoAtual.headers());
    if (response.statusCode == 200) {
      final List dados = jsonDecode(utf8.decode(response.bodyBytes));
      return dados.map((json) => Operador.fromJson(json)).toList();
    }
    throw Exception('Falha ao carregar operadores: ${response.statusCode}');
  }

  // Só funciona se o operador logado for ADMIN — o backend recusa com 403
  // caso contrário.
  Future<Operador> cadastrar({
    required String nome,
    required String login,
    required String senha,
    required String papel,
  }) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: SessaoAtual.headers(),
      body: jsonEncode({'nome': nome, 'login': login, 'senha': senha, 'papel': papel}),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Operador.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception(utf8.decode(response.bodyBytes));
  }

  Future<void> desativar(int id) async {
    final response = await http.put(Uri.parse('$baseUrl/$id/desativar'), headers: SessaoAtual.headers());
    if (response.statusCode != 200) {
      throw Exception('Falha ao desativar operador: ${response.statusCode}');
    }
  }

  Future<void> reativar(int id) async {
    final response = await http.put(Uri.parse('$baseUrl/$id/reativar'), headers: SessaoAtual.headers());
    if (response.statusCode != 200) {
      throw Exception('Falha ao reativar operador: ${response.statusCode}');
    }
  }
}
