import 'package:intl/intl.dart';

/// Date and time presentation helpers shared by mobile and admin.
abstract final class DateTimeUtils {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _shortDateTimeFormat =
      DateFormat('dd MMM yyyy, HH:mm');
  static final DateFormat _timeFormat = DateFormat('HH:mm');

  static String formatDate(DateTime? value) =>
      value == null ? '—' : _dateFormat.format(value);

  static String formatDateTime(DateTime? value) =>
      value == null ? '—' : _shortDateTimeFormat.format(value);

  static String formatTime(DateTime? value) =>
      value == null ? '—' : _timeFormat.format(value);

  static String greeting([DateTime? now]) {
    final hour = (now ?? DateTime.now()).hour;
    if (hour < 12) {
      return 'Good morning';
    }
    if (hour < 17) {
      return 'Good afternoon';
    }
    return 'Good evening';
  }

  static String relative(DateTime value, {DateTime? now}) {
    final difference = (now ?? DateTime.now()).difference(value);
    if (difference.isNegative) {
      return formatDate(value);
    }
    if (difference.inMinutes < 1) {
      return 'Just now';
    }
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} min ago';
    }
    if (difference.inHours < 24) {
      return '${difference.inHours} hr ago';
    }
    if (difference.inDays < 7) {
      return '${difference.inDays} d ago';
    }
    return formatDate(value);
  }

  static String fileStamp([DateTime? value]) =>
      DateFormat('yyyyMMdd_HHmm').format(value ?? DateTime.now());
}
