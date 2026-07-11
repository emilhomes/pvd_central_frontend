// lib/services/venda_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'sessao_atual.dart';

class VendaService {

  // Envia a venda e seus itens para o Spring Boot
  Future<void> finalizarVenda(Map<String, dynamic> dadosVenda) async {
    try {
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}/venda'), // Seguindo o padrão singular do seu projeto
        headers: SessaoAtual.headers(),
        body: jsonEncode(dadosVenda),
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        // Agora ele vai ler o texto do erro que o seu VendaController enviou!
        final erroJava = response.body;
        throw Exception(erroJava.isNotEmpty ? erroJava : 'Código ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Falha ao conectar com o servidor: $e');
    }
  }
}
