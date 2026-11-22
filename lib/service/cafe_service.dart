// ignore_for_file: avoid_types_as_parameter_names, invalid_return_type_for_catch_error

import 'dart:async';
import 'dart:math' as math;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../model/account.dart';
import '../model/booking.dart';
import '../model/console.dart';
import '../model/prices.dart';
import 'auth_service.dart';
import 'format.dart';

/// A rule of the cafe was broken (or the network failed).
/// [message] is safe to show to the person.
class CafeException implements Exception {
  const CafeException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Consoles, prices and bookings, kept live from Firestore.
///
/// Double booking is blocked with "slot locks": every booked hour of a PS has
/// its own document, slots/PS-01_2026110718. A booking creates its locks in a
/// transaction and fails if one already exists, so two phones can never book
/// the same PS at the same hour.
///
/// Firestore layout:
///   users/{uid}        name, phone, role
///   consoles/{PS-01}   type, isVip, status
///   settings/prices    ps4, ps5, extraController, vipExtra
///   bookings/{B-XXXXX} the booking (customers only see their own)
///   slots/{...}        consoleId, startMs, bookingId (the hour locks)
class CafeService extends ChangeNotifier {
  CafeService(this._auth) {
    _auth.addListener(_onAuthChanged);
    // Start loading the shared data the moment the password is accepted,
    // while the profile is still downloading (saves one waiting step).
    _auth.onSignedIn = _bindPublic;
    _auth.onSignInFailed = _unbind;
  }

  /// Opening hours: bookings are allowed only inside them.
  /// Start times: 4 PM ... 9 PM, the last session ends at 10 PM.
  /// The admin can change them on the Prices tab (saved in settings/hours).
  static const int defaultOpenHour = 16;
  static const int defaultCloseHour = 22;
  static const int maxBookingHours = 6;

  final AuthService _auth;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  final List<StreamSubscription<dynamic>> _subs = [];
  final List<Console> _consoles = [];
  final List<Booking> _bookings = [];
  final Map<String, String> _slots = {}; // slot id -> booking id
  Prices _prices = Prices.defaults();
  int _openHour = defaultOpenHour;
  int _closeHour = defaultCloseHour;
  bool _consolesLoaded = false;
  bool _publicBound = false;
  String? _boundUid;
  Timer? _timer;
  final Set<String> _finishing = {};

  // ------------------------------------------------------- live data (bind)

  /// True while the first data is still arriving after login.
  bool get loading => _auth.current != null && !_consolesLoaded;

  void _onAuthChanged() {
    final me = _auth.current;
    if (me?.id == _boundUid) return;
    // A fresh login keeps the shared data already loading (see _bindPublic);
    // logging out or switching person starts clean.
    if (me == null || _boundUid != null) _unbind();
    _boundUid = me?.id;
    if (me != null) _bind(me);
    notifyListeners();
  }

  void _unbind() {
    for (final s in _subs) {
      s.cancel();
    }
    _subs.clear();
    _timer?.cancel();
    _timer = null;
    _consoles.clear();
    _bookings.clear();
    _slots.clear();
    _consolesLoaded = false;
    _publicBound = false;
    _finishing.clear();
  }

  void _onError(Object e) => debugPrint('Firestore listen error: $e');

  /// Data every signed-in person needs: consoles, prices, opening hours.
  /// Safe to call twice (the second call does nothing).
  void _bindPublic() {
    if (_publicBound) return;
    _publicBound = true;

    _subs.add(_db.collection('consoles').snapshots().listen((snap) {
      _consoles
        ..clear()
        ..addAll(snap.docs.map((d) => Console.fromJson(d.id, d.data())));
      _consolesLoaded = true;
      notifyListeners();
    }, onError: _onError));

    _subs.add(_db.collection('settings').doc('prices').snapshots().listen(
      (snap) {
        final data = snap.data();
        if (data != null) {
          _prices = Prices.fromJson(data);
        } else if (_auth.current?.isAdmin ?? false) {
          // First start: save the starting prices (the admin can change them).
          _db
              .collection('settings')
              .doc('prices')
              .set(Prices.defaults().toJson());
        }
        notifyListeners();
      },
      onError: _onError,
    ));

    _subs.add(_db.collection('settings').doc('hours').snapshots().listen(
      (snap) {
        final data = snap.data();
        final open = (data?['openHour'] as num?)?.toInt();
        final close = (data?['closeHour'] as num?)?.toInt();
        if (open != null && close != null && open >= 0 && close <= 24 && open < close) {
          _openHour = open;
          _closeHour = close;
        } else {
          _openHour = defaultOpenHour;
          _closeHour = defaultCloseHour;
        }
        notifyListeners();
      },
      onError: _onError,
    ));
  }

  void _bind(Account me) {
    final isAdmin = me.isAdmin;
    _bindPublic();

    if (isAdmin) {
      // First start only: save the starting prices if none exist yet.
      _db.collection('settings').doc('prices').get().then((s) {
        if (!s.exists) {
          _db.collection('settings').doc('prices').set(Prices.defaults().toJson());
        }
      }).catchError((Object e) => _onError(e));
    }

    // The admin sees every booking. A customer sees only their own.
    final Query<Map<String, dynamic>> bookingsQuery = isAdmin
        ? _db.collection('bookings')
        : _db.collection('bookings').where('userId', isEqualTo: me.id);
    _subs.add(bookingsQuery.snapshots().listen((snap) {
      _bookings
        ..clear()
        ..addAll(snap.docs.map((d) => Booking.fromJson({...d.data(), 'id': d.id})));
      if (isAdmin) {
        _settle();
      } else {
        notifyListeners();
      }
    }, onError: _onError));

    // Locks of every booked hour from today on: used to show free / busy.
    final now = DateTime.now();
    final todayMs = DateTime(now.year, now.month, now.day).millisecondsSinceEpoch;
    _subs.add(_db
        .collection('slots')
        .where('startMs', isGreaterThanOrEqualTo: todayMs)
        .snapshots()
        .listen((snap) {
      _slots.clear();
      for (final d in snap.docs) {
        _slots[d.id] = (d.data()['bookingId'] as String?) ?? '';
      }
      notifyListeners();
    }, onError: _onError));

    // Refresh "busy until" and finish sessions whose time is over.
    _timer = Timer.periodic(const Duration(seconds: 30), (_) {
      if (isAdmin) {
        _settle();
      } else {
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _auth.removeListener(_onAuthChanged);
    _unbind();
    super.dispose();
  }

  /// Admin app only: checked-in sessions whose time is over become "Done".
  /// A customer's total hours is the sum of their Done bookings.
  void _settle() {
    final now = DateTime.now();
    for (final b in List.of(_bookings)) {
      if (b.checkedIn &&
          b.status == BookingStatus.confirmed &&
          !b.end.isAfter(now) &&
          !_finishing.contains(b.id)) {
        _finishing.add(b.id);
        _release(b, BookingStatus.done)
            .catchError((Object e) => debugPrint('finish failed: $e'))
            .whenComplete(() => _finishing.remove(b.id));
      }
    }
    notifyListeners();
  }

  // ----------------------------------------------------------------- errors

  static String _friendly(FirebaseException e) {
    switch (e.code) {
      case 'permission-denied':
        return 'You do not have permission to do this.';
      case 'unavailable':
      case 'network-request-failed':
      case 'deadline-exceeded':
        return 'No internet connection. Try again.';
      default:
        return e.message ?? e.code;
    }
  }

  /// Runs a Firestore action and turns failures into [CafeException]s.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action().timeout(const Duration(seconds: 20));
    } on CafeException {
      rethrow;
    } on FirebaseException catch (e) {
      throw CafeException(_friendly(e));
    } on TimeoutException {
      throw const CafeException('No internet connection. Try again.');
    }
  }

  // ------------------------------------------------------------------ reads

  Prices get prices => _prices;

  List<Console> get consoles =>
      List.of(_consoles)..sort((a, b) => a.id.compareTo(b.id));

  /// What customers see (hidden consoles are not listed).
  List<Console> get activeConsoles =>
      consoles.where((c) => c.isActive).toList();

  Console? consoleById(String id) {
    for (final c in _consoles) {
      if (c.id == id) return c;
    }
    return null;
  }

  List<Booking> get allBookings =>
      List.of(_bookings)..sort((a, b) => a.start.compareTo(b.start));

  Booking? findBooking(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  String customerName(Booking b) => b.userName;
  String customerPhone(Booking b) => b.userPhone;

  /// Total hours played = hours of the customer's finished (Done) sessions.
  int hoursPlayed(String userId) => _bookings
      .where((b) => b.userId == userId && b.status == BookingStatus.done)
      .fold<int>(0, (sum, b) => sum + b.hours);

  // ----------------------------------------------------------- availability

  /// Opening and closing hour (24 hour clock, closing 24 = midnight).
  int get openHour => _openHour;
  int get closeHour => _closeHour;

  /// Start times customers can pick: every hour from opening until closing.
  List<int> get slotHours => [for (var h = _openHour; h < _closeHour; h++) h];

  static DateTime slot(DateTime day, int hour) =>
      DateTime(day.year, day.month, day.day, hour);

  /// Longest booking that starts at [startHour] and ends by closing time.
  int maxHoursFor(int startHour) =>
      math.max(1, math.min(maxBookingHours, _closeHour - startHour));

  /// A slot that already started (before the current hour) cannot be booked.
  static bool isPast(DateTime start) {
    final now = DateTime.now();
    return start.isBefore(DateTime(now.year, now.month, now.day, now.hour));
  }

  /// Is the PS free for every hour of [start] .. [start] + [hours]?
  bool isFree(
    Console c,
    DateTime start,
    int hours, {
    String? ignoreBookingId,
  }) {
    for (var i = 0; i < hours; i++) {
      final hour = DateTime(start.year, start.month, start.day, start.hour + i);
      final owner = _slots[Booking.slotId(c.id, hour)];
      if (owner != null && owner != ignoreBookingId) return false;
    }
    return true;
  }

  /// checkAvailability(): which PS IDs are free for this date, time and hours.
  List<Console> freeConsoles(DateTime start, int hours) =>
      activeConsoles.where((c) => isFree(c, start, hours)).toList();

  /// Can a booking of at least one hour start in this slot?
  bool canStart(Console c, DateTime day, int hour) {
    final start = slot(day, hour);
    return !isPast(start) && isFree(c, start, 1);
  }

  /// When the PS becomes free again if it is busy right now, else null.
  DateTime? busyUntil(Console c, [DateTime? at]) {
    final now = at ?? DateTime.now();
    var cursor = DateTime(now.year, now.month, now.day, now.hour);
    DateTime? until;
    while (_slots.containsKey(Booking.slotId(c.id, cursor))) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day, cursor.hour + 1);
      until = cursor;
    }
    return until;
  }

  // ------------------------------------------------------------------ price

  int quote(
    Console c, {
    required int hours,
    required int controllers,
    required bool vip,
  }) =>
      _prices.priceFor(
        type: c.type,
        controllers: controllers,
        vip: vip && c.isVip,
        hours: hours,
      );

  // ---------------------------------------------------------------- booking

  String _newId() {
    const chars = '23456789ABCDEFGHJKLMNPQRSTUVWXYZ';
    final r = math.Random.secure();
    return 'B-${List.generate(5, (_) => chars[r.nextInt(chars.length)]).join()}';
  }

  void _validate(
    Console c,
    DateTime start,
    int hours,
    int controllers, {
    String? ignoreBookingId,
    bool checkPast = true,
  }) {
    if (!c.isActive) {
      throw const CafeException('This PlayStation is not available.');
    }
    if (controllers < 1 || controllers > 4) {
      throw const CafeException('Choose 1 to 4 controllers.');
    }
    if (hours < 1 || hours > maxBookingHours) {
      throw const CafeException('You can book 1 to $maxBookingHours hours.');
    }
    if (start.minute != 0 ||
        start.hour < _openHour ||
        start.hour + hours > _closeHour) {
      throw CafeException(
        'The cafe is open from ${Fmt.hour(_openHour)} to ${Fmt.hour(_closeHour)}.',
      );
    }
    if (checkPast && isPast(start)) {
      throw const CafeException('This time has already started.');
    }
    if (!isFree(c, start, hours, ignoreBookingId: ignoreBookingId)) {
      throw CafeException('${c.id} is already booked for these hours.');
    }
  }

  DocumentReference<Map<String, dynamic>> _slotRef(String id) =>
      _db.collection('slots').doc(id);

  Map<String, dynamic> _slotData(String consoleId, DateTime hour, String bookingId) => {
        'consoleId': consoleId,
        'startMs': hour.millisecondsSinceEpoch,
        'bookingId': bookingId,
      };

  /// bookPS(): creates a pending booking (the admin accepts or rejects it).
  /// Double booking is blocked, even between two phones.
  Future<Booking> createBooking({
    required Account user,
    required Console console,
    required DateTime start,
    required int hours,
    required int controllers,
    required bool vip,
  }) async {
    _validate(console, start, hours, controllers);
    final booking = Booking(
      id: _newId(),
      userId: user.id,
      userName: user.name,
      userPhone: user.phone,
      consoleId: console.id,
      start: start,
      hours: hours,
      controllers: controllers,
      vip: vip && console.isVip,
      price: quote(console, hours: hours, controllers: controllers, vip: vip),
      createdAt: DateTime.now(),
    );
    final bookingRef = _db.collection('bookings').doc(booking.id);
    final hourStarts = booking.hourStarts;
    final slotIds = booking.slotIds;

    await _guard(() => _db.runTransaction((tx) async {
          for (final id in slotIds) {
            final snap = await tx.get(_slotRef(id));
            if (snap.exists) {
              throw CafeException(
                '${console.id} was just booked by someone else. Please pick another time.',
              );
            }
          }
          tx.set(bookingRef, booking.toJson());
          for (var i = 0; i < slotIds.length; i++) {
            tx.set(_slotRef(slotIds[i]),
                _slotData(console.id, hourStarts[i], booking.id));
          }
        }));

    _bookings.add(booking);
    for (final id in slotIds) {
      _slots[id] = booking.id;
    }
    notifyListeners();
    return booking;
  }

  /// myBookings(): the customer's own bookings (Firestore only sends them
  /// their own).
  List<Booking> bookingsOf(String userId) =>
      allBookings.where((b) => b.userId == userId).toList();

  /// A customer can cancel only before the booking starts.
  bool canCancel(Booking b) =>
      b.blocksSlot && !b.checkedIn && b.start.isAfter(DateTime.now());

  Booking? nextCancellable(String userId) {
    for (final b in bookingsOf(userId)) {
      if (canCancel(b)) return b;
    }
    return null;
  }

  /// cancelBooking()
  Future<void> cancelBooking(String bookingId, {required String userId}) async {
    final b = findBooking(bookingId);
    if (b == null || b.userId != userId) {
      throw const CafeException('Booking not found.');
    }
    if (!canCancel(b)) {
      throw const CafeException('You can cancel only before the booking starts.');
    }
    await _release(b, BookingStatus.cancelled);
  }

  /// Sets a final status (cancelled / done) and frees the hour locks.
  Future<void> _release(Booking b, BookingStatus status) async {
    final batch = _db.batch();
    batch.update(_db.collection('bookings').doc(b.id), {'status': status.name});
    for (final id in b.slotIds) {
      batch.delete(_slotRef(id));
    }
    await _guard(() => batch.commit());
    b.status = status;
    for (final id in b.slotIds) {
      _slots.remove(id);
    }
    notifyListeners();
  }

  // ------------------------------------------------------------ admin: bookings

  int get newBookingsCount =>
      _bookings.where((b) => b.status == BookingStatus.pending).length;

  Booking _require(String id) {
    final b = findBooking(id);
    if (b == null) throw const CafeException('Booking not found.');
    return b;
  }

  Future<void> accept(String id) async {
    final b = _require(id);
    await _guard(() => _db
        .collection('bookings')
        .doc(id)
        .update({'status': BookingStatus.confirmed.name}));
    b.status = BookingStatus.confirmed;
    notifyListeners();
  }

  Future<void> reject(String id) => _release(_require(id), BookingStatus.cancelled);

  /// editBooking(): changed bookings are checked for double booking.
  /// If PS, hours or controllers change, the price is calculated again with
  /// the current prices; otherwise the old price stays.
  Future<void> updateBooking(
    String id, {
    required String consoleId,
    required DateTime start,
    required int hours,
    required int controllers,
  }) async {
    final b = _require(id);
    final c = consoleById(consoleId);
    if (c == null) throw const CafeException('PlayStation not found.');

    final oldIds = b.slotIds;
    final newHours = [
      for (var i = 0; i < hours; i++)
        DateTime(start.year, start.month, start.day, start.hour + i),
    ];
    final newIds = [for (final h in newHours) Booking.slotId(consoleId, h)];
    final priceChanged = consoleId != b.consoleId ||
        hours != b.hours ||
        controllers != b.controllers;
    final newVip = b.vip && c.isVip;
    final newPrice = priceChanged
        ? _prices.priceFor(
            type: c.type,
            controllers: controllers,
            vip: newVip,
            hours: hours,
          )
        : b.price;
    final fields = <String, dynamic>{
      'consoleId': consoleId,
      'start': start.toIso8601String(),
      'hours': hours,
      'controllers': controllers,
      'vip': newVip,
      'price': newPrice,
    };
    final bookingRef = _db.collection('bookings').doc(id);

    if (b.blocksSlot) {
      _validate(c, start, hours, controllers,
          ignoreBookingId: id, checkPast: false);
      await _guard(() => _db.runTransaction((tx) async {
            for (final sid in newIds) {
              if (oldIds.contains(sid)) continue;
              final snap = await tx.get(_slotRef(sid));
              if (snap.exists) {
                throw CafeException('$consoleId is already booked for these hours.');
              }
            }
            tx.update(bookingRef, fields);
            for (final sid in oldIds) {
              if (!newIds.contains(sid)) tx.delete(_slotRef(sid));
            }
            for (var i = 0; i < newIds.length; i++) {
              if (!oldIds.contains(newIds[i])) {
                tx.set(_slotRef(newIds[i]), _slotData(consoleId, newHours[i], id));
              }
            }
          }));
      for (final sid in oldIds) {
        _slots.remove(sid);
      }
      for (final sid in newIds) {
        _slots[sid] = id;
      }
    } else {
      await _guard(() => bookingRef.update(fields));
    }

    b.consoleId = consoleId;
    b.start = start;
    b.hours = hours;
    b.controllers = controllers;
    b.vip = newVip;
    b.price = newPrice;
    notifyListeners();
  }

  /// deleteBooking()
  Future<void> deleteBooking(String id) async {
    final b = _require(id);
    final batch = _db.batch();
    batch.delete(_db.collection('bookings').doc(id));
    for (final sid in b.slotIds) {
      batch.delete(_slotRef(sid));
    }
    await _guard(() => batch.commit());
    _bookings.removeWhere((x) => x.id == id);
    for (final sid in b.slotIds) {
      _slots.remove(sid);
    }
    notifyListeners();
  }

  // ----------------------------------------------------------- admin: QR scan

  /// Finds the booking for a scanned QR (or a typed booking ID).
  Booking? findByCode(String raw) {
    var code = raw.trim().toUpperCase();
    if (code.startsWith('PSCAFE:')) code = code.substring(7);
    if (!code.startsWith('B-') && code.length == 5) code = 'B-$code';
    return findBooking(code);
  }

  /// null when the customer can be checked in, otherwise the reason why not.
  String? checkInProblem(Booking b) {
    if (b.status == BookingStatus.cancelled) return 'This booking was cancelled.';
    if (b.status == BookingStatus.done) return 'This session is already finished.';
    if (b.checkedIn) return 'This customer is already checked in.';
    if (!Fmt.sameDay(b.start, DateTime.now())) {
      return 'This booking is for ${Fmt.day(b.start)}, not today.';
    }
    return null;
  }

  /// scanQR(): checks the customer in. A pending booking becomes confirmed.
  Future<void> checkIn(String id) async {
    final b = _require(id);
    final problem = checkInProblem(b);
    if (problem != null) throw CafeException(problem);
    await _guard(() => _db.collection('bookings').doc(id).update({
          'status': BookingStatus.confirmed.name,
          'checkedIn': true,
        }));
    b.status = BookingStatus.confirmed;
    b.checkedIn = true;
    notifyListeners();
  }

  /// End a checked-in session now. The hours count in the customer's total.
  Future<void> finishSession(String id) async {
    final b = _require(id);
    if (!b.checkedIn || b.status == BookingStatus.done) {
      throw const CafeException('This session is not running.');
    }
    await _release(b, BookingStatus.done);
  }

  // ------------------------------------------------------------ admin: consoles

  /// editPS(): add a new PS or save changes to an existing one.
  Future<void> saveConsole(Console c, {required bool isNew}) async {
    if (isNew) {
      if (c.id.isEmpty) throw const CafeException('Enter a PS ID.');
      if (!RegExp(r'^[A-Z0-9-]+$').hasMatch(c.id)) {
        throw const CafeException('PS ID can use only letters, numbers and -.');
      }
      if (consoleById(c.id) != null) {
        throw CafeException('${c.id} already exists.');
      }
    }
    await _guard(() => _db.collection('consoles').doc(c.id).set(c.toJson()));
  }

  /// Disable (hide from customers) or enable a PS.
  Future<void> setConsoleActive(String id, bool active) async {
    final status = active ? ConsoleStatus.active : ConsoleStatus.hidden;
    await _guard(() =>
        _db.collection('consoles').doc(id).update({'status': status.name}));
  }

  /// Delete a PS. Not allowed while it has pending/confirmed bookings in the
  /// future (disable it instead).
  Future<void> deleteConsole(String id) async {
    final now = DateTime.now();
    final busy = _bookings.any((b) => b.consoleId == id && b.isUpcoming(now));
    if (busy) {
      throw CafeException(
        '$id has upcoming bookings. Disable it instead, or handle those bookings first.',
      );
    }
    await _guard(() => _db.collection('consoles').doc(id).delete());
  }

  // ------------------------------------------------------------- admin: hours

  /// Opening hours for the whole cafe. Existing bookings are not changed.
  Future<void> saveHours(int open, int close) async {
    if (open < 0 || close > 24 || open >= close) {
      throw const CafeException('Closing time must be after opening time.');
    }
    await _guard(() => _db
        .collection('settings')
        .doc('hours')
        .set({'openHour': open, 'closeHour': close}));
  }

  // ------------------------------------------------------------- admin: prices

  /// editPrices(): new prices apply to new bookings only, because every
  /// booking keeps the price it was made with.
  Future<void> savePrices(Prices p) async {
    await _guard(() => _db.collection('settings').doc('prices').set(p.toJson()));
  }
}
