/// Severance under Law 27/2026 on Labour Protection (in force
/// 28 October 2026), with a diff against the PP 35/2021 multipliers
/// it replaced.
library;

/// Why the employment ended. Multipliers follow UU 27/2026.
enum TerminationReason {
  /// Merger/takeover/split; employee does not want to continue. Art. 236(1).
  mergerEmployeeRefuses,

  /// Merger/takeover/split; employer does not accept the employee. Art. 236(2).
  mergerEmployerRefuses,

  /// Company closes after two consecutive years of losses. Art. 237.
  closureAfterLosses,

  /// Company closes permanently by the owner's decision. Art. 238.
  closureByOwner,

  /// Force majeure. Art. 239.
  forceMajeure,

  /// Suspension of debt payments (PKPU) or bankruptcy. Art. 240.
  bankruptcy,

  /// Employer misconduct; employee asks the court to end it. Art. 241(1).
  employerMisconduct,

  /// Employee's termination request rejected; employer not at fault. Art. 241(2).
  requestRejected,

  /// Resignation meeting the Art. 231(i) conditions. Art. 242.
  resignation,

  /// Absent 5+ consecutive working days without valid explanation. Art. 243.
  absentFiveDays,

  /// Breach of rules after three warning letters. Art. 244.
  breachAfterWarnings,

  /// Detained 6 months, no loss to the company. Art. 245(4).
  detainedNoLoss,

  /// Detained 6 months causing loss, or convicted earlier. Art. 245(3)/(6).
  detainedWithLoss,

  /// Long illness or work-accident disability over 12 months. Art. 246.
  longIllness,

  /// Retirement. Art. 247.
  retirement,

  /// Death; paid to the heirs. Art. 249.
  death,
}

class _Multipliers {
  const _Multipliers(this.severance, this.longService,
      {this.separationPay = false});
  final double severance;
  final double longService;
  final bool separationPay;
}

/// UU 27/2026 multipliers. Note there is no 0.5x anywhere; that was PP 35/2021.
const _uu272026 = <TerminationReason, _Multipliers>{
  TerminationReason.mergerEmployeeRefuses: _Multipliers(1, 1),
  TerminationReason.mergerEmployerRefuses: _Multipliers(2, 1),
  TerminationReason.closureAfterLosses: _Multipliers(1, 1),
  TerminationReason.closureByOwner: _Multipliers(1, 1.5),
  TerminationReason.forceMajeure: _Multipliers(1, 1),
  TerminationReason.bankruptcy: _Multipliers(1, 1),
  TerminationReason.employerMisconduct: _Multipliers(2, 1),
  TerminationReason.requestRejected: _Multipliers(0, 0),
  TerminationReason.resignation: _Multipliers(0, 0, separationPay: true),
  TerminationReason.absentFiveDays: _Multipliers(0, 0, separationPay: true),
  TerminationReason.breachAfterWarnings: _Multipliers(1, 1),
  TerminationReason.detainedNoLoss: _Multipliers(0, 1),
  TerminationReason.detainedWithLoss: _Multipliers(0, 0, separationPay: true),
  TerminationReason.longIllness: _Multipliers(2, 2),
  TerminationReason.retirement: _Multipliers(2, 1),
  TerminationReason.death: _Multipliers(2, 1),
};

/// PP 35/2021 multipliers where a legacy equivalent exists; null where the
/// old regime had no comparable ground (or no separation-pay floor).
const _pp352021 = <TerminationReason, _Multipliers?>{
  TerminationReason.mergerEmployeeRefuses: _Multipliers(1, 1),
  TerminationReason.mergerEmployerRefuses: _Multipliers(1, 1),
  TerminationReason.closureAfterLosses: _Multipliers(0.5, 1),
  TerminationReason.closureByOwner: _Multipliers(1, 1),
  TerminationReason.forceMajeure: _Multipliers(0.5, 1),
  TerminationReason.bankruptcy: _Multipliers(0.5, 1),
  TerminationReason.employerMisconduct: _Multipliers(1, 1),
  TerminationReason.requestRejected: null,
  TerminationReason.resignation: _Multipliers(0, 0, separationPay: true),
  TerminationReason.absentFiveDays: _Multipliers(0, 0, separationPay: true),
  TerminationReason.breachAfterWarnings: _Multipliers(0.5, 1),
  TerminationReason.detainedNoLoss: null,
  TerminationReason.detainedWithLoss: null,
  TerminationReason.longIllness: _Multipliers(2, 1),
  TerminationReason.retirement: _Multipliers(1.75, 1),
  TerminationReason.death: _Multipliers(2, 1),
};

/// Months of wage owed as uang pesangon for [completedYears] of service.
int severanceMonths(int completedYears) {
  if (completedYears < 0) {
    throw ArgumentError.value(completedYears, 'completedYears', 'must be >= 0');
  }
  return completedYears >= 8 ? 9 : completedYears + 1;
}

/// Months of wage owed as UPMK (long-service pay) for [completedYears].
int longServiceMonths(int completedYears) {
  if (completedYears < 0) {
    throw ArgumentError.value(completedYears, 'completedYears', 'must be >= 0');
  }
  if (completedYears < 3) return 0;
  if (completedYears >= 24) return 10;
  return 2 + (completedYears - 3) ~/ 3;
}

/// One line of a severance breakdown.
class SeveranceLine {
  const SeveranceLine(this.label, this.amount);
  final String label;

  /// Rupiah.
  final int amount;

  @override
  String toString() => '$label: Rp$amount';
}

/// Full severance result; [lines] sums to [total].
class SeveranceResult {
  const SeveranceResult({
    required this.reason,
    required this.severancePay,
    required this.longServicePay,
    required this.compensationForRights,
    required this.separationPay,
    required this.lines,
  });

  final TerminationReason reason;

  /// Uang pesangon, after the reason multiplier. Rupiah.
  final int severancePay;

  /// UPMK, after the reason multiplier. Rupiah.
  final int longServicePay;

  /// UPH: unused leave + relocation + other rights. Rupiah.
  final int compensationForRights;

  /// Uang pisah (resignation/absence/detention cases). Rupiah.
  final int separationPay;

  final List<SeveranceLine> lines;

  int get total =>
      severancePay + longServicePay + compensationForRights + separationPay;

  /// Final PPh 21 if [total] is paid as a lump sum (PP 68/2009).
  int get lumpSumTax => severanceTax(total);

  int get netAfterTax => total - lumpSumTax;
}

int _round(double v) => v.round();

SeveranceResult _compute({
  required int monthlyWage,
  required int completedYears,
  required TerminationReason reason,
  required _Multipliers m,
  required bool separationFloor,
  int unusedLeaveDays = 0,
  int workDaysPerWeek = 6,
  int relocationCost = 0,
  int otherRights = 0,
  int? companySeparationPay,
}) {
  if (monthlyWage < 0) {
    throw ArgumentError.value(monthlyWage, 'monthlyWage', 'must be >= 0');
  }
  if (workDaysPerWeek != 5 && workDaysPerWeek != 6) {
    throw ArgumentError.value(
        workDaysPerWeek, 'workDaysPerWeek', 'must be 5 or 6');
  }
  final upMonths = severanceMonths(completedYears);
  final upmkMonths = longServiceMonths(completedYears);
  final severancePay = _round(upMonths * m.severance * monthlyWage);
  final longServicePay = _round(upmkMonths * m.longService * monthlyWage);

  // UPH: leave is valued at wage/25 (6-day week) or wage/21 (5-day week).
  final leaveValue = unusedLeaveDays == 0
      ? 0
      : _round(
          unusedLeaveDays * monthlyWage / (workDaysPerWeek == 6 ? 25 : 21));
  final uph = leaveValue + relocationCost + otherRights;

  var separationPay = 0;
  if (m.separationPay) {
    // UU 27/2026 Art. 233: company rules set the amount, but if they are
    // silent the floor is one month's wage; a higher company amount wins.
    final floor = separationFloor ? monthlyWage : 0;
    separationPay =
        (companySeparationPay ?? 0) > floor ? companySeparationPay! : floor;
  }

  final lines = <SeveranceLine>[
    if (severancePay > 0 || m.severance > 0)
      SeveranceLine(
          'Uang pesangon ($upMonths months x ${m.severance})', severancePay),
    if (longServicePay > 0 || m.longService > 0)
      SeveranceLine(
          'UPMK ($upmkMonths months x ${m.longService})', longServicePay),
    if (leaveValue > 0)
      SeveranceLine('UPH - unused leave ($unusedLeaveDays days)', leaveValue),
    if (relocationCost > 0) SeveranceLine('UPH - relocation', relocationCost),
    if (otherRights > 0) SeveranceLine('UPH - other rights', otherRights),
    if (separationPay > 0) SeveranceLine('Uang pisah', separationPay),
  ];

  return SeveranceResult(
    reason: reason,
    severancePay: severancePay,
    longServicePay: longServicePay,
    compensationForRights: uph,
    separationPay: separationPay,
    lines: List.unmodifiable(lines),
  );
}

/// Severance owed under UU 27/2026.
///
/// [monthlyWage] is basic pay plus fixed allowances (Art. 234); for
/// daily-paid workers pass 30x the daily wage. Amounts are minimums — a
/// contract or collective agreement may pay more, never less.
SeveranceResult severance({
  required int monthlyWage,
  required int completedYears,
  required TerminationReason reason,
  int unusedLeaveDays = 0,
  int workDaysPerWeek = 6,
  int relocationCost = 0,
  int otherRights = 0,
  int? companySeparationPay,
}) =>
    _compute(
      monthlyWage: monthlyWage,
      completedYears: completedYears,
      reason: reason,
      m: _uu272026[reason]!,
      separationFloor: true,
      unusedLeaveDays: unusedLeaveDays,
      workDaysPerWeek: workDaysPerWeek,
      relocationCost: relocationCost,
      otherRights: otherRights,
      companySeparationPay: companySeparationPay,
    );

/// The same case under the old PP 35/2021 multipliers, or null when the old
/// regime had no equivalent ground. Uang pisah had no statutory floor then,
/// so only a company-set amount is counted.
SeveranceResult? severanceLegacyPP35({
  required int monthlyWage,
  required int completedYears,
  required TerminationReason reason,
  int unusedLeaveDays = 0,
  int workDaysPerWeek = 6,
  int relocationCost = 0,
  int otherRights = 0,
  int? companySeparationPay,
}) {
  final m = _pp352021[reason];
  if (m == null) return null;
  return _compute(
    monthlyWage: monthlyWage,
    completedYears: completedYears,
    reason: reason,
    m: m,
    separationFloor: false,
    unusedLeaveDays: unusedLeaveDays,
    workDaysPerWeek: workDaysPerWeek,
    relocationCost: relocationCost,
    otherRights: otherRights,
    companySeparationPay: companySeparationPay,
  );
}

/// New-law total minus old-law total for the same case; null when there is
/// no legacy equivalent. This is the amount a PP 35/2021-era spreadsheet
/// would under-quote.
int? regimeDelta({
  required int monthlyWage,
  required int completedYears,
  required TerminationReason reason,
  int unusedLeaveDays = 0,
  int workDaysPerWeek = 6,
  int relocationCost = 0,
  int otherRights = 0,
  int? companySeparationPay,
}) {
  final legacy = severanceLegacyPP35(
    monthlyWage: monthlyWage,
    completedYears: completedYears,
    reason: reason,
    unusedLeaveDays: unusedLeaveDays,
    workDaysPerWeek: workDaysPerWeek,
    relocationCost: relocationCost,
    otherRights: otherRights,
    companySeparationPay: companySeparationPay,
  );
  if (legacy == null) return null;
  final current = severance(
    monthlyWage: monthlyWage,
    completedYears: completedYears,
    reason: reason,
    unusedLeaveDays: unusedLeaveDays,
    workDaysPerWeek: workDaysPerWeek,
    relocationCost: relocationCost,
    otherRights: otherRights,
    companySeparationPay: companySeparationPay,
  );
  return current.total - legacy.total;
}

/// Final PPh 21 on severance paid in a lump sum (or instalments within two
/// calendar years), PP 68/2009 layers. No PTKP deduction.
int severanceTax(int gross) {
  if (gross < 0) throw ArgumentError.value(gross, 'gross', 'must be >= 0');
  const layers = <(int, double)>[
    (50000000, 0.0),
    (100000000, 0.05),
    (500000000, 0.15),
    (1 << 62, 0.25),
  ];
  var tax = 0.0;
  var lower = 0;
  for (final (upper, rate) in layers) {
    if (gross <= lower) break;
    final taxable = (gross < upper ? gross : upper) - lower;
    tax += taxable * rate;
    lower = upper;
  }
  return tax.round();
}
