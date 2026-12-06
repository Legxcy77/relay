import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

enum RelayTaskPriority {
  urgent(labelTh: 'ด่วนมาก', shortLabel: 'Urgent', color: AppColors.statusAlert, icon: Icons.priority_high_rounded),
  high(labelTh: 'สูง', shortLabel: 'High', color: AppColors.statusProgress, icon: Icons.signal_cellular_alt_rounded),
  medium(labelTh: 'กลาง', shortLabel: 'Med', color: AppColors.accent, icon: Icons.signal_cellular_alt_2_bar_rounded),
  low(labelTh: 'ต่ำ', shortLabel: 'Low', color: AppColors.inkMuted, icon: Icons.signal_cellular_alt_1_bar_rounded);

  const RelayTaskPriority({
    required this.labelTh,
    required this.shortLabel,
    required this.color,
    required this.icon,
  });

  final String labelTh;
  final String shortLabel;
  final Color color;
  final IconData icon;
}

class GitHubBoardIssue {
  final int number;
  final String title;
  final List<String> labels;

  const GitHubBoardIssue({
    required this.number,
    required this.title,
    this.labels = const [],
  });

  factory GitHubBoardIssue.fromJson(Map<String, dynamic> json) {
    final rawLabels = json['labels'];
    return GitHubBoardIssue(
      number: (json['number'] as num?)?.toInt() ?? 0,
      title: json['title'] as String? ?? '',
      labels: rawLabels is List
          ? rawLabels.map((e) => e.toString()).toList()
          : const [],
    );
  }
}

class GitHubBoardCommit {
  final String sha;
  final String fullSha;
  final String message;

  const GitHubBoardCommit({
    required this.sha,
    required this.fullSha,
    required this.message,
  });

  factory GitHubBoardCommit.fromJson(Map<String, dynamic> json) {
    return GitHubBoardCommit(
      sha: json['sha'] as String? ?? '',
      fullSha: json['fullSha'] as String? ?? '',
      message: json['message'] as String? ?? '',
    );
  }
}

class GitHubBoardData {
  final String repo;
  final List<GitHubBoardIssue> issues;
  final List<GitHubBoardCommit> commits;

  const GitHubBoardData({
    required this.repo,
    required this.issues,
    required this.commits,
  });

  factory GitHubBoardData.fromJson(Map<String, dynamic> json) {
    final rawIssues = json['issues'];
    final rawCommits = json['commits'];
    return GitHubBoardData(
      repo: json['repo'] as String? ?? 'Legxcy77/relay',
      issues: rawIssues is List
          ? rawIssues
              .whereType<Map>()
              .map((e) =>
                  GitHubBoardIssue.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
      commits: rawCommits is List
          ? rawCommits
              .whereType<Map>()
              .map((e) =>
                  GitHubBoardCommit.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : const [],
    );
  }
}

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
  final RelayTaskPriority priority;
  final List<String> tags;
  final DateTime createdAt;

  const RelayTask({
    required this.id,
    required this.title,
    required this.channelId,
    required this.status,
    this.priority = RelayTaskPriority.medium,
    this.tags = const [],
    required this.createdAt,
  });

  RelayTask copyWith({
    RelayTaskStatus? status,
    RelayTaskPriority? priority,
    List<String>? tags,
    String? title,
  }) {
    return RelayTask(
      id: id,
      title: title ?? this.title,
      channelId: channelId,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      tags: tags ?? this.tags,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'channelId': channelId,
        'status': status.name,
        'priority': priority.name,
        'tags': tags,
        'createdAt': createdAt.toIso8601String(),
      };

  factory RelayTask.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    return RelayTask(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      channelId: json['channelId'] as String? ?? 'general',
      status: RelayTaskStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => RelayTaskStatus.todo,
      ),
      priority: RelayTaskPriority.values.firstWhere(
        (p) => p.name == json['priority'],
        orElse: () => RelayTaskPriority.medium,
      ),
      tags: rawTags is List
          ? rawTags.map((e) => e.toString()).toList()
          : const [],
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
