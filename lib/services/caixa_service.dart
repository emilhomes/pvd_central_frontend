// lib/services/caixa_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'sessao_atual.dart';
import '../models/caixa.dart';

class CaixaService {
  // O backend não tem uma rota específica "caixa aberto agora", então
  // buscamos a lista toda (geralmente pequena, um negócio não abre
  // centenas de caixas) e filtramos localmente pelo status "ABERTO".
  Future<Caixa?> getCaixaAberto() async {
    final response = await http.get(Uri.parse('${ApiConfig.baseUrl}/caixa'), headers: SessaoAtual.headers());
    if (response.statusCode != 200) {
      throw Exception('Falha ao consultar status do caixa: ${response.statusCode}');
    }
    final List dados = jsonDecode(utf8.decode(response.bodyBytes));
    final caixas = dados.map((json) => Caixa.fromJson(json)).toList();
    try {
      return caixas.firstWhere((c) => c.estaAberto);
    } catch (_) {
      return null; // nenhum caixa aberto no momento
    }
  }

  Future<Caixa> abrirCaixa(double saldoInicial) async {
    final response = await http.post(
      Uri.parse('${ApiConfig.baseUrl}/caixa/abrir'),
      headers: SessaoAtual.headers(),
      body: jsonEncode({'saldoInicial': saldoInicial}),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      return Caixa.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception(utf8.decode(response.bodyBytes));
  }

  Future<Caixa> fecharCaixa(double saldoFinal) async {
    final response = await http.put(
      Uri.parse('${ApiConfig.baseUrl}/caixa/fechar'),
      headers: SessaoAtual.headers(),
      body: jsonEncode({'saldoFinal': saldoFinal}),
    );
    if (response.statusCode == 200) {
      return Caixa.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception(utf8.decode(response.bodyBytes));
  }
}