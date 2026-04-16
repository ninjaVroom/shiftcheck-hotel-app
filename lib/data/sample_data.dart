import 'package:flutter/material.dart';
import '../models/shift.dart';
import '../models/user_profile.dart';

final kCurrentUser = UserProfile(
  id: 'u-001',
  fullName: 'Sarah Chen',
  email: 'sarah.chen@grandhotel.com',
  role: 'Front Desk Associate',
  department: 'Front Desk',
  employeeId: 'EMP-2847',
  joinedDate: DateTime(2022, 3, 15),
);

final _today = DateTime.now();

DateTime _day(int offset) =>
    DateTime(_today.year, _today.month, _today.day + offset);

final List<Shift> kSampleShifts = [
  Shift(
    id: 's-001',
    date: _day(0),
    startTime: const TimeOfDay(hour: 9, minute: 0),
    endTime: const TimeOfDay(hour: 17, minute: 0),
    type: ShiftType.morning,
    status: ShiftStatus.active,
    department: 'Front Desk',
  ),
  Shift(
    id: 's-002',
    date: _day(1),
    startTime: const TimeOfDay(hour: 9, minute: 0),
    endTime: const TimeOfDay(hour: 17, minute: 0),
    type: ShiftType.morning,
    status: ShiftStatus.upcoming,
    department: 'Front Desk',
  ),
  Shift(
    id: 's-003',
    date: _day(3),
    startTime: const TimeOfDay(hour: 14, minute: 0),
    endTime: const TimeOfDay(hour: 22, minute: 0),
    type: ShiftType.afternoon,
    status: ShiftStatus.upcoming,
    department: 'Concierge',
  ),
  Shift(
    id: 's-004',
    date: _day(5),
    startTime: const TimeOfDay(hour: 22, minute: 0),
    endTime: const TimeOfDay(hour: 6, minute: 0),
    type: ShiftType.night,
    status: ShiftStatus.upcoming,
    department: 'Front Desk',
  ),
  Shift(
    id: 's-005',
    date: _day(-1),
    startTime: const TimeOfDay(hour: 9, minute: 0),
    endTime: const TimeOfDay(hour: 17, minute: 0),
    type: ShiftType.morning,
    status: ShiftStatus.completed,
    department: 'Front Desk',
    hoursWorked: 7.8,
  ),
  Shift(
    id: 's-006',
    date: _day(-3),
    startTime: const TimeOfDay(hour: 14, minute: 0),
    endTime: const TimeOfDay(hour: 22, minute: 0),
    type: ShiftType.afternoon,
    status: ShiftStatus.completed,
    department: 'Front Desk',
    hoursWorked: 8.0,
  ),
  Shift(
    id: 's-007',
    date: _day(-5),
    startTime: const TimeOfDay(hour: 9, minute: 0),
    endTime: const TimeOfDay(hour: 17, minute: 0),
    type: ShiftType.morning,
    status: ShiftStatus.completed,
    department: 'Concierge',
    hoursWorked: 8.0,
  ),
  Shift(
    id: 's-008',
    date: _day(-7),
    startTime: const TimeOfDay(hour: 18, minute: 0),
    endTime: const TimeOfDay(hour: 23, minute: 0),
    type: ShiftType.evening,
    status: ShiftStatus.completed,
    department: 'Front Desk',
    hoursWorked: 5.0,
  ),
];

Shift? get kActiveShift {
  try {
    return kSampleShifts.firstWhere((s) => s.status == ShiftStatus.active);
  } catch (_) {
    return null;
  }
}

List<Shift> get kUpcomingShifts => (kSampleShifts
      .where((s) =>
          s.status == ShiftStatus.upcoming || s.status == ShiftStatus.active)
      .toList()
    ..sort((a, b) => a.date.compareTo(b.date)));

List<Shift> get kPastShifts => (kSampleShifts
      .where((s) =>
          s.status == ShiftStatus.completed ||
          s.status == ShiftStatus.cancelled)
      .toList()
    ..sort((a, b) => b.date.compareTo(a.date)));

double get kHoursThisWeek {
  final weekStart = _day(-7);
  return kSampleShifts
      .where((s) =>
          s.status == ShiftStatus.completed && s.date.isAfter(weekStart))
      .fold(0.0, (sum, s) => sum + (s.hoursWorked ?? 0));
}
