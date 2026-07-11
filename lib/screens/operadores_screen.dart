import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/logout_helper.dart';
import '../models/operador.dart';
import '../services/operador_service.dart';
import '../services/sessao_atual.dart';

/// Tela de gestão de operadores — cadastrar novos usuários do sistema e
/// ativar/desativar acessos. Só quem está logado como ADMIN consegue
/// criar/desativar (o backend também valida isso, essa tela só reflete
/// a permissão na UI).
///
/// Acessada a partir do atalho "Operadores" no Dashboard (só aparece pra
/// quem é ADMIN).
class OperadoresScreen extends StatefulWidget {
  const OperadoresScreen({super.key});

  @override
  State<OperadoresScreen> createState() => _OperadoresScreenState();
}

class _OperadoresScreenState extends State<OperadoresScreen> {
  final _service = OperadorService();
  List<Operador> _operadores = [];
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
      final dados = await _service.getOperadores();
      setState(() {
        _operadores = dados;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _erro = 'Não foi possível carregar os operadores.';
        _isLoading = false;
      });
    }
  }

  void _abrirFormularioCadastro() {
    final nomeController = TextEditingController();
    final loginController = TextEditingController();
    final senhaController = TextEditingController();
    String papel = 'OPERADOR';
    final formKey = GlobalKey<FormState>();
    bool salvando = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Novo Operador'),
            content: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: nomeController,
                      decoration: const InputDecoration(labelText: 'Nome', prefixIcon: Icon(Icons.person)),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: loginController,
                      decoration: const InputDecoration(labelText: 'Login (usuário)', prefixIcon: Icon(Icons.account_circle)),
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Campo obrigatório' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      controller: senhaController,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Senha provisória', prefixIcon: Icon(Icons.lock_outline)),
                      validator: (v) => (v == null || v.length < 4) ? 'Mínimo 4 caracteres' : null,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    DropdownButtonFormField<String>(
                      value: papel,
                      decoration: const InputDecoration(labelText: 'Papel', prefixIcon: Icon(Icons.badge)),
                      items: const [
                        DropdownMenuItem(value: 'OPERADOR', child: Text('Operador (uso diário)')),
                        DropdownMenuItem(value: 'ADMIN', child: Text('Administrador')),
                      ],
                      onChanged: (v) => setStateDialog(() => papel = v ?? 'OPERADOR'),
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
                          await _service.cadastrar(
                            nome: nomeController.text.trim(),
                            login: loginController.text.trim(),
                            senha: senhaController.text,
                            papel: papel,
                          );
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

  Future<void> _alternarAtivo(Operador operador) async {
    try {
      if (operador.ativo) {
        await _service.desativar(operador.id!);
      } else {
        await _service.reativar(operador.id!);
      }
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
      currentIndex: 0,
      onDestinationSelected: (index) {},
      onLogout: () => confirmarLogout(context),
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.arrow_back), onPressed: () => Navigator.of(context).maybePop()),
        title: const Text('Operadores'),
        automaticallyImplyLeading: false,
      ),
      floatingActionButton: SessaoAtual.isAdmin
          ? FloatingActionButton.extended(
              onPressed: _abrirFormularioCadastro,
              icon: const Icon(Icons.person_add),
              label: const Text('Novo Operador'),
            )
          : null,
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

    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.md),
      itemCount: _operadores.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, i) {
        final op = _operadores[i];
        final ehVoceMesmo = op.id == SessaoAtual.operadorId;
        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: op.isAdmin ? AppColors.primaryContainer : AppColors.secondaryContainer,
                child: Icon(op.isAdmin ? Icons.shield : Icons.person,
                    color: op.isAdmin ? AppColors.onPrimaryContainer : AppColors.onSecondaryContainer),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(op.nome, style: AppTextStyles.labelLg()),
                        if (ehVoceMesmo) ...[
                          const SizedBox(width: 6),
                          Text('(você)', style: AppTextStyles.labelMd(color: AppColors.onSurfaceVariant)),
                        ],
                      ],
                    ),
                    Text('@${op.login} · ${op.isAdmin ? 'Administrador' : 'Operador'}',
                        style: AppTextStyles.bodyMd()),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
                decoration: BoxDecoration(
                  color: op.ativo ? AppColors.statusOkBg : AppColors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  op.ativo ? 'Ativo' : 'Inativo',
                  style: AppTextStyles.labelMd(color: op.ativo ? AppColors.statusOkFg : AppColors.onSurfaceVariant),
                ),
              ),
              if (SessaoAtual.isAdmin && !ehVoceMesmo) ...[
                const SizedBox(width: AppSpacing.xs),
                IconButton(
                  icon: Icon(op.ativo ? Icons.block : Icons.check_circle_outline,
                      size: 20, color: op.ativo ? AppColors.error : AppColors.statusOkFg),
                  tooltip: op.ativo ? 'Desativar' : 'Reativar',
                  onPressed: () => _alternarAtivo(op),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}
