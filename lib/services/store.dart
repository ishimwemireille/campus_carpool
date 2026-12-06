import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_user.dart';
import '../models/booking.dart';
import '../models/ride.dart';

/// Holds every ride, booking and account, and saves them on the phone.
///
/// This is the only place that talks to storage. Screens listen to it and
/// rebuild when it calls [notifyListeners], so no screen keeps its own copy
/// of the data.
class Store extends ChangeNotifier {
  static const _usersKey = 'users';
  static const _ridesKey = 'rides';
  static const _bookingsKey = 'bookings';
  static const _currentUserKey = 'currentUserId';

  late SharedPreferences _prefs;

  final List<AppUser> _users = [];
  final List<Ride> _rides = [];
  final List<Booking> _bookings = [];
  AppUser? _currentUser;

  AppUser? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;

  /// Rides that have not left yet and still have a free seat,
  /// soonest first, excluding the ones you are driving yourself.
  List<Ride> get openRides {
    final list = _rides
        .where((r) => !r.hasLeft && !r.isFull && r.driverId != _currentUser?.id)
        .toList();
    list.sort((a, b) => a.departure.compareTo(b.departure));
    return list;
  }

  /// Rides the signed-in driver is offering, soonest first.
  List<Ride> get myOfferedRides {
    final list = _rides.where((r) => r.driverId == _currentUser?.id).toList();
    list.sort((a, b) => a.departure.compareTo(b.departure));
    return list;
  }

  /// Rides the signed-in passenger has booked a seat on.
  List<Ride> get myBookedRides {
    final ids = _bookings
        .where((b) => b.passengerId == _currentUser?.id)
        .map((b) => b.rideId)
        .toSet();
    final list = _rides.where((r) => ids.contains(r.id)).toList();
    list.sort((a, b) => a.departure.compareTo(b.departure));
    return list;
  }

  Booking? myBookingFor(String rideId) {
    for (final b in _bookings) {
      if (b.rideId == rideId && b.passengerId == _currentUser?.id) return b;
    }
    return null;
  }

  int bookedSeatsOn(String rideId) {
    var total = 0;
    for (final b in _bookings) {
      if (b.rideId == rideId) total += b.seats;
    }
    return total;
  }

  List<Booking> passengersOn(String rideId) =>
      _bookings.where((b) => b.rideId == rideId).toList();

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    _readList(_usersKey, _users, AppUser.fromJson);
    _readList(_ridesKey, _rides, Ride.fromJson);
    _readList(_bookingsKey, _bookings, Booking.fromJson);

    final id = _prefs.getString(_currentUserKey);
    if (id != null) {
      for (final u in _users) {
        if (u.id == id) _currentUser = u;
      }
    }
    if (_rides.isEmpty) await _seedExampleRides();
    notifyListeners();
  }

  void _readList<T>(
    String key,
    List<T> target,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    final raw = _prefs.getString(key);
    if (raw == null) return;
    target
      ..clear()
      ..addAll(
        (jsonDecode(raw) as List).map(
          (e) => fromJson(e as Map<String, dynamic>),
        ),
      );
  }

  Future<void> _save() async {
    await _prefs.setString(
      _usersKey,
      jsonEncode(_users.map((e) => e.toJson()).toList()),
    );
    await _prefs.setString(
      _ridesKey,
      jsonEncode(_rides.map((e) => e.toJson()).toList()),
    );
    await _prefs.setString(
      _bookingsKey,
      jsonEncode(_bookings.map((e) => e.toJson()).toList()),
    );
  }

  String _newId() => DateTime.now().microsecondsSinceEpoch.toString();

  // ---------------------------------------------------------------- accounts

  /// Creates an account. Returns an error message, or null when it worked.
  Future<String?> signUp({
    required String name,
    required String email,
    required String phone,
    required bool isDriver,
  }) async {
    final taken = _users.any(
      (u) => u.email.toLowerCase() == email.toLowerCase(),
    );
    if (taken) return 'That email already has an account.';

    final user = AppUser(
      id: _newId(),
      name: name,
      email: email,
      phone: phone,
      isDriver: isDriver,
    );
    _users.add(user);
    _currentUser = user;
    await _prefs.setString(_currentUserKey, user.id);
    await _save();
    notifyListeners();
    return null;
  }

  /// Signs in by email. Returns an error message, or null when it worked.
  Future<String?> signIn(String email) async {
    for (final u in _users) {
      if (u.email.toLowerCase() == email.toLowerCase().trim()) {
        _currentUser = u;
        await _prefs.setString(_currentUserKey, u.id);
        notifyListeners();
        return null;
      }
    }
    return 'No account with that email. Sign up first.';
  }

  Future<void> signOut() async {
    _currentUser = null;
    await _prefs.remove(_currentUserKey);
    notifyListeners();
  }

  // ------------------------------------------------------------------- rides

  Future<void> offerRide({
    required String from,
    required String to,
    required DateTime departure,
    required int seats,
    required int pricePerSeat,
    required String note,
  }) async {
    final me = _currentUser!;
    _rides.add(
      Ride(
        id: _newId(),
        driverId: me.id,
        driverName: me.name,
        driverPhone: me.phone,
        from: from,
        to: to,
        departure: departure,
        totalSeats: seats,
        seatsTaken: 0,
        pricePerSeat: pricePerSeat,
        note: note,
      ),
    );
    await _save();
    notifyListeners();
  }

  Future<void> cancelRide(Ride ride) async {
    _rides.removeWhere((r) => r.id == ride.id);
    _bookings.removeWhere((b) => b.rideId == ride.id);
    await _save();
    notifyListeners();
  }

  /// Books [seats] places. Returns an error message, or null when it worked.
  Future<String?> bookSeat(Ride ride, int seats) async {
    if (ride.hasLeft) return 'That ride has already left.';
    if (seats > ride.seatsFree) {
      return 'Only ${ride.seatsFree} seat(s) left on this ride.';
    }
    if (myBookingFor(ride.id) != null) {
      return 'You already have a seat on this ride.';
    }

    final me = _currentUser!;
    _bookings.add(
      Booking(
        id: _newId(),
        rideId: ride.id,
        passengerId: me.id,
        passengerName: me.name,
        seats: seats,
        bookedAt: DateTime.now(),
      ),
    );
    ride.seatsTaken += seats;
    await _save();
    notifyListeners();
    return null;
  }

  Future<void> cancelBooking(Booking booking) async {
    for (final r in _rides) {
      if (r.id == booking.rideId) {
        r.seatsTaken -= booking.seats;
        if (r.seatsTaken < 0) r.seatsTaken = 0;
      }
    }
    _bookings.removeWhere((b) => b.id == booking.id);
    await _save();
    notifyListeners();
  }

  /// Rides matching a search. Empty fields match everything.
  List<Ride> search({String from = '', String to = ''}) {
    final f = from.trim().toLowerCase();
    final t = to.trim().toLowerCase();
    return openRides.where((r) {
      final okFrom = f.isEmpty || r.from.toLowerCase().contains(f);
      final okTo = t.isEmpty || r.to.toLowerCase().contains(t);
      return okFrom && okTo;
    }).toList();
  }

  /// Three rides from other drivers so a new phone is not empty on day one.
  Future<void> _seedExampleRides() async {
    final now = DateTime.now();
    DateTime at(int addDays, int hour, int minute) =>
        DateTime(now.year, now.month, now.day + addDays, hour, minute);

    _rides.addAll([
      Ride(
        id: 'seed-1',
        driverId: 'seed-driver-1',
        driverName: 'Aline Uwase',
        driverPhone: '+250 788 123 456',
        from: 'Nyabugogo',
        to: 'AUCA Gishushu',
        departure: at(0, 17, 30),
        totalSeats: 4,
        seatsTaken: 1,
        pricePerSeat: 1000,
        note: 'White Toyota Vitz, I leave from the taxi park side.',
      ),
      Ride(
        id: 'seed-2',
        driverId: 'seed-driver-2',
        driverName: 'Eric Habimana',
        driverPhone: '+250 788 987 654',
        from: 'Kimironko',
        to: 'AUCA Gishushu',
        departure: at(1, 7, 15),
        totalSeats: 3,
        seatsTaken: 0,
        pricePerSeat: 800,
        note: 'Morning run, please be on time.',
      ),
      Ride(
        id: 'seed-3',
        driverId: 'seed-driver-3',
        driverName: 'Chantal Mukamana',
        driverPhone: '+250 789 222 333',
        from: 'AUCA Gishushu',
        to: 'Remera',
        departure: at(1, 18, 0),
        totalSeats: 2,
        seatsTaken: 0,
        pricePerSeat: 700,
        note: '',
      ),
    ]);
    await _save();
  }
}
