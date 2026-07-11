import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/responsive_scaffold.dart';

import '../services/venda_service.dart';
// IMPORTAÇÕES NOVAS PARA O FIADO FUNCIONAR
import '../services/cliente_service.dart';
import '../models/cliente.dart';
import 'caixa_screen.dart';

enum FormaPagamento { dinheiro, pix, creditoCartao, debitoCartao, fiado }

class PagamentoScreen extends StatefulWidget {
  final double valorTotal;
  final List<ItemCarrinho> carrinho;

  const PagamentoScreen({
    super.key,
    required this.valorTotal,
    required this.carrinho,
  });

  @override
  State<PagamentoScreen> createState() => _PagamentoScreenState();
}

class _PagamentoScreenState extends State<PagamentoScreen> {
  FormaPagamento _forma = FormaPagamento.dinheiro;
  final _valorRecebidoController = TextEditingController(text: '20,00');
  bool _isProcessando = false;

  // VARIÁVEIS NOVAS PARA GERIR OS CLIENTES
  List<Cliente> _clientes = [];
  Cliente? _clienteSelecionado;
  bool _isLoadingClientes = true;

  double get _valorRecebido {
    final raw = _valorRecebidoController.text.replaceAll(',', '.');
    return double.tryParse(raw) ?? 0;
  }

  double get _troco => (_valorRecebido - widget.valorTotal).clamp(0, double.infinity);

  @override
  void initState() {
    super.initState();
    _carregarClientes(); // Busca os clientes assim que a tela abre
  }

  Future<void> _carregarClientes() async {
    try {
      final service = ClienteService();
      final clientes = await service.getClientes();
      setState(() {
        _clientes = clientes;
        _isLoadingClientes = false;
      });
    } catch (e) {
      setState(() => _isLoadingClientes = false);
      // Opcional: mostrar erro se não carregar os clientes
    }
  }

  @override
  void dispose() {
    _valorRecebidoController.dispose();
    super.dispose();
  }

  Future<void> _concluirVendaNoBackend() async {
    // TRAVA DE SEGURANÇA: Exige cliente se for Fiado
    if (_forma == FormaPagamento.fiado && _clienteSelecionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor, selecione um cliente para registrar o Fiado.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _isProcessando = true);

    try {
      String formaEnum = _forma.toString().split('.').last.toUpperCase();

      final dadosVenda = {
        // AGORA ENVIAMOS O ID REAL DO CLIENTE SE FOR FIADO!
        "clienteId": _forma == FormaPagamento.fiado ? _clienteSelecionado?.id : null,
        "itens": widget.carrinho.map((item) => {
          "produtoId": item.produto.id,
          "quantidade": item.quantidade,
          "precoUnitario": item.produto.precoVenda,
          "subtotal": item.subtotal,
        }).toList(),
        "pagamentos": [
          {
            "metodoPagamento": formaEnum,
            "valorPago": widget.valorTotal
          }
        ]
      };

      final service = VendaService();
      await service.finalizarVenda(dadosVenda);

      if (mounted) {
        _mostrarPopupSucesso();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao registrar venda: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } finally {
      setState(() => _isProcessando = false);
    }
  }

  void _mostrarPopupSucesso() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surfaceContainerLowest,
        title: Row(
          children: const [
            Icon(Icons.check_circle, color: Colors.green, size: 28),
            SizedBox(width: 8),
            Text('Venda Concluída!'),
          ],
        ),
        content: const Text('A venda foi salva e o estoque foi atualizado com sucesso.'),
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pop();
            },
            child: const Text('Nova Venda'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      currentIndex: 1,
      onDestinationSelected: (index) {},
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: const Text('Pagamento'),
        automaticallyImplyLeading: false,
        actions: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: Center(child: Text('Caixa: Terminal 01')),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= AppBreakpoints.desktop;

          final formSection = _PaymentFormSection(
            forma: _forma,
            onFormaChanged: (f) => setState(() => _forma = f),
            valorRecebidoController: _valorRecebidoController,
            onValorChanged: () => setState(() {}),
            onQuickValue: (v) => setState(() {
              _valorRecebidoController.text = v.toStringAsFixed(2).replaceAll('.', ',');
            }),
            valorTotal: widget.valorTotal,
            // PASSANDO OS DADOS DOS CLIENTES PARA O FORMULÁRIO
            clientes: _clientes,
            clienteSelecionado: _clienteSelecionado,
            isLoadingClientes: _isLoadingClientes,
            onClienteChanged: (c) => setState(() => _clienteSelecionado = c),
          );

          final summarySection = _SummarySection(
            valorTotal: widget.valorTotal,
            valorReceived: _valorRecebido,
            troco: _troco,
            formaSelecionada: _forma,
            isProcessando: _isProcessando,
            onConfirmar: _concluirVendaNoBackend,
          );

          if (isDesktop) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.marginDesktop),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: formSection),
                  const SizedBox(width: AppSpacing.lg),
                  Expanded(flex: 2, child: summarySection),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.marginMobile),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                formSection,
                const SizedBox(height: AppSpacing.lg),
                summarySection,
              ],
            ),
          );
        },
      ),
    );
  }
}

class _PaymentFormSection extends StatelessWidget {
  final FormaPagamento forma;
  final ValueChanged<FormaPagamento> onFormaChanged;
  final TextEditingController valorRecebidoController;
  final VoidCallback onValorChanged;
  final ValueChanged<double> onQuickValue;
  final double valorTotal;

  // PROPRIEDADES NOVAS DO CLIENTE
  final List<Cliente> clientes;
  final Cliente? clienteSelecionado;
  final bool isLoadingClientes;
  final ValueChanged<Cliente?> onClienteChanged;

  const _PaymentFormSection({
    required this.forma,
    required this.onFormaChanged,
    required this.valorRecebidoController,
    required this.onValorChanged,
    required this.onQuickValue,
    required this.valorTotal,
    required this.clientes,
    required this.clienteSelecionado,
    required this.isLoadingClientes,
    required this.onClienteChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Forma de Pagamento', style: AppTextStyles.titleLg()),
        const SizedBox(height: AppSpacing.md),
        GridView.count(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 3,
          mainAxisSpacing: AppSpacing.sm,
          crossAxisSpacing: AppSpacing.sm,
          childAspectRatio: 1.1,
          children: [
            _PaymentMethodTile(
              icon: Icons.payments,
              label: 'Dinheiro',
              selected: forma == FormaPagamento.dinheiro,
              onTap: () => onFormaChanged(FormaPagamento.dinheiro),
            ),
            _PaymentMethodTile(
              icon: Icons.qr_code_scanner,
              label: 'Pix',
              selected: forma == FormaPagamento.pix,
              onTap: () => onFormaChanged(FormaPagamento.pix),
            ),
            _PaymentMethodTile(
              icon: Icons.credit_card,
              label: 'Cartão de Crédito',
              selected: forma == FormaPagamento.creditoCartao,
              onTap: () => onFormaChanged(FormaPagamento.creditoCartao),
            ),
            _PaymentMethodTile(
              icon: Icons.credit_card,
              label: 'Cartão de Débito',
              selected: forma == FormaPagamento.debitoCartao,
              onTap: () => onFormaChanged(FormaPagamento.debitoCartao),
            ),
            _PaymentMethodTile(
              icon: Icons.account_box,
              label: 'Fiado (Crediário)',
              selected: forma == FormaPagamento.fiado,
              onTap: () => onFormaChanged(FormaPagamento.fiado),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        if (forma == FormaPagamento.dinheiro) ...[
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Valor Recebido (R\$)', style: AppTextStyles.titleLg()),
                    TextButton.icon(
                      onPressed: () {
                        valorRecebidoController.clear();
                        onValorChanged();
                      },
                      icon: const Icon(Icons.backspace, size: 16),
                      label: const Text('Limpar'),
                    ),
                  ],
                ),
                TextField(
                  controller: valorRecebidoController,
                  onChanged: (_) => onValorChanged(),
                  textAlign: TextAlign.right,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  style: AppTextStyles.displayLg().copyWith(fontSize: 32),
                  decoration: const InputDecoration(prefixText: 'R\$  ', hintText: '0,00'),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    _QuickValueButton(label: 'Exato', onTap: () => onQuickValue(valorTotal)),
                    _QuickValueButton(label: 'R\$ 50', onTap: () => onQuickValue(50)),
                    _QuickValueButton(label: 'R\$ 100', onTap: () => onQuickValue(100)),
                    _QuickValueButton(label: 'R\$ 200', onTap: () => onQuickValue(200)),
                  ],
                ),
              ],
            ),
          ),
        ] else if (forma == FormaPagamento.fiado) ...[
          // MÁGICA VISUAL: AQUI ENTRA O DROPDOWN INTELIGENTE
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: isLoadingClientes
                ? const Center(child: CircularProgressIndicator())
                : DropdownButtonFormField<Cliente>(
              value: clienteSelecionado,
              decoration: const InputDecoration(
                labelText: 'Selecione o Cliente para o Fiado',
                prefixIcon: Icon(Icons.person_search),
                border: OutlineInputBorder(),
              ),
              items: clientes.map((c) {
                return DropdownMenuItem<Cliente>(
                  value: c,
                  child: Text('${c.nome} (Limite Livre: R\$ ${(c.limiteCredito - c.saldoDevedor).toStringAsFixed(2).replaceAll('.', ',')})'),
                );
              }).toList(),
              onChanged: onClienteChanged,
            ),
          ),
        ] else ...[
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.xl),
              border: Border.all(color: AppColors.outlineVariant),
            ),
            child: Row(
              children: [
                const Icon(Icons.point_of_sale, color: AppColors.onSurfaceVariant),
                const SizedBox(width: AppSpacing.sm),
                Text('Selecione a máquina de cartão...', style: AppTextStyles.labelLg(color: AppColors.onSurfaceVariant)),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _PaymentMethodTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _PaymentMethodTile({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primaryContainer : AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(
              color: selected ? AppColors.primary : AppColors.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, size: 32, color: selected ? AppColors.onPrimaryContainer : AppColors.primary),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.labelLg(color: selected ? AppColors.onPrimaryContainer : AppColors.onSurface),
                    ),
                  ],
                ),
              ),
              if (selected)
                const Positioned(
                  top: 8,
                  right: 8,
                  child: Icon(Icons.check_circle, size: 18, color: AppColors.onPrimaryContainer),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _QuickValueButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _QuickValueButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: OutlinedButton(
          onPressed: onTap,
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primaryFixedDim),
          ),
          child: Text(label),
        ),
      ),
    );
  }
}

class _SummarySection extends StatelessWidget {
  final double valorTotal;
  final double valorReceived;
  final double troco;
  final FormaPagamento formaSelecionada;
  final bool isProcessando;
  final VoidCallback onConfirmar;

  const _SummarySection({
    required this.valorTotal,
    required this.valorReceived,
    required this.troco,
    required this.formaSelecionada,
    required this.isProcessando,
    required this.onConfirmar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              children: [
                _SummaryRow(
                  label: 'Valor Total da Venda',
                  value: valorTotal,
                  labelStyle: AppTextStyles.titleLg(color: AppColors.onSurfaceVariant),
                  valueStyle: AppTextStyles.headlineLg(),
                ),
                const Divider(height: AppSpacing.lg),
                if (formaSelecionada == FormaPagamento.dinheiro) ...[
                  _SummaryRow(
                    label: 'Valor Recebido (Dinheiro)',
                    value: valorReceived,
                    labelStyle: AppTextStyles.bodyLg(color: AppColors.onSurfaceVariant),
                    valueStyle: AppTextStyles.titleLg(),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: const Border(left: BorderSide(color: AppColors.primary, width: 8)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('TROCO A DEVOLVER', style: AppTextStyles.labelLg(color: AppColors.primary)),
                        Text(
                          'R\$ ${troco.toStringAsFixed(2).replaceAll('.', ',')}',
                          style: AppTextStyles.displayLg(color: AppColors.primary).copyWith(fontSize: 32),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.lg),
            color: AppColors.surfaceContainerHigh,
            child: ElevatedButton.icon(
              onPressed: isProcessando ? null : onConfirmar,
              icon: isProcessando
                  ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: AppColors.primary, strokeWidth: 2))
                  : const Icon(Icons.check_circle, size: 28),
              label: Text(isProcessando ? 'Processando...' : 'Confirmar Pagamento'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryContainer,
                foregroundColor: AppColors.onPrimaryContainer,
                minimumSize: const Size.fromHeight(56),
                textStyle: AppTextStyles.headlineLg(color: AppColors.onPrimaryContainer).copyWith(fontSize: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final double value;
  final TextStyle labelStyle;
  final TextStyle valueStyle;

  const _SummaryRow({
    required this.label,
    required this.value,
    required this.labelStyle,
    required this.valueStyle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: labelStyle),
        Text('R\$ ${value.toStringAsFixed(2).replaceAll('.', ',')}', style: valueStyle),
      ],
    );
  }
}