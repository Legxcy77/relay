import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../domain/models/relay_models.dart';
import '../providers/relay_providers.dart';

class RelayShellScreen extends ConsumerStatefulWidget {
  const RelayShellScreen({super.key});

  @override
  ConsumerState<RelayShellScreen> createState() => _RelayShellScreenState();
}

class _RelayShellScreenState extends ConsumerState<RelayShellScreen> {
  int _tabIndex = 0;

  void _openCommandSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surfaceElevated,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        side: BorderSide(color: AppColors.border),
      ),
      builder: (sheetCtx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text('⌘K', style: AppTypography.labelMono),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'คำสั่งลัด Relay',
                      style: AppTypography.titleMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...RelayChannel.defaults.map(
                  (ch) => ListTile(
                    dense: true,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                    leading: const Icon(
                      Icons.tag_rounded,
                      size: 18,
                      color: AppColors.accent,
                    ),
                    title: Text(
                      '# ${ch.name}',
                      style: AppTypography.bodyMedium
                          .copyWith(color: AppColors.inkPrimary),
                    ),
                    subtitle: Text(ch.descriptionTh, style: AppTypography.bodySmall),
                    onTap: () {
                      ref.read(activeChannelProvider.notifier).state = ch.id;
                      setState(() => _tabIndex = 0);
                      Navigator.of(sheetCtx).pop();
                    },
                  ),
                ),
                const Divider(height: 18),
                ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                  leading: const Icon(
                    Icons.bolt_rounded,
                    size: 18,
                    color: AppColors.statusProgress,
                  ),
                  title: Text(
                    'ดูโน้ตทั้งหมดใน n8n (/notes)',
                    style: AppTypography.bodyMedium
                        .copyWith(color: AppColors.inkPrimary),
                  ),
                  onTap: () {
                    Navigator.of(sheetCtx).pop();
                    setState(() => _tabIndex = 0);
                    ref.read(relayMessagesProvider.notifier).sendMessage('/notes');
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeChannel = ref.watch(activeChannelProvider);
    final settings = ref.watch(relaySettingsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: AppColors.accentSoft,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.accent.withValues(alpha: 0.5)),
              ),
              child: const Icon(
                Icons.terminal_rounded,
                size: 15,
                color: AppColors.accent,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Relay', style: AppTypography.headlineMedium),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: Text(
                '# $activeChannel',
                style: AppTypography.labelMono.copyWith(
                  color: AppColors.inkSecondary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.circle, size: 7, color: AppColors.statusDone),
                const SizedBox(width: 5),
                Text(settings.ollamaModel, style: AppTypography.labelMono),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Command Palette',
            onPressed: _openCommandSheet,
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.border),
              ),
              child: const Text('⌘K', style: AppTypography.labelMono),
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: const [
          _CommandChatTab(),
          _IssuesBoardTab(),
          _ConnectionsTab(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.borderSubtle)),
        ),
        child: NavigationBar(
          height: 64,
          backgroundColor: AppColors.background,
          indicatorColor: AppColors.accentSoft,
          selectedIndex: _tabIndex,
          onDestinationSelected: (i) => setState(() => _tabIndex = i),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.terminal_outlined),
              selectedIcon: Icon(Icons.terminal_rounded, color: AppColors.accent),
              label: 'คำสั่ง',
            ),
            NavigationDestination(
              icon: Icon(Icons.check_circle_outline),
              selectedIcon: Icon(Icons.check_circle_rounded, color: AppColors.accent),
              label: 'งาน & โน้ต',
            ),
            NavigationDestination(
              icon: Icon(Icons.hub_outlined),
              selectedIcon: Icon(Icons.hub_rounded, color: AppColors.accent),
              label: 'เชื่อมต่อ',
            ),
          ],
        ),
      ),
    );
  }
}

class _CommandChatTab extends ConsumerStatefulWidget {
  const _CommandChatTab();

  @override
  ConsumerState<_CommandChatTab> createState() => _CommandChatTabState();
}

class _CommandChatTabState extends ConsumerState<_CommandChatTab> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
      );
    });
  }

  void _send() {
    final text = _inputController.text.trim();
    if (text.isEmpty) return;
    _inputController.clear();
    ref.read(relayMessagesProvider.notifier).sendMessage(text);
  }

  void _insertPrefix(String prefix) {
    _inputController.text = prefix;
    _inputController.selection = TextSelection.fromPosition(
      TextPosition(offset: _inputController.text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeChannel = ref.watch(activeChannelProvider);
    final allMessages = ref.watch(relayMessagesProvider);
    final isSending = ref.watch(isSendingCommandProvider);

    final messages =
        allMessages.where((m) => m.channelId == activeChannel).toList();

    if (messages.length != _lastMessageCount) {
      _lastMessageCount = messages.length;
      _scrollToBottom();
    }

    return Column(
      children: [
        // Channel selector strip
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            itemCount: RelayChannel.defaults.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final ch = RelayChannel.defaults[index];
              final selected = ch.id == activeChannel;
              return InkWell(
                onTap: () =>
                    ref.read(activeChannelProvider.notifier).state = ch.id,
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected
                        ? AppColors.accentSoft
                        : AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: selected ? AppColors.accent : AppColors.border,
                    ),
                  ),
                  child: Text(
                    '# ${ch.name}',
                    style: AppTypography.labelMono.copyWith(
                      color: selected
                          ? AppColors.inkPrimary
                          : AppColors.inkMuted,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(height: 1),

        // Message Feed (Linear flat document rows)
        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Text(
                    'ยังไม่มีข้อความใน # $activeChannel\nพิมพ์ข้อความหรือใช้ /task, /note ได้เลย',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall,
                  ),
                )
              : ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                  itemCount: messages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    return _RelayMessageRow(
                      message: msg,
                      onConvertToTask: msg.sender == RelaySender.system
                          ? null
                          : () {
                              ref
                                  .read(relayTasksProvider.notifier)
                                  .addTask(msg.text, channelId: activeChannel);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('เพิ่มเข้า "งาน & โน้ต" แล้ว'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            },
                    );
                  },
                ),
        ),

        if (isSending)
          const LinearProgressIndicator(
            minHeight: 2,
            color: AppColors.accent,
            backgroundColor: AppColors.surfaceElevated,
          ),

        // Bottom Slash Command Composer
        Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.borderSubtle)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _SlashChip(
                    label: '/cal',
                    onTap: () => _insertPrefix('/cal '),
                  ),
                  const SizedBox(width: 6),
                  _SlashChip(
                    label: '/task',
                    onTap: () => _insertPrefix('/task '),
                  ),
                  const SizedBox(width: 6),
                  _SlashChip(
                    label: '/note',
                    onTap: () => _insertPrefix('/note '),
                  ),
                  const SizedBox(width: 6),
                  _SlashChip(
                    label: '/notes',
                    onTap: () => ref
                        .read(relayMessagesProvider.notifier)
                        .sendMessage('/notes'),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        style: AppTypography.bodyMedium.copyWith(
                          color: AppColors.inkPrimary,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'พิมพ์คำสั่ง หรือถาม AI...',
                          hintStyle: AppTypography.bodySmall,
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    IconButton(
                      onPressed: isSending ? null : _send,
                      style: IconButton.styleFrom(
                        backgroundColor: AppColors.accent,
                        foregroundColor: Colors.white,
                        minimumSize: const Size(36, 36),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      icon: const Icon(Icons.arrow_upward_rounded, size: 18),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RelayMessageRow extends StatelessWidget {
  const _RelayMessageRow({
    required this.message,
    this.onConvertToTask,
  });

  final RelayMessage message;
  final VoidCallback? onConvertToTask;

  @override
  Widget build(BuildContext context) {
    final isUser = message.sender == RelaySender.user;
    final isSystem = message.sender == RelaySender.system;
    final timeStr =
        '${message.createdAt.hour.toString().padLeft(2, '0')}:${message.createdAt.minute.toString().padLeft(2, '0')}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 22,
              height: 22,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isUser
                    ? AppColors.surfaceSubtle
                    : (isSystem
                        ? AppColors.statusDoneBg
                        : AppColors.accentSoft),
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: AppColors.border),
              ),
              child: isUser
                  ? Text('P', style: AppTypography.labelMono)
                  : Icon(
                      isSystem ? Icons.check_rounded : Icons.auto_awesome,
                      size: 13,
                      color:
                          isSystem ? AppColors.statusDone : AppColors.accent,
                    ),
            ),
            const SizedBox(width: 8),
            Text(
              isUser ? 'คุณ' : (isSystem ? 'ระบบ' : 'Relay AI'),
              style: AppTypography.titleMedium.copyWith(fontSize: 13),
            ),
            if (message.actionTag != null) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  message.actionTag!,
                  style: AppTypography.labelMono.copyWith(fontSize: 10),
                ),
              ),
            ],
            const Spacer(),
            Text(timeStr, style: AppTypography.labelMono),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(left: 30),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isUser ? AppColors.surface : AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _MarkdownRichText(text: message.text),
              if (onConvertToTask != null) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: InkWell(
                    onTap: onConvertToTask,
                    borderRadius: BorderRadius.circular(5),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceSubtle,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        '+ แปลงเป็น Task',
                        style: AppTypography.labelMono,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MarkdownRichText extends StatelessWidget {
  const _MarkdownRichText({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final baseStyle = AppTypography.bodyMedium.copyWith(
      color: AppColors.inkPrimary,
    );
    final boldStyle = baseStyle.copyWith(
      fontWeight: FontWeight.w700,
      color: Colors.white,
    );
    final codeStyle = AppTypography.labelMono.copyWith(
      fontSize: 12.5,
      color: AppColors.accent,
      backgroundColor: AppColors.surfaceSubtle,
    );

    final pattern = RegExp(r'\*\*(.+?)\*\*|`([^`]+)`');
    final spans = <InlineSpan>[];
    int cursor = 0;

    for (final match in pattern.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start)));
      }
      if (match.group(1) != null) {
        spans.add(TextSpan(text: match.group(1), style: boldStyle));
      } else if (match.group(2) != null) {
        spans.add(TextSpan(text: ' ${match.group(2)} ', style: codeStyle));
      }
      cursor = match.end;
    }
    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor)));
    }

    return SelectableText.rich(
      TextSpan(style: baseStyle, children: spans),
    );
  }
}

class _SlashChip extends StatelessWidget {
  const _SlashChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(5),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: AppColors.border),
        ),
        child: Text(label, style: AppTypography.labelMono),
      ),
    );
  }
}

class _IssuesBoardTab extends ConsumerWidget {
  const _IssuesBoardTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasks = ref.watch(relayTasksProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text('งาน & โน้ตของคุณ', style: AppTypography.headlineMedium),
            const Spacer(),
            Text(
              '${tasks.length} รายการ',
              style: AppTypography.labelMono,
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'แตะที่จุดสถานะด้านหน้าเพื่อสลับ Todo → กำลังทำ → เสร็จแล้ว',
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: 14),
        if (tasks.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(32),
              child: Text('ยังไม่มีงาน ลองพิมพ์ /task ในแท็บคำสั่ง'),
            ),
          )
        else
          ...tasks.map(
            (task) => Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              decoration: BoxDecoration(
                color: AppColors.surfaceElevated,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () => ref
                        .read(relayTasksProvider.notifier)
                        .cycleStatus(task.id),
                    borderRadius: BorderRadius.circular(12),
                    child: Padding(
                      padding: const EdgeInsets.all(4),
                      child: Icon(
                        task.status.icon,
                        size: 18,
                        color: task.status.color,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(task.id, style: AppTypography.labelMono),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      task.title,
                      style: AppTypography.bodyMedium.copyWith(
                        color: task.status == RelayTaskStatus.done
                            ? AppColors.inkMuted
                            : AppColors.inkPrimary,
                        decoration: task.status == RelayTaskStatus.done
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceSubtle,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Text(
                      task.channelId,
                      style: AppTypography.labelMono.copyWith(fontSize: 10),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _ConnectionsTab extends ConsumerStatefulWidget {
  const _ConnectionsTab();

  @override
  ConsumerState<_ConnectionsTab> createState() => _ConnectionsTabState();
}

class _ConnectionsTabState extends ConsumerState<_ConnectionsTab> {
  late final TextEditingController _urlController;
  late final TextEditingController _tokenController;
  String? _pingResult;
  bool _pinging = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(relaySettingsProvider);
    _urlController = TextEditingController(text: settings.n8nWebhookUrl);
    _tokenController = TextEditingController(text: settings.relayToken);
  }

  @override
  void dispose() {
    _urlController.dispose();
    _tokenController.dispose();
    super.dispose();
  }

  Future<void> _saveAndPing() async {
    final current = ref.read(relaySettingsProvider);
    final updated = current.copyWith(
      n8nWebhookUrl: _urlController.text.trim(),
      relayToken: _tokenController.text.trim(),
    );
    await ref.read(relaySettingsProvider.notifier).updateSettings(updated);
    setState(() {
      _pinging = true;
      _pingResult = null;
    });
    final ok = await ref
        .read(n8nRelayServiceProvider)
        .pingWebhookBase(updated.n8nWebhookUrl);
    if (!mounted) return;
    setState(() {
      _pinging = false;
      _pingResult = ok
          ? 'เชื่อมต่อ n8n สำเร็จ (HTTP 200)'
          : 'ยังไม่พบ n8n ที่ URL นี้ (เช็ก IP ของ Mac หรือเปิด Tailscale)';
    });
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(relaySettingsProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('การเชื่อมต่อ n8n & Ollama', style: AppTypography.headlineMedium),
        const SizedBox(height: 4),
        const Text(
          'ใช้ IP เครื่อง Mac ใน Wi-Fi เดียวกัน หรือ IP ของ Tailscale เมื่ออยู่นอกบ้าน',
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: 16),
        const Text('n8n Webhook URL', style: AppTypography.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SlashChip(
              label: 'USB (127.0.0.1)',
              onTap: () => setState(() {
                _urlController.text =
                    'http://127.0.0.1:5678/webhook/command-chat';
              }),
            ),
            _SlashChip(
              label: 'Tailscale (100.123.67.55)',
              onTap: () => setState(() {
                _urlController.text =
                    'http://100.123.67.55:5678/webhook/command-chat';
              }),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _urlController,
          style: AppTypography.bodyMedium.copyWith(color: AppColors.inkPrimary),
          decoration: InputDecoration(
            filled: true,
            fillColor: AppColors.surfaceElevated,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Relay Security Token (X-Relay-Token)', style: AppTypography.titleMedium),
        const SizedBox(height: 8),
        TextField(
          controller: _tokenController,
          style: AppTypography.labelMono.copyWith(color: AppColors.inkPrimary),
          decoration: InputDecoration(
            hintText: 'relay-sec-...',
            filled: true,
            fillColor: AppColors.surfaceElevated,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: AppColors.border),
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('โมเดล Ollama เริ่มต้น', style: AppTypography.titleMedium),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: ['gemma3:4b', 'qwen2.5:7b', 'qwen3:14b'].map((model) {
            final selected = settings.ollamaModel == model;
            return ChoiceChip(
              selected: selected,
              selectedColor: AppColors.accentSoft,
              backgroundColor: AppColors.surfaceElevated,
              side: BorderSide(
                color: selected ? AppColors.accent : AppColors.border,
              ),
              label: Text(model, style: AppTypography.labelMono),
              onSelected: (_) => ref
                  .read(relaySettingsProvider.notifier)
                  .updateSettings(settings.copyWith(ollamaModel: model)),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: _pinging ? null : _saveAndPing,
          icon: _pinging
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.network_check_rounded, size: 18),
          label: const Text('บันทึกและทดสอบการเชื่อมต่อ'),
        ),
        if (_pingResult != null) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(_pingResult!, style: AppTypography.bodySmall),
          ),
        ],
      ],
    );
  }
}
