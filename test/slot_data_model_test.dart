import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_booking_app/models/slot_data_model.dart';

void main() {
  group('SlotDataModel', () {
    test('parses API slot payloads and formats display times', () {
      final model = SlotDataModel.fromApiResponse({
        'available_slots': [
          {
            'slot_id': 'slot-1',
            'start_time': '15:25',
            'end_time': '15:50',
          }
        ],
        'booked_slots': [
          {
            'slot_id': 'slot-2',
            'start_time': '16:00',
            'end_time': '16:20',
          }
        ],
      });

      expect(model.availableSlots.length, 1);
      expect(model.bookedSlots.length, 1);
      expect(model.availableSlots.first['displayStartTime'], '03:25 PM');
      expect(model.availableSlots.first['displayEndTime'], '03:50 PM');
    });

    test('removes duplicate doctor prefix from display names', () {
      expect(
          SlotDataModel.sanitizeDisplayName('Dr. Dr. Karthik'), 'Dr. Karthik');
      expect(SlotDataModel.sanitizeDisplayName('Dr. Ananya Rao'),
          'Dr. Ananya Rao');
      expect(SlotDataModel.sanitizeDisplayName('Karthik'), 'Karthik');
    });
  });
}
