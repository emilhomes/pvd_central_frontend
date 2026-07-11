import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/logout_helper.dart';
import '../models/fornecedor.dart';
import '../services/fornecedor_service.dart';

/// Tela de cadastro/gestão de Fornecedores — acessada a partir da tela de
/// Estoque (botão "Fornecedores"). Mantém "Estoque" destacado no menu
/// principal (índice 2), já que faz parte desse fluxo.
class FornecedoresScreen extends StatefulWidget {
  const FornecedoresScreen({super.key});

  @override
  State<FornecedoresScreen> createState() => _FornecedoresScreenState();
}

class _FornecedoresScreenState extends State<FornecedoresScreen> {
  final _service = FornecedorService();
  List<Fornecedor> _fornecedores = [];
  bool _isLoading = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });
    try {
      final dados = await _service.getFornecedores();
      setState(() {
        _fornecedores = dados;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _erro = 'Não foi possível carregar os fornecedores.';
        _isLoading = false;
      });
    }
  }

  void _abrirFormulario({Fornecedor? existente}) {
    final nomeController = TextEditingController(text: existente?.nome ?? '');
    final telefoneController = TextEditingController(text: existente?.telefone ?? '');
    final emailController = TextEditingController(text: existente?.email ?? '');
    final obsController = TextEditingController(text: existente?.observacoes ?? '');
    final formKey = GlobalKey<FormState>();
    bool salvando = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: Text(existente == null ? 'Novo Fornecedor' : 'Editar Fornecedor'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nomeController,
                      decoration: const InputDecoration(labelText: 'Nome', prefixIcon: Icon(Icons.storefront)),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: telefoneController,
                      decoration: const InputDecoration(labelText: 'Telefone (opcional)', prefixIcon: Icon(Icons.phone)),
                      keyboardType: TextInputType.phone,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: emailController,
                      decoration: const InputDecoration(labelText: 'E-mail (opcional)', prefixIcon: Icon(Icons.email_outlined)),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: obsController,
                      decoration: const InputDecoration(labelText: 'Observações (opcional)', prefixIcon: Icon(Icons.notes)),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: salvando ? null : () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton.icon(
                onPressed: salvando
                    ? null
                    : () async {
                        if (!formKey.currentState!.validate()) return;
                        setStateDialog(() => salvando = true);
                        try {
                          final fornecedor = Fornecedor(
                            id: existente?.id,
                            nome: nomeController.text.trim(),
                            telefone: telefoneController.text.trim().isEmpty ? null : telefoneController.text.trim(),
                            email: emailController.text.trim().isEmpty ? null : emailController.text.trim(),
                            observacoes: obsController.text.trim().isEmpty ? null : obsController.text.trim(),
                          );
                          if (existente == null) {
                            await _service.cadastrar(fornecedor);
                          } else {
                            await _service.atualizar(existente.id!, fornecedor);
                          }
                          if (context.mounted) {
                            Navigator.pop(context);
                            _carregar();
                          }
                        } catch (e) {
                          setStateDialog(() => salvando = false);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Erro ao salvar: $e'), backgroundColor: AppColors.error),
                            );
                          }
                        }
                      },
                icon: salvando
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.save),
                label: Text(salvando ? 'Salvando...' : 'Salvar'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _confirmarExclusao(Fornecedor fornecedor) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir fornecedor'),
        content: Text('Tem certeza que deseja excluir "${fornecedor.nome}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true) return;

    try {
      await _service.excluir(fornecedor.id!);
      _carregar();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppColors.error),
        );
      }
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
        title: const Text('Fornecedores'),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Novo Fornecedor'),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_erro != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
            const SizedBox(height: 16),
            Text(_erro!, style: AppTextStyles.titleLg(color: AppColors.error)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _carregar, child: const Text('Tentar Novamente')),
          ],
        ),
      );
    }
    if (_fornecedores.isEmpty) {
      return Center(
        child: Text('Nenhum fornecedor cadastrado ainda.',
            style: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant)),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: _fornecedores.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) {
        final f = _fornecedores[i];
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Row(
            children: [
              const CircleAvatar(
                backgroundColor: AppColors.secondaryContainer,
                child: Icon(Icons.storefront, color: AppColors.onSecondaryContainer),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(f.nome, style: AppTextStyles.labelLg()),
                    if (f.telefone != null || f.email != null)
                      Text(
                        [f.telefone, f.email].where((s) => s != null && s.isNotEmpty).join(' · '),
                        style: AppTextStyles.bodyMd(),
                      ),
                  ],
                ),
              ),
              IconButton(icon: const Icon(Icons.edit, size: 20), onPressed: () => _abrirFormulario(existente: f)),
              IconButton(
                icon: const Icon(Icons.delete, size: 20, color: AppColors.error),
                onPressed: () => _confirmarExclusao(f),
              ),
            ],
          ),
        );
      },
    );
  }
}
