import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/relay_repository.dart';
import '../../data/services/n8n_relay_service.dart';
import '../../domain/models/relay_models.dart';

final relayStorageProvider = Provider<RelayStorage>((ref) {
  return HiveRelayStorage();
});

final n8nRelayServiceProvider = Provider<N8nRelayService>((ref) {
  return N8nRelayService();
});

final activeChannelProvider = StateProvider<String>((ref) => 'general');

final relaySettingsProvider =
    StateNotifierProvider<RelaySettingsNotifier, RelaySettings>((ref) {
  return RelaySettingsNotifier(ref.read(relayStorageProvider));
});

class RelaySettingsNotifier extends StateNotifier<RelaySettings> {
  RelaySettingsNotifier(this._storage) : super(const RelaySettings()) {
    _init();
  }

  final RelayStorage _storage;

  Future<void> _init() async {
    try {
      state = await _storage.loadSettings();
    } catch (_) {}
  }

  Future<void> updateSettings(RelaySettings updated) async {
    state = updated;
    await _storage.saveSettings(updated);
  }
}

final relayTasksProvider =
    StateNotifierProvider<RelayTasksNotifier, List<RelayTask>>((ref) {
  return RelayTasksNotifier(ref.read(relayStorageProvider));
});

class RelayTasksNotifier extends StateNotifier<List<RelayTask>> {
  RelayTasksNotifier(this._storage) : super(const []) {
    _init();
  }

  final RelayStorage _storage;

  Future<void> _init() async {
    try {
      final loaded = await _storage.loadTasks();
      if (loaded.isNotEmpty) {
        state = loaded;
      } else {
        state = [
          RelayTask(
            id: 'REL-1',
            title: 'เชื่อม Tailscale เพื่อสั่ง n8n จากนอกบ้าน',
            channelId: 'general',
            status: RelayTaskStatus.todo,
            priority: RelayTaskPriority.high,
            tags: const ['ops'],
            createdAt: DateTime.now(),
          ),
          RelayTask(
            id: 'REL-2',
            title: 'เพิ่มรูปอาหารในหน้า Detail ของ MidnightChef',
            channelId: 'midnight-chef',
            status: RelayTaskStatus.inProgress,
            priority: RelayTaskPriority.medium,
            tags: const ['feat', 'ui'],
            createdAt: DateTime.now(),
          ),
        ];
      }
    } catch (_) {}
  }

  Future<RelayTask> addTask(
    String rawTitle, {
    String channelId = 'general',
    RelayTaskPriority? priority,
    List<String>? tags,
  }) async {
    var cleanTitle = rawTitle.trim();
    var parsedPriority = priority ?? RelayTaskPriority.medium;

    final priMatch =
        RegExp(r'\[(urgent|high|medium|med|low)\]', caseSensitive: false)
            .firstMatch(cleanTitle);
    if (priMatch != null) {
      final p = priMatch.group(1)!.toLowerCase();
      parsedPriority = switch (p) {
        'urgent' => RelayTaskPriority.urgent,
        'high' => RelayTaskPriority.high,
        'low' => RelayTaskPriority.low,
        _ => RelayTaskPriority.medium,
      };
      cleanTitle = cleanTitle.replaceFirst(priMatch.group(0)!, '').trim();
    }

    final parsedTags = <String>[...?tags];
    final tagMatches = RegExp(r'#([a-zA-Z0-9_-]+)').allMatches(cleanTitle);
    for (final m in tagMatches) {
      final t = m.group(1)!.toLowerCase();
      if (!parsedTags.contains(t)) parsedTags.add(t);
    }
    cleanTitle =
        cleanTitle.replaceAll(RegExp(r'#([a-zA-Z0-9_-]+)'), '').trim();

    final nextNum = state.length + 1;
    final task = RelayTask(
      id: 'REL-$nextNum',
      title: cleanTitle.isEmpty ? rawTitle.trim() : cleanTitle,
      channelId: channelId,
      status: RelayTaskStatus.todo,
      priority: parsedPriority,
      tags: parsedTags,
      createdAt: DateTime.now(),
    );
    state = [task, ...state];
    await _storage.saveTasks(state);
    return task;
  }

  Future<void> cycleStatus(String taskId) async {
    state = [
      for (final t in state)
        if (t.id == taskId) t.copyWith(status: t.status.next) else t,
    ];
    await _storage.saveTasks(state);
  }

  Future<void> updateTask(RelayTask updated) async {
    state = [
      for (final t in state)
        if (t.id == updated.id) updated else t,
    ];
    await _storage.saveTasks(state);
  }

  Future<void> deleteTask(String taskId) async {
    state = state.where((t) => t.id != taskId).toList();
    await _storage.saveTasks(state);
  }
}

final relayMessagesProvider =
    StateNotifierProvider<RelayMessagesNotifier, List<RelayMessage>>((ref) {
  return RelayMessagesNotifier(
    ref.read(relayStorageProvider),
    ref.read(n8nRelayServiceProvider),
    ref,
  );
});

final isSendingCommandProvider = StateProvider<bool>((ref) => false);

class RelayMessagesNotifier extends StateNotifier<List<RelayMessage>> {
  RelayMessagesNotifier(this._storage, this._service, this._ref)
      : super(const []) {
    _init();
  }

  final RelayStorage _storage;
  final N8nRelayService _service;
  final Ref _ref;

  Future<void> _init() async {
    try {
      final loaded = await _storage.loadMessages();
      if (loaded.isNotEmpty) {
        state = loaded;
      } else {
        state = [
          RelayMessage(
            id: 'welcome-1',
            channelId: 'general',
            sender: RelaySender.assistant,
            text:
                'ยินดีต้อนรับสู่ Relay — ศูนย์สั่งการส่วนตัวของคุณ\nลองพิมพ์คำสั่งได้เลย เช่น:\n• /task แก้หน้า Detail\n• /note กาแฟ 75 บาท\n• หรือถามอะไรก็ได้เพื่อคุยกับ Ollama ผ่าน n8n',
            createdAt: DateTime.now(),
            actionTag: 'READY',
          ),
        ];
      }
    } catch (_) {}
  }

  Future<void> sendMessage(String rawText) async {
    final text = rawText.trim();
    if (text.isEmpty) return;

    final channelId = _ref.read(activeChannelProvider);
    final userMsg = RelayMessage(
      id: 'msg-${DateTime.now().microsecondsSinceEpoch}',
      channelId: channelId,
      sender: RelaySender.user,
      text: text,
      createdAt: DateTime.now(),
    );
    state = [...state, userMsg];
    await _storage.saveMessages(state);

    // Local 0ms command: /task <title>
    if (text.startsWith('/task ')) {
      final title = text.replaceFirst('/task ', '').trim();
      if (title.isNotEmpty) {
        final task = await _ref
            .read(relayTasksProvider.notifier)
            .addTask(title, channelId: channelId);
        final confirm = RelayMessage(
          id: 'sys-${DateTime.now().microsecondsSinceEpoch}',
          channelId: channelId,
          sender: RelaySender.system,
          text: 'สร้างงาน ${task.id}: "${task.title}" เรียบร้อยแล้ว',
          createdAt: DateTime.now(),
          actionTag: 'TASK',
          linkedTaskId: task.id,
        );
        state = [...state, confirm];
        await _storage.saveMessages(state);
        return;
      }
    }

    // Forward recent channel history + message to n8n Webhook + Ollama
    final recentHistory = state
        .where((m) =>
            m.channelId == channelId &&
            m.id != userMsg.id &&
            m.sender != RelaySender.system)
        .toList();
    final trimmedHistory = recentHistory
        .skip(recentHistory.length > 8 ? recentHistory.length - 8 : 0)
        .map((m) => {
              'role': m.sender == RelaySender.user ? 'user' : 'assistant',
              'content': m.text,
            })
        .toList();

    final settings = _ref.read(relaySettingsProvider);
    _ref.read(isSendingCommandProvider.notifier).state = true;
    try {
      final result = await _service.sendCommand(
        webhookUrl: settings.n8nWebhookUrl,
        message: text,
        model: settings.ollamaModel,
        channelId: channelId,
        relayToken: settings.relayToken,
        history: trimmedHistory,
      );
      final replyMsg = RelayMessage(
        id: 'ai-${DateTime.now().microsecondsSinceEpoch}',
        channelId: channelId,
        sender: RelaySender.assistant,
        text: result.reply,
        createdAt: DateTime.now(),
        actionTag: result.action ?? settings.ollamaModel,
        diffData: result.diffData,
      );
      state = [...state, replyMsg];
      await _storage.saveMessages(state);
    } catch (e) {
      final errMsg = RelayMessage(
        id: 'err-${DateTime.now().microsecondsSinceEpoch}',
        channelId: channelId,
        sender: RelaySender.system,
        text:
            'เชื่อมต่อ n8n ยังไม่ได้ (${settings.n8nWebhookUrl})\nเช็กว่าเปิด n8n และใช้ IP ของ Mac ในหน้า "เชื่อมต่อ" แล้วหรือยัง',
        createdAt: DateTime.now(),
        actionTag: 'OFFLINE',
      );
      state = [...state, errMsg];
      await _storage.saveMessages(state);
    } finally {
      _ref.read(isSendingCommandProvider.notifier).state = false;
    }
  }
}
