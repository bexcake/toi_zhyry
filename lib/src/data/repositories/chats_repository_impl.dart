import '../../core/network/api_client.dart';
import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_preview.dart';
import '../../domain/entities/page_data.dart';
import '../../domain/repositories/chats_repository.dart';
import '../models/chat_mapper.dart';
import '../models/page_mapper.dart';

class ChatsRepositoryImpl implements ChatsRepository {
  const ChatsRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<ChatPreview> createOrGetChat(String partnerId) async {
    final data =
        await _client.postJson(
              '/api/v1/chats',
              authMode: AuthMode.required,
              body: {'partnerId': partnerId},
            )
            as Map<String, dynamic>;
    return ChatMapper.previewFromJson(data);
  }

  @override
  Future<PageData<ChatPreview>> getChats({
    required bool asPartner,
    int size = 50,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/chats/my/${asPartner ? 'partner' : 'client'}',
              query: {'page': '0', 'size': '$size'},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<ChatPreview>(data, ChatMapper.previewFromJson);
  }

  @override
  Future<PageData<ChatMessage>> getMessages(
    String chatId, {
    int size = 100,
  }) async {
    final data =
        await _client.getJson(
              '/api/v1/chats/$chatId/messages',
              query: {'page': '0', 'size': '$size'},
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return PageMapper.fromJson<ChatMessage>(data, ChatMapper.messageFromJson);
  }

  @override
  Future<int> getUnreadCount() async {
    final data =
        await _client.getJson(
              '/api/v1/chats/unread-count',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return (data['unreadCount'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<int> markAsRead(String chatId) async {
    final data =
        await _client.postJson(
              '/api/v1/chats/$chatId/read',
              authMode: AuthMode.required,
            )
            as Map<String, dynamic>;
    return (data['markedAsRead'] as num?)?.toInt() ?? 0;
  }

  @override
  Future<ChatMessage> sendMessage({
    required String chatId,
    required String content,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/chats/$chatId/messages',
              authMode: AuthMode.required,
              body: {'content': content},
            )
            as Map<String, dynamic>;
    return ChatMapper.messageFromJson(data);
  }
}
