import 'package:flutter/material.dart';

// Importando o seu tema (que está dentro da pasta theme)
import 'theme/app_theme.dart';

// Importando as telas (que estão dentro da pasta screens)
import 'screens/auth_gate.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/caixa_screen.dart';
import 'screens/estoque_screen.dart';
import 'screens/clientes_fiados_screen.dart';
import 'screens/relatorios_screen.dart';
import 'screens/fornecedores_screen.dart';
import 'screens/reposicao_estoque_screen.dart';
import 'screens/operadores_screen.dart';

void main() {
  runApp(const CentralBebidasApp());
}

class CentralBebidasApp extends StatelessWidget {
  const CentralBebidasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Central das Bebidas',
      debugShowCheckedModeBanner: false,

      // 1. Puxando as cores e fontes exatas do seu AppTheme
      theme: AppTheme.light,

      // 2. A tela inicial agora é o AuthGate: ele decide sozinho se manda
      // para o Login ou direto para o Dashboard (se já houver uma sessão
      // salva). Veja screens/auth_gate.dart.
      initialRoute: '/',

      // 3. Mapeando as rotas (links) para cada ficheiro separado
      routes: {
        '/': (context) => const AuthGate(),
        '/login': (context) => const LoginScreen(),
        '/dashboard': (context) => const DashboardScreen(),
        '/caixa': (context) => const CaixaScreen(),
        '/estoque': (context) => const EstoqueScreen(),
        '/clientes': (context) => const ClientesFiadosScreen(),
        '/relatorios': (context) => const RelatorioScreen(),
        '/fornecedores': (context) => const FornecedoresScreen(),
        '/reposicao-estoque': (context) => const ReposicaoEstoqueScreen(),
        '/operadores': (context) => const OperadoresScreen(),
      },
    );
  }
}
