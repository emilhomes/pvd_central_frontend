import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../models/produto.dart';
import '../services/produto_service.dart';

/// Banner de alerta que aparece no topo do Dashboard quando há produtos
/// com estoque crítico (< 5 unidades). Busca os dados sozinho (widget
/// autocontido) — não precisa que a tela pai vire StatefulWidget.
///
/// Fica invisível (SizedBox.shrink) enquanto carrega e se não houver
/// nenhum produto crítico, para não gerar "flash" nem ocupar espaço à toa.
class EstoqueCriticoBanner extends StatefulWidget {
  const EstoqueCriticoBanner({super.key});

  @override
  State<EstoqueCriticoBanner> createState() => _EstoqueCriticoBannerState();
}

class _EstoqueCriticoBannerState extends State<EstoqueCriticoBanner> {
  List<Produto> _produtos = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _carregar();
  }

  Future<void> _carregar() async {
    try {
      final produtos = await ProdutoService().getEstoqueCritico();
      if (!mounted) return;
      setState(() {
        _produtos = produtos;
        _isLoading = false;
      });
    } catch (e) {
      // Falha silenciosa de propósito: este é só um alerta complementar,
      // não vale a pena atrapalhar o Dashboard com uma mensagem de erro
      // se essa checagem específica falhar.
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _produtos.isEmpty) return const SizedBox.shrink();

    final nomes = _produtos.take(3).map((p) => p.nome).join(', ');
    final resto = _produtos.length > 3 ? ' e mais ${_produtos.length - 3}' : '';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.lg),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.error.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber_rounded, color: AppColors.error),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_produtos.length} ${_produtos.length == 1 ? 'produto' : 'produtos'} com estoque crítico',
                  style: AppTextStyles.labelLg(color: AppColors.onErrorContainer),
                ),
                Text(
                  '$nomes$resto',
                  style: AppTextStyles.bodyMd(color: AppColors.onErrorContainer),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed('/estoque'),
            child: const Text('Ver Estoque'),
          ),
        ],
      ),
    );
  }
}
