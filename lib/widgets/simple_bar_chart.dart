import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

/// Um ponto de dado genérico para os gráficos simples desta tela
/// (evita acoplar o widget ao model RelatorioDashboard específico).
class DadoGrafico {
  final String label;
  final double valor;
  const DadoGrafico({required this.label, required this.valor});
}

/// Gráfico de barras verticais simples, sem nenhuma dependência externa —
/// pensado para séries curtas (ex.: faturamento dos últimos 7 dias).
///
/// Não é uma biblioteca de gráficos completa: não tem eixo, zoom, tooltip
/// interativo, etc. É deliberadamente simples, como pedido.
class SimpleBarChart extends StatelessWidget {
  final List<DadoGrafico> dados;
  final Color corBarra;
  final double altura;

  const SimpleBarChart({
    super.key,
    required this.dados,
    this.corBarra = AppColors.primary,
    this.altura = 160,
  });

  @override
  Widget build(BuildContext context) {
    if (dados.isEmpty) {
      return SizedBox(
        height: altura,
        child: Center(
          child: Text('Sem dados no período.',
              style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
        ),
      );
    }

    final maiorValor = dados.map((d) => d.valor).fold<double>(0, (a, b) => a > b ? a : b);
    final maiorValorSeguro = maiorValor <= 0 ? 1.0 : maiorValor;

    return SizedBox(
      height: altura,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final dado in dados)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (dado.valor > 0)
                      Text(
                        _formatarCompacto(dado.valor),
                        style: AppTextStyles.labelMd(color: AppColors.onSurfaceVariant),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.base)),
                      child: Container(
                        height: (altura - 48) * (dado.valor / maiorValorSeguro).clamp(0.02, 1.0),
                        decoration: BoxDecoration(
                          color: corBarra,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.base)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      dado.label,
                      style: AppTextStyles.labelMd(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  String _formatarCompacto(double valor) {
    if (valor >= 1000) {
      return 'R\$${(valor / 1000).toStringAsFixed(1)}k';
    }
    return valor.toStringAsFixed(0);
  }
}

/// Lista de proporções (barras horizontais) — usada para mostrar a
/// distribuição de vendas por forma de pagamento, por exemplo.
class ProportionBarList extends StatelessWidget {
  final Map<String, double> dados;
  final Map<String, Color>? cores;

  const ProportionBarList({super.key, required this.dados, this.cores});

  static const Map<String, String> _rotulos = {
    'DINHEIRO': 'Dinheiro',
    'PIX': 'Pix',
    'DEBITO': 'Cartão de Débito',
    'CREDITO': 'Cartão de Crédito',
    'FIADO': 'Fiado',
  };

  static const List<Color> _paleta = [
    AppColors.primary,
    AppColors.tertiary,
    AppColors.secondary,
    AppColors.error,
    AppColors.outline,
  ];

  @override
  Widget build(BuildContext context) {
    if (dados.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Text('Sem vendas no período.',
            style: AppTextStyles.bodyMd(color: AppColors.onSurfaceVariant)),
      );
    }

    final total = dados.values.fold<double>(0, (a, b) => a + b);
    final totalSeguro = total <= 0 ? 1.0 : total;
    final entradas = dados.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < entradas.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _LinhaProporcao(
              label: _rotulos[entradas[i].key] ?? entradas[i].key,
              valor: entradas[i].value,
              proporcao: entradas[i].value / totalSeguro,
              cor: _paleta[i % _paleta.length],
            ),
          ),
      ],
    );
  }
}

class _LinhaProporcao extends StatelessWidget {
  final String label;
  final double valor;
  final double proporcao;
  final Color cor;

  const _LinhaProporcao({
    required this.label,
    required this.valor,
    required this.proporcao,
    required this.cor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: AppTextStyles.labelLg()),
            Text(
              'R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')} (${(proporcao * 100).toStringAsFixed(0)}%)',
              style: AppTextStyles.labelMd(),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: LinearProgressIndicator(
            value: proporcao.clamp(0.0, 1.0),
            minHeight: 8,
            backgroundColor: AppColors.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation(cor),
          ),
        ),
      ],
    );
  }
}
