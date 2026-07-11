// lib/services/sessao_atual.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Guarda os dados do operador logado durante a sessão do app (em memória,
/// acessível de qualquer service/tela via `SessaoAtual.xxx`) e persiste
/// entre reinícios do app usando SharedPreferences — assim o operador não
/// precisa logar toda vez que abrir o app.
class SessaoAtual {
  SessaoAtual._();

  static String? token;
  static int? operadorId;
  static String? nome;
  static String? login;
  static String? papel;

  static bool get estaLogado => token != null;
  static bool get isAdmin => papel == 'ADMIN';

  static const _chaveToken = 'sessao_token';
  static const _chaveDados = 'sessao_dados';

  static Future<void> salvar({
    required String token,
    required int operadorId,
    required String nome,
    required String login,
    required String papel,
  }) async {
    SessaoAtual.token = token;
    SessaoAtual.operadorId = operadorId;
    SessaoAtual.nome = nome;
    SessaoAtual.login = login;
    SessaoAtual.papel = papel;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_chaveToken, token);
    await prefs.setString(
      _chaveDados,
      jsonEncode({
        'operadorId': operadorId,
        'nome': nome,
        'login': login,
        'papel': papel,
      }),
    );
  }

  /// Tenta recarregar uma sessão salva anteriormente (chamar no início do
  /// app, antes de decidir se mostra a tela de Login ou o Dashboard direto).
  /// Retorna `true` se havia uma sessão salva.
  static Future<bool> carregar() async {
    final prefs = await SharedPreferences.getInstance();
    final tokenSalvo = prefs.getString(_chaveToken);
    final dadosStr = prefs.getString(_chaveDados);
    if (tokenSalvo == null || dadosStr == null) return false;

    final dados = jsonDecode(dadosStr) as Map<String, dynamic>;
    token = tokenSalvo;
    operadorId = dados['operadorId'];
    nome = dados['nome'];
    login = dados['login'];
    papel = dados['papel'];
    return true;
  }

  static Future<void> limpar() async {
    token = null;
    operadorId = null;
    nome = null;
    login = null;
    papel = null;

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_chaveToken);
    await prefs.remove(_chaveDados);
  }

  /// Headers prontos para usar em qualquer chamada http — já inclui o
  /// token de autenticação (se houver sessão ativa).
  static Map<String, String> headers({bool json = true}) {
    return {
      if (json) 'Content-Type': 'application/json; charset=UTF-8',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
