class SlotDataModel {
  final List<Map<String, dynamic>> availableSlots;
  final List<Map<String, dynamic>> bookedSlots;

  SlotDataModel({required this.availableSlots, required this.bookedSlots});

  SlotDataModel.empty()
      : availableSlots = [],
        bookedSlots = [];

  factory SlotDataModel.fromApiResponse(Map<String, dynamic> response) {
    final availableSlots = _parseSlots(response['available_slots']);
    final bookedSlots = _parseSlots(response['booked_slots']);

    return SlotDataModel(
      availableSlots: availableSlots,
      bookedSlots: bookedSlots,
    );
  }

  static List<Map<String, dynamic>> _parseSlots(dynamic rawSlots) {
    if (rawSlots is! List) return [];

    return rawSlots.whereType<Map<String, dynamic>>().map((slot) {
      final startTime = slot['start_time']?.toString() ?? '';
      final endTime = slot['end_time']?.toString() ?? '';
      final normalized = Map<String, dynamic>.from(slot);
      normalized['displayStartTime'] = formatTimeTo12Hour(startTime);
      normalized['displayEndTime'] = formatTimeTo12Hour(endTime);
      normalized['displayLabel'] =
          '${normalized['displayStartTime']} - ${normalized['displayEndTime']}';
      return normalized;
    }).toList();
  }

  static String formatTimeTo12Hour(String? value) {
    if (value == null || value.trim().isEmpty) return '';
    final trimmed = value.trim();
    final parts = trimmed.split(':');
    if (parts.length < 2) return trimmed;

    final hour = int.tryParse(parts[0]);
    final minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return trimmed;

    final safeHour = hour % 24;
    final suffix = safeHour >= 12 ? 'PM' : 'AM';
    final displayHour = safeHour % 12 == 0 ? 12 : safeHour % 12;
    final displayMinute = minute.toString().padLeft(2, '0');
    return '${displayHour.toString().padLeft(2, '0')}:$displayMinute $suffix';
  }

  static String sanitizeDisplayName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Unknown';

    final normalized = name.replaceAll(RegExp(r'\s+'), ' ');
    if (normalized.toLowerCase().startsWith('dr.')) {
      final withoutPrefix = normalized.substring(3).trim();
      if (withoutPrefix.isNotEmpty) {
        return withoutPrefix.startsWith('Dr.')
            ? sanitizeDisplayName(withoutPrefix)
            : 'Dr. $withoutPrefix';
      }
    }

    return normalized;
  }
}
