import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/logout_helper.dart';

import '../services/produto_service.dart';
import '../models/produto.dart';
import 'fornecedores_screen.dart';
import 'reposicao_estoque_screen.dart';

class EstoqueScreen extends StatefulWidget {
  const EstoqueScreen({super.key});

  @override
  State<EstoqueScreen> createState() => _EstoqueScreenState();
}

class _EstoqueScreenState extends State<EstoqueScreen> {
  List<Produto> _produtos = [];
  List<Produto> _produtosFiltrados = [];
  bool _isLoading = true;
  String _erro = '';
  final TextEditingController _buscaController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _carregarProdutos();
    _buscaController.addListener(_filtrarProdutos);
  }

  @override
  void dispose() {
    _buscaController.dispose();
    super.dispose();
  }

  Future<void> _carregarProdutos() async {
    setState(() => _isLoading = true);
    try {
      final service = ProdutoService();
      final produtosDoBanco = await service.getProdutos();
      setState(() {
        _produtos = produtosDoBanco;
        _produtosFiltrados = produtosDoBanco;
        _isLoading = false;
        _erro = '';
      });
    } catch (e) {
      setState(() {
        _erro = 'Falha ao conectar ao servidor.\nVerifique o Spring Boot.';
        _isLoading = false;
      });
    }
  }

  void _filtrarProdutos() {
    final query = _buscaController.text.toLowerCase();
    setState(() {
      _produtosFiltrados = _produtos.where((p) => p.nome.toLowerCase().contains(query)).toList();
    });
  }

  void _abrirFormularioProduto({Produto? produto}) {
    // DECLARAÇÃO CORRETA DE TODOS OS CONTROLADORES
    final codigoController = TextEditingController(text: produto?.codigo ?? '');
    final nomeController = TextEditingController(text: produto?.nome ?? '');
    final categoriaController = TextEditingController(text: produto?.categoria ?? '');
    final precoCustoController = TextEditingController(text: produto != null ? produto.precoCusto.toStringAsFixed(2).replaceAll('.', ',') : '');
    final precoVendaController = TextEditingController(text: produto != null ? produto.precoVenda.toStringAsFixed(2).replaceAll('.', ',') : '');
    final estoqueController = TextEditingController(text: produto != null ? produto.estoque.toString() : '');

    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text(produto == null ? 'Novo Produto' : 'Editar Produto'),
            content: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: codigoController,
                      decoration: const InputDecoration(labelText: 'Código (Barras)', prefixIcon: Icon(Icons.qr_code)),
                      validator: (value) => value == null || value.isEmpty ? 'Obrigatório' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: categoriaController,
                      decoration: const InputDecoration(labelText: 'Categoria', prefixIcon: Icon(Icons.category)),
                      validator: (value) => value == null || value.isEmpty ? 'Obrigatório' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: nomeController,
                      decoration: const InputDecoration(labelText: 'Nome da Bebida/Produto', prefixIcon: Icon(Icons.liquor)),
                      validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: precoCustoController,
                            decoration: const InputDecoration(labelText: 'Custo (R\$)', prefixIcon: Icon(Icons.money_off)),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (value) => double.tryParse(value?.replaceAll(',', '.') ?? '') == null ? 'Inválido' : null,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: precoVendaController,
                            decoration: const InputDecoration(labelText: 'Venda (R\$)', prefixIcon: Icon(Icons.monetization_on)),
                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                            validator: (value) => double.tryParse(value?.replaceAll(',', '.') ?? '') == null ? 'Inválido' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: estoqueController,
                      decoration: const InputDecoration(labelText: 'Estoque Atual', prefixIcon: Icon(Icons.inventory)),
                      keyboardType: TextInputType.number,
                      validator: (value) => int.tryParse(value ?? '') == null ? 'Apenas números' : null,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(onPressed: isSaving ? null : () => Navigator.pop(context), child: const Text('Cancelar')),
              ElevatedButton.icon(
                onPressed: isSaving ? null : () async {
                  if (formKey.currentState!.validate()) {
                    setStateDialog(() => isSaving = true);
                    try {
                      final p = Produto(
                        id: produto?.id,
                        codigo: codigoController.text,
                        nome: nomeController.text,
                        categoria: categoriaController.text,
                        precoCusto: double.parse(precoCustoController.text.replaceAll(',', '.')),
                        precoVenda: double.parse(precoVendaController.text.replaceAll(',', '.')),
                        estoque: int.parse(estoqueController.text),
                      );

                      final service = ProdutoService();
                      if (produto == null) {
                        await service.cadastrarProduto(p);
                      } else {
                        await service.atualizarProduto(p.id!, p);
                      }

                      if (context.mounted) {
                        Navigator.pop(context);
                        _carregarProdutos();
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(produto == null ? 'Produto cadastrado!' : 'Produto atualizado!'), backgroundColor: Colors.green));
                      }
                    } catch (e) {
                      setStateDialog(() => isSaving = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
                    }
                  }
                },
                icon: isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.save),
                label: Text(isSaving ? 'Salvando...' : 'Salvar'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _confirmarExclusao(Produto produto) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir Produto', style: TextStyle(color: AppColors.error)),
        content: Text('Tem certeza que deseja excluir "${produto.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await ProdutoService().excluirProduto(produto.id!);
                _carregarProdutos();
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Produto excluído!'), backgroundColor: Colors.green));
              } catch (e) {
                if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: Colors.red));
              }
            },
            icon: const Icon(Icons.delete, color: Colors.white),
            label: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      currentIndex: 2,
      onDestinationSelected: (index) {},
      onLogout: () => confirmarLogout(context),
      appBar: AppBar(title: const Text('Controle de Estoque'), automaticallyImplyLeading: false),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (_isLoading) return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          if (_erro.isNotEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
                  const SizedBox(height: 16),
                  Text(_erro, textAlign: TextAlign.center, style: AppTextStyles.titleLg(color: AppColors.error)),
                  ElevatedButton(onPressed: _carregarProdutos, child: const Text('Tentar Novamente')),
                ],
              ),
            );
          }

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                color: AppColors.surface,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _buscaController,
                      decoration: const InputDecoration(hintText: 'Pesquisar produto...', prefixIcon: Icon(Icons.search), isDense: true),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _abrirFormularioProduto(),
                            icon: const Icon(Icons.add),
                            label: const Text('Novo Produto'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () async {
                              final atualizou = await Navigator.of(context).push<bool>(
                                MaterialPageRoute(builder: (_) => const ReposicaoEstoqueScreen()),
                              );
                              if (atualizou == true) _carregarProdutos();
                            },
                            icon: const Icon(Icons.add_box_outlined),
                            label: const Text('Repor Estoque'),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          OutlinedButton.icon(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const FornecedoresScreen()),
                            ),
                            icon: const Icon(Icons.storefront_outlined),
                            label: const Text('Fornecedores'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: _produtosFiltrados.length,
                  itemBuilder: (context, index) {
                    final produto = _produtosFiltrados[index];
                    final baixo = produto.estoqueBaixo;
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        leading: CircleAvatar(backgroundColor: baixo ? AppColors.errorContainer : AppColors.primaryContainer, child: Icon(Icons.liquor, color: baixo ? AppColors.error : AppColors.primary)),
                        title: Text(produto.nome, style: AppTextStyles.titleLg()),
                        subtitle: Text('${produto.categoria} • Cód: ${produto.codigo}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('${produto.estoque} un', style: AppTextStyles.labelLg(color: baixo ? AppColors.error : AppColors.onSurfaceVariant)),
                            IconButton(icon: const Icon(Icons.edit, color: AppColors.primary), onPressed: () => _abrirFormularioProduto(produto: produto)),
                            IconButton(icon: const Icon(Icons.delete_outline, color: AppColors.error), onPressed: () => _confirmarExclusao(produto)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}