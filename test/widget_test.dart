import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:world_weaver/src/app.dart';
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/state/providers.dart';

void main() {
  testWidgets('shows the local-first project home', (tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [databaseProvider.overrideWithValue(database)],
        child: const WorldWeaverApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('世界织机'), findsOneWidget);
    expect(find.text('新建空白世界'), findsOneWidget);
    expect(find.text('还没有世界'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
