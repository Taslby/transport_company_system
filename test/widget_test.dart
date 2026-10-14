import 'package:flutter_test/flutter_test.dart';
import 'package:transport_company_system/main.dart';

void main() {
  testWidgets('shows sign in and create account modes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const TransportCompanyApp());

    expect(
      find.text('Access your transport operations dashboard.'),
      findsOneWidget,
    );
    expect(find.text('Email address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
    expect(find.text('New here? Create an account'), findsOneWidget);

    await tester.tap(find.text('Create account').first);
    await tester.pump();

    expect(
      find.text('Set up your secure company access in a few details.'),
      findsOneWidget,
    );
    expect(find.text('Full name'), findsOneWidget);
    expect(find.text('Company name'), findsOneWidget);
    expect(find.text('Create account'), findsWidgets);
  });
}
