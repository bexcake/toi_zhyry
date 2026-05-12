import '../entities/booking_item.dart';
import '../repositories/bookings_repository.dart';

class BookingsUseCases {
  const BookingsUseCases(this.repository);

  final BookingsRepository repository;

  Future<List<BookingItem>> getBookings({String? status}) =>
      repository.getBookings(status: status);

  Future<void> createBooking({
    required String serviceId,
    required DateTime eventDate,
    required String eventTime,
    required int guestsCount,
    String? notes,
  }) {
    return repository.createBooking(
      serviceId: serviceId,
      eventDate: eventDate,
      eventTime: eventTime,
      guestsCount: guestsCount,
      notes: notes,
    );
  }

  Future<void> cancelBooking(String bookingId) =>
      repository.cancelBooking(bookingId);
}
