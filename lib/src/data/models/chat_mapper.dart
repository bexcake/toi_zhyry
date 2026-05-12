import '../../domain/entities/chat_message.dart';
import '../../domain/entities/chat_preview.dart';
import 'mapper_utils.dart';

class ChatMapper {
  static ChatPreview previewFromJson(Map<String, dynamic> json) {
    return ChatPreview(
      id: readString(json['id']),
      userId: readString(json['userId']),
      userFullName: readString(json['userFullName']),
      partnerId: readString(json['partnerId']),
      partnerCompanyName: readString(json['partnerCompanyName']),
      partnerLogoUrl: readString(json['partnerLogoUrl']),
      lastMessageContent: readString(json['lastMessageContent']),
      lastMessageSenderId: readString(json['lastMessageSenderId']),
      lastMessageAt: readDateTime(json['lastMessageAt']),
      unreadCount: readInt(json['unreadCount']),
      createdAt: readDateTime(json['createdAt']),
    );
  }

  static ChatMessage messageFromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: readString(json['id']),
      chatId: readString(json['chatId']),
      senderId: readString(json['senderId']),
      senderFullName: readString(json['senderFullName']),
      content: readString(json['content']),
      attachmentUrls: readStringList(json['attachmentUrls']),
      isRead: readBool(json['isRead']),
      readAt: readDateTime(json['readAt']),
      createdAt: readDateTime(json['createdAt']),
    );
  }
}
