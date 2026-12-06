import 'package:flutter/material.dart';

import '../services/store.dart';
import '../widgets/empty_state.dart';
import '../widgets/ride_card.dart';
import 'offer_ride_screen.dart';
import 'ride_details_screen.dart';

/// The board of rides other people are offering, with a search on top.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store});

  final Store store;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final fromController = TextEditingController();
  final toController = TextEditingController();
  bool searching = false;

  @override
  void dispose() {
    fromController.dispose();
    toController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final store = widget.store;
    final rides = searching
        ? store.search(from: fromController.text, to: toController.text)
        : store.openRides;
    final filtered =
        searching &&
        (fromController.text.trim().isNotEmpty ||
            toController.text.trim().isNotEmpty);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find a ride'),
        actions: [
          IconButton(
            tooltip: searching ? 'Close search' : 'Search',
            icon: Icon(searching ? Icons.close : Icons.search),
            onPressed: () => setState(() {
              searching = !searching;
              if (!searching) {
                fromController.clear();
                toController.clear();
              }
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => OfferRideScreen(store: store)),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Offer a ride'),
      ),
      body: Column(
        children: [
          if (searching)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: fromController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: 'From',
                        prefixIcon: Icon(Icons.my_location, size: 18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: toController,
                      onChanged: (_) => setState(() {}),
                      decoration: const InputDecoration(
                        isDense: true,
                        hintText: 'To',
                        prefixIcon: Icon(Icons.place_outlined, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          if (filtered)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${rides.length} ride${rides.length == 1 ? '' : 's'} match',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ),
          Expanded(
            child: rides.isEmpty
                ? EmptyState(
                    icon: filtered
                        ? Icons.search_off
                        : Icons.directions_car_outlined,
                    title: filtered ? 'No ride matches' : 'No rides yet',
                    message: filtered
                        ? 'Try a different place, or clear the search.'
                        : 'Nobody is offering a ride right now. '
                              'Tap Offer a ride to put yours on the board.',
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                    itemCount: rides.length,
                    itemBuilder: (context, index) {
                      final ride = rides[index];
                      return RideCard(
                        ride: ride,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                RideDetailsScreen(store: store, ride: ride),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
