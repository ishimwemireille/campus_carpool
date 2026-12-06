import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../services/store.dart';

/// A driver fills this in to put a ride on the board.
class OfferRideScreen extends StatefulWidget {
  const OfferRideScreen({super.key, required this.store});

  final Store store;

  @override
  State<OfferRideScreen> createState() => _OfferRideScreenState();
}

class _OfferRideScreenState extends State<OfferRideScreen> {
  final fromController = TextEditingController();
  final toController = TextEditingController(text: 'AUCA Gishushu');
  final priceController = TextEditingController(text: '1000');
  final noteController = TextEditingController();

  DateTime date = DateTime.now();
  TimeOfDay time = TimeOfDay.now();
  int seats = 3;
  String? error;

  @override
  void dispose() {
    fromController.dispose();
    toController.dispose();
    priceController.dispose();
    noteController.dispose();
    super.dispose();
  }

  DateTime get departure =>
      DateTime(date.year, date.month, date.day, time.hour, time.minute);

  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: date,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: now.add(const Duration(days: 60)),
    );
    if (picked != null) setState(() => date = picked);
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(context: context, initialTime: time);
    if (picked != null) setState(() => time = picked);
  }

  Future<void> publish() async {
    final from = fromController.text.trim();
    final to = toController.text.trim();
    final price = int.tryParse(priceController.text.trim());

    if (from.isEmpty || to.isEmpty) {
      setState(() => error = 'Fill in where the ride starts and ends.');
      return;
    }
    if (from.toLowerCase() == to.toLowerCase()) {
      setState(() => error = 'The start and the destination are the same.');
      return;
    }
    if (price == null || price < 0) {
      setState(() => error = 'The price must be a number, in RWF.');
      return;
    }
    if (departure.isBefore(DateTime.now())) {
      setState(() => error = 'That time has already passed. Pick a later one.');
      return;
    }

    await widget.store.offerRide(
      from: from,
      to: to,
      departure: departure,
      seats: seats,
      pricePerSeat: price,
      note: noteController.text.trim(),
    );

    if (!mounted) return;
    Navigator.pop(context);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Your ride is on the board')));
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Offer a ride')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: fromController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Leaving from',
              hintText: 'Kimironko',
              prefixIcon: Icon(Icons.my_location),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: toController,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Going to',
              prefixIcon: Icon(Icons.place_outlined),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _PickerTile(
                  icon: Icons.calendar_today,
                  label: 'Date',
                  value: DateFormat('EEE d MMM').format(date),
                  onTap: pickDate,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _PickerTile(
                  icon: Icons.schedule,
                  label: 'Time',
                  value: time.format(context),
                  onTap: pickTime,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Seats for passengers',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              for (final n in [1, 2, 3, 4, 5, 6])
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
          TextField(
            controller: priceController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Price per seat (RWF)',
              prefixIcon: Icon(Icons.payments_outlined),
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: noteController,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Note for passengers (optional)',
              hintText: 'Car colour, where exactly you wait',
              prefixIcon: Icon(Icons.sticky_note_2_outlined),
            ),
          ),
          if (error != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: scheme.errorContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 18,
                    color: scheme.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      error!,
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 28),
          FilledButton(onPressed: publish, child: const Text('Publish ride')),
        ],
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: scheme.outlineVariant),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: scheme.primary),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
