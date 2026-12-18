import 'package:intl/intl.dart';

/// Single source for the device's real current date and time.
///
/// Nothing in this app should ever use a hardcoded demo date.
class LiveDateService {
  const LiveDateService();

  DateTime now() => DateTime.now();

  int currentYear() => DateTime.now().year;

  String formatDate(DateTime value) =>
      DateFormat('EEEE, d MMMM yyyy').format(value);

  String formatTime(DateTime value) => DateFormat('h:mm a').format(value);

  String formatDateTime(DateTime value) =>
      '${formatDate(value)}  •  ${formatTime(value)}';
}
