import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:world_weaver/src/data/app_database.dart';
import 'package:world_weaver/src/domain/models.dart';
import 'package:world_weaver/src/generated_content_quality.dart';

void main() {
  test('recognizes model test and JSON-repair placeholders exactly', () {
    for (final value in const [
      'Hello',
      'test',
      'This is a test message.',
      'This is a valid JSON response.',
      'Output fixed.',
      '这是一条测试消息。',
    ]) {
      expect(isModelPlaceholderText(value), isTrue, reason: value);
    }
    expect(isModelPlaceholderText('你好，我们可以继续讨论合作条件。'), isFalse);
    expect(isModelPlaceholderText('测试消息的真伪也是本轮谈判需要解决的问题。'), isFalse);
  });

  test('purges only placeholder chat messages', () async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);
    final projectId = await database.createProject(name: '清理测试');
    final project = (await database.findProject(projectId))!;
    final channelId = await database.createChatChannel(
      projectId: projectId,
      branchId: project.currentBranchId,
      kind: ChatChannelKind.publicLobby,
      title: '世界大厅',
      memberIds: const [],
    );
    for (final body in const [
      'Hello',
      'This is a valid JSON response.',
      'Output fixed.',
      '我们应当重新讨论边境贸易条件。',
    ]) {
      await database.saveChatMessage(
        projectId: projectId,
        branchId: project.currentBranchId,
        channelId: channelId,
        senderId: null,
        body: body,
        visibility: VisibilityLevel.public,
      );
    }

    expect(await database.purgeModelPlaceholderChatMessages(), 3);
    final remaining = await database.loadChatMessages(channelId);
    expect(remaining.map((message) => message.body), ['我们应当重新讨论边境贸易条件。']);
  });

  test('schema 8 to 9 migration removes existing placeholder chats', () async {
    final directory = await Directory.systemTemp.createTemp(
      'world-weaver-placeholder-migration-',
    );
    addTearDown(() async {
      if (await directory.exists()) {
        await directory.delete(recursive: true);
      }
    });
    final file = File(p.join(directory.path, 'world-weaver.sqlite'));
    final source = AppDatabase(NativeDatabase(file));
    final projectId = await source.createProject(name: '旧聊天世界');
    final project = (await source.findProject(projectId))!;
    final channelId = await source.createChatChannel(
      projectId: projectId,
      branchId: project.currentBranchId,
      kind: ChatChannelKind.publicLobby,
      title: '世界大厅',
      memberIds: const [],
    );
    await source.saveChatMessage(
      projectId: projectId,
      branchId: project.currentBranchId,
      channelId: channelId,
      body: 'Hello',
      visibility: VisibilityLevel.public,
    );
    await source.saveChatMessage(
      projectId: projectId,
      branchId: project.currentBranchId,
      channelId: channelId,
      body: '这是一条正常的剧情消息。',
      visibility: VisibilityLevel.public,
    );
    await source.customStatement('PRAGMA user_version = 8');
    await source.close();

    final migrated = AppDatabase(NativeDatabase(file));
    addTearDown(migrated.close);
    final remaining = await migrated.loadChatMessages(channelId);
    expect(remaining.map((message) => message.body), ['这是一条正常的剧情消息。']);
    expect(
      await migrated.loadSchemaMigrationHistory(),
      containsPair(9, isNotEmpty),
    );
  });
}
