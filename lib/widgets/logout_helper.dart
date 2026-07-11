import 'package:flutter/material.dart';
import '../services/auth_service.dart';

/// Mostra um diálogo de confirmação e, se confirmado, encerra a sessão do
/// operador e volta para a tela de Login — limpando toda a pilha de rotas
/// (o usuário não consegue "voltar" para telas internas depois de sair).
///
/// Uso em qualquer tela: passar `onLogout: () => confirmarLogout(context)`
/// para o `ResponsiveScaffold`.
Future<void> confirmarLogout(BuildContext context) async {
  final confirmou = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Sair'),
      content: const Text('Tem certeza que deseja encerrar a sessão?'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Sair'),
        ),
      ],
    ),
  );

  if (confirmou != true || !context.mounted) return;

  await AuthService().logout();
  if (!context.mounted) return;
  Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
}
