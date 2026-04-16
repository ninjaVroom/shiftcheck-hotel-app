import 'package:flutter/material.dart';

enum ShiftType { morning, afternoon, evening, night }

enum ShiftStatus { upcoming, active, completed, cancelled }

class Shift {
  const Shift({
    required this.id,
    required this.date,
    required this.startTime,
    required this.endTime,
    required this.type,
    required this.status,
    required this.department,
    this.hoursWorked,
  });

  final String id;
  final DateTime date;
  final TimeOfDay startTime;
  final TimeOfDay endTime;
  final ShiftType type;
  final ShiftStatus status;
  final String department;
  final double? hoursWorked;

  double get scheduledHours {
    final start = startTime.hour + startTime.minute / 60.0;
    final end = endTime.hour + endTime.minute / 60.0;
    return end > start ? end - start : (24 - start) + end;
  }

  String get timeRange {
    String fmt(TimeOfDay t) {
      final h = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
      final m = t.minute.toString().padLeft(2, '0');
      final period = t.period == DayPeriod.am ? 'AM' : 'PM';
      return '$h:$m $period';
    }
    return '${fmt(startTime)} – ${fmt(endTime)}';
  }
}
