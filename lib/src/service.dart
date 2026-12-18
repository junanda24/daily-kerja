/// Length-of-service arithmetic that does not drift on month ends.
library;

/// Completed service between two dates.
class ServicePeriod {
  const ServicePeriod({
    required this.completedYears,
    required this.completedMonths,
    required this.extraDays,
  });

  /// Whole years — what the severance/UPMK tables key on.
  final int completedYears;

  /// Whole months in total — what THR and PKWT compensation key on.
  final int completedMonths;

  /// Days beyond the last whole month.
  final int extraDays;

  @override
  String toString() =>
      '$completedYears years, ${completedMonths % 12} months, $extraDays days';
}

DateTime _addMonths(DateTime start, int months) {
  final total = (start.year * 12 + (start.month - 1)) + months;
  final year = total ~/ 12;
  final month = total % 12 + 1;
  // Clamp the day to the target month's length (31 Jan + 1 month = 28/29 Feb).
  final lastDay = DateTime(year, month + 1, 0).day;
  final day = start.day < lastDay ? start.day : lastDay;
  return DateTime(year, month, day);
}

/// Service from [start] (first working day) to [end] (last working day,
/// inclusive of the anniversary: starting 1 Jul 2019, 1 Jul 2026 completes
/// 7 years). Time-of-day is ignored.
ServicePeriod servicePeriod(DateTime start, DateTime end) {
  final s = DateTime(start.year, start.month, start.day);
  final e = DateTime(end.year, end.month, end.day);
  if (e.isBefore(s)) {
    throw ArgumentError('end must not be before start');
  }
  var months = (e.year - s.year) * 12 + (e.month - s.month);
  if (_addMonths(s, months).isAfter(e)) months--;
  final anchor = _addMonths(s, months);
  return ServicePeriod(
    completedYears: months ~/ 12,
    completedMonths: months,
    extraDays: e.difference(anchor).inDays,
  );
}
