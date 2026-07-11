import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/produto.dart';
import 'sessao_atual.dart';

class ProdutoService {
  static const String baseUrl = 'https://pdv-central-bebidas-api.onrender.com/produto';

  Future<List<Produto>> getProdutos() async {
    final response = await http.get(Uri.parse(baseUrl), headers: SessaoAtual.headers());
    if (response.statusCode == 200) {
      final List dados = jsonDecode(utf8.decode(response.bodyBytes));
      return dados.map((json) => Produto.fromJson(json)).toList();
    } else {
      throw Exception('Falha ao carregar produtos do estoque.');
    }
  }

  // Produtos com estoque crítico (< 5 un.) — usado pelo alerta do Dashboard.
  Future<List<Produto>> getEstoqueCritico() async {
    final response = await http.get(Uri.parse('$baseUrl/estoque-critico'), headers: SessaoAtual.headers());
    if (response.statusCode == 200) {
      final List dados = jsonDecode(utf8.decode(response.bodyBytes));
      return dados.map((json) => Produto.fromJson(json)).toList();
    } else {
      throw Exception('Falha ao carregar estoque crítico.');
    }
  }

  Future<void> cadastrarProduto(Produto produto) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: SessaoAtual.headers(),
      body: jsonEncode(produto.toJson()),
    );
    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Erro ao cadastrar produto.');
    }
  }

  Future<void> atualizarProduto(int id, Produto produto) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: SessaoAtual.headers(),
      body: jsonEncode(produto.toJson()),
    );
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erro ao atualizar produto.');
    }
  }

  Future<void> excluirProduto(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'), headers: SessaoAtual.headers());

    // Tratamento elegante para o erro de Chave Estrangeira do PostgreSQL
    if (response.statusCode == 500 || response.statusCode == 409) {
      throw Exception('Este produto já foi vendido no Caixa. Não pode ser excluído para não corromper o histórico de vendas.');
    }

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erro ao excluir produto. Código: ${response.statusCode}');
    }
  }
}
