import '../entities/chat_message.dart';
import '../entities/chat_preview.dart';
import '../entities/page_data.dart';

abstract class ChatsRepository {
  Future<PageData<ChatPreview>> getChats({
    required bool asPartner,
    int size = 50,
  });

  Future<ChatPreview> createOrGetChat(String partnerId);

  Future<PageData<ChatMessage>> getMessages(String chatId, {int size = 100});

  Future<ChatMessage> sendMessage({
    required String chatId,
    required String content,
  });

  Future<int> markAsRead(String chatId);

  Future<int> getUnreadCount();
}
