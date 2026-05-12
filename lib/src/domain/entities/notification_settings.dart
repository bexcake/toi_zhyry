class NotificationSettings {
  const NotificationSettings({
    required this.pushEnabled,
    required this.emailEnabled,
    required this.smsEnabled,
    required this.bookingUpdates,
    required this.chatMessages,
    required this.promotions,
    required this.eventReminders,
    required this.newBookings,
  });

  final bool pushEnabled;
  final bool emailEnabled;
  final bool smsEnabled;
  final bool bookingUpdates;
  final bool chatMessages;
  final bool promotions;
  final bool eventReminders;
  final bool newBookings;

  NotificationSettings copyWith({
    bool? pushEnabled,
    bool? emailEnabled,
    bool? smsEnabled,
    bool? bookingUpdates,
    bool? chatMessages,
    bool? promotions,
    bool? eventReminders,
    bool? newBookings,
  }) {
    return NotificationSettings(
      pushEnabled: pushEnabled ?? this.pushEnabled,
      emailEnabled: emailEnabled ?? this.emailEnabled,
      smsEnabled: smsEnabled ?? this.smsEnabled,
      bookingUpdates: bookingUpdates ?? this.bookingUpdates,
      chatMessages: chatMessages ?? this.chatMessages,
      promotions: promotions ?? this.promotions,
      eventReminders: eventReminders ?? this.eventReminders,
      newBookings: newBookings ?? this.newBookings,
    );
  }

  Map<String, dynamic> toPatchJson() {
    return {
      'pushEnabled': pushEnabled,
      'emailEnabled': emailEnabled,
      'smsEnabled': smsEnabled,
      'bookingUpdates': bookingUpdates,
      'chatMessages': chatMessages,
      'promotions': promotions,
      'eventReminders': eventReminders,
      'newBookings': newBookings,
    };
  }
}
