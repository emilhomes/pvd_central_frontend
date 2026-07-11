import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../services/sessao_atual.dart';

/// Tela "invisível" que roda ao abrir o app: verifica se já existe uma
/// sessão salva (SharedPreferences) e manda o usuário direto para o
/// Dashboard; caso contrário, manda para o Login.
///
/// Esta é a `initialRoute` do app (ver main.dart) — nenhuma tela real é
/// mostrada aqui, só um spinner rápido enquanto decide.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  void initState() {
    super.initState();
    _decidirRota();
  }

  Future<void> _decidirRota() async {
    final temSessao = await SessaoAtual.carregar();
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(temSessao ? '/dashboard' : '/login');
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.surface,
      body: Center(child: CircularProgressIndicator(color: AppColors.primary)),
    );
  }
}
