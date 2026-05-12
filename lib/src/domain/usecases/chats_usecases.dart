import '../entities/chat_message.dart';
import '../entities/chat_preview.dart';
import '../entities/page_data.dart';
import '../repositories/chats_repository.dart';

class ChatsUseCases {
  const ChatsUseCases(this.repository);

  final ChatsRepository repository;

  Future<PageData<ChatPreview>> getChats({
    required bool asPartner,
    int size = 50,
  }) {
    return repository.getChats(asPartner: asPartner, size: size);
  }

  Future<ChatPreview> createOrGetChat(String partnerId) =>
      repository.createOrGetChat(partnerId);

  Future<PageData<ChatMessage>> getMessages(String chatId, {int size = 100}) {
    return repository.getMessages(chatId, size: size);
  }

  Future<ChatMessage> sendMessage({
    required String chatId,
    required String content,
  }) {
    return repository.sendMessage(chatId: chatId, content: content);
  }

  Future<int> markAsRead(String chatId) => repository.markAsRead(chatId);

  Future<int> getUnreadCount() => repository.getUnreadCount();
}
