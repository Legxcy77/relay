import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum RelayTaskStatus {
  todo(labelTh: 'รอดำเนินการ', color: AppColors.statusTodo, icon: Icons.radio_button_unchecked),
  inProgress(labelTh: 'กำลังทำ', color: AppColors.statusProgress, icon: Icons.timelapse_rounded),
  done(labelTh: 'เสร็จแล้ว', color: AppColors.statusDone, icon: Icons.check_circle_rounded);

  const RelayTaskStatus({
    required this.labelTh,
    required this.color,
    required this.icon,
  });

  final String labelTh;
  final Color color;
  final IconData icon;

  RelayTaskStatus get next => switch (this) {
        RelayTaskStatus.todo => RelayTaskStatus.inProgress,
        RelayTaskStatus.inProgress => RelayTaskStatus.done,
        RelayTaskStatus.done => RelayTaskStatus.todo,
      };
}

class RelayChannel {
  final String id;
  final String name;
  final String descriptionTh;

  const RelayChannel({
    required this.id,
    required this.name,
    required this.descriptionTh,
  });

  static const List<RelayChannel> defaults = [
    RelayChannel(id: 'general', name: 'general', descriptionTh: 'สั่งงาน & คุยทั่วไป'),
    RelayChannel(id: 'midnight-chef', name: 'midnight-chef', descriptionTh: 'งานแอป MidnightChef'),
    RelayChannel(id: 'ideas', name: 'ideas', descriptionTh: 'ไอเดียโปรเจกต์ใหม่'),
    RelayChannel(id: 'links', name: 'links', descriptionTh: 'สรุปเว็บ & โน้ต'),
  ];
}

enum RelaySender { user, assistant, system }

class RelayMessage {
  final String id;
  final String channelId;
  final RelaySender sender;
  final String text;
  final DateTime createdAt;
  final String? actionTag;
  final String? linkedTaskId;

  const RelayMessage({
    required this.id,
    required this.channelId,
    required this.sender,
    required this.text,
    required this.createdAt,
    this.actionTag,
    this.linkedTaskId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'channelId': channelId,
        'sender': sender.name,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'actionTag': actionTag,
        'linkedTaskId': linkedTaskId,
      };

  factory RelayMessage.fromJson(Map<String, dynamic> json) {
    return RelayMessage(
      id: json['id'] as String,
      channelId: json['channelId'] as String? ?? 'general',
      sender: RelaySender.values.firstWhere(
        (s) => s.name == json['sender'],
        orElse: () => RelaySender.user,
      ),
      text: json['text'] as String? ?? '',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      actionTag: json['actionTag'] as String?,
      linkedTaskId: json['linkedTaskId'] as String?,
    );
  }
}

class RelayTask {
  final String id;
  final String title;
  final String channelId;
  final RelayTaskStatus status;
  final DateTime createdAt;

  const RelayTask({
    required this.id,
    required this.title,
    required this.channelId,
    required this.status,
    required this.createdAt,
  });

  RelayTask copyWith({
    RelayTaskStatus? status,
    String? title,
  }) {
    return RelayTask(
      id: id,
      title: title ?? this.title,
      channelId: channelId,
      status: status ?? this.status,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'channelId': channelId,
        'status': status.name,
        'createdAt': createdAt.toIso8601String(),
      };

  factory RelayTask.fromJson(Map<String, dynamic> json) {
    return RelayTask(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      channelId: json['channelId'] as String? ?? 'general',
      status: RelayTaskStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => RelayTaskStatus.todo,
      ),
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class RelaySettings {
  final String n8nWebhookUrl;
  final String ollamaModel;
  final String relayToken;

  const RelaySettings({
    this.n8nWebhookUrl = 'http://127.0.0.1:5678/webhook/command-chat',
    this.ollamaModel = 'gemma3:4b',
    this.relayToken = 'relay-sec-9f3a7c2e1b84',
  });

  RelaySettings copyWith({
    String? n8nWebhookUrl,
    String? ollamaModel,
    String? relayToken,
  }) {
    return RelaySettings(
      n8nWebhookUrl: n8nWebhookUrl ?? this.n8nWebhookUrl,
      ollamaModel: ollamaModel ?? this.ollamaModel,
      relayToken: relayToken ?? this.relayToken,
    );
  }

  Map<String, dynamic> toJson() => {
        'n8nWebhookUrl': n8nWebhookUrl,
        'ollamaModel': ollamaModel,
        'relayToken': relayToken,
      };

  factory RelaySettings.fromJson(Map<String, dynamic> json) {
    return RelaySettings(
      n8nWebhookUrl: json['n8nWebhookUrl'] as String? ??
          'http://127.0.0.1:5678/webhook/command-chat',
      ollamaModel: json['ollamaModel'] as String? ?? 'gemma3:4b',
      relayToken: json['relayToken'] as String? ?? 'relay-sec-9f3a7c2e1b84',
    );
  }
}
