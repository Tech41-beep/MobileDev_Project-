import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_project/app_scope.dart';
import 'package:mobile_project/main.dart';

void main() {
  testWidgets('Home shows the empty state when there are no circles', (
    tester,
  ) async {
    await tester.pumpWidget(SplitMateApp(services: AppServices()));

    expect(find.text('SplitMate'), findsOneWidget);
    expect(find.text('No circles yet'), findsOneWidget);
    expect(find.text('Create Circle'), findsOneWidget);
  });

  testWidgets('Home lists existing circles with member count', (tester) async {
    final services = AppServices();
    final circle = services.circles.create(
      name: 'Siem Reap Trip',
      ownerName: 'Kim',
    );
    services.circles.addMember(circle.id, 'Lay');

    await tester.pumpWidget(SplitMateApp(services: services));

    expect(find.text('Siem Reap Trip'), findsOneWidget);
    expect(find.text('2 members'), findsOneWidget);
    expect(find.text('No circles yet'), findsNothing);
  });

  testWidgets('Creating a circle saves it with its members and lists it', (
    tester,
  ) async {
    final services = AppServices();
    await tester.pumpWidget(SplitMateApp(services: services));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.widgetWithText(TextFormField, 'Enter circle name'),
      'Beach Trip',
    );

    final memberField = find.widgetWithText(TextField, 'Enter member name');
    await tester.scrollUntilVisible(
      memberField,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(memberField, 'Lay');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pump();

    final createButton = find.widgetWithText(ElevatedButton, 'Create Circle');
    await tester.scrollUntilVisible(
      createButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(createButton);
    await tester.pumpAndSettle();

    // Back on Home, and the circle was saved through CircleService.
    expect(find.text('Beach Trip'), findsOneWidget);
    expect(find.text('2 members'), findsOneWidget);

    final saved = services.circles.getAll().single;
    expect(saved.members.map((m) => m.name), ['You', 'Lay']);
  });
}
