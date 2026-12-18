/// THR, overtime, BPJS contributions and PKWT compensation.
library;

void _requireNonNegative(int v, String name) {
  if (v < 0) throw ArgumentError.value(v, name, 'must be >= 0');
}

/// Religious holiday allowance (THR), Permenaker 6/2016: one month's wage
/// at 12+ months of service, pro-rata from 1 month, nothing under 1 month.
/// Due no later than 7 days before the employee's religious holiday.
int thr({required int monthlyWage, required int monthsOfService}) {
  _requireNonNegative(monthlyWage, 'monthlyWage');
  _requireNonNegative(monthsOfService, 'monthsOfService');
  if (monthsOfService < 1) return 0;
  if (monthsOfService >= 12) return monthlyWage;
  return (monthsOfService / 12 * monthlyWage).round();
}

/// Overtime wage basis: basic + fixed allowances, but if that is under 75%
/// of the total wage (i.e. variable allowances dominate), 75% of total
/// (PP 35/2021 Art. 32, carried over under UU 27/2026).
int overtimeBasis({
  required int basicWage,
  int fixedAllowances = 0,
  int variableAllowances = 0,
}) {
  _requireNonNegative(basicWage, 'basicWage');
  _requireNonNegative(fixedAllowances, 'fixedAllowances');
  _requireNonNegative(variableAllowances, 'variableAllowances');
  final fixed = basicWage + fixedAllowances;
  final total = fixed + variableAllowances;
  final floor = (0.75 * total).round();
  return fixed > floor ? fixed : floor;
}

enum OvertimeDay {
  /// Normal working day: 1.5x first hour, 2x after.
  workingDay,

  /// Weekly rest day or public holiday: 2x/3x/4x tiers by work pattern.
  restDayOrHoliday,
}

/// Sum of hourly-rate multipliers for [hours] of overtime.
double overtimeMultiplier({
  required int hours,
  required OvertimeDay day,
  int workDaysPerWeek = 5,
  bool shortestDay = false,
}) {
  _requireNonNegative(hours, 'hours');
  if (workDaysPerWeek != 5 && workDaysPerWeek != 6) {
    throw ArgumentError.value(
        workDaysPerWeek, 'workDaysPerWeek', 'must be 5 or 6');
  }
  if (hours == 0) return 0;
  if (day == OvertimeDay.workingDay) {
    return 1.5 + 2.0 * (hours - 1);
  }
  // Rest day / holiday tiers (PP 35/2021 Art. 31(2)-(3)).
  final (twoX, threeX) = switch ((workDaysPerWeek, shortestDay)) {
    (6, true) => (5, 1), // hours 1-5 at 2x, hour 6 at 3x, rest 4x
    (6, false) => (7, 1), // hours 1-7 at 2x, hour 8 at 3x, rest 4x
    _ => (8, 1), // 5-day: hours 1-8 at 2x, hour 9 at 3x, rest 4x
  };
  var remaining = hours;
  var sum = 0.0;
  final at2 = remaining < twoX ? remaining : twoX;
  sum += at2 * 2;
  remaining -= at2;
  final at3 = remaining < threeX ? remaining : threeX;
  sum += at3 * 3;
  remaining -= at3;
  sum += remaining * 4;
  return sum;
}

/// Overtime pay in rupiah. Hourly wage is basis/173 (Art. 116 UU 27/2026).
/// Only whole hours count. Working-day overtime is capped by law at
/// 4 hours/day and 18 hours/week; this computes pay, it does not police
/// the cap.
int overtimePay({
  required int basis,
  required int hours,
  required OvertimeDay day,
  int workDaysPerWeek = 5,
  bool shortestDay = false,
}) {
  _requireNonNegative(basis, 'basis');
  final mult = overtimeMultiplier(
    hours: hours,
    day: day,
    workDaysPerWeek: workDaysPerWeek,
    shortestDay: shortestDay,
  );
  return (mult * basis / 173).round();
}

/// Monthly wage equivalent for a daily-paid worker (overtime basis):
/// 25x daily wage on a 6-day week, 21x on a 5-day week.
int monthlyFromDaily({required int dailyWage, int workDaysPerWeek = 6}) {
  _requireNonNegative(dailyWage, 'dailyWage');
  if (workDaysPerWeek != 5 && workDaysPerWeek != 6) {
    throw ArgumentError.value(
        workDaysPerWeek, 'workDaysPerWeek', 'must be 5 or 6');
  }
  return dailyWage * (workDaysPerWeek == 6 ? 25 : 21);
}

/// JKK (work-accident) employer rate by risk class 1-5.
double jkkRate(int riskClass) => switch (riskClass) {
      1 => 0.0024,
      2 => 0.0054,
      3 => 0.0089,
      4 => 0.0127,
      5 => 0.0174,
      _ => throw ArgumentError.value(riskClass, 'riskClass', 'must be 1-5'),
    };

/// One BPJS programme's split for a month.
class BpjsLine {
  const BpjsLine(this.programme, this.employer, this.employee);
  final String programme;

  /// Rupiah per month.
  final int employer;
  final int employee;

  @override
  String toString() => '$programme: employer Rp$employer, employee Rp$employee';
}

class BpjsResult {
  const BpjsResult(this.lines);
  final List<BpjsLine> lines;

  int get employerTotal => lines.fold(0, (s, l) => s + l.employer);
  int get employeeTotal => lines.fold(0, (s, l) => s + l.employee);

  /// What the employee actually loses from take-home pay.
  int get takeHomeDeduction => employeeTotal;

  /// Total cost of employing, on top of the wage itself.
  int get employerCostOnTop => employerTotal;
}

/// BPJS contributions for a wage-earning employee (PPU), December 2026
/// rules. [jpWageCap] defaults to the March 2026 cap of Rp11,086,300;
/// it is re-indexed every March, so pass the current value in later years.
/// [extraFamilyMembers] adds 1% of the health basis to the employee share
/// per additional family member beyond the covered five.
BpjsResult bpjs({
  required int monthlyWage,
  int jkkRiskClass = 1,
  int jpWageCap = 11086300,
  int healthWageCap = 12000000,
  int extraFamilyMembers = 0,
}) {
  _requireNonNegative(monthlyWage, 'monthlyWage');
  _requireNonNegative(extraFamilyMembers, 'extraFamilyMembers');
  final healthBase = monthlyWage < healthWageCap ? monthlyWage : healthWageCap;
  final jpBase = monthlyWage < jpWageCap ? monthlyWage : jpWageCap;
  int pct(int base, double rate) => (base * rate).round();
  return BpjsResult(List.unmodifiable([
    BpjsLine('BPJS Kesehatan', pct(healthBase, 0.04),
        pct(healthBase, 0.01 + 0.01 * extraFamilyMembers)),
    BpjsLine('JHT', pct(monthlyWage, 0.037), pct(monthlyWage, 0.02)),
    BpjsLine('JP', pct(jpBase, 0.02), pct(jpBase, 0.01)),
    BpjsLine('JKK', pct(monthlyWage, jkkRate(jkkRiskClass)), 0),
    BpjsLine('JKM', pct(monthlyWage, 0.003), 0),
  ]));
}

/// Fixed-term (PKWT) end-of-contract compensation: months/12 x one month's
/// wage (PP 35/2021 formula, still applied under UU 27/2026 Art. 88 until
/// the new government regulation sets the amount). Owed from 1 month of
/// service.
int pkwtCompensation({required int monthlyWage, required int monthsWorked}) {
  _requireNonNegative(monthlyWage, 'monthlyWage');
  _requireNonNegative(monthsWorked, 'monthsWorked');
  if (monthsWorked < 1) return 0;
  return (monthsWorked / 12 * monthlyWage).round();
}

/// Wages owed when either party ends a PKWT early: the remaining contract
/// months at the monthly wage (UU 27/2026 Art. 90).
int pkwtEarlyTermination({
  required int monthlyWage,
  required int remainingMonths,
}) {
  _requireNonNegative(monthlyWage, 'monthlyWage');
  _requireNonNegative(remainingMonths, 'remainingMonths');
  return monthlyWage * remainingMonths;
}
