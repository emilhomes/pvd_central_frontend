import 'package:flutter/material.dart';

/// Representa um item de navegação usado tanto na sidebar (desktop)
/// quanto na bottom navigation bar (mobile), garantindo que os dois
/// layouts fiquem sempre sincronizados.
class NavItem {
  final String label;
  final IconData icon;
  final IconData activeIcon;

  const NavItem({
    required this.label,
    required this.icon,
    IconData? activeIcon,
  }) : activeIcon = activeIcon ?? icon;
}

/// Lista única e padrão de navegação principal do PDV.
/// Qualquer alteração aqui reflete automaticamente na sidebar E na
/// bottom nav de todas as telas.
const List<NavItem> kMainNavItems = [
  NavItem(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    activeIcon: Icons.dashboard,
  ),
  NavItem(
    label: 'Caixa',
    icon: Icons.point_of_sale_outlined,
    activeIcon: Icons.point_of_sale,
  ),
  NavItem(
    label: 'Estoque',
    icon: Icons.inventory_2_outlined,
    activeIcon: Icons.inventory_2,
  ),
  NavItem(
    label: 'Clientes',
    icon: Icons.group_outlined,
    activeIcon: Icons.group,
  ),
  NavItem(
    label: 'Relatórios',
    icon: Icons.assessment_outlined,
    activeIcon: Icons.assessment,
  ),
];
