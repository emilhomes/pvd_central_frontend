import 'package:flutter/material.dart';
import '../theme/app_dimens.dart';
import 'app_bottom_nav.dart';
import 'app_sidebar.dart';

class ResponsiveScaffold extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onDestinationSelected;
  final Widget body;
  final PreferredSizeWidget? appBar;
  final Widget? floatingActionButton;
  final VoidCallback? onNewSale;
  final VoidCallback? onHelp;
  final VoidCallback? onLogout;
  final Color? backgroundColor;

  const ResponsiveScaffold({
    super.key,
    required this.currentIndex,
    required this.onDestinationSelected,
    required this.body,
    this.appBar,
    this.floatingActionButton,
    this.onNewSale,
    this.onHelp,
    this.onLogout,
    this.backgroundColor,
  });

  // ==========================================
  // LÓGICA CENTRAL DE NAVEGAÇÃO
  // ==========================================
  void _navegarPara(BuildContext context, int index) {
    // Se o utilizador clicar na tela que já está aberta, não faz nada
    if (index == currentIndex) return;

    switch (index) {
      case 0:
        Navigator.pushReplacementNamed(context, '/dashboard');
        break;
      case 1:
        Navigator.pushReplacementNamed(context, '/caixa');
        break;
      case 2:
        Navigator.pushReplacementNamed(context, '/estoque');
        break;
      case 3:
        Navigator.pushReplacementNamed(context, '/clientes');
        break;
      case 4:
        Navigator.pushReplacementNamed(context, '/relatorios');
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // Pega o breakpoint que você definiu no tema (ex: 900)
    final isDesktop = width >= AppBreakpoints.desktop;

    if (isDesktop) {
      return Scaffold(
        backgroundColor: backgroundColor,
        body: Row(
          children: [
            AppSidebar(
              currentIndex: currentIndex,
              // Usamos a nossa função central em vez da que vem da tela
              onDestinationSelected: (index) => _navegarPara(context, index),
              onNewSale: onNewSale,
              onHelp: onHelp,
              onLogout: onLogout,
            ),
            Expanded(
              child: Column(
                children: [
                  if (appBar != null) appBar!,
                  Expanded(child: body),
                ],
              ),
            ),
          ],
        ),
        floatingActionButton: floatingActionButton,
      );
    }

    // Layout mobile
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: appBar,
      body: body,
      floatingActionButton: floatingActionButton,
      bottomNavigationBar: AppBottomNav(
        currentIndex: currentIndex,
        // Usamos a nossa função central também no mobile
        onDestinationSelected: (index) => _navegarPara(context, index),
      ),
    );
  }
}