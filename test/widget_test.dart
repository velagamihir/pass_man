import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:pass_man/models/vault_item.dart';
import 'package:pass_man/pages/home_page.dart';
import 'package:pass_man/pages/login_page.dart';

void main() {
  testWidgets('EmptyPage displays equally spaced columns and fetched vault items', (
    WidgetTester tester,
  ) async {
    Future<List<VaultItem>> mockFetch() async {
      return const [
        VaultItem(
          id: 'item-1',
          encryptedPayload: 'cipher',
          nonce: 'nonce-1',
          kdfSalt: 'salt-1',
          title: 'GitHub',
          username: 'alice',
          password: 'secret',
        ),
      ];
    }

    await tester.pumpWidget(
      MaterialApp(
        home: EmptyPage(fetchItems: mockFetch),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(EmptyPage), findsOneWidget);
    expect(find.byType(Table), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);

    final double titleX = tester.getTopLeft(find.text('Title')).dx;
    final double usernameX = tester.getTopLeft(find.text('Username')).dx;
    final double passwordX = tester.getTopLeft(find.text('Password')).dx;
    expect(usernameX - titleX, closeTo(passwordX - usernameX, 0.1));

    expect(find.text('GitHub'), findsOneWidget);
    expect(find.text('alice'), findsOneWidget);
    expect(find.text('secret'), findsOneWidget);
  });

  testWidgets('EmptyPage shows error and retry button when fetch fails', (
    WidgetTester tester,
  ) async {
    Future<List<VaultItem>> mockFetchError() async {
      throw StateError('Failed to load vault');
    }

    await tester.pumpWidget(
      MaterialApp(
        home: EmptyPage(fetchItems: mockFetchError),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('Failed to load vault'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
  });

  testWidgets('LoginPage validates inputs and calls onSignIn', (
    WidgetTester tester,
  ) async {
    String? signedInEmail;
    String? signedInPassword;

    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          onSignIn: (String email, String password) async {
            signedInEmail = email;
            signedInPassword = password;
          },
        ),
      ),
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pump();

    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 6 characters'), findsOneWidget);
    expect(signedInEmail, isNull);

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      '  alice@example.com  ',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();

    expect(signedInEmail, 'alice@example.com');
    expect(signedInPassword, 'secret123');
  });

  testWidgets('LoginPage toggles to Create Account and shows errors', (
    WidgetTester tester,
  ) async {
    String? registeredEmail;

    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          onRegister: (String email, String password) async {
            registeredEmail = email;
            throw StateError('Email already in use');
          },
        ),
      ),
    );

    await tester.tap(find.text('Need an account? Create Account'));
    await tester.pump();

    expect(
      find.widgetWithText(FilledButton, 'Create Account'),
      findsOneWidget,
    );

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'bob@example.com',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Password'),
      'secret123',
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(registeredEmail, 'bob@example.com');
    expect(find.textContaining('Email already in use'), findsOneWidget);
  });
}
