import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final activeChannel = ref.watch(activeChannelProvider);
    final settings = ref.watch(relaySettingsProvider);

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawerEdgeDragWidth: 72,
      drawer: _RelaySidebar(
        activeTabIndex: _tabIndex,
        activeChannelId: activeChannel,
        onSelectTab: (index) {
          setState(() => _tabIndex = index);
          Navigator.of(context).pop();
        },
        onSelectChannel: (channelId) {
          ref.read(activeChannelProvider.notifier).state = channelId;
          setState(() => _tabIndex = 0);
          Navigator.of(context).pop();
        },
      ),
      appBar: AppBar(
        backgroundColor: AppColors.background,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: InkWell(
          onTap: () => _scaffoldKey.currentState?.openDrawer(),
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(
                  'assets/images/relay_logo.png',
                  width: 34,
                  height: 34,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 10),
                const Text('Relay', style: AppTypography.headlineMedium),
              ],
            ),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.surfaceElevated,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.circle, size: 7, color: AppColors.statusDone),
                const SizedBox(width: 6),
                Text(settings.ollamaModel, style: AppTypography.labelMono),
              ],
            ),
          ),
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
    );
  }
}

class _RelaySidebar extends StatelessWidget {
  const _RelaySidebar({
    required this.activeTabIndex,
    required this.activeChannelId,
    required this.onSelectTab,
    required this.onSelectChannel,
  });

  final int activeTabIndex;
  final String activeChannelId;
  final ValueChanged<int> onSelectTab;
  final ValueChanged<String> onSelectChannel;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 280,
      backgroundColor: const Color(0xFF0C0D10),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.zero,
        side: BorderSide(color: AppColors.borderSubtle),
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
              child: Row(
                children: [
                  Image.asset(
                    'assets/images/relay_logo.png',
                    width: 32,
                    height: 32,
                    fit: BoxFit.contain,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Relay', style: AppTypography.headlineMedium),
                        Text(
                          'Personal AI Workspace',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.labelMono.copyWith(
                            fontSize: 10,
                            color: AppColors.inkDim,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                'WORKSPACE',
                style: AppTypography.labelMono.copyWith(
                  fontSize: 10,
                  letterSpacing: 1.1,
                  color: AppColors.inkDim,
                ),
              ),
            ),
            const SizedBox(height: 6),
            _SidebarNavItem(
              icon: Icons.terminal_rounded,
              label: 'คำสั่ง',
              selected: activeTabIndex == 0,
              onTap: () => onSelectTab(0),
            ),
            _SidebarNavItem(
              icon: Icons.check_circle_outline_rounded,
              label: 'งาน & โน้ต',
              selected: activeTabIndex == 1,
              onTap: () => onSelectTab(1),
            ),
            _SidebarNavItem(
              icon: Icons.hub_outlined,
              label: 'เชื่อมต่อ',
              selected: activeTabIndex == 2,
              onTap: () => onSelectTab(2),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 14),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18),
              child: Text(
                'CHANNELS',
                style: AppTypography.labelMono.copyWith(
                  fontSize: 10,
                  letterSpacing: 1.1,
                  color: AppColors.inkDim,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: RelayChannel.defaults.map((ch) {
                  final selected =
                      activeTabIndex == 0 && ch.id == activeChannelId;
                  return _SidebarNavItem(
                    icon: Icons.tag_rounded,
                    label: ch.name,
                    subtitle: ch.descriptionTh,
                    selected: selected,
                    onTap: () => onSelectChannel(ch.id),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? AppColors.accentSoft : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected
                  ? AppColors.accent.withValues(alpha: 0.45)
                  : Colors.transparent,
              width: 0.8,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                size: 16,
                color: selected ? AppColors.accent : AppColors.inkMuted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: AppTypography.bodyMedium.copyWith(
                        fontSize: 13.5,
                        fontWeight:
                            selected ? FontWeight.w600 : FontWeight.w400,
                        color: selected
                            ? AppColors.inkPrimary
                            : AppColors.inkSecondary,
                      ),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodySmall.copyWith(fontSize: 11),
                      ),
                  ],
                ),
              ),
            ],
          ),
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

class _SlashSpec {
  final String command;
  final String fillText;
  final String description;
  final IconData icon;
  final List<String> keywords;
  final bool immediate;

  const _SlashSpec({
    required this.command,
    required this.fillText,
    required this.description,
    required this.icon,
    this.keywords = const [],
    this.immediate = false,
  });

  bool matches(String query) {
    final q = query.replaceFirst('/', '').trim().toLowerCase();
    if (q.isEmpty) return true;
    return command.toLowerCase().contains(q) ||
        description.toLowerCase().contains(q) ||
        keywords.any((k) => k.contains(q));
  }

  static const List<_SlashSpec> all = [
    _SlashSpec(
      command: '/cal',
      fillText: '/cal ',
      description: 'บันทึก แก้ไข ลบ หรือเช็กตาราง Google Calendar',
      icon: Icons.calendar_today_rounded,
      keywords: ['นัด', 'ปฏิทิน', 'เวลา', 'schedule', 'calendar'],
    ),
    _SlashSpec(
      command: '/cal เช็ก',
      fillText: '/cal พรุ่งนี้มีงานไรบ้าง',
      description: 'ส่งดูตารางนัดพรุ่งนี้ใน Google Calendar ทันที',
      icon: Icons.event_note_rounded,
      keywords: ['เช็ก', 'ดูตาราง', 'ว่าง', 'พรุ่งนี้', 'วันนี้'],
      immediate: true,
    ),
    _SlashSpec(
      command: '/cal แก้',
      fillText: '/cal แก้ไขงาน ... วันที่ ... เป็นเวลา ...',
      description: 'เติมโครงคำสั่งแก้ไขเวลาหรือชื่องานในปฏิทิน',
      icon: Icons.edit_calendar_rounded,
      keywords: ['แก้', 'เลื่อน', 'เปลี่ยน'],
    ),
    _SlashSpec(
      command: '/cal ลบ',
      fillText: '/cal ลบนัด ... วันที่ ...',
      description: 'เติมโครงคำสั่งลบนัดหมายออกจากปฏิทิน',
      icon: Icons.event_busy_rounded,
      keywords: ['ลบ', 'ยกเลิก'],
    ),
    _SlashSpec(
      command: '/gh',
      fillText: '/gh ',
      description: 'สั่งงาน GitHub Repo (ดู Issue, Commit, คอมเมนต์, ปิด Issue)',
      icon: Icons.code_rounded,
      keywords: ['github', 'repo', 'issue', 'commit', 'คอมเมนต์'],
    ),
    _SlashSpec(
      command: '/gh commits',
      fillText: '/gh ดู commit ล่าสุด',
      description: 'ดึงรายการ 5 commit ล่าสุดจาก repo relay ทันที',
      icon: Icons.commit_rounded,
      keywords: ['github', 'commit', 'git'],
      immediate: true,
    ),
    _SlashSpec(
      command: '/task',
      fillText: '/task ',
      description: 'เพิ่มงานใหม่ลงบอร์ด งาน & โน้ต',
      icon: Icons.check_circle_outline_rounded,
      keywords: ['งาน', 'todo', 'task'],
    ),
    _SlashSpec(
      command: '/note',
      fillText: '/note ',
      description: 'จดโน้ตหรือรายจ่ายด่วนเก็บไว้ในระบบ',
      icon: Icons.sticky_note_2_outlined,
      keywords: ['จด', 'บันทึก', 'รายจ่าย', 'note'],
    ),
    _SlashSpec(
      command: '/notes',
      fillText: '/notes',
      description: 'ดูรายการโน้ตทั้งหมดที่บันทึกไว้',
      icon: Icons.format_list_bulleted_rounded,
      keywords: ['ดูโน้ต', 'บันทึก', 'notes'],
      immediate: true,
    ),
    _SlashSpec(
      command: '/delnote',
      fillText: '/delnote ',
      description: 'ลบโน้ตด้วยลำดับเลขหรือคำค้นหา',
      icon: Icons.delete_outline_rounded,
      keywords: ['ลบโน้ต', 'delnote'],
    ),
  ];
}

class _CommandChatTabState extends ConsumerState<_CommandChatTab> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  int _lastMessageCount = 0;
  String _slashQuery = '';
  bool _hasText = false;
  bool _isRewriting = false;

  @override
  void initState() {
    super.initState();
    _inputController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    final text = _inputController.text;
    final nextHasText = text.trim().isNotEmpty;
    final nextQuery = (text.startsWith('/') && !text.contains(' '))
        ? text.toLowerCase()
        : '';
    if (nextQuery != _slashQuery || nextHasText != _hasText) {
      setState(() {
        _slashQuery = nextQuery;
        _hasText = nextHasText;
      });
    }
  }

  @override
  void dispose() {
    _inputController.removeListener(_onInputChanged);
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

  Future<void> _rewriteDraft() async {
    final draft = _inputController.text.trim();
    if (draft.isEmpty || _isRewriting) return;
    setState(() => _isRewriting = true);
    try {
      final settings = ref.read(relaySettingsProvider);
      final rewritten = await ref.read(n8nRelayServiceProvider).rewriteCommand(
            webhookUrl: settings.n8nWebhookUrl,
            draft: draft,
            model: settings.ollamaModel,
            relayToken: settings.relayToken,
          );
      if (!mounted) return;
      _inputController.text = rewritten;
      _inputController.selection = TextSelection.fromPosition(
        TextPosition(offset: _inputController.text.length),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('เกลาคำไม่สำเร็จ: $e')),
      );
    } finally {
      if (mounted) setState(() => _isRewriting = false);
    }
  }

  void _applySlash(_SlashSpec spec) {
    if (spec.immediate) {
      _inputController.clear();
      ref.read(relayMessagesProvider.notifier).sendMessage(spec.fillText);
      return;
    }
    _inputController.text = spec.fillText;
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

    final matchingSlash = _slashQuery.isEmpty
        ? const <_SlashSpec>[]
        : _SlashSpec.all.where((s) => s.matches(_slashQuery)).toList();

    return Column(
      children: [
        // Message Feed (Linear flat document rows)
        Expanded(
          child: messages.isEmpty
              ? Center(
                  child: Text(
                    'ยังไม่มีข้อความใน # $activeChannel\nพิมพ์ข้อความหรือพิมพ์ / เพื่อดูคำสั่งได้เลย',
                    textAlign: TextAlign.center,
                    style: AppTypography.bodySmall,
                  ),
                )
              : ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: messages.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final msg = messages[index];
                    return _RelayMessageRow(
                      message: msg,
                      onConvertToTask: msg.sender == RelaySender.assistant
                          ? () {
                              ref
                                  .read(relayTasksProvider.notifier)
                                  .addTask(msg.text, channelId: activeChannel);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('เพิ่มเข้า "งาน & โน้ต" แล้ว'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            }
                          : null,
                    );
                  },
                ),
        ),

        if (isSending)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
            decoration: const BoxDecoration(
              color: AppColors.surface,
              border: Border(top: BorderSide(color: AppColors.borderSubtle)),
            ),
            child: Row(
              children: [
                const SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.6,
                    color: AppColors.accent,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Relay AI กำลังประมวลผล...',
                  style: AppTypography.labelMono.copyWith(
                    color: AppColors.inkSecondary,
                  ),
                ),
              ],
            ),
          ),

        // Floating Slash Command Palette when typing '/'
        if (matchingSlash.isNotEmpty)
          Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 8),
            padding: const EdgeInsets.all(1),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.accent.withValues(alpha: 0.55),
                  AppColors.border,
                  AppColors.accent.withValues(alpha: 0.18),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.accent.withValues(alpha: 0.12),
                  blurRadius: 18,
                  spreadRadius: -4,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Container(
              constraints: const BoxConstraints(maxHeight: 230),
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF131419),
                borderRadius: BorderRadius.circular(10),
              ),
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: matchingSlash.map((spec) {
                  return InkWell(
                    onTap: () => _applySlash(spec),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      child: Row(
                        children: [
                          Icon(spec.icon, size: 15, color: AppColors.accent),
                          const SizedBox(width: 10),
                          SizedBox(
                            width: 86,
                            child: Text(
                              spec.command,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.labelMono.copyWith(
                                color: AppColors.inkPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              spec.description,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTypography.bodySmall.copyWith(
                                fontSize: 12,
                                color: AppColors.inkMuted,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

        // Minimal Bottom Composer (Input + Send only)
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
            child: Container(
              padding: const EdgeInsets.all(1),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.accent.withValues(alpha: 0.48),
                    AppColors.border,
                    AppColors.accent.withValues(alpha: 0.16),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.accent.withValues(alpha: 0.10),
                    blurRadius: 16,
                    spreadRadius: -4,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(10),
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
                          hintText: 'พิมพ์คำสั่ง (พิมพ์ / เพื่อดูตัวเลือก) หรือถาม AI...',
                          hintStyle: AppTypography.bodySmall,
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onSubmitted: (_) => _send(),
                      ),
                    ),
                    if (_hasText)
                      IconButton(
                        tooltip: 'เกลาคำสั่งด้วย AI',
                        onPressed:
                            (isSending || _isRewriting) ? null : _rewriteDraft,
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.surfaceSubtle,
                          foregroundColor: AppColors.inkSecondary,
                          minimumSize: const Size(34, 34),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                            side: const BorderSide(
                              color: AppColors.border,
                              width: 0.8,
                            ),
                          ),
                        ),
                        icon: _isRewriting
                            ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 1.5,
                                  color: AppColors.accent,
                                ),
                              )
                            : const Icon(Icons.auto_awesome, size: 16),
                      ),
                    if (_hasText) const SizedBox(width: 6),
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
            ),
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
      crossAxisAlignment:
          isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
            left: isUser ? 44 : 0,
            right: isUser ? 0 : 8,
          ),
          child: Row(
            children: [
              if (!isUser) ...[
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isSystem
                          ? [
                              AppColors.statusDone.withValues(alpha: 0.25),
                              AppColors.surfaceElevated,
                            ]
                          : [
                              AppColors.accent.withValues(alpha: 0.35),
                              AppColors.surfaceElevated,
                            ],
                    ),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isSystem
                          ? AppColors.statusDone.withValues(alpha: 0.45)
                          : AppColors.accent.withValues(alpha: 0.45),
                      width: 0.8,
                    ),
                  ),
                  child: Icon(
                    isSystem ? Icons.check_rounded : Icons.auto_awesome,
                    size: 13,
                    color: isSystem ? AppColors.statusDone : AppColors.accent,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Text(
                isUser ? 'คุณ' : (isSystem ? 'ระบบ' : 'Relay AI'),
                style: AppTypography.titleMedium.copyWith(
                  fontSize: 12.5,
                  color: isUser ? AppColors.inkSecondary : AppColors.inkPrimary,
                ),
              ),
              if (message.actionTag != null) ...[
                const SizedBox(width: 8),
                _ActionBadge(tag: message.actionTag!),
              ],
              const Spacer(),
              Text(timeStr, style: AppTypography.labelMono),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          margin: EdgeInsets.only(
            left: isUser ? 44 : 26,
            right: isUser ? 0 : 8,
          ),
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isUser
                  ? [
                      const Color(0xFF4B4E5C).withValues(alpha: 0.65),
                      AppColors.borderSubtle,
                      const Color(0xFF2B2D36).withValues(alpha: 0.35),
                    ]
                  : isSystem
                      ? [
                          AppColors.statusDone.withValues(alpha: 0.48),
                          AppColors.borderSubtle,
                          AppColors.statusDone.withValues(alpha: 0.14),
                        ]
                      : [
                          const Color(0xFF838DF0).withValues(alpha: 0.55),
                          const Color(0xFF2D2F3A),
                          AppColors.accent.withValues(alpha: 0.22),
                        ],
            ),
            boxShadow: isUser
                ? null
                : [
                    BoxShadow(
                      color: (isSystem ? AppColors.statusDone : AppColors.accent)
                          .withValues(alpha: 0.09),
                      blurRadius: 18,
                      spreadRadius: -5,
                      offset: const Offset(0, 6),
                    ),
                  ],
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(13, 11, 13, 11),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isUser
                    ? const [Color(0xFF131418), Color(0xFF0E0F12)]
                    : const [Color(0xFF17181E), Color(0xFF111216)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _MarkdownRichText(text: message.text),
                if (!isUser && !isSystem) ...[
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      if (message.diffData != null) ...[
                        InkWell(
                          onTap: () => showModalBottomSheet<void>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (_) =>
                                _CommitDiffSheet(diff: message.diffData!),
                          ),
                          borderRadius: BorderRadius.circular(5),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.statusDoneBg,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color:
                                    AppColors.statusDone.withValues(alpha: 0.45),
                                width: 0.8,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.difference_outlined,
                                    size: 11, color: AppColors.statusDone),
                                const SizedBox(width: 4),
                                Text(
                                  'ดู Diff (${message.diffData!.files.length})',
                                  style: AppTypography.labelMono.copyWith(
                                    fontSize: 10,
                                    color: AppColors.statusDone,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      InkWell(
                        onTap: () {
                          Clipboard.setData(ClipboardData(text: message.text));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('คัดลอกข้อความแล้ว'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        borderRadius: BorderRadius.circular(5),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceSubtle.withValues(alpha: 0.7),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: AppColors.borderSubtle,
                              width: 0.8,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.copy_rounded,
                                  size: 11, color: AppColors.inkMuted),
                              const SizedBox(width: 4),
                              Text(
                                'คัดลอก',
                                style: AppTypography.labelMono
                                    .copyWith(fontSize: 10),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (onConvertToTask != null) ...[
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: onConvertToTask,
                          borderRadius: BorderRadius.circular(5),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.accentSoft,
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.4),
                                width: 0.8,
                              ),
                            ),
                            child: Text(
                              '+ แปลงเป็น Task',
                              style: AppTypography.labelMono.copyWith(
                                fontSize: 10,
                                color: AppColors.inkPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CommitDiffSheet extends ConsumerStatefulWidget {
  const _CommitDiffSheet({required this.diff});

  final CommitDiffData diff;

  @override
  ConsumerState<_CommitDiffSheet> createState() => _CommitDiffSheetState();
}

class _CommitDiffSheetState extends ConsumerState<_CommitDiffSheet> {
  String? _aiResult;
  String? _aiTitle;
  bool _loadingAi = false;
  bool _showCommentBox = false;
  bool _sendingComment = false;
  final TextEditingController _commentController = TextEditingController();

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _runDiffAi(String mode, String title) async {
    if (_loadingAi) return;
    setState(() {
      _loadingAi = true;
      _aiTitle = title;
      _aiResult = null;
    });
    try {
      final settings = ref.read(relaySettingsProvider);
      final out = await ref.read(n8nRelayServiceProvider).analyzeDiff(
            webhookUrl: settings.n8nWebhookUrl,
            mode: mode,
            diff: widget.diff,
            model: settings.ollamaModel,
            relayToken: settings.relayToken,
          );
      if (!mounted) return;
      setState(() => _aiResult = out);
    } catch (e) {
      if (!mounted) return;
      setState(() => _aiResult = 'ไม่สามารถวิเคราะห์ Diff ได้: $e');
    } finally {
      if (mounted) setState(() => _loadingAi = false);
    }
  }

  Future<void> _submitComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty || _sendingComment) return;
    setState(() => _sendingComment = true);
    try {
      final settings = ref.read(relaySettingsProvider);
      final reply = await ref.read(n8nRelayServiceProvider).commentCommit(
            webhookUrl: settings.n8nWebhookUrl,
            repo: widget.diff.repo,
            sha: widget.diff.sha,
            comment: text,
            model: settings.ollamaModel,
            relayToken: settings.relayToken,
          );
      if (!mounted) return;
      _commentController.clear();
      setState(() {
        _showCommentBox = false;
        _aiTitle = 'ผลคอมเมนต์ GitHub';
        _aiResult = reply;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ส่งคอมเมนต์ไม่สำเร็จ: $e')),
      );
    } finally {
      if (mounted) setState(() => _sendingComment = false);
    }
  }

  void _addTask(String title) {
    final activeChannel = ref.read(activeChannelProvider);
    ref.read(relayTasksProvider.notifier).addTask(title, channelId: activeChannel);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('เพิ่มเข้า "งาน & โน้ต" แล้ว'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final diff = widget.diff;
    return DraggableScrollableSheet(
      initialChildSize: 0.86,
      minChildSize: 0.5,
      maxChildSize: 0.96,
      builder: (context, scrollController) {
        return Container(
          padding: const EdgeInsets.only(top: 1),
          decoration: BoxDecoration(
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(16)),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.topRight,
              colors: [
                AppColors.accent.withValues(alpha: 0.55),
                AppColors.border,
                AppColors.statusDone.withValues(alpha: 0.35),
              ],
            ),
          ),
          child: Container(
            decoration: const BoxDecoration(
              color: Color(0xFF0B0C0F),
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 10, bottom: 8),
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 12, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 7, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentSoft,
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: AppColors.accent
                                          .withValues(alpha: 0.45),
                                      width: 0.8,
                                    ),
                                  ),
                                  child: Text(
                                    diff.shortSha,
                                    style: AppTypography.labelMono.copyWith(
                                      color: AppColors.inkPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    diff.repo,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.labelMono,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              diff.message,
                              style: AppTypography.titleMedium.copyWith(
                                fontSize: 14,
                                color: AppColors.inkPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Text(
                                  '${diff.files.length} ไฟล์',
                                  style: AppTypography.labelMono,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  '+${diff.additions}',
                                  style: AppTypography.labelMono.copyWith(
                                    color: const Color(0xFF4ADE80),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '-${diff.deletions}',
                                  style: AppTypography.labelMono.copyWith(
                                    color: const Color(0xFFF87171),
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded,
                            size: 20, color: AppColors.inkMuted),
                      ),
                    ],
                  ),
                ),
                // 4 Linear Diff Action Buttons
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      _DiffActionPill(
                        icon: Icons.auto_awesome,
                        label: 'AI รีวิว Diff',
                        accented: true,
                        onTap: () => _runDiffAi('diff_review', 'AI รีวิว Diff'),
                      ),
                      const SizedBox(width: 8),
                      _DiffActionPill(
                        icon: Icons.notes_rounded,
                        label: 'Changelog',
                        onTap: () =>
                            _runDiffAi('diff_changelog', 'Changelog สรุปงาน'),
                      ),
                      const SizedBox(width: 8),
                      _DiffActionPill(
                        icon: Icons.check_circle_outline_rounded,
                        label: '+ Task',
                        onTap: () => _addTask(
                            'ตรวจ Commit ${diff.shortSha}: ${diff.message}'),
                      ),
                      const SizedBox(width: 8),
                      _DiffActionPill(
                        icon: Icons.chat_bubble_outline_rounded,
                        label: 'คอมเมนต์',
                        onTap: () => setState(
                            () => _showCommentBox = !_showCommentBox),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (_showCommentBox)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(12, 4, 6, 4),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceElevated,
                        borderRadius: BorderRadius.circular(9),
                        border: Border.all(
                            color: AppColors.accent.withValues(alpha: 0.45)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _commentController,
                              style: AppTypography.bodySmall.copyWith(
                                  color: AppColors.inkPrimary, fontSize: 13),
                              decoration: InputDecoration(
                                hintText:
                                    'คอมเมนต์ลง ${diff.shortSha} บน GitHub...',
                                hintStyle: AppTypography.bodySmall,
                                border: InputBorder.none,
                                isDense: true,
                              ),
                              onSubmitted: (_) => _submitComment(),
                            ),
                          ),
                          IconButton(
                            onPressed:
                                _sendingComment ? null : _submitComment,
                            icon: _sendingComment
                                ? const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 1.5),
                                  )
                                : const Icon(Icons.send_rounded,
                                    size: 16, color: AppColors.accent),
                          ),
                        ],
                      ),
                    ),
                  ),
                const Divider(height: 1),
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
                    children: [
                      if (_loadingAi)
                        Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF14151C),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.4)),
                          ),
                          child: Row(
                            children: [
                              const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                    strokeWidth: 1.6, color: AppColors.accent),
                              ),
                              const SizedBox(width: 10),
                              Text('กำลังวิเคราะห์ Diff ด้วย AI...',
                                  style: AppTypography.labelMono),
                            ],
                          ),
                        ),
                      if (_aiResult != null)
                        Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF14151C),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                                color: AppColors.accent.withValues(alpha: 0.45)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(_aiTitle ?? 'ผลวิเคราะห์',
                                      style: AppTypography.labelMono.copyWith(
                                          color: AppColors.accent,
                                          fontWeight: FontWeight.w600)),
                                  const Spacer(),
                                  InkWell(
                                    onTap: () {
                                      Clipboard.setData(
                                          ClipboardData(text: _aiResult!));
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(const SnackBar(
                                        content: Text('คัดลอกแล้ว'),
                                        duration: Duration(seconds: 1),
                                      ));
                                    },
                                    child: Text('คัดลอก',
                                        style: AppTypography.labelMono),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              _MarkdownRichText(text: _aiResult!),
                            ],
                          ),
                        ),
                      ...diff.files.map((file) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _CommitFileDiffCard(
                              file: file,
                              onAddTask: () => _addTask(
                                  'เช็กไฟล์ ${file.filename} (${diff.shortSha})'),
                            ),
                          )),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DiffActionPill extends StatelessWidget {
  const _DiffActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
    this.accented = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool accented;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(7),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: accented ? AppColors.accentSoft : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: accented
                ? AppColors.accent.withValues(alpha: 0.5)
                : AppColors.border,
            width: 0.8,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon,
                size: 13,
                color: accented ? AppColors.accent : AppColors.inkSecondary),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTypography.labelMono.copyWith(
                fontSize: 11,
                color: AppColors.inkPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CommitFileDiffCard extends StatelessWidget {
  const _CommitFileDiffCard({required this.file, this.onAddTask});

  final CommitFileDiff file;
  final VoidCallback? onAddTask;

  @override
  Widget build(BuildContext context) {
    final lines = file.patch.isEmpty
        ? const <String>[]
        : file.patch.split('\n');

    return Container(
      padding: const EdgeInsets.all(1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.border,
            AppColors.borderSubtle,
          ],
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF101116),
          borderRadius: BorderRadius.circular(9),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: const BoxDecoration(
                color: Color(0xFF16181F),
                borderRadius: BorderRadius.vertical(top: Radius.circular(9)),
                border: Border(bottom: BorderSide(color: AppColors.borderSubtle)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      file.filename,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.labelMono.copyWith(
                        fontSize: 11.5,
                        color: AppColors.inkPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '+${file.additions}',
                    style: AppTypography.labelMono.copyWith(
                      fontSize: 10.5,
                      color: const Color(0xFF4ADE80),
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '-${file.deletions}',
                    style: AppTypography.labelMono.copyWith(
                      fontSize: 10.5,
                      color: const Color(0xFFF87171),
                    ),
                  ),
                  if (onAddTask != null) ...[
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: onAddTask,
                      child: const Icon(Icons.add_task_rounded,
                          size: 14, color: AppColors.inkMuted),
                    ),
                  ],
                ],
              ),
            ),
            if (lines.isEmpty)
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'ไม่มีข้อมูล patch สำหรับไฟล์นี้ (${file.status})',
                  style: AppTypography.bodySmall,
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: lines.map((line) {
                    final isHunk = line.startsWith('@@');
                    final isAdd = !isHunk && line.startsWith('+');
                    final isDel = !isHunk && line.startsWith('-');

                    final Color bg = isHunk
                        ? const Color(0xFF151823)
                        : isAdd
                            ? const Color(0xFF12291C)
                            : isDel
                                ? const Color(0xFF2D1418)
                                : Colors.transparent;

                    final Color fg = isHunk
                        ? const Color(0xFF818CF8)
                        : isAdd
                            ? const Color(0xFF86EFAC)
                            : isDel
                                ? const Color(0xFFFCA5A5)
                                : AppColors.inkSecondary;

                    return Container(
                      constraints: const BoxConstraints(minWidth: 340),
                      color: bg,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 2.5),
                      child: Text(
                        line.isEmpty ? ' ' : line,
                        style: AppTypography.labelMono.copyWith(
                          fontSize: 11.5,
                          height: 1.45,
                          color: fg,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActionBadge extends StatelessWidget {
  const _ActionBadge({required this.tag});

  final String tag;

  @override
  Widget build(BuildContext context) {
    final (String label, Color tint, IconData icon) = switch (tag) {
      'google_calendar' => (
          'ปฏิทิน',
          AppColors.accent,
          Icons.calendar_today_rounded,
        ),
      'google_calendar_created' => (
          'เพิ่มนัดแล้ว',
          AppColors.statusDone,
          Icons.event_available_rounded,
        ),
      'google_calendar_updated' => (
          'แก้นัดแล้ว',
          const Color(0xFF818CF8),
          Icons.edit_calendar_rounded,
        ),
      'google_calendar_deleted' => (
          'ลบนัดแล้ว',
          AppColors.statusAlert,
          Icons.event_busy_rounded,
        ),
      'google_calendar_not_found' => (
          'ไม่พบนัด',
          AppColors.statusProgress,
          Icons.search_off_rounded,
        ),
      'saved_note' || 'list_notes' || 'deleted_note' => (
          'โน้ต',
          const Color(0xFF38BDF8),
          Icons.sticky_note_2_outlined,
        ),
      'github_issues' ||
      'github_commits' ||
      'github_commit_diff' ||
      'github_repos' ||
      'github_issue_created' ||
      'github_commented' ||
      'github_issue_closed' => (
          'GitHub',
          const Color(0xFFD0D6E0),
          Icons.code_rounded,
        ),
      'github_auth_required' || 'github_error' => (
          'GitHub',
          AppColors.statusProgress,
          Icons.code_rounded,
        ),
      'unauthorized' => (
          'Token ผิด',
          AppColors.statusAlert,
          Icons.lock_outline_rounded,
        ),
      'error' => (
          'ขัดข้อง',
          AppColors.statusAlert,
          Icons.error_outline_rounded,
        ),
      _ => (tag, AppColors.inkMuted, Icons.auto_awesome),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: tint.withValues(alpha: 0.38), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: tint),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.labelMono.copyWith(
              fontSize: 10,
              color: tint,
            ),
          ),
        ],
      ),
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

class _IssuesBoardTab extends ConsumerStatefulWidget {
  const _IssuesBoardTab();

  @override
  ConsumerState<_IssuesBoardTab> createState() => _IssuesBoardTabState();
}

class _IssuesBoardTabState extends ConsumerState<_IssuesBoardTab> {
  String _searchQuery = '';
  RelayTaskStatus? _statusFilter;
  bool _priorityHighOnly = false;
  bool _syncingGitHub = false;
  GitHubBoardData? _githubBoard;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _syncGitHub() async {
    if (_syncingGitHub) return;
    setState(() => _syncingGitHub = true);
    try {
      final settings = ref.read(relaySettingsProvider);
      final data = await ref.read(n8nRelayServiceProvider).fetchGitHubBoard(
            webhookUrl: settings.n8nWebhookUrl,
            model: settings.ollamaModel,
            relayToken: settings.relayToken,
          );
      if (!mounted) return;
      setState(() => _githubBoard = data);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ซิงก์ GitHub ไม่สำเร็จ: $e')),
      );
    } finally {
      if (mounted) setState(() => _syncingGitHub = false);
    }
  }

  void _openTaskDetail(RelayTask task) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _TaskDetailSheet(task: task),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allTasks = ref.watch(relayTasksProvider);
    final q = _searchQuery.trim().toLowerCase();
    final tasks = allTasks.where((t) {
      if (_statusFilter != null && t.status != _statusFilter) return false;
      if (_priorityHighOnly &&
          t.priority != RelayTaskPriority.urgent &&
          t.priority != RelayTaskPriority.high) {
        return false;
      }
      if (q.isNotEmpty) {
        final inTitle = t.title.toLowerCase().contains(q);
        final inId = t.id.toLowerCase().contains(q);
        final inTags = t.tags.any((tag) => tag.toLowerCase().contains(q));
        if (!inTitle && !inId && !inTags) return false;
      }
      return true;
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            const Text('Linear Issues Board',
                style: AppTypography.headlineMedium),
            const Spacer(),
            InkWell(
              onTap: _syncingGitHub ? null : _syncGitHub,
              borderRadius: BorderRadius.circular(7),
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.surfaceElevated,
                  borderRadius: BorderRadius.circular(7),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (_syncingGitHub)
                      const SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                            strokeWidth: 1.5, color: AppColors.accent),
                      )
                    else
                      const Icon(Icons.sync_rounded,
                          size: 13, color: AppColors.accent),
                    const SizedBox(width: 6),
                    Text('Sync GitHub',
                        style: AppTypography.labelMono.copyWith(
                            fontSize: 11, color: AppColors.inkPrimary)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          '${tasks.length} / ${allTasks.length} งาน — แตะที่งานเพื่อแก้ Priority / Tags',
          style: AppTypography.bodySmall,
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          decoration: BoxDecoration(
            color: AppColors.surfaceElevated,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.borderSubtle),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded,
                  size: 16, color: AppColors.inkMuted),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _searchQuery = v),
                  style: AppTypography.bodySmall
                      .copyWith(color: AppColors.inkPrimary, fontSize: 13),
                  decoration: const InputDecoration(
                    hintText: 'ค้นหางาน, รหัส REL-, หรือ #tag...',
                    hintStyle: AppTypography.bodySmall,
                    border: InputBorder.none,
                    isDense: true,
                  ),
                ),
              ),
              if (_searchQuery.isNotEmpty)
                InkWell(
                  onTap: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                  child: const Icon(Icons.close_rounded,
                      size: 15, color: AppColors.inkMuted),
                ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 30,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _FilterChipPill(
                label: 'ทั้งหมด',
                selected: _statusFilter == null && !_priorityHighOnly,
                onTap: () => setState(() {
                  _statusFilter = null;
                  _priorityHighOnly = false;
                }),
              ),
              const SizedBox(width: 6),
              _FilterChipPill(
                label: 'ด่วน/สูง',
                selected: _priorityHighOnly,
                onTap: () =>
                    setState(() => _priorityHighOnly = !_priorityHighOnly),
              ),
              const SizedBox(width: 6),
              ...RelayTaskStatus.values.map((st) => Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: _FilterChipPill(
                      label: st.labelTh,
                      selected: _statusFilter == st,
                      onTap: () => setState(() =>
                          _statusFilter = _statusFilter == st ? null : st),
                    ),
                  )),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (tasks.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(28),
              child: Text('ไม่พบงานที่ตรงกับตัวกรอง ลองพิมพ์ /task ในแชท'),
            ),
          )
        else
          ...tasks.map(
            (task) => InkWell(
              onTap: () => _openTaskDetail(task),
              borderRadius: BorderRadius.circular(9),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(1),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(9),
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      task.priority == RelayTaskPriority.urgent
                          ? AppColors.statusAlert.withValues(alpha: 0.45)
                          : AppColors.border,
                      AppColors.borderSubtle,
                    ],
                  ),
                ),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceElevated,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(task.priority.icon,
                              size: 14, color: task.priority.color),
                          const SizedBox(width: 6),
                          InkWell(
                            onTap: () => ref
                                .read(relayTasksProvider.notifier)
                                .cycleStatus(task.id),
                            borderRadius: BorderRadius.circular(12),
                            child: Padding(
                              padding: const EdgeInsets.all(3),
                              child: Icon(
                                task.status.icon,
                                size: 17,
                                color: task.status.color,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(task.id, style: AppTypography.labelMono),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              task.title,
                              style: AppTypography.bodyMedium.copyWith(
                                fontSize: 13.5,
                                color: task.status == RelayTaskStatus.done
                                    ? AppColors.inkMuted
                                    : AppColors.inkPrimary,
                                decoration: task.status == RelayTaskStatus.done
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (task.tags.isNotEmpty || task.channelId != 'general')
                        Padding(
                          padding: const EdgeInsets.only(left: 46, top: 6),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              ...task.tags.map((tag) => Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 6, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: AppColors.accentSoft,
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(
                                        color: AppColors.accent
                                            .withValues(alpha: 0.35),
                                        width: 0.7,
                                      ),
                                    ),
                                    child: Text(
                                      '#$tag',
                                      style: AppTypography.labelMono.copyWith(
                                          fontSize: 9.5,
                                          color: AppColors.inkSecondary),
                                    ),
                                  )),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: AppColors.surfaceSubtle,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                      color: AppColors.borderSubtle,
                                      width: 0.7),
                                ),
                                child: Text(
                                  task.channelId,
                                  style: AppTypography.labelMono
                                      .copyWith(fontSize: 9.5),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        if (_githubBoard != null) ...[
          const SizedBox(height: 18),
          const Divider(height: 1),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.code_rounded,
                  size: 16, color: AppColors.inkSecondary),
              const SizedBox(width: 8),
              Text(
                'GitHub: ${_githubBoard!.repo}',
                style: AppTypography.titleMedium.copyWith(fontSize: 13.5),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_githubBoard!.issues.isEmpty)
            Text('ไม่มี Open Issues ใน ${_githubBoard!.repo}',
                style: AppTypography.bodySmall)
          else
            ..._githubBoard!.issues.map((iss) => Container(
                  margin: const EdgeInsets.only(bottom: 6),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
                  decoration: BoxDecoration(
                    color: const Color(0xFF121318),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.borderSubtle),
                  ),
                  child: Row(
                    children: [
                      Text('#${iss.number}',
                          style: AppTypography.labelMono
                              .copyWith(color: AppColors.statusDone)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(iss.title,
                            style: AppTypography.bodySmall
                                .copyWith(color: AppColors.inkPrimary)),
                      ),
                      InkWell(
                        onTap: () {
                          ref.read(relayTasksProvider.notifier).addTask(
                                '[high] GH#${iss.number}: ${iss.title}',
                                tags: const ['github'],
                              );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('นำเข้าเป็น Task แล้ว'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accentSoft,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('+ Task',
                              style: AppTypography.labelMono.copyWith(
                                  fontSize: 10, color: AppColors.inkPrimary)),
                        ),
                      ),
                    ],
                  ),
                )),
          if (_githubBoard!.commits.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text('Commits ล่าสุด', style: AppTypography.labelMono),
            const SizedBox(height: 6),
            ..._githubBoard!.commits.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Row(
                    children: [
                      Text(c.sha,
                          style: AppTypography.labelMono
                              .copyWith(color: AppColors.accent)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          c.message,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.bodySmall,
                        ),
                      ),
                    ],
                  ),
                )),
          ],
        ],
      ],
    );
  }
}

class _FilterChipPill extends StatelessWidget {
  const _FilterChipPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? AppColors.accentSoft : AppColors.surfaceElevated,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(
            color: selected ? AppColors.accent : AppColors.borderSubtle,
            width: 0.8,
          ),
        ),
        child: Text(
          label,
          style: AppTypography.labelMono.copyWith(
            fontSize: 10.5,
            color: selected ? AppColors.inkPrimary : AppColors.inkMuted,
          ),
        ),
      ),
    );
  }
}

class _TaskDetailSheet extends ConsumerStatefulWidget {
  const _TaskDetailSheet({required this.task});

  final RelayTask task;

  @override
  ConsumerState<_TaskDetailSheet> createState() => _TaskDetailSheetState();
}

class _TaskDetailSheetState extends ConsumerState<_TaskDetailSheet> {
  late TextEditingController _titleController;
  late RelayTaskStatus _status;
  late RelayTaskPriority _priority;
  late List<String> _tags;

  static const _presetTags = ['feat', 'bug', 'ui', 'ops', 'n8n'];

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.task.title);
    _status = widget.task.status;
    _priority = widget.task.priority;
    _tags = [...widget.task.tags];
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final updated = widget.task.copyWith(
      title: _titleController.text.trim().isEmpty
          ? widget.task.title
          : _titleController.text.trim(),
      status: _status,
      priority: _priority,
      tags: _tags,
    );
    await ref.read(relayTasksProvider.notifier).updateTask(updated);
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 14, 16, MediaQuery.of(context).viewInsets.bottom + 20),
      decoration: const BoxDecoration(
        color: Color(0xFF101116),
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(widget.task.id,
                  style: AppTypography.labelMono
                      .copyWith(color: AppColors.accent)),
              const Spacer(),
              IconButton(
                tooltip: 'ลบงานนี้',
                onPressed: () async {
                  await ref
                      .read(relayTasksProvider.notifier)
                      .deleteTask(widget.task.id);
                  if (context.mounted) Navigator.of(context).pop();
                },
                icon: const Icon(Icons.delete_outline_rounded,
                    size: 19, color: AppColors.statusAlert),
              ),
            ],
          ),
          TextField(
            controller: _titleController,
            style: AppTypography.titleMedium.copyWith(color: AppColors.inkPrimary),
            decoration: const InputDecoration(
              border: InputBorder.none,
              hintText: 'ชื่องาน...',
            ),
          ),
          const SizedBox(height: 10),
          Text('สถานะ', style: AppTypography.labelMono),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: RelayTaskStatus.values
                .map((s) => ChoiceChip(
                      selected: _status == s,
                      selectedColor: AppColors.accentSoft,
                      backgroundColor: AppColors.surfaceElevated,
                      label: Text(s.labelTh, style: AppTypography.labelMono),
                      onSelected: (_) => setState(() => _status = s),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),
          Text('Priority', style: AppTypography.labelMono),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: RelayTaskPriority.values
                .map((p) => ChoiceChip(
                      selected: _priority == p,
                      selectedColor: p.color.withValues(alpha: 0.2),
                      backgroundColor: AppColors.surfaceElevated,
                      avatar: Icon(p.icon, size: 13, color: p.color),
                      label: Text(p.shortLabel, style: AppTypography.labelMono),
                      onSelected: (_) => setState(() => _priority = p),
                    ))
                .toList(),
          ),
          const SizedBox(height: 10),
          Text('Tags', style: AppTypography.labelMono),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: _presetTags.map((tag) {
              final has = _tags.contains(tag);
              return FilterChip(
                selected: has,
                selectedColor: AppColors.accentSoft,
                backgroundColor: AppColors.surfaceElevated,
                label: Text('#$tag', style: AppTypography.labelMono),
                onSelected: (v) => setState(() {
                  if (v) {
                    _tags = [..._tags, tag];
                  } else {
                    _tags = _tags.where((t) => t != tag).toList();
                  }
                }),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.accent,
                foregroundColor: Colors.white,
              ),
              child: const Text('บันทึกการเปลี่ยนแปลง'),
            ),
          ),
        ],
      ),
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
