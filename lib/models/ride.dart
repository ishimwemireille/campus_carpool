/// A ride a driver offers: where it leaves from, where it goes,
/// when, how many seats are free and what a seat costs.
class Ride {
  Ride({
    required this.id,
    required this.driverId,
    required this.driverName,
    required this.driverPhone,
    required this.from,
    required this.to,
    required this.departure,
    required this.totalSeats,
    required this.seatsTaken,
    required this.pricePerSeat,
    this.note = '',
  });

  final String id;
  final String driverId;
  final String driverName;
  final String driverPhone;
  final String from;
  final String to;
  final DateTime departure;
  final int totalSeats;
  int seatsTaken;
  final int pricePerSeat;
  final String note;

  int get seatsFree => totalSeats - seatsTaken;
  bool get isFull => seatsFree <= 0;
  bool get hasLeft => departure.isBefore(DateTime.now());

  Map<String, dynamic> toJson() => {
    'id': id,
    'driverId': driverId,
    'driverName': driverName,
    'driverPhone': driverPhone,
    'from': from,
    'to': to,
    'departure': departure.toIso8601String(),
    'totalSeats': totalSeats,
    'seatsTaken': seatsTaken,
    'pricePerSeat': pricePerSeat,
    'note': note,
  };

  factory Ride.fromJson(Map<String, dynamic> json) => Ride(
    id: json['id'] as String,
    driverId: json['driverId'] as String,
    driverName: json['driverName'] as String,
    driverPhone: json['driverPhone'] as String,
    from: json['from'] as String,
    to: json['to'] as String,
    departure: DateTime.parse(json['departure'] as String),
    totalSeats: json['totalSeats'] as int,
    seatsTaken: json['seatsTaken'] as int,
    pricePerSeat: json['pricePerSeat'] as int,
    note: json['note'] as String? ?? '',
  );
}
