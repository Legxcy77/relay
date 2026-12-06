import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:relay/core/theme/app_theme.dart';
import 'package:relay/data/repositories/relay_repository.dart';
import 'package:relay/domain/models/relay_models.dart';
import 'package:relay/presentation/providers/relay_providers.dart';
import 'package:relay/presentation/screens/relay_shell_screen.dart';

void main() {
  testWidgets('Relay Phase 1 shell renders tabs, creates /task locally, and cycles task status',
      (WidgetTester tester) async {
    final storage = InMemoryRelayStorage();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          relayStorageProvider.overrideWithValue(storage),
        ],
        child: MaterialApp(
          theme: AppTheme.dark,
          home: const RelayShellScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Relay'), findsOneWidget);
    expect(find.text('⌘K'), findsNothing);

    // Typing '/' opens the floating slash command palette
    await tester.enterText(find.byType(TextField).first, '/');
    await tester.pumpAndSettle();
    expect(find.text('/cal'), findsOneWidget);
    expect(find.text('/gh'), findsOneWidget);

    // Filtering '/del' surfaces '/delnote'
    await tester.enterText(find.byType(TextField).first, '/del');
    await tester.pumpAndSettle();
    expect(find.text('/delnote'), findsOneWidget);

    // Fuzzy Thai keyword matching ('/นัด' -> '/cal') + AI rewrite button visible
    await tester.enterText(find.byType(TextField).first, '/นัด');
    await tester.pumpAndSettle();
    expect(find.text('/cal'), findsOneWidget);
    expect(find.byIcon(Icons.auto_awesome), findsWidgets);

    // Create a local task with [high] priority and #ui tag via /task
    await tester.enterText(
        find.byType(TextField).first, '/task [high] ทดสอบระบบ Relay #ui');
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pumpAndSettle();

    expect(find.textContaining('ทดสอบระบบ Relay'), findsWidgets);

    // Open swipe sidebar by tapping the Relay logo header and switch to Tasks view
    await tester.tap(find.text('Relay').first);
    await tester.pumpAndSettle();
    expect(find.text('CHANNELS'), findsOneWidget);

    await tester.tap(find.text('งาน & โน้ต'));
    await tester.pumpAndSettle();

    expect(find.text('ทดสอบระบบ Relay'), findsOneWidget);
    expect(find.text('#ui'), findsWidgets);
    expect(find.text('Sync GitHub'), findsOneWidget);
    expect(find.byIcon(RelayTaskPriority.high.icon), findsWidgets);

    // Cycle task status from todo -> inProgress
    await tester.tap(find.byIcon(RelayTaskStatus.todo.icon).first);
    await tester.pumpAndSettle();

    expect(find.byIcon(RelayTaskStatus.inProgress.icon), findsWidgets);
  });
}
