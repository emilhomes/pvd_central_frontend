// lib/services/fornecedor_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'sessao_atual.dart';
import '../models/fornecedor.dart';

class FornecedorService {
  final String baseUrl = '${ApiConfig.baseUrl}/fornecedores';

  Future<List<Fornecedor>> getFornecedores() async {
    final response = await http.get(Uri.parse(baseUrl), headers: SessaoAtual.headers());
    if (response.statusCode == 200) {
      final List dados = jsonDecode(utf8.decode(response.bodyBytes));
      return dados.map((json) => Fornecedor.fromJson(json)).toList();
    }
    throw Exception('Falha ao carregar fornecedores: ${response.statusCode}');
  }

  Future<Fornecedor> cadastrar(Fornecedor fornecedor) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: SessaoAtual.headers(),
      body: jsonEncode(fornecedor.toJson()),
    );
    if (response.statusCode == 201 || response.statusCode == 200) {
      return Fornecedor.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception('Falha ao cadastrar fornecedor: ${response.statusCode}');
  }

  Future<Fornecedor> atualizar(int id, Fornecedor fornecedor) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: SessaoAtual.headers(),
      body: jsonEncode(fornecedor.toJson()),
    );
    if (response.statusCode == 200) {
      return Fornecedor.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    }
    throw Exception('Falha ao atualizar fornecedor: ${response.statusCode}');
  }

  Future<void> excluir(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'), headers: SessaoAtual.headers());
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(utf8.decode(response.bodyBytes));
    }
  }
}
