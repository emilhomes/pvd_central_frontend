import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/logout_helper.dart';

// Importando os serviços e modelos necessários
import '../services/cliente_service.dart';
import '../models/cliente.dart';
import '../models/transacao.dart';

class ClientesFiadosScreen extends StatefulWidget {
  const ClientesFiadosScreen({super.key});

  @override
  State<ClientesFiadosScreen> createState() => _ClientesFiadosScreenState();
}

class _ClientesFiadosScreenState extends State<ClientesFiadosScreen> {
  // Variáveis da Lista de Clientes
  List<Cliente> _clientes = [];
  bool _isLoading = true;
  String _erro = '';
  int _selectedIndex = 0;
  bool _showDetailOnMobile = false;

  // Variáveis do Histórico do Cliente Selecionado
  List<Transacao> _historico = [];
  bool _isLoadingHistorico = false;

  @override
  void initState() {
    super.initState();
    _carregarClientesDoBackend();
  }

  Future<void> _carregarClientesDoBackend() async {
    try {
      final service = ClienteService();
      final clientesDoBanco = await service.getClientes();

      setState(() {
        _clientes = clientesDoBanco;
        _isLoading = false;
      });

      // Se encontrou clientes, carrega o histórico do primeiro da lista
      if (_clientes.isNotEmpty && _clientes[0].id != null) {
        _carregarHistorico(_clientes[0].id!);
      }
    } catch (e) {
      setState(() {
        _erro = 'Não foi possível conectar ao servidor.\nVerifique se o backend Java está a rodar.';
        _isLoading = false;
      });
    }
  }

  // Busca o histórico de compras/pagamentos no Spring Boot
  Future<void> _carregarHistorico(int clienteId) async {
    setState(() => _isLoadingHistorico = true);
    try {
      final service = ClienteService();
      final transacoes = await service.getHistoricoCliente(clienteId);
      setState(() {
        _historico = transacoes;
        _isLoadingHistorico = false;
      });
    } catch (e) {
      setState(() {
        _historico = [];
        _isLoadingHistorico = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      currentIndex: 3,
      onDestinationSelected: (index) {},
      onLogout: () => confirmarLogout(context),
      appBar: AppBar(
        title: Text(_showDetailOnMobile ? 'Detalhes do Cliente' : 'Clientes'),
        leading: _showDetailOnMobile
            ? IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => setState(() => _showDetailOnMobile = false),
        )
            : null,
        automaticallyImplyLeading: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          if (_isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }

          if (_erro.isNotEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_off, size: 64, color: AppColors.error),
                    const SizedBox(height: 16),
                    Text(
                        _erro,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.titleLg(color: AppColors.error)
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _isLoading = true;
                          _erro = '';
                        });
                        _carregarClientesDoBackend();
                      },
                      child: const Text('Tentar Novamente'),
                    )
                  ],
                ),
              ),
            );
          }

          if (_clientes.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Nenhum cliente encontrado na base de dados.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: () => _abrirFormularioCadastroCliente(context, _carregarClientesDoBackend),
                      icon: const Icon(Icons.person_add),
                      label: const Text('Cadastrar Cliente'),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => _carregarClientesDoBackend(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Atualizar'),
                    )
                  ],
                ),
              ),
            );
          }

          final isDesktop = constraints.maxWidth >= AppBreakpoints.desktop;

          final list = _ClienteList(
            clientes: _clientes,
            selectedIndex: _selectedIndex,
            onSelect: (index) {
              setState(() {
                _selectedIndex = index;
                _showDetailOnMobile = true;
              });
              if (_clientes[index].id != null) {
                _carregarHistorico(_clientes[index].id!);
              }
            },
            onRefresh: _carregarClientesDoBackend,
          );

          final detail = _ClienteDetail(
            cliente: _clientes[_selectedIndex < _clientes.length ? _selectedIndex : 0],
            historico: _historico,
            isLoadingHistorico: _isLoadingHistorico,
            onRefresh: () {
              setState(() => _selectedIndex = 0);
              _carregarClientesDoBackend();
            },
          );

          if (isDesktop) {
            return Row(
              children: [
                SizedBox(width: 340, child: list),
                const VerticalDivider(width: 1),
                Expanded(child: detail),
              ],
            );
          }

          return _showDetailOnMobile ? detail : list;
        },
      ),
    );
  }
}

// Função solta (fora de qualquer classe) para abrir o formulário de
// cadastro de cliente. Fica aqui — em vez de presa dentro de _ClienteList
// — porque tanto a tela de "lista vazia" quanto o cabeçalho da lista
// normal precisam conseguir chamá-la.
void _abrirFormularioCadastroCliente(BuildContext context, VoidCallback onRefresh) {
  final nomeController = TextEditingController();
  final telefoneController = TextEditingController();
  final limiteController = TextEditingController();
  final formKey = GlobalKey<FormState>();
  bool isSaving = false;

  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (context) => StatefulBuilder(
      builder: (context, setStateDialog) {
        return AlertDialog(
          title: const Text('Cadastrar Novo Cliente'),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: nomeController,
                  decoration: const InputDecoration(labelText: 'Nome do Cliente', prefixIcon: Icon(Icons.person)),
                  validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: telefoneController,
                  decoration: const InputDecoration(labelText: 'Telefone (Opcional)', prefixIcon: Icon(Icons.phone)),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: limiteController,
                  decoration: const InputDecoration(labelText: 'Limite de Crédito (R\$)', prefixIcon: Icon(Icons.monetization_on)),
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (value) {
                    if (value == null || value.isEmpty) return 'Informe um limite';
                    if (double.tryParse(value.replaceAll(',', '.')) == null) return 'Valor inválido';
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: isSaving ? null : () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            ElevatedButton.icon(
              onPressed: isSaving
                  ? null
                  : () async {
                if (formKey.currentState!.validate()) {
                  setStateDialog(() => isSaving = true);
                  try {
                    final novoCliente = Cliente(
                      nome: nomeController.text,
                      telefone: telefoneController.text,
                      limiteCredito: double.parse(limiteController.text.replaceAll(',', '.')),
                    );
                    final service = ClienteService();
                    await service.cadastrarCliente(novoCliente);

                    if (context.mounted) {
                      Navigator.pop(context);
                      onRefresh();
                    }
                  } catch (e) {
                    setStateDialog(() => isSaving = false);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao salvar: $e'), backgroundColor: Colors.red));
                  }
                }
              },
              icon: isSaving
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.save),
              label: Text(isSaving ? 'Salvando...' : 'Salvar'),
            ),
          ],
        );
      },
    ),
  );
}

class _ClienteList extends StatelessWidget {
  final List<Cliente> clientes;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onRefresh;

  const _ClienteList({
    required this.clientes,
    required this.selectedIndex,
    required this.onSelect,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.surfaceContainerLowest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            color: AppColors.surface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(child: Text('Clientes', style: AppTextStyles.titleLg())),
                    IconButton.filled(
                      icon: const Icon(Icons.person_add),
                      onPressed: () => _abrirFormularioCadastroCliente(context, onRefresh),
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.secondaryContainer,
                        foregroundColor: AppColors.onSecondaryContainer,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                const TextField(
                  decoration: InputDecoration(hintText: 'Pesquisar cliente por nome...', prefixIcon: Icon(Icons.search), isDense: true),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: clientes.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, i) {
                final c = clientes[i];
                final selected = i == selectedIndex;
                return _ClienteTile(cliente: c, selected: selected, onTap: () => onSelect(i));
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ClienteTile extends StatelessWidget {
  final Cliente cliente;
  final bool selected;
  final VoidCallback onTap;

  const _ClienteTile({required this.cliente, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final excedido = cliente.status == StatusCliente.limiteExcedido;
    return Material(
      color: selected ? AppColors.surfaceContainerHighest : AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border(left: BorderSide(color: selected ? AppColors.primary : Colors.transparent, width: 4)),
          ),
          child: Row(
            children: [
              const CircleAvatar(radius: 20, backgroundColor: AppColors.surfaceVariant, child: Icon(Icons.person, color: AppColors.onSurfaceVariant)),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(cliente.nome, style: AppTextStyles.labelLg(), overflow: TextOverflow.ellipsis),
                    Text(cliente.telefone, style: AppTextStyles.bodyMd()),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 4),
                decoration: BoxDecoration(
                  color: excedido ? AppColors.errorContainer : const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  excedido ? 'Limite Excedido' : 'Em dia',
                  style: AppTextStyles.labelMd(color: excedido ? AppColors.onErrorContainer : const Color(0xFF15803D)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ClienteDetail extends StatelessWidget {
  final Cliente cliente;
  final List<Transacao> historico;
  final bool isLoadingHistorico;
  final VoidCallback onRefresh;

  const _ClienteDetail({
    required this.cliente,
    required this.historico,
    required this.isLoadingHistorico,
    required this.onRefresh,
  });

  void _confirmarExclusao(BuildContext context) {
    bool isDeleting = false;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Excluir Cliente', style: TextStyle(color: AppColors.error)),
            content: Text('Tem certeza que deseja excluir ${cliente.nome}? Esta ação apagará o histórico e não pode ser desfeita.'),
            actions: [
              TextButton(
                onPressed: isDeleting ? null : () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: AppColors.error, foregroundColor: Colors.white),
                onPressed: isDeleting
                    ? null
                    : () async {
                  setStateDialog(() => isDeleting = true);
                  try {
                    final service = ClienteService();
                    await service.excluirCliente(cliente.id!);
                    if (context.mounted) {
                      Navigator.pop(context);
                      onRefresh();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cliente excluído com sucesso!'), backgroundColor: Colors.green));
                    }
                  } catch (e) {
                    setStateDialog(() => isDeleting = false);
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
                  }
                },
                icon: isDeleting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.delete, color: Colors.white),
                label: Text(isDeleting ? 'Excluindo...' : 'Excluir'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _abrirFormularioEdicao(BuildContext context) {
    final nomeController = TextEditingController(text: cliente.nome);
    final telefoneController = TextEditingController(text: cliente.telefone);
    final limiteController = TextEditingController(text: cliente.limiteCredito.toStringAsFixed(2).replaceAll('.', ','));
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Editar Cliente'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nomeController,
                    decoration: const InputDecoration(labelText: 'Nome do Cliente', prefixIcon: Icon(Icons.person)),
                    validator: (value) => value == null || value.isEmpty ? 'Campo obrigatório' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: telefoneController,
                    decoration: const InputDecoration(labelText: 'Telefone (Opcional)', prefixIcon: Icon(Icons.phone)),
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: limiteController,
                    decoration: const InputDecoration(labelText: 'Limite de Crédito (R\$)', prefixIcon: Icon(Icons.monetization_on)),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Informe um limite';
                      if (double.tryParse(value.replaceAll(',', '.')) == null) return 'Valor inválido';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton.icon(
                onPressed: isSaving
                    ? null
                    : () async {
                  if (formKey.currentState!.validate()) {
                    setStateDialog(() => isSaving = true);
                    try {
                      final clienteEditado = Cliente(
                        id: cliente.id,
                        nome: nomeController.text,
                        telefone: telefoneController.text,
                        limiteCredito: double.parse(limiteController.text.replaceAll(',', '.')),
                        saldoDevedor: cliente.saldoDevedor,
                      );

                      final service = ClienteService();
                      await service.atualizarCliente(cliente.id!, clienteEditado);

                      if (context.mounted) {
                        Navigator.pop(context);
                        onRefresh();
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Cliente atualizado com sucesso!'), backgroundColor: Colors.green));
                      }
                    } catch (e) {
                      setStateDialog(() => isSaving = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao salvar: $e'), backgroundColor: Colors.red));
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

  // NOVO FORMULÁRIO DE PAGAMENTO
  void _abrirFormularioPagamento(BuildContext context) {
    // Abre com o valor total já preenchido para facilitar
    final valorController = TextEditingController(text: cliente.saldoDevedor.toStringAsFixed(2).replaceAll('.', ','));
    final formKey = GlobalKey<FormState>();
    bool isSaving = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Receber Pagamento'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.errorContainer.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Dívida Total: R\$ ${cliente.saldoDevedor.toStringAsFixed(2).replaceAll('.', ',')}',
                      style: AppTextStyles.titleLg(color: AppColors.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: valorController,
                    decoration: const InputDecoration(labelText: 'Valor Recebido (R\$)', prefixIcon: Icon(Icons.payments)),
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    style: AppTextStyles.headlineLg(),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Informe o valor';
                      final val = double.tryParse(value.replaceAll(',', '.'));
                      if (val == null || val <= 0) return 'Valor inválido';
                      if (val > cliente.saldoDevedor) return 'Valor é maior que a dívida!';
                      return null;
                    },
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF166534), foregroundColor: Colors.white),
                onPressed: isSaving
                    ? null
                    : () async {
                  if (formKey.currentState!.validate()) {
                    setStateDialog(() => isSaving = true);
                    try {
                      final valorPago = double.parse(valorController.text.replaceAll(',', '.'));
                      final service = ClienteService();
                      await service.registrarPagamento(cliente.id!, valorPago);

                      if (context.mounted) {
                        Navigator.pop(context);
                        onRefresh(); // Dispara a atualização visual
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Pagamento recebido com sucesso!'), backgroundColor: Colors.green));
                      }
                    } catch (e) {
                      setStateDialog(() => isSaving = false);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro: $e'), backgroundColor: Colors.red));
                    }
                  }
                },
                icon: isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Icon(Icons.check, color: Colors.white),
                label: Text(isSaving ? 'Processando...' : 'Confirmar Pagamento'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            color: AppColors.surfaceContainerLow,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const CircleAvatar(radius: 32, backgroundColor: AppColors.secondaryContainer, child: Icon(Icons.person, size: 32, color: AppColors.onSecondaryContainer)),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(cliente.nome, style: AppTextStyles.headlineLg()),
                          const SizedBox(height: 2),
                          Wrap(spacing: AppSpacing.sm, children: [Text(cliente.telefone, style: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant))]),
                        ],
                      ),
                    ),
                    OutlinedButton.icon(onPressed: () => _abrirFormularioEdicao(context), icon: const Icon(Icons.edit, size: 16), label: const Text('Editar')),
                    const SizedBox(width: 8),
                    IconButton(onPressed: () => _confirmarExclusao(context), icon: const Icon(Icons.delete_outline, color: AppColors.error), tooltip: 'Excluir Cliente'),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: [
                    Expanded(
                      child: _SummaryCard(
                        label: 'Limite de Crédito',
                        value: 'R\$ ${cliente.limiteCredito.toStringAsFixed(2).replaceAll('.', ',')}',
                        icon: Icons.account_balance_wallet,
                        color: AppColors.tertiary,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: _SummaryCard(
                        label: 'Saldo Devedor Atual',
                        value: 'R\$ ${cliente.saldoDevedor.toStringAsFixed(2).replaceAll('.', ',')}',
                        icon: Icons.warning,
                        color: AppColors.error,
                        emphasize: cliente.saldoDevedor > 0,
                      ),
                    ),
                  ],
                ),

                // MÁGICA: O botão verde de pagamento só aparece se a pessoa estiver a dever!
                if (cliente.saldoDevedor > 0) ...[
                  const SizedBox(height: AppSpacing.lg),
                  ElevatedButton.icon(
                    onPressed: () => _abrirFormularioPagamento(context),
                    icon: const Icon(Icons.payments, size: 24),
                    label: const Text('Receber Pagamento'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF166534), // Verde escuro de sucesso
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(56),
                      textStyle: AppTextStyles.titleLg(color: Colors.white),
                    ),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Histórico (Extrato)', style: AppTextStyles.titleLg()),
                const SizedBox(height: AppSpacing.md),
                if (isLoadingHistorico)
                  const Center(child: Padding(padding: EdgeInsets.all(32.0), child: CircularProgressIndicator()))
                else if (historico.isEmpty)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32.0),
                      child: Text('Nenhuma transação encontrada para este cliente.', style: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant)),
                    ),
                  )
                else
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppRadius.xl),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Column(
                      children: [
                        for (final t in historico) _TransacaoTile(transacao: t),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final bool emphasize;

  const _SummaryCard({required this.label, required this.value, required this.icon, required this.color, this.emphasize = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: emphasize ? AppColors.errorContainer.withOpacity(0.4) : AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: emphasize ? AppColors.errorContainer : AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTextStyles.labelLg(color: emphasize ? AppColors.error : AppColors.onSurfaceVariant)),
                Text(value, style: AppTextStyles.headlineLg(color: emphasize ? AppColors.error : AppColors.onSurface)),
              ],
            ),
          ),
          CircleAvatar(backgroundColor: color.withOpacity(0.15), child: Icon(icon, color: color)),
        ],
      ),
    );
  }
}

class _TransacaoTile extends StatelessWidget {
  final Transacao transacao;
  const _TransacaoTile({required this.transacao});

  @override
  Widget build(BuildContext context) {
    final debito = transacao.isDebito;
    final color = debito ? const Color(0xFF991B1B) : const Color(0xFF166534);

    final dataFormatada = '${transacao.data.day.toString().padLeft(2, '0')}/${transacao.data.month.toString().padLeft(2, '0')}/${transacao.data.year}';

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.outlineVariant))),
      child: Row(
        children: [
          Icon(debito ? Icons.arrow_downward : Icons.arrow_upward, size: 16, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(debito ? 'Nova Compra' : 'Pagamento', style: AppTextStyles.labelMd(color: color)),
                Text('$dataFormatada • ${transacao.observacao}', style: AppTextStyles.bodyMd()),
              ],
            ),
          ),
          Text('R\$ ${transacao.valor.toStringAsFixed(2).replaceAll('.', ',')}', style: AppTextStyles.labelLg(color: color)),
        ],
      ),
    );
  }
}