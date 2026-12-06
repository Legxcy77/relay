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
    expect(find.text('⌘K'), findsOneWidget);

    // Create a local task via /task slash command
    await tester.enterText(find.byType(TextField).first, '/task ทดสอบระบบ Relay');
    await tester.tap(find.byIcon(Icons.arrow_upward_rounded));
    await tester.pumpAndSettle();

    expect(find.textContaining('ทดสอบระบบ Relay'), findsWidgets);

    // Switch to Tasks tab and verify the created task is listed
    await tester.tap(find.text('งาน & โน้ต'));
    await tester.pumpAndSettle();

    expect(find.text('ทดสอบระบบ Relay'), findsOneWidget);

    // Cycle task status from todo -> inProgress
    await tester.tap(find.byIcon(RelayTaskStatus.todo.icon).first);
    await tester.pumpAndSettle();

    expect(find.byIcon(RelayTaskStatus.inProgress.icon), findsWidgets);
  });
}
