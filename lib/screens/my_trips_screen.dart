import 'package:flutter/material.dart';

import '../services/store.dart';
import '../widgets/empty_state.dart';
import '../widgets/ride_card.dart';
import 'ride_details_screen.dart';

/// Two tabs: the rides you drive, and the rides you ride on.
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key, required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My trips'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Driving'),
              Tab(text: 'Riding'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _DrivingTab(store: store),
            _RidingTab(store: store),
          ],
        ),
      ),
    );
  }
}

class _DrivingTab extends StatelessWidget {
  const _DrivingTab({required this.store});

  final Store store;

  Future<void> confirmCancel(BuildContext context, ride) async {
    final taken = store.bookedSeatsOn(ride.id);
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel this ride?'),
        content: Text(
          taken > 0
              ? 'There are $taken seat(s) booked. '
                    'Cancelling removes the ride and those bookings.'
              : 'The ride will be taken off the board.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep it'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel ride'),
          ),
        ],
      ),
    );
    if (ok == true) await store.cancelRide(ride);
  }

  @override
  Widget build(BuildContext context) {
    final rides = store.myOfferedRides;
    if (rides.isEmpty) {
      return const EmptyState(
        icon: Icons.directions_car_outlined,
        title: 'You are not driving yet',
        message: 'Offer a ride from the Find a ride tab and it shows up here.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: rides.length,
      itemBuilder: (context, index) {
        final ride = rides[index];
        return RideCard(
          ride: ride,
          trailing: IconButton(
            tooltip: 'Cancel ride',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => confirmCancel(context, ride),
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RideDetailsScreen(store: store, ride: ride),
            ),
          ),
        );
      },
    );
  }
}

class _RidingTab extends StatelessWidget {
  const _RidingTab({required this.store});

  final Store store;

  @override
  Widget build(BuildContext context) {
    final rides = store.myBookedRides;
    if (rides.isEmpty) {
      return const EmptyState(
        icon: Icons.event_seat_outlined,
        title: 'No seats booked',
        message: 'Find a ride you like and book a seat. It appears here.',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      itemCount: rides.length,
      itemBuilder: (context, index) {
        final ride = rides[index];
        final booking = store.myBookingFor(ride.id);
        return RideCard(
          ride: ride,
          trailing: IconButton(
            tooltip: 'Give up my seat',
            icon: const Icon(Icons.close),
            onPressed: booking == null
                ? null
                : () async {
                    await store.cancelBooking(booking);
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Your seat was released')),
                    );
                  },
          ),
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => RideDetailsScreen(store: store, ride: ride),
            ),
          ),
        );
      },
    );
  }
}
