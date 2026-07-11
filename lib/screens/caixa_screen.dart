import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';
import '../widgets/responsive_scaffold.dart';
import '../widgets/logout_helper.dart';

import '../models/produto.dart';
import '../services/produto_service.dart';
import 'pagamento_screen.dart';

class ItemCarrinho {
  final Produto produto;
  int quantidade;

  ItemCarrinho({required this.produto, this.quantidade = 1});

  double get subtotal => produto.precoVenda * quantidade;
}

class CaixaScreen extends StatefulWidget {
  const CaixaScreen({super.key});

  @override
  State<CaixaScreen> createState() => _CaixaScreenState();
}

class _CaixaScreenState extends State<CaixaScreen> {
  // Estado do Carrinho
  final List<ItemCarrinho> _carrinho = [];

  // Estado dos Produtos do Backend
  List<Produto> _produtos = [];
  bool _isLoading = true;
  String _erro = '';

  double get _subtotal => _carrinho.fold(0, (sum, item) => sum + item.subtotal);

  @override
  void initState() {
    super.initState();
    _carregarProdutosParaVenda();
  }

  Future<void> _carregarProdutosParaVenda() async {
    try {
      final service = ProdutoService();
      final produtos = await service.getProdutos(); // já é List<Produto>

      setState(() {
        _produtos = produtos; // sem Produto.fromJson() de novo
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _erro = 'Falha ao carregar produtos do caixa:\n$e';
        _isLoading = false;
      });
    }
  }

  void _addToCart(Produto p) {
    setState(() {
      final existing = _carrinho.where((i) => i.produto.id == p.id).toList();
      if (existing.isNotEmpty) {
        existing.first.quantidade++;
      } else {
        _carrinho.add(ItemCarrinho(produto: p));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveScaffold(
      currentIndex: 1,
      onDestinationSelected: (index) {},
      onLogout: () => confirmarLogout(context),
      appBar: AppBar(title: const Text('Caixa'), automaticallyImplyLeading: false),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= AppBreakpoints.desktop;

          if (_isLoading) {
            return const Center(child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (_erro.isNotEmpty) {
            return Center(child: Text(_erro, style: AppTextStyles.titleLg(color: AppColors.error)));
          }

          final catalog = _ProductCatalog(
            produtos: _produtos,
            isDesktop: isDesktop,
            onAdd: _addToCart,
          );

          if (isDesktop) {
            return Row(
              children: [
                Expanded(child: catalog),
                _CartPanel(
                  carrinho: _carrinho,
                  subtotal: _subtotal,
                  onChanged: () => setState(() {}),
                ),
              ],
            );
          }

          // Mobile Layout
          return Stack(
            children: [
              Positioned.fill(child: catalog),
              if (_carrinho.isNotEmpty)
                Align(
                  alignment: Alignment.bottomCenter,
                  child: _MobileCartBar(
                    subtotal: _subtotal,
                    itemCount: _carrinho.length,
                    onTap: () => _showCartSheet(context),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  void _showCartSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.85,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          return StatefulBuilder(
            builder: (context, setSheetState) {
              return ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                child: _CartPanel(
                  carrinho: _carrinho,
                  subtotal: _subtotal,
                  fullWidth: true,
                  scrollController: scrollController,
                  onChanged: () {
                    setSheetState(() {});
                    setState(() {});
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _ProductCatalog extends StatelessWidget {
  final List<Produto> produtos;
  final bool isDesktop;
  final ValueChanged<Produto> onAdd;

  const _ProductCatalog({
    required this.produtos,
    required this.isDesktop,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.all(isDesktop ? AppSpacing.marginDesktop : AppSpacing.marginMobile),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Buscar produto por código ou nome...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: const Icon(Icons.qr_code_scanner),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                height: 40,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: const [
                    _CategoryChip(label: 'Todos', selected: true),
                    _CategoryChip(label: 'Cervejas'),
                    _CategoryChip(label: 'Refrigerantes'),
                    _CategoryChip(label: 'Destilados'),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: produtos.isEmpty
              ? const Center(child: Text('Nenhum produto disponível para venda.'))
              : GridView.builder(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? AppSpacing.marginDesktop : AppSpacing.marginMobile,
              0,
              isDesktop ? AppSpacing.marginDesktop : AppSpacing.marginMobile,
              AppSpacing.xl,
            ),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 4 : 2,
              mainAxisSpacing: AppSpacing.md,
              crossAxisSpacing: AppSpacing.md,
              childAspectRatio: 0.75,
            ),
            itemCount: produtos.length,
            itemBuilder: (context, i) => _ProductCard(produto: produtos[i], onAdd: onAdd),
          ),
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  const _CategoryChip({required this.label, this.selected = false});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSpacing.sm),
      child: Chip(
        label: Text(label),
        backgroundColor:
        selected ? AppColors.primaryContainer : AppColors.surfaceContainerLowest,
        labelStyle: AppTextStyles.labelLg(
            color: selected ? AppColors.onPrimaryContainer : AppColors.onSurface),
        side: BorderSide(color: selected ? Colors.transparent : AppColors.outlineVariant),
        shape: const StadiumBorder(),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Produto produto;
  final ValueChanged<Produto> onAdd;
  const _ProductCard({required this.produto, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppRadius.xl),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: const Icon(Icons.shopping_bag, size: 40, color: AppColors.outline),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(produto.nome,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.titleLg().copyWith(fontSize: 15, height: 1.2)),
          Text(
            'Estoque: ${produto.estoque}',
            style: AppTextStyles.labelMd(color: produto.estoqueBaixo ? AppColors.error : AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'R\$ ${produto.precoVenda.toStringAsFixed(2).replaceAll('.', ',')}',
                style: AppTextStyles.titleLg(color: AppColors.primary),
              ),
              InkWell(
                onTap: () => onAdd(produto),
                borderRadius: BorderRadius.circular(AppRadius.full),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MobileCartBar extends StatelessWidget {
  final double subtotal;
  final int itemCount;
  final VoidCallback onTap;

  const _MobileCartBar({
    required this.subtotal,
    required this.itemCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Material(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppRadius.full),
          elevation: 4,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Row(
                children: [
                  const Icon(Icons.shopping_cart, color: Colors.white),
                  const SizedBox(width: AppSpacing.sm),
                  Text('$itemCount ${itemCount == 1 ? 'item' : 'itens'}',
                      style: AppTextStyles.labelLg(color: Colors.white)),
                  const Spacer(),
                  Text('R\$ ${subtotal.toStringAsFixed(2).replaceAll('.', ',')}',
                      style: AppTextStyles.titleLg(color: Colors.white)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CartPanel extends StatelessWidget {
  final List<ItemCarrinho> carrinho;
  final double subtotal;
  final VoidCallback onChanged;
  final bool fullWidth;
  final ScrollController? scrollController;

  const _CartPanel({
    required this.carrinho,
    required this.subtotal,
    required this.onChanged,
    this.fullWidth = false,
    this.scrollController,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          color: AppColors.surfaceContainerLowest,
          child: Row(
            children: [
              const Icon(Icons.shopping_cart, color: AppColors.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text('Carrinho Atual',
                    style: AppTextStyles.headlineLg().copyWith(fontSize: 20)),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline),
                color: AppColors.onSurfaceVariant,
                onPressed: () {
                  carrinho.clear();
                  onChanged();
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.separated(
            controller: scrollController,
            padding: const EdgeInsets.all(AppSpacing.sm),
            itemCount: carrinho.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) {
              final item = carrinho[i];
              return Container(
                padding: const EdgeInsets.all(AppSpacing.sm),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: AppColors.outlineVariant.withOpacity(0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                            child: Text(item.produto.nome,
                                style: AppTextStyles.bodyLg().copyWith(fontWeight: FontWeight.w600))),
                        Text(
                            'R\$ ${item.subtotal.toStringAsFixed(2).replaceAll('.', ',')}',
                            style: AppTextStyles.titleLg()),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                            'R\$ ${item.produto.precoVenda.toStringAsFixed(2).replaceAll('.', ',')} / un',
                            style: AppTextStyles.labelMd()),
                        _QuantityStepper(
                          quantidade: item.quantidade,
                          onDecrement: () {
                            if (item.quantidade > 1) {
                              item.quantidade--;
                            } else {
                              carrinho.remove(item);
                            }
                            onChanged();
                          },
                          onIncrement: () {
                            item.quantidade++;
                            onChanged();
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Container(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.xl),
          decoration: const BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            border: Border(top: BorderSide(color: AppColors.outlineVariant)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Subtotal (${carrinho.length} itens)',
                      style: AppTextStyles.bodyMd()),
                  Text('R\$ ${subtotal.toStringAsFixed(2).replaceAll('.', ',')}',
                      style: AppTextStyles.bodyMd()),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              const Divider(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total', style: AppTextStyles.titleLg()),
                  Text('R\$ ${subtotal.toStringAsFixed(2).replaceAll('.', ',')}',
                      style: AppTextStyles.displayLg(color: AppColors.primary).copyWith(fontSize: 28)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              ElevatedButton.icon(
                onPressed: carrinho.isEmpty
                    ? null
                    : () {
                  // Enviando o valor total E os itens do carrinho para o checkout
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => PagamentoScreen(
                        valorTotal: subtotal,
                        carrinho: carrinho, // Passando os itens reais
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.point_of_sale),
                label: const Text('Finalizar Venda'),
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(52)),
              ),
            ],
          ),
        ),
      ],
    );

    if (fullWidth) {
      return Container(color: AppColors.surfaceContainer, child: content);
    }

    return Container(
      width: 380,
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainer,
        border: Border(left: BorderSide(color: AppColors.outlineVariant)),
      ),
      child: content,
    );
  }
}

class _QuantityStepper extends StatelessWidget {
  final int quantidade;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  const _QuantityStepper({
    required this.quantidade,
    required this.onDecrement,
    required this.onIncrement,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(AppRadius.full),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StepperButton(icon: Icons.remove, onTap: onDecrement),
          SizedBox(
            width: 28,
            child: Text('$quantidade',
                textAlign: TextAlign.center, style: AppTextStyles.labelLg()),
          ),
          _StepperButton(icon: Icons.add, onTap: onIncrement),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  const _StepperButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(width: 32, height: 32, child: Icon(icon, size: 16)),
    );
  }
}