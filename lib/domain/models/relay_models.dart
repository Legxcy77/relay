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

class CommitFileDiff {
  final String filename;
  final String status;
  final int additions;
  final int deletions;
  final String patch;

  const CommitFileDiff({
    required this.filename,
    required this.status,
    required this.additions,
    required this.deletions,
    required this.patch,
  });

  Map<String, dynamic> toJson() => {
        'filename': filename,
        'status': status,
        'additions': additions,
        'deletions': deletions,
        'patch': patch,
      };

  factory CommitFileDiff.fromJson(Map<String, dynamic> json) {
    return CommitFileDiff(
      filename: json['filename'] as String? ?? '',
      status: json['status'] as String? ?? 'modified',
      additions: (json['additions'] as num?)?.toInt() ?? 0,
      deletions: (json['deletions'] as num?)?.toInt() ?? 0,
      patch: json['patch'] as String? ?? '',
    );
  }
}

class CommitDiffData {
  final String repo;
  final String sha;
  final String shortSha;
  final String message;
  final String author;
  final String dateLabel;
  final int additions;
  final int deletions;
  final List<CommitFileDiff> files;

  const CommitDiffData({
    required this.repo,
    required this.sha,
    required this.shortSha,
    required this.message,
    required this.author,
    required this.dateLabel,
    required this.additions,
    required this.deletions,
    required this.files,
  });

  Map<String, dynamic> toJson() => {
        'repo': repo,
        'sha': sha,
        'shortSha': shortSha,
        'message': message,
        'author': author,
        'dateLabel': dateLabel,
        'additions': additions,
        'deletions': deletions,
        'files': files.map((f) => f.toJson()).toList(),
      };

  factory CommitDiffData.fromJson(Map<String, dynamic> json) {
    final rawFiles = json['files'];
    final parsedFiles = rawFiles is List
        ? rawFiles
            .whereType<Map>()
            .map((e) => CommitFileDiff.fromJson(Map<String, dynamic>.from(e)))
            .toList()
        : const <CommitFileDiff>[];
    return CommitDiffData(
      repo: json['repo'] as String? ?? '',
      sha: json['sha'] as String? ?? '',
      shortSha: json['shortSha'] as String? ?? '',
      message: json['message'] as String? ?? '',
      author: json['author'] as String? ?? '',
      dateLabel: json['dateLabel'] as String? ?? '',
      additions: (json['additions'] as num?)?.toInt() ?? 0,
      deletions: (json['deletions'] as num?)?.toInt() ?? 0,
      files: parsedFiles,
    );
  }
}

class RelayMessage {
  final String id;
  final String channelId;
  final RelaySender sender;
  final String text;
  final DateTime createdAt;
  final String? actionTag;
  final String? linkedTaskId;
  final CommitDiffData? diffData;

  const RelayMessage({
    required this.id,
    required this.channelId,
    required this.sender,
    required this.text,
    required this.createdAt,
    this.actionTag,
    this.linkedTaskId,
    this.diffData,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'channelId': channelId,
        'sender': sender.name,
        'text': text,
        'createdAt': createdAt.toIso8601String(),
        'actionTag': actionTag,
        'linkedTaskId': linkedTaskId,
        if (diffData != null) 'diffData': diffData!.toJson(),
      };

  factory RelayMessage.fromJson(Map<String, dynamic> json) {
    final rawDiff = json['diffData'];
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
      diffData: rawDiff is Map
          ? CommitDiffData.fromJson(Map<String, dynamic>.from(rawDiff))
          : null,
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
