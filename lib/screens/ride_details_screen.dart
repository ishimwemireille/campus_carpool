import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/ride.dart';
import '../services/store.dart';

/// Everything about one ride, and the button to take a seat on it.
class RideDetailsScreen extends StatefulWidget {
  const RideDetailsScreen({super.key, required this.store, required this.ride});

  final Store store;
  final Ride ride;

  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> {
  int seats = 1;

  Future<void> book() async {
    final error = await widget.store.bookSeat(widget.ride, seats);
    if (!mounted) return;

    if (error != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Seat booked. ${widget.ride.driverName} will see you on the list.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ride = widget.ride;
    final mine = widget.store.myBookingFor(ride.id);
    final isOwn = ride.driverId == widget.store.currentUser?.id;

    return Scaffold(
      appBar: AppBar(title: const Text('Ride details')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  ride.from,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Icon(
                    Icons.arrow_downward,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
                Text(
                  ride.to,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: scheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _Row(
            icon: Icons.schedule,
            label: 'Leaves',
            value: DateFormat('EEEE d MMMM, HH:mm').format(ride.departure),
          ),
          _Row(
            icon: Icons.event_seat,
            label: 'Seats',
            value: ride.isFull
                ? 'Full'
                : '${ride.seatsFree} free of ${ride.totalSeats}',
          ),
          _Row(
            icon: Icons.payments_outlined,
            label: 'Price',
            value: '${ride.pricePerSeat} RWF per seat',
          ),
          _Row(
            icon: Icons.person_outline,
            label: 'Driver',
            value: ride.driverName,
          ),
          _Row(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: ride.driverPhone,
          ),
          if (ride.note.isNotEmpty)
            _Row(
              icon: Icons.sticky_note_2_outlined,
              label: 'Note',
              value: ride.note,
            ),

          const SizedBox(height: 24),

          if (isOwn)
            _Banner(
              icon: Icons.directions_car_filled,
              text:
                  'This is your own ride. '
                  '${widget.store.bookedSeatsOn(ride.id)} seat(s) booked so far.',
            )
          else if (mine != null)
            _Banner(
              icon: Icons.check_circle,
              text: 'You have ${mine.seats} seat(s) on this ride.',
            )
          else if (ride.hasLeft)
            const _Banner(
              icon: Icons.history,
              text: 'This ride has already left.',
            )
          else if (ride.isFull)
            const _Banner(icon: Icons.block, text: 'This ride is full.')
          else ...[
            Text(
              'How many seats?',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var n = 1; n <= ride.seatsFree && n <= 4; n++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('$n'),
                      selected: seats == n,
                      onSelected: (_) => setState(() => seats = n),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: book,
              child: Text(
                'Book $seats seat${seats == 1 ? '' : 's'} '
                '· ${ride.pricePerSeat * seats} RWF',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.value});

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: scheme.primary),
          const SizedBox(width: 14),
          SizedBox(
            width: 64,
            child: Text(
              label,
              style: TextStyle(color: scheme.onSurfaceVariant, fontSize: 13.5),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 19, color: scheme.primary),
          const SizedBox(width: 12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}
