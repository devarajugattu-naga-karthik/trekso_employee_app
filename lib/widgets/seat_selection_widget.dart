import 'package:material_ui/material_ui.dart';
class SeatSelectionWidget extends StatefulWidget {
  const SeatSelectionWidget({super.key});

  @override
  State<SeatSelectionWidget> createState() {
    return _SeatSelectionWidgetState();
  }
}

class _SeatSelectionWidgetState
    extends State<SeatSelectionWidget> {

  final Set<int> selectedSeats = {};

  final int totalSeats = 12;

  void toggleSeat(int seatNumber) {
    setState(() {
      if (selectedSeats.contains(seatNumber)) {
        selectedSeats.remove(seatNumber);
      } else {
        selectedSeats.add(seatNumber);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Text(
          'Select Your Bus Seats',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: List.generate(totalSeats, (index) {
            final seatNumber = index + 1;

            final isSelected =
                selectedSeats.contains(seatNumber);

            return ElevatedButton(
              onPressed: () => toggleSeat(seatNumber),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                    isSelected ? Colors.green : Colors.grey,
                foregroundColor: Colors.white,
                minimumSize: const Size(65, 50),
              ),
              child: Text('S$seatNumber'),
            );
          }),
        ),

        const SizedBox(height: 20),

        Text(
          'Selected Seats: ${selectedSeats.length}',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}