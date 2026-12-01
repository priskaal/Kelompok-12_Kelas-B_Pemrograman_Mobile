import 'package:intl/intl.dart';

/// Indonesian date/time formatting helpers.
class DateFormatter {
  DateFormatter._();

  static final DateFormat _shortFormat = DateFormat(
    'd MMM yyyy, HH.mm',
    'id_ID',
  );
  static final DateFormat _dateOnlyFormat = DateFormat('d MMMM yyyy', 'id_ID');

  /// Formats [dateTime] in local timezone, or returns a safe placeholder when
  /// a Firestore server timestamp is still resolving.
  static String format(DateTime? dateTime) {
    if (dateTime == null) {
      return 'Menunggu sinkronisasi server';
    }
    return _shortFormat.format(dateTime.toLocal());
  }

  static String formatDateOnly(DateTime? dateTime) {
    if (dateTime == null) return 'Belum diisi';
    return _dateOnlyFormat.format(dateTime.toLocal());
  }
}
