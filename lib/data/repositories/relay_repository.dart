import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../domain/models/relay_models.dart';

abstract class RelayStorage {
  Future<List<RelayMessage>> loadMessages();
  Future<void> saveMessages(List<RelayMessage> messages);
  Future<List<RelayTask>> loadTasks();
  Future<void> saveTasks(List<RelayTask> tasks);
  Future<RelaySettings> loadSettings();
  Future<void> saveSettings(RelaySettings settings);
}

class InMemoryRelayStorage implements RelayStorage {
  List<RelayMessage> _messages = [];
  List<RelayTask> _tasks = [];
  RelaySettings _settings = const RelaySettings();

  @override
  Future<List<RelayMessage>> loadMessages() async => List.of(_messages);

  @override
  Future<void> saveMessages(List<RelayMessage> messages) async {
    _messages = List.of(messages);
  }

  @override
  Future<List<RelayTask>> loadTasks() async => List.of(_tasks);

  @override
  Future<void> saveTasks(List<RelayTask> tasks) async {
    _tasks = List.of(tasks);
  }

  @override
  Future<RelaySettings> loadSettings() async => _settings;

  @override
  Future<void> saveSettings(RelaySettings settings) async {
    _settings = settings;
  }
}

class HiveRelayStorage implements RelayStorage {
  static const String _boxName = 'relay_workspace_v1';
  static const String _messagesKey = 'messages';
  static const String _tasksKey = 'tasks';
  static const String _settingsKey = 'settings';

  Future<Box<String>> _openBox() async {
    if (!Hive.isBoxOpen(_boxName)) {
      return Hive.openBox<String>(_boxName);
    }
    return Hive.box<String>(_boxName);
  }

  @override
  Future<List<RelayMessage>> loadMessages() async {
    final box = await _openBox();
    final raw = box.get(_messagesKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => RelayMessage.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveMessages(List<RelayMessage> messages) async {
    final box = await _openBox();
    await box.put(
      _messagesKey,
      jsonEncode(messages.map((m) => m.toJson()).toList()),
    );
  }

  @override
  Future<List<RelayTask>> loadTasks() async {
    final box = await _openBox();
    final raw = box.get(_tasksKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((e) => RelayTask.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<void> saveTasks(List<RelayTask> tasks) async {
    final box = await _openBox();
    await box.put(
      _tasksKey,
      jsonEncode(tasks.map((t) => t.toJson()).toList()),
    );
  }

  @override
  Future<RelaySettings> loadSettings() async {
    final box = await _openBox();
    final raw = box.get(_settingsKey);
    if (raw == null || raw.isEmpty) return const RelaySettings();
    return RelaySettings.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  @override
  Future<void> saveSettings(RelaySettings settings) async {
    final box = await _openBox();
    await box.put(_settingsKey, jsonEncode(settings.toJson()));
  }
}
