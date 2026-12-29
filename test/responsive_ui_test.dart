import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:memcard/data/auth_provider.dart';
import 'package:memcard/data/card_provider.dart';
import 'package:memcard/data/card_store.dart';
import 'package:memcard/models/flashcard.dart';
import 'package:memcard/services/api_service.dart';
import 'package:memcard/ui/auth/login_screen.dart';
import 'package:memcard/ui/auth/register_screen.dart';
import 'package:memcard/ui/cards_tab.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Cards extends ChangeNotifier implements CardStore {
  @override
  final cards = [
    for (final word in ['Bonjour', 'Merci'])
      Flashcard(
        id: word,
        front: word,
        back: word == 'Bonjour' ? 'Hello' : 'Thanks',
        createdAt: DateTime(2025),
        dueAt: DateTime(2025),
        intervalDays: 1,
      ),
  ];
  @override
  List<Flashcard> dueCards({DateTime? now}) => cards;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late ApiService api;
  late AuthProvider auth;
  setUp(() {
    api = ApiService();
    auth = AuthProvider(apiService: api);
    addTearDown(auth.dispose);
  });

  for (final size in [const Size(320, 568), const Size(1280, 800)]) {
    testWidgets('Account forms remain reachable at $size', (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      for (final screen in [
        LoginScreen(authProvider: auth, onGoToRegister: () {}),
        RegisterScreen(authProvider: auth, onGoToLogin: () {}),
      ]) {
        tester.view.resetViewInsets();
        await tester.pumpWidget(
          MaterialApp(theme: ThemeData.dark(), home: screen),
        );
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(TextFormField).first).width,
          lessThan(480),
        );
        tester.view.viewInsets = const FakeViewPadding(bottom: 280);
        await tester.pumpAndSettle();
        final button = find.byType(FilledButton);
        await tester.ensureVisible(button);
        await tester.pumpAndSettle();
        expect(button.hitTestable(), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('Search both sides and restore all cards', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = _Cards();
    addTearDown(store.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: CardProvider(
          store: store,
          child: CardsTab(authProvider: auth, apiService: api),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final input = find.byType(TextField);
    await tester.enterText(input, ' HELLO ');
    await tester.pump();
    expect(find.text('Bonjour'), findsOneWidget);
    expect(find.text('Merci'), findsNothing);
    await tester.enterText(input, 'mer');
    await tester.pump();
    expect(find.text('Merci'), findsOneWidget);
    expect(find.text('Bonjour'), findsNothing);
    await tester.enterText(input, 'unknown');
    await tester.pump();
    expect(find.text('No matching cards'), findsOneWidget);
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    expect(find.text('Bonjour'), findsOneWidget);
    expect(find.text('Merci'), findsOneWidget);
  });
}
