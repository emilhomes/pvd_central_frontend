import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/logout_helper.dart';
import '../widgets/simple_bar_chart.dart';
import '../models/relatorio_dashboard.dart';
import '../services/relatorio_service.dart';

/// Tela de Relatórios Gerenciais — visão consolidada do negócio:
/// fiado em aberto, faturamento e lucro (dia/mês/ano), ticket médio,
/// estoque crítico, produtos mais vendidos e forma de pagamento.
///
/// Índice na navegação principal: 4 ("Relatórios").
class RelatorioScreen extends StatefulWidget {
  const RelatorioScreen({super.key});

  @override
  State<RelatorioScreen> createState() => _RelatorioScreenState();
}

class _RelatorioScreenState extends State<RelatorioScreen> {
  final _service = RelatorioService();

  RelatorioDashboard _dados = RelatorioDashboard.vazio();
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
      final dados = await _service.getDashboard();
      setState(() {
        _dados = dados;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _erro = 'Não foi possível carregar os relatórios.\nVerifique se o backend Java está a rodar.';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      currentIndex: 4,
      onDestinationSelected: (index) {
        // TODO: integrar com a navegação/rotas do seu projeto.
      },
      onLogout: () => confirmarLogout(context),
      appBar: AppBar(
        title: const Text('Relatórios Gerenciais'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
            onPressed: _isLoading ? null : _carregar,
          ),
        ],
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
            Text(_erro!, textAlign: TextAlign.center, style: AppTextStyles.titleLg(color: AppColors.error)),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _carregar, child: const Text('Tentar Novamente')),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= AppBreakpoints.desktop;
        return RefreshIndicator(
          onRefresh: _carregar,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(
                isDesktop ? AppSpacing.marginDesktop : AppSpacing.marginMobile),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _CardsResumo(dados: _dados, isDesktop: isDesktop),
                const SizedBox(height: AppSpacing.lg),
                if (isDesktop)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 3, child: _CardFaturamento7Dias(dados: _dados)),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(flex: 2, child: _CardFormaPagamento(dados: _dados)),
                      ],
                    ),
                  )
                else ...[
                  _CardFaturamento7Dias(dados: _dados),
                  const SizedBox(height: AppSpacing.md),
                  _CardFormaPagamento(dados: _dados),
                ],
                const SizedBox(height: AppSpacing.md),
                if (isDesktop)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(child: _CardEstoqueCritico(dados: _dados)),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(child: _CardMaisVendidos(dados: _dados)),
                      ],
                    ),
                  )
                else ...[
                  _CardEstoqueCritico(dados: _dados),
                  const SizedBox(height: AppSpacing.md),
                  _CardMaisVendidos(dados: _dados),
                ],
                const SizedBox(height: AppSpacing.xl),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _CardsResumo extends StatelessWidget {
  final RelatorioDashboard dados;
  final bool isDesktop;
  const _CardsResumo({required this.dados, required this.isDesktop});

  @override
  Widget build(BuildContext context) {
    final cards = [
      _ResumoTile(
        icone: Icons.warning_amber_rounded,
        cor: AppColors.error,
        titulo: 'Total em Fiado',
        valor: _moeda(dados.totalFiado),
        subtitulo: 'a receber dos clientes',
      ),
      _ResumoTile(
        icone: Icons.point_of_sale,
        cor: AppColors.primary,
        titulo: 'Faturamento Hoje',
        valor: _moeda(dados.faturamentoHoje),
        subtitulo: '${dados.numeroVendasHoje} ${dados.numeroVendasHoje == 1 ? 'venda' : 'vendas'} hoje',
        variacaoPercentual: dados.variacaoFaturamentoHojePercentual,
      ),
      _ResumoTile(
        icone: Icons.calendar_month,
        cor: AppColors.tertiary,
        titulo: 'Faturamento no Mês',
        valor: _moeda(dados.faturamentoMes),
        variacaoPercentual: dados.variacaoFaturamentoMesPercentual,
      ),
      _ResumoTile(
        icone: Icons.event,
        cor: AppColors.tertiary,
        titulo: 'Faturamento no Ano',
        valor: _moeda(dados.faturamentoAno),
      ),
      _ResumoTile(
        icone: Icons.trending_up,
        cor: AppColors.statusOkFg,
        titulo: 'Lucro Hoje',
        valor: _moeda(dados.lucroHoje),
        subtitulo: 'preço de venda - custo',
        variacaoPercentual: dados.variacaoLucroHojePercentual,
      ),
      _ResumoTile(
        icone: Icons.show_chart,
        cor: AppColors.statusOkFg,
        titulo: 'Lucro no Mês',
        valor: _moeda(dados.lucroMes),
      ),
      _ResumoTile(
        icone: Icons.insights,
        cor: AppColors.statusOkFg,
        titulo: 'Lucro no Ano',
        valor: _moeda(dados.lucroAno),
      ),
      _ResumoTile(
        icone: Icons.receipt_long,
        cor: AppColors.secondary,
        titulo: 'Ticket Médio (Hoje)',
        valor: _moeda(dados.ticketMedioHoje),
        subtitulo: 'por venda',
      ),
    ];

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: isDesktop ? 4 : 2,
      mainAxisSpacing: AppSpacing.md,
      crossAxisSpacing: AppSpacing.md,
      childAspectRatio: isDesktop ? 1.5 : 1.2,
      children: cards,
    );
  }

  String _moeda(double valor) => 'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}';
}

class _ResumoTile extends StatelessWidget {
  final IconData icone;
  final Color cor;
  final String titulo;
  final String valor;
  final String? subtitulo;
  final double? variacaoPercentual;

  const _ResumoTile({
    required this.icone,
    required this.cor,
    required this.titulo,
    required this.valor,
    this.subtitulo,
    this.variacaoPercentual,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(icone, size: 20, color: cor),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(titulo,
                    style: AppTextStyles.labelMd(color: AppColors.onSurfaceVariant),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(valor, style: AppTextStyles.headlineLg().copyWith(fontSize: 24)),
                ),
              ),
              if (variacaoPercentual != null) ...[
                const SizedBox(width: AppSpacing.xs),
                _BadgeVariacao(percentual: variacaoPercentual!),
              ],
            ],
          ),
          if (subtitulo != null) ...[
            const SizedBox(height: 2),
            Text(subtitulo!,
                style: AppTextStyles.labelMd(color: AppColors.onSurfaceVariant),
                maxLines: 1,
                overflow: TextOverflow.ellipsis),
          ],
        ],
      ),
    );
  }
}

/// Pequeno selo com seta e percentual, comparando com o período anterior
/// (ex.: "▲ 12%" em verde, ou "▼ 8%" em vermelho).
class _BadgeVariacao extends StatelessWidget {
  final double percentual;
  const _BadgeVariacao({required this.percentual});

  @override
  Widget build(BuildContext context) {
    final positivo = percentual >= 0;
    final cor = positivo ? AppColors.statusOkFg : AppColors.error;
    final corFundo = positivo ? AppColors.statusOkBg : AppColors.errorContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: corFundo,
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(positivo ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: cor),
          const SizedBox(width: 2),
          Text(
            '${percentual.abs().toStringAsFixed(0)}%',
            style: AppTextStyles.labelMd(color: cor).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String titulo;
  final IconData icone;
  final Widget child;

  const _SectionCard({required this.titulo, required this.icone, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, size: 20, color: AppColors.onSurfaceVariant),
              const SizedBox(width: AppSpacing.sm),
              Text(titulo, style: AppTextStyles.labelLg()),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          child,
        ],
      ),
    );
  }
}

class _CardFaturamento7Dias extends StatelessWidget {
  final RelatorioDashboard dados;
  const _CardFaturamento7Dias({required this.dados});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      titulo: 'Faturamento — Últimos 7 dias',
      icone: Icons.bar_chart,
      child: SimpleBarChart(
        dados: [
          for (final p in dados.faturamentoUltimos7Dias)
            DadoGrafico(label: p.label, valor: p.valor),
        ],
      ),
    );
  }
}

class _CardFormaPagamento extends StatelessWidget {
  final RelatorioDashboard dados;
  const _CardFormaPagamento({required this.dados});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      titulo: 'Vendas por Forma de Pagamento (30 dias)',
      icone: Icons.pie_chart,
      child: ProportionBarList(dados: dados.vendasPorFormaPagamento),
    );
  }
}

class _CardEstoqueCritico extends StatelessWidget {
  final RelatorioDashboard dados;
  const _CardEstoqueCritico({required this.dados});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      titulo: 'Estoque Crítico (< ${dados.limiteEstoqueCritico} un.)',
      icone: Icons.inventory_2,
      child: dados.produtosEstoqueCritico.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Row(
                children: [
                  const Icon(Icons.check_circle, color: AppColors.statusOkFg, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Text('Nenhum produto em estoque crítico. 🎉',
                      style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
                ],
              ),
            )
          : Column(
              children: [
                for (final p in dados.produtosEstoqueCritico)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(p.nome,
                              style: AppTextStyles.bodyMd(color: AppColors.onSurface),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.errorContainer,
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: Text('${p.quantidadeEstoque} un',
                              style: AppTextStyles.labelMd(color: AppColors.onErrorContainer)),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _CardMaisVendidos extends StatelessWidget {
  final RelatorioDashboard dados;
  const _CardMaisVendidos({required this.dados});

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      titulo: 'Produtos Mais Vendidos (30 dias)',
      icone: Icons.trending_up,
      child: dados.produtosMaisVendidos.isEmpty
          ? Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
              child: Text('Sem vendas registradas no período.',
                  style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
            )
          : Column(
              children: [
                for (int i = 0; i < dados.produtosMaisVendidos.length; i++)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: i == 0 ? AppColors.primaryFixed : AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(AppRadius.base),
                          ),
                          child: Text('${i + 1}', style: AppTextStyles.labelMd()),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(dados.produtosMaisVendidos[i].nome,
                              style: AppTextStyles.bodyMd(color: AppColors.onSurface),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ),
                        Text('${dados.produtosMaisVendidos[i].quantidadeVendida} un',
                            style: AppTextStyles.labelLg()),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}
