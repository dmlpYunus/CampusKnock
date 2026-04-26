import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:campusknock/main.dart';
import 'package:campusknock/firebase_options.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // Exactly the same setup as main.dart before runApp
    await dotenv.load(fileName: '.env', mergeWith: {});
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  });

  testWidgets('E2E: App boots, navigates to register, and creates an account', (tester) async {
    // 1. Boot up the app
    await tester.pumpWidget(const ProviderScope(child: CampusKnockApp()));
    await tester.pumpAndSettle();

    // 2. We should be on Login Screen. Verify "CampusKnock" is there.
    expect(find.text('CampusKnock'), findsWidgets);

    // 3. Find and tap the "Kayıt Ol" or "Register" button (TextButton below login)
    // Wait, the signup link in LoginScreen says "Hesabınız yok mu? Kayıt Ol". Wait, let's just find by text.
    // Or we can find by type: TextButton and tap the first one. Let's find "Kayıt Ol" or "Sign up".
    // I don't know if the language is TR or EN by default, maybe TR based on system.
    // Let's just tap the TextButton since there's typically one for "Register" and one for "Forgot Password".
    // Or let's look for "Hesabınız yok mu?" and tap its child/sibling text button.
    
    // Instead of text, find by type TextButton and pick the one with index 1 (usually forgot pasword is 0, register is 1).
    // In LoginScreen, the "Hesabınız yok mu? " is a TextButton too.
    var tapped = false;
    for (final btn in tester.widgetList<TextButton>(find.byType(TextButton))) {
      final child = btn.child;
      if (child is Text) {
        final text = child.data ?? '';
        if (text.contains('Hesabınız yok mu') || text.contains('Kayıt Ol') || text.contains('Sign Up') || text.contains('account')) {
          await tester.tap(find.byWidget(btn));
          await tester.pumpAndSettle();
          tapped = true;
          break;
        }
      }
    }
    
    expect(tapped, isTrue, reason: 'Should have found the registration button.');

    // 4. We are on Sign Up screen now.
    expect(find.text('CampusKnock'), findsWidgets);
    
    // Generate a random student E2E string
    final rand = Random().nextInt(100000);
    final email = 'test_e2e_$rand@example.com';
    const password = 'Password123!';
    final studentNum = '999$rand';

    // 5. Fill out the form
    // Since we know the fields, we can enter them.
    // TextFormFields: 0: Name, 1: Last Name, 2: Email, 3: Student Number. 4: Password, 5: Confirm Password
    final textFields = find.byType(TextFormField);
    
    await tester.enterText(textFields.at(0), 'E2E'); // First Name
    await tester.enterText(textFields.at(1), 'User'); // Last Name
    await tester.enterText(textFields.at(2), email); // Email
    await tester.enterText(textFields.at(3), studentNum); // Student Number

    // Need to select Department. Let's tap the dropdown inside singleChildScrollView.
    final dropdownIcon = find.byIcon(Icons.arrow_drop_down);
    await tester.ensureVisible(dropdownIcon);
    await tester.pumpAndSettle();
    await tester.tap(dropdownIcon);
    await tester.pumpAndSettle();
    
    // Now a bottom sheet is open, let's tap the first ListTile
    final firstDept = find.byType(ListTile).first;
    await tester.tap(firstDept);
    await tester.pumpAndSettle();

    // Fill passwords
    await tester.ensureVisible(textFields.at(4));
    await tester.pumpAndSettle();
    await tester.enterText(textFields.at(4), password);

    await tester.ensureVisible(textFields.at(5));
    await tester.pumpAndSettle();
    await tester.enterText(textFields.at(5), password);
    
    // 6. Submit the form
    final submitObj = find.byType(OutlinedButton);
    await tester.ensureVisible(submitObj);
    await tester.pumpAndSettle();
    await tester.tap(submitObj);

    // Wait for network response (it will create user in Firebase, then login, and then router redirects!)
    // Wait up to 10 seconds for the transition.
    for (var i = 0; i < 50; i++) {
        await tester.pump(const Duration(milliseconds: 200));
    }
    
    // 7. Verify we are on the dashboard
    // Look for BottomNavigationBar
    expect(find.byType(BottomNavigationBar), findsWidgets);
  });
}
