import 'package:flutter_test/flutter_test.dart';
import 'package:pdv_frontend/main.dart'; // Importa o nosso main.dart

void main() {
  testWidgets('Verifica se o App carrega corretamente', (WidgetTester tester) async {
    // 1. Constrói o nosso aplicativo usando o nome correto da classe
    await tester.pumpWidget(const CentralBebidasApp());

    // 2. Verifica se o texto do nosso Dashboard aparece na tela
    // Usamos findsWidgets porque o nome pode aparecer no menu e na AppBar
    expect(find.text('CENTRAL DAS BEBIDAS'), findsWidgets);
  });
}