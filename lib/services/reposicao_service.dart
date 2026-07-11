// lib/services/reposicao_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'sessao_atual.dart';

class ReposicaoService {
  final String baseUrl = '${ApiConfig.baseUrl}/reposicoes';

  Future<void> registrarReposicao({
    required int produtoId,
    int? fornecedorId,
    required int quantidade,
    required double custoUnitario,
    String? observacoes,
  }) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: SessaoAtual.headers(),
      body: jsonEncode({
        'produtoId': produtoId,
        'fornecedorId': fornecedorId,
        'quantidade': quantidade,
        'custoUnitario': custoUnitario,
        'observacoes': observacoes,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(utf8.decode(response.bodyBytes));
    }
  }
}
