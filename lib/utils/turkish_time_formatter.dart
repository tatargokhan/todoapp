import 'package:flutter/material.dart';

class TurkishTimeFormatter {
  static String formatTimeOfDay(TimeOfDay time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String formatTimeOfDayWithContext(BuildContext context, TimeOfDay time) {
    // Always use 24-hour format for Turkish
    return formatTimeOfDay(time);
  }

  static String formatDateTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }

  static String formatDateTimeWithDate(DateTime dateTime) {
    const months = [
      'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
      'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
    ];
    
    final day = dateTime.day;
    final month = months[dateTime.month - 1];
    final year = dateTime.year;
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    
    return '$day $month $year, $hour:$minute';
  }

  static String formatRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inDays == 0) {
      return 'Bugün ${formatDateTime(dateTime)}';
    } else if (difference.inDays == 1) {
      return 'Dün ${formatDateTime(dateTime)}';
    } else if (difference.inDays == -1) {
      return 'Yarın ${formatDateTime(dateTime)}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} gün önce';
    } else {
      return '${-difference.inDays} gün sonra';
    }
  }

  static TimeOfDay parseTimeString(String timeString) {
    final parts = timeString.split(':');
    if (parts.length != 2) {
      throw FormatException('Invalid time format: $timeString');
    }
    
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    
    return TimeOfDay(hour: hour, minute: minute);
  }

  static bool isValidTimeString(String timeString) {
    try {
      parseTimeString(timeString);
      return true;
    } catch (e) {
      return false;
    }
  }
}