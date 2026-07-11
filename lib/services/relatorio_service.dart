// lib/services/relatorio_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'sessao_atual.dart';
import '../models/relatorio_dashboard.dart';

class RelatorioService {
  Future<RelatorioDashboard> getDashboard() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/relatorios/dashboard'),
        headers: SessaoAtual.headers(),
      );

      if (response.statusCode == 200) {
        final json = jsonDecode(utf8.decode(response.bodyBytes));
        return RelatorioDashboard.fromJson(json);
      } else {
        throw Exception('Falha ao carregar relatórios: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erro de conexão com o servidor: $e');
    }
  }
}
