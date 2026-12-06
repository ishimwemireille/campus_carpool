/// A seat a passenger has taken on someone else's ride.
class Booking {
  Booking({
    required this.id,
    required this.rideId,
    required this.passengerId,
    required this.passengerName,
    required this.seats,
    required this.bookedAt,
  });

  final String id;
  final String rideId;
  final String passengerId;
  final String passengerName;
  final int seats;
  final DateTime bookedAt;

  Map<String, dynamic> toJson() => {
    'id': id,
    'rideId': rideId,
    'passengerId': passengerId,
    'passengerName': passengerName,
    'seats': seats,
    'bookedAt': bookedAt.toIso8601String(),
  };

  factory Booking.fromJson(Map<String, dynamic> json) => Booking(
    id: json['id'] as String,
    rideId: json['rideId'] as String,
    passengerId: json['passengerId'] as String,
    passengerName: json['passengerName'] as String,
    seats: json['seats'] as int,
    bookedAt: DateTime.parse(json['bookedAt'] as String),
  );
}
