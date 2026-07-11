// lib/services/auth_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'sessao_atual.dart';

class AuthService {
  Future<void> login(String login, String senha) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/auth/login'),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
        body: jsonEncode({'login': login, 'senha': senha}),
      );

      if (response.statusCode == 200) {
        final dados = jsonDecode(utf8.decode(response.bodyBytes));
        await SessaoAtual.salvar(
          token: dados['token'],
          operadorId: dados['id'],
          nome: dados['nome'],
          login: dados['login'],
          papel: dados['papel'],
        );
      } else {
        throw Exception('Login ou senha inválidos.');
      }
    } catch (e) {
      throw Exception('Não foi possível entrar: $e');
    }
  }

  Future<void> logout() async {
    await SessaoAtual.limpar();
  }
}
