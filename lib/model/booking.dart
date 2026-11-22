import 'console.dart';
import 'prices.dart';

enum BookingStatus { pending, confirmed, done, cancelled }

extension BookingStatusLabel on BookingStatus {
  String get label => switch (this) {
        BookingStatus.pending => 'Pending',
        BookingStatus.confirmed => 'Confirmed',
        BookingStatus.done => 'Done',
        BookingStatus.cancelled => 'Cancelled',
      };
}

class Booking {
  Booking({
    required this.id,
    required this.userId,
    required this.userName,
    required this.userPhone,
    required this.consoleId,
    required this.start,
    required this.hours,
    required this.controllers,
    required this.vip,
    required this.price,
    required this.createdAt,
    this.status = BookingStatus.pending,
    this.checkedIn = false,
  });

  final String id; // e.g. B-1024
  final String userId;
  final String userName; // snapshot, used only if the account is gone
  final String userPhone;
  String consoleId;
  DateTime start; // date + start time
  int hours;
  int controllers; // 1-4
  bool vip; // customer chose the VIP (AC) room
  int price; // fixed when booked, later price changes do not touch it
  final DateTime createdAt;
  BookingStatus status;
  bool checkedIn; // admin scanned the QR

  DateTime get end =>
      DateTime(start.year, start.month, start.day, start.hour + hours);

  /// The start of every hour this booking uses (a 2 hour booking = 2 slots).
  List<DateTime> get hourStarts => [
        for (var i = 0; i < hours; i++)
          DateTime(start.year, start.month, start.day, start.hour + i),
      ];

  /// Id of the lock document for one PS in one hour, e.g. PS-01_2026110718.
  /// Two bookings can never create the same lock, so double booking is
  /// impossible even from two phones at the same moment.
  static String slotId(String consoleId, DateTime hourStart) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${consoleId}_${hourStart.year}${two(hourStart.month)}'
        '${two(hourStart.day)}${two(hourStart.hour)}';
  }

  List<String> get slotIds =>
      [for (final h in hourStarts) slotId(consoleId, h)];

  /// Pending and confirmed bookings keep the PS busy.
  bool get blocksSlot =>
      status == BookingStatus.pending || status == BookingStatus.confirmed;

  bool overlaps(DateTime otherStart, DateTime otherEnd) =>
      start.isBefore(otherEnd) && end.isAfter(otherStart);

  /// Still to come or running: shown under "Upcoming".
  bool isUpcoming(DateTime now) => blocksSlot && end.isAfter(now);

  /// generateQR(): the QR holds the booking ID.
  String get qrCode => 'PSCAFE:$id';

  /// calculatePrice() with the prices that are current right now.
  int calculatePrice(Prices prices, Console console) => prices.priceFor(
        type: console.type,
        controllers: controllers,
        vip: vip && console.isVip,
        hours: hours,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'userPhone': userPhone,
        'consoleId': consoleId,
        'start': start.toIso8601String(),
        'hours': hours,
        'controllers': controllers,
        'vip': vip,
        'price': price,
        'createdAt': createdAt.toIso8601String(),
        'status': status.name,
        'checkedIn': checkedIn,
      };

  factory Booking.fromJson(Map<String, dynamic> j) => Booking(
        id: j['id'] as String,
        userId: j['userId'] as String,
        userName: j['userName'] as String,
        userPhone: j['userPhone'] as String,
        consoleId: j['consoleId'] as String,
        start: DateTime.parse(j['start'] as String),
        hours: (j['hours'] as num).toInt(),
        controllers: (j['controllers'] as num).toInt(),
        vip: j['vip'] as bool,
        price: (j['price'] as num).toInt(),
        createdAt: DateTime.parse(j['createdAt'] as String),
        status: BookingStatus.values.byName(j['status'] as String),
        checkedIn: j['checkedIn'] as bool? ?? false,
      );
}
