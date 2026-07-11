import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/logout_helper.dart';
import '../widgets/estoque_critico_banner.dart';
import '../services/sessao_atual.dart';
import '../services/caixa_service.dart';
import '../models/caixa.dart';
import 'operadores_screen.dart';

/// Tela inicial do PDV — visão geral do dia (status do caixa, atalhos
/// rápidos, próximas entregas e produtos mais vendidos).
///
/// Índice na navegação principal: 0 ("Dashboard").
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      currentIndex: 0,
      onDestinationSelected: (index) {
        // TODO: integrar com a navegação/rotas do seu projeto.
      },
      onLogout: () => confirmarLogout(context),
      appBar: AppBar(
        title: const Text('Dashboard'),
        automaticallyImplyLeading: false,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= AppBreakpoints.desktop;
          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop
                  ? AppSpacing.marginDesktop
                  : AppSpacing.marginMobile,
              vertical: AppSpacing.lg,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1000),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const EstoqueCriticoBanner(),
                    const _CashStatusCard(),
                    const SizedBox(height: AppSpacing.lg),
                    _WelcomeBentoSection(isDesktop: isDesktop),
                    const SizedBox(height: AppSpacing.lg),
                    Text('Atalhos Rápidos', style: AppTextStyles.titleLg()),
                    const SizedBox(height: AppSpacing.md),
                    _ShortcutGrid(isDesktop: isDesktop),
                    const SizedBox(height: AppSpacing.lg),
                    _InsightsSection(isDesktop: isDesktop),
                    const SizedBox(height: AppSpacing.xl),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Card de status do caixa — conectado de verdade ao backend agora.
/// Mostra "Caixa Fechado" + botão "Abrir Caixa" (pedindo o valor inicial
/// / fundo de troco) ou "Caixa Aberto" + botão "Fechar Caixa" (pedindo o
/// valor contado no fechamento), dependendo do que o backend responder.
class _CashStatusCard extends StatefulWidget {
  const _CashStatusCard();

  @override
  State<_CashStatusCard> createState() => _CashStatusCardState();
}

class _CashStatusCardState extends State<_CashStatusCard> {
  final _service = CaixaService();
  Caixa? _caixaAtual;
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _carregarStatus();
  }

  Future<void> _carregarStatus() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });
    try {
      final caixa = await _service.getCaixaAberto();
      setState(() {
        _caixaAtual = caixa;
        _carregando = false;
      });
    } catch (e) {
      setState(() {
        _erro = 'Não foi possível consultar o status do caixa.';
        _carregando = false;
      });
    }
  }

  void _abrirDialogoAbrirCaixa() {
    final valorController = TextEditingController(text: '0,00');
    final formKey = GlobalKey<FormState>();
    bool salvando = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Abrir Caixa'),
            content: Form(
              key: formKey,
              child: TextFormField(
                controller: valorController,
                autofocus: true,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Valor Inicial (fundo de troco)',
                  prefixText: 'R\$  ',
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Informe o valor';
                  final val = double.tryParse(v.trim().replaceAll(',', '.'));
                  if (val == null || val < 0) return 'Valor inválido';
                  return null;
                },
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
                    final valor = double.parse(valorController.text.trim().replaceAll(',', '.'));
                    await _service.abrirCaixa(valor);
                    if (context.mounted) {
                      Navigator.pop(context);
                      _carregarStatus();
                    }
                  } catch (e) {
                    setStateDialog(() => salvando = false);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erro ao abrir caixa: $e'), backgroundColor: AppColors.error),
                      );
                    }
                  }
                },
                icon: salvando
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check),
                label: Text(salvando ? 'Abrindo...' : 'Abrir Caixa'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _abrirDialogoFecharCaixa() {
    final valorController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool salvando = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) {
          return AlertDialog(
            title: const Text('Fechar Caixa'),
            content: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_caixaAtual != null)
                    Text(
                      'Valor de abertura: R\$ ${_caixaAtual!.saldoInicial.toStringAsFixed(2).replaceAll('.', ',')}',
                      style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant),
                    ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: valorController,
                    autofocus: true,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Valor Final Contado',
                      prefixText: 'R\$  ',
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Informe o valor';
                      final val = double.tryParse(v.trim().replaceAll(',', '.'));
                      if (val == null || val < 0) return 'Valor inválido';
                      return null;
                    },
                  ),
                ],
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
                    final valor = double.parse(valorController.text.trim().replaceAll(',', '.'));
                    await _service.fecharCaixa(valor);
                    if (context.mounted) {
                      Navigator.pop(context);
                      _carregarStatus();
                    }
                  } catch (e) {
                    setStateDialog(() => salvando = false);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Erro ao fechar caixa: $e'), backgroundColor: AppColors.error),
                      );
                    }
                  }
                },
                icon: salvando
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.check),
                label: Text(salvando ? 'Fechando...' : 'Fechar Caixa'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final aberto = _caixaAtual?.estaAberto ?? false;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
        boxShadow: const [
          BoxShadow(color: Color(0x0D000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: aberto ? const Color(0xFFDCFCE7) : AppColors.errorContainer,
              shape: BoxShape.circle,
            ),
            child: _carregando
                ? const Padding(
              padding: EdgeInsets.all(14),
              child: CircularProgressIndicator(strokeWidth: 2),
            )
                : Icon(
              aberto ? Icons.check_circle : Icons.lock_clock,
              color: aberto ? const Color(0xFF15803D) : AppColors.error,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'STATUS ATUAL',
                  style: AppTextStyles.labelMd(color: AppColors.onSurfaceVariant),
                ),
                Text(
                  _carregando
                      ? 'Verificando...'
                      : (_erro ?? (aberto ? 'Caixa Aberto' : 'Caixa Fechado')),
                  style: AppTextStyles.titleLg(),
                ),
              ],
            ),
          ),
          if (!_carregando)
            _erro != null
                ? TextButton(onPressed: _carregarStatus, child: const Text('Tentar Novamente'))
                : (aberto
                ? OutlinedButton(
              onPressed: _abrirDialogoFecharCaixa,
              child: const Text('Fechar Caixa'),
            )
                : ElevatedButton(
              onPressed: _abrirDialogoAbrirCaixa,
              child: const Text('Abrir Caixa'),
            )),
        ],
      ),
    );
  }
}

class _WelcomeBentoSection extends StatelessWidget {
  final bool isDesktop;
  const _WelcomeBentoSection({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final welcomeCard = Container(
      height: 180,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -16,
            right: -16,
            child: Opacity(
              opacity: 0.2,
              child: Icon(Icons.local_bar,
                  size: 120, color: AppColors.onPrimaryContainer),
            ),
          ),
          Align(
            alignment: Alignment.bottomLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Olá, Gerente!',
                  style: AppTextStyles.headlineLgMobile(
                      color: AppColors.onPrimaryContainer),
                ),
                Text(
                  'Pronto para mais um dia de alta produtividade?',
                  style: AppTextStyles.bodyLg(
                      color: AppColors.onPrimaryContainer.withOpacity(0.8)),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    final goalCard = Container(
      height: 180,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.secondaryContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('META DIÁRIA',
              style: AppTextStyles.labelMd(color: AppColors.onSecondaryContainer)),
          const SizedBox(height: AppSpacing.sm),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: LinearProgressIndicator(
              value: 0.65,
              minHeight: 8,
              backgroundColor: Colors.white.withOpacity(0.3),
              valueColor:
              AlwaysStoppedAnimation(AppColors.onSecondaryContainer),
            ),
          ),
          const Spacer(),
          Text('65%',
              style: AppTextStyles.displayLg(color: AppColors.onSecondaryContainer)
                  .copyWith(fontSize: 32)),
          Text('R\$ 4.250,00 atingidos',
              style: AppTextStyles.bodyMd(
                  color: AppColors.onSecondaryContainer.withOpacity(0.7))),
        ],
      ),
    );

    if (isDesktop) {
      return Row(
        children: [
          Expanded(flex: 8, child: welcomeCard),
          const SizedBox(width: AppSpacing.md),
          Expanded(flex: 4, child: goalCard),
        ],
      );
    }
    return Column(
      children: [
        welcomeCard,
        const SizedBox(height: AppSpacing.md),
        goalCard,
      ],
    );
  }
}

class _ShortcutGrid extends StatelessWidget {
  final bool isDesktop;
  const _ShortcutGrid({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final items = [
      (Icons.point_of_sale, 'Nova Venda', AppColors.primary),
      (Icons.group, 'Clientes e Fiado', AppColors.secondary),
      (Icons.inventory_2, 'Produtos', AppColors.tertiary),
      (Icons.analytics, 'Relatórios', AppColors.error),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isDesktop ? 4 : 2,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: 1,
      children: [
        for (final (icon, label, color) in items)
          _ShortcutTile(icon: icon, label: label, color: color),
        if (SessaoAtual.isAdmin)
          _ShortcutTile(
            icon: Icons.manage_accounts,
            label: 'Operadores',
            color: AppColors.secondary,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OperadoresScreen()),
            ),
          ),
      ],
    );
  }
}

class _ShortcutTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _ShortcutTile({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(AppRadius.xl),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.xl),
        onTap: onTap ?? () {},
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(label,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.labelLg()),
            ],
          ),
        ),
      ),
    );
  }
}

class _InsightsSection extends StatelessWidget {
  final bool isDesktop;
  const _InsightsSection({required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final deliveries = _InsightCard(
      icon: Icons.local_shipping,
      iconColor: AppColors.primary,
      title: 'Próximas Entregas',
      child: Column(
        children: const [
          _RowItem(label: 'Ambev S.A.', value: 'Hoje, 14:00', highlight: true),
          SizedBox(height: AppSpacing.sm),
          _RowItem(label: 'Coca-Cola FEMSA', value: 'Amanhã, 09:00'),
        ],
      ),
    );

    final bestSellers = _InsightCard(
      icon: Icons.trending_up,
      iconColor: AppColors.secondary,
      title: 'Mais Vendidos (Semana)',
      child: Column(
        children: const [
          _RankedRowItem(
              rank: 1,
              label: 'Cerveja Pilsen 269ml (Lata)',
              value: '1.240 un'),
          SizedBox(height: AppSpacing.sm),
          _RankedRowItem(
              rank: 2, label: 'Refrigerante Cola 2L', value: '840 un'),
        ],
      ),
    );

    if (isDesktop) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: deliveries),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: bestSellers),
        ],
      );
    }
    return Column(
      children: [
        deliveries,
        const SizedBox(height: AppSpacing.md),
        bestSellers,
      ],
    );
  }
}

class _InsightCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final Widget child;

  const _InsightCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: iconColor, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Text(title, style: AppTextStyles.labelLg()),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _RowItem extends StatelessWidget {
  final String label;
  final String value;
  final bool highlight;
  const _RowItem({required this.label, required this.value, this.highlight = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTextStyles.bodyMd(color: AppColors.onSurface)),
          Text(value,
              style: AppTextStyles.labelMd(
                  color: highlight ? AppColors.tertiary : AppColors.onSurfaceVariant)),
        ],
      ),
    );
  }
}

class _RankedRowItem extends StatelessWidget {
  final int rank;
  final String label;
  final String value;
  const _RankedRowItem({required this.rank, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final bg = rank == 1 ? AppColors.primaryFixed : AppColors.secondaryFixed;
    final fg = rank == 1 ? AppColors.onPrimaryFixed : AppColors.onSecondaryFixed;
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppRadius.base)),
          child: Text('$rank', style: AppTextStyles.labelLg(color: fg)),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(child: Text(label, style: AppTextStyles.bodyMd(color: AppColors.onSurface))),
        Text(value, style: AppTextStyles.labelMd()),
      ],
    );
  }
}