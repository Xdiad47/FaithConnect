import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class DateFormatter {
  // Format: "2 hours ago"
  static String timeAgo(DateTime dateTime) {
    return timeago.format(dateTime, locale: 'en'); // ✅ Changed from 'en_short' to 'en'
  }


  // Format: "Jan 8, 2026"
  static String formatDate(DateTime dateTime) {
    return DateFormat('MMM d, y').format(dateTime);
  }

  // Format: "10:30 PM"
  static String formatTime(DateTime dateTime) {
    return DateFormat('h:mm a').format(dateTime);
  }

  // Format: "Jan 8 at 10:30 PM"
  static String formatDateTime(DateTime dateTime) {
    return DateFormat('MMM d \'at\' h:mm a').format(dateTime);
  }

  // Format: "Today", "Yesterday", or date
  static String formatChatDate(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final messageDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (messageDate == today) {
      return 'Today';
    } else if (messageDate == yesterday) {
      return 'Yesterday';
    } else {
      return formatDate(dateTime);
    }
  }
}
