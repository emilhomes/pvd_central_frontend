import 'package:flutter/material.dart';
import '../models/nav_item.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimens.dart';
import '../theme/app_text_styles.dart';

/// Sidebar padrão exibida em telas desktop/tablet largo (>= [AppBreakpoints.desktop]).
///
/// Usada por [ResponsiveScaffold] — não precisa ser chamada diretamente
/// nas telas.
class AppSidebar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final VoidCallback? onNewSale;
  final VoidCallback? onHelp;
  final VoidCallback? onLogout;

  const AppSidebar({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    this.onNewSale,
    this.onHelp,
    this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 264,
      height: double.infinity,
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLow,
        border: Border(
          right: BorderSide(color: AppColors.outlineVariant),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Brand(),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.marginDesktop,
              vertical: AppSpacing.sm,
            ),
            child: ElevatedButton.icon(
              onPressed: onNewSale,
              icon: const Icon(Icons.add),
              label: const Text('Nova Venda'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(44),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
              itemCount: kMainNavItems.length,
              separatorBuilder: (_, __) => const SizedBox(height: 4),
              itemBuilder: (context, index) {
                final item = kMainNavItems[index];
                final selected = index == currentIndex;
                return _SidebarTile(
                  item: item,
                  selected: selected,
                  onTap: () => onDestinationSelected(index),
                );
              },
            ),
          ),
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.xs,
              vertical: AppSpacing.sm,
            ),
            child: Column(
              children: [
                _FooterTile(
                  icon: Icons.help_outline,
                  label: 'Ajuda',
                  onTap: onHelp,
                ),
                _FooterTile(
                  icon: Icons.logout,
                  label: 'Sair',
                  onTap: onLogout,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.marginDesktop,
        AppSpacing.lg,
        AppSpacing.marginDesktop,
        AppSpacing.md,
      ),
      child: Row(
        children: [
          const Icon(Icons.local_bar, color: AppColors.primary, size: 30),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              'Central das Bebidas',
              style: AppTextStyles.headlineLgMobile(color: AppColors.primary)
                  .copyWith(fontSize: 18, height: 1.2),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarTile extends StatelessWidget {
  final NavItem item;
  final bool selected;
  final VoidCallback onTap;

  const _SidebarTile({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.secondaryContainer : Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.full),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(
                selected ? item.activeIcon : item.icon,
                size: 22,
                color: selected
                    ? AppColors.onSecondaryContainer
                    : AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.md),
              Text(
                item.label,
                style: AppTextStyles.labelLg(
                  color: selected
                      ? AppColors.onSecondaryContainer
                      : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FooterTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  const _FooterTile({
    required this.icon,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(AppRadius.full),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.full),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: AppSpacing.sm,
          ),
          child: Row(
            children: [
              Icon(icon, size: 22, color: AppColors.onSurfaceVariant),
              const SizedBox(width: AppSpacing.md),
              Text(label, style: AppTextStyles.labelLg(color: AppColors.onSurfaceVariant)),
            ],
          ),
        ),
      ),
    );
  }
}
