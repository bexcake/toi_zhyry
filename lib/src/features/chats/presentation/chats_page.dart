import 'package:flutter/material.dart';

import '../../../app/di/app_scope.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../../domain/entities/app_entities.dart';

class ChatsPage extends StatefulWidget {
  const ChatsPage({super.key, required this.scope, this.initialPartnerId});

  final AppScope scope;
  final String? initialPartnerId;

  @override
  State<ChatsPage> createState() => _ChatsPageState();
}

class _ChatsPageState extends State<ChatsPage> {
  bool _loading = true;
  List<ChatPreview> _items = const [];

  bool get _asPartner =>
      widget.scope.session.profile?.role.toUpperCase() == 'PARTNER';

  @override
  void initState() {
    super.initState();
    _load(initialPartnerId: widget.initialPartnerId);
  }

  Future<void> _load({String? initialPartnerId}) async {
    setState(() => _loading = true);
    try {
      if (initialPartnerId != null && initialPartnerId.isNotEmpty) {
        final preview = await widget.scope.chatsUseCases.createOrGetChat(
          initialPartnerId,
        );
        if (!mounted) {
          return;
        }
        await _openRoom(preview);
      }
      final page = await widget.scope.chatsUseCases.getChats(
        asPartner: _asPartner,
      );
      if (!mounted) {
        return;
      }
      setState(() => _items = page.items);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _openRoom(ChatPreview chat) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChatRoomPage(scope: widget.scope, preview: chat),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Чаты')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 120),
          children: [
            const SectionTitle(
              title: 'Диалоги',
              subtitle: 'Общение с партнерами и клиентами',
            ),
            const SizedBox(height: 14),
            if (_loading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_items.isEmpty)
              const EmptyStateCard(
                icon: Icons.forum_outlined,
                title: 'Чатов пока нет',
                message:
                    'Начните диалог из карточки услуги, и он появится здесь.',
              )
            else
              ..._items.map(
                (chat) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Card(
                    child: ListTile(
                      onTap: () => _openRoom(chat),
                      leading: CircleAvatar(
                        backgroundColor: AppPalette.teal.withValues(
                          alpha: 0.12,
                        ),
                        child: Text(
                          (chat.partnerCompanyName.isNotEmpty
                                  ? chat.partnerCompanyName[0]
                                  : 'C')
                              .toUpperCase(),
                          style: const TextStyle(
                            color: AppPalette.teal,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      title: Text(
                        chat.partnerCompanyName.isNotEmpty
                            ? chat.partnerCompanyName
                            : chat.userFullName,
                      ),
                      subtitle: Text(
                        chat.lastMessageContent.isNotEmpty
                            ? chat.lastMessageContent
                            : 'Диалог готов к старту',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: chat.unreadCount > 0
                          ? CircleAvatar(
                              radius: 12,
                              backgroundColor: AppPalette.teal,
                              child: Text(
                                '${chat.unreadCount}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            )
                          : const Icon(Icons.chevron_right_rounded),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ChatRoomPage extends StatefulWidget {
  const ChatRoomPage({super.key, required this.scope, required this.preview});

  final AppScope scope;
  final ChatPreview preview;

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  final _messageController = TextEditingController();
  bool _loading = true;
  bool _sending = false;
  List<ChatMessage> _messages = const [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      await widget.scope.chatsUseCases.markAsRead(widget.preview.id);
      final page = await widget.scope.chatsUseCases.getMessages(
        widget.preview.id,
      );
      if (!mounted) {
        return;
      }
      setState(() => _messages = page.items.reversed.toList());
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _send() async {
    final text = _messageController.text.trim();
    if (text.isEmpty) {
      return;
    }
    setState(() => _sending = true);
    try {
      final message = await widget.scope.chatsUseCases.sendMessage(
        chatId: widget.preview.id,
        content: text,
      );
      if (!mounted) {
        return;
      }
      _messageController.clear();
      setState(() => _messages = [..._messages, message]);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = widget.scope.session.profile?.id ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.preview.partnerCompanyName.isNotEmpty
              ? widget.preview.partnerCompanyName
              : widget.preview.userFullName,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: EmptyStateCard(
                        icon: Icons.chat_bubble_outline_rounded,
                        title: 'Начните диалог',
                        message:
                            'Отправьте первое сообщение и продолжайте общение прямо в приложении.',
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final isMine = message.senderId == currentUserId;
                      return Align(
                        alignment: isMine
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          constraints: const BoxConstraints(maxWidth: 280),
                          decoration: BoxDecoration(
                            color: isMine ? AppPalette.teal : Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (!isMine)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 4),
                                  child: Text(
                                    message.senderFullName,
                                    style: Theme.of(context).textTheme.bodySmall
                                        ?.copyWith(
                                          color: Colors.black54,
                                          fontWeight: FontWeight.w700,
                                        ),
                                  ),
                                ),
                              Text(
                                message.content.isNotEmpty
                                    ? message.content
                                    : 'Сообщение без текста',
                                style: Theme.of(context).textTheme.bodyMedium
                                    ?.copyWith(
                                      color: isMine
                                          ? Colors.white
                                          : Colors.black87,
                                      height: 1.4,
                                    ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatDateTimeLabel(message.createdAt),
                                style: Theme.of(context).textTheme.bodySmall
                                    ?.copyWith(
                                      color: isMine
                                          ? Colors.white70
                                          : Colors.black45,
                                    ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      minLines: 1,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        hintText: 'Введите сообщение',
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _sending ? null : _send,
                    child: Text(_sending ? '...' : 'Отправить'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
