import 'dart:convert';
import 'package:http/http.dart' as http;
import 'api_config.dart';
import 'sessao_atual.dart';
import '../models/cliente.dart';
import '../models/transacao.dart';

class ClienteService {
  final String baseUrl = '${ApiConfig.baseUrl}/cliente'; // Ajuste se a sua rota no Java for diferente (ex: /cliente)

  // Vai buscar a lista de clientes ao Spring Boot
  Future<List<Cliente>> getClientes() async {
    final response = await http.get(Uri.parse(baseUrl), headers: SessaoAtual.headers());

    if (response.statusCode == 200) {
      final List dadosJson = jsonDecode(utf8.decode(response.bodyBytes));
      return dadosJson.map((json) => Cliente.fromJson(json)).toList();
    } else {
      throw Exception('Falha ao carregar clientes do servidor.');
    }
  }

  // Envia um novo cliente para ser guardado no banco de dados
  Future<Cliente> cadastrarCliente(Cliente cliente) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: SessaoAtual.headers(),
      body: jsonEncode(cliente.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      return Cliente.fromJson(jsonDecode(utf8.decode(response.bodyBytes)));
    } else {
      throw Exception('Falha ao cadastrar cliente. Código: ${response.statusCode}');
    }
  }

  Future<List<Transacao>> getHistoricoCliente(int clienteId) async {
    final response = await http.get(Uri.parse('$baseUrl/$clienteId/historico'), headers: SessaoAtual.headers());

    if (response.statusCode == 200) {
      final List dadosJson = jsonDecode(utf8.decode(response.bodyBytes));
      return dadosJson.map((json) => Transacao.fromJson(json)).toList();
    } else {
      throw Exception('Falha ao carregar o histórico.');
    }
  }

  Future<void> atualizarCliente(int id, Cliente cliente) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: SessaoAtual.headers(),
      body: jsonEncode(cliente.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Falha ao atualizar cliente. Código: ${response.statusCode}');
    }
  }

  // Exclui um cliente (DELETE)
  Future<void> excluirCliente(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'), headers: SessaoAtual.headers());

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Falha ao excluir cliente. Código: ${response.statusCode}');
    }
  }

  Future<void> registrarPagamento(int clienteId, double valorPago) async {
    final response = await http.post(
      Uri.parse('$baseUrl/$clienteId/pagar'),
      headers: SessaoAtual.headers(),
      body: jsonEncode({'valorPago': valorPago}),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Falha ao registrar pagamento. Código: ${response.statusCode}');
    }
  }
}
