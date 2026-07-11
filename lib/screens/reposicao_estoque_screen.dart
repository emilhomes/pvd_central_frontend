import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/logout_helper.dart';
import '../models/produto.dart';
import '../models/fornecedor.dart';
import '../services/produto_service.dart';
import '../services/fornecedor_service.dart';
import '../services/reposicao_service.dart';

/// Tela de registro de reposição/entrada de estoque — acessada a partir
/// da tela de Estoque (botão "Repor Estoque"). Mantém "Estoque" destacado
/// no menu principal (índice 2).
///
/// Ao salvar: soma a quantidade no estoque do produto e recalcula o custo
/// médio ponderado (isso é feito no backend, ver ReposicaoEstoqueService).
class ReposicaoEstoqueScreen extends StatefulWidget {
  const ReposicaoEstoqueScreen({super.key});

  @override
  State<ReposicaoEstoqueScreen> createState() => _ReposicaoEstoqueScreenState();
}

class _ReposicaoEstoqueScreenState extends State<ReposicaoEstoqueScreen> {
  final _formKey = GlobalKey<FormState>();
  final _quantidadeController = TextEditingController();
  final _custoController = TextEditingController();
  final _observacoesController = TextEditingController();

  List<Produto> _produtos = [];
  List<Fornecedor> _fornecedores = [];
  Produto? _produtoSelecionado;
  Fornecedor? _fornecedorSelecionado;

  bool _carregandoListas = true;
  bool _salvando = false;
  String? _erroListas;
  String? _erroSalvar;

  @override
  void initState() {
    super.initState();
    _carregarListas();
  }

  @override
  void dispose() {
    _quantidadeController.dispose();
    _custoController.dispose();
    _observacoesController.dispose();
    super.dispose();
  }

  Future<void> _carregarListas() async {
    setState(() {
      _carregandoListas = true;
      _erroListas = null;
    });
    try {
      final produtos = await ProdutoService().getProdutos();
      final fornecedores = await FornecedorService().getFornecedores();
      setState(() {
        _produtos = produtos;
        _fornecedores = fornecedores;
        _carregandoListas = false;
      });
    } catch (e) {
      setState(() {
        _erroListas = 'Não foi possível carregar produtos/fornecedores.';
        _carregandoListas = false;
      });
    }
  }

  double? _parseMoeda(String texto) {
    final normalizado = texto.trim().replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(normalizado);
  }

  Future<void> _salvar() async {
    if (_produtoSelecionado == null) {
      setState(() => _erroSalvar = 'Selecione um produto.');
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _salvando = true;
      _erroSalvar = null;
    });

    try {
      await ReposicaoService().registrarReposicao(
        produtoId: _produtoSelecionado!.id!,
        fornecedorId: _fornecedorSelecionado?.id,
        quantidade: int.parse(_quantidadeController.text.trim()),
        custoUnitario: _parseMoeda(_custoController.text)!,
        observacoes: _observacoesController.text.trim().isEmpty ? null : _observacoesController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Estoque de "${_produtoSelecionado!.nome}" atualizado com sucesso!'),
          backgroundColor: AppColors.statusOkFg,
        ),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _erroSalvar = 'Não foi possível registrar a reposição:\n$e';
        _salvando = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      currentIndex: 2,
      onDestinationSelected: (index) {},
      onLogout: () => confirmarLogout(context),
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).maybePop()),
        title: const Text('Repor Estoque'),
        automaticallyImplyLeading: false,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_carregandoListas) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_erroListas != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(_erroListas!, style: AppTextStyles.titleLg(color: AppColors.error)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _carregarListas, child: const Text('Tentar Novamente')),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= AppBreakpoints.desktop;
        return SingleChildScrollView(
          padding: EdgeInsets.all(isDesktop ? AppSpacing.marginDesktop : AppSpacing.marginMobile),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Registrar Entrada de Estoque', style: AppTextStyles.headlineLg()),
                    const SizedBox(height: 4),
                    Text(
                      'A quantidade é somada ao estoque atual e o custo médio do produto é recalculado automaticamente.',
                      style: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(AppRadius.xl),
                        border: Border.all(color: AppColors.outlineVariant),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_erroSalvar != null) ...[
                            Container(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              decoration: BoxDecoration(
                                color: AppColors.errorContainer,
                                borderRadius: BorderRadius.circular(AppRadius.lg),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.error_outline, color: AppColors.onErrorContainer),
                                  const SizedBox(width: AppSpacing.sm),
                                  Expanded(
                                    child: Text(_erroSalvar!,
                                        style: AppTextStyles.bodyMd(color: AppColors.onErrorContainer)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          Text('Produto', style: AppTextStyles.labelLg()),
                          const SizedBox(height: AppSpacing.xs),
                          DropdownButtonFormField<Produto>(
                            value: _produtoSelecionado,
                            isExpanded: true,
                            decoration: const InputDecoration(prefixIcon: Icon(Icons.inventory_2)),
                            hint: const Text('Selecione o produto'),
                            items: [
                              for (final p in _produtos)
                                DropdownMenuItem(
                                  value: p,
                                  child: Text('${p.nome} (estoque atual: ${p.estoque})', overflow: TextOverflow.ellipsis),
                                ),
                            ],
                            onChanged: (p) => setState(() => _produtoSelecionado = p),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Fornecedor (opcional)', style: AppTextStyles.labelLg()),
                          const SizedBox(height: AppSpacing.xs),
                          DropdownButtonFormField<Fornecedor?>(
                            value: _fornecedorSelecionado,
                            isExpanded: true,
                            decoration: const InputDecoration(prefixIcon: Icon(Icons.storefront)),
                            hint: const Text('Nenhum'),
                            items: [
                              const DropdownMenuItem<Fornecedor?>(value: null, child: Text('Nenhum')),
                              for (final f in _fornecedores)
                                DropdownMenuItem(value: f, child: Text(f.nome, overflow: TextOverflow.ellipsis)),
                            ],
                            onChanged: (f) => setState(() => _fornecedorSelecionado = f),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          isDesktop
                              ? Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(child: _campoQuantidade()),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(child: _campoCusto()),
                                  ],
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    _campoQuantidade(),
                                    const SizedBox(height: AppSpacing.md),
                                    _campoCusto(),
                                  ],
                                ),
                          const SizedBox(height: AppSpacing.md),
                          Text('Observações (opcional)', style: AppTextStyles.labelLg()),
                          const SizedBox(height: AppSpacing.xs),
                          TextFormField(
                            controller: _observacoesController,
                            decoration: const InputDecoration(hintText: 'Ex: nota fiscal nº 1234'),
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _salvando ? null : () => Navigator.of(context).maybePop(),
                            child: const Text('Cancelar'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: _salvando ? null : _salvar,
                            icon: _salvando
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.onPrimary),
                                  )
                                : const Icon(Icons.check),
                            label: Text(_salvando ? 'Salvando...' : 'Registrar Entrada'),
                            style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _campoQuantidade() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Quantidade', style: AppTextStyles.labelLg()),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: _quantidadeController,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(hintText: 'Ex: 50'),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Informe a quantidade';
            final n = int.tryParse(v.trim());
            if (n == null || n <= 0) return 'Quantidade inválida';
            return null;
          },
        ),
      ],
    );
  }

  Widget _campoCusto() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Custo Unitário (R\$)', style: AppTextStyles.labelLg()),
        const SizedBox(height: AppSpacing.xs),
        TextFormField(
          controller: _custoController,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(hintText: 'Ex: 8,00', prefixText: 'R\$  '),
          validator: (v) {
            if (v == null || v.trim().isEmpty) return 'Informe o custo';
            if (_parseMoeda(v) == null) return 'Valor inválido';
            return null;
          },
        ),
      ],
    );
  }
}
