import 'package:daily_kerja/daily_kerja.dart';

String rp(int v) {
  final s = v.toString();
  final buf = StringBuffer('Rp');
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write('.');
    buf.write(s[i]);
  }
  return buf.toString();
}

void main() {
  // Operator, joined 1 July 2019, plant closes after two years of losses.
  // Last day 19 December 2026, wage (basic + fixed) Rp9,000,000.
  final service = servicePeriod(DateTime(2019, 7, 1), DateTime(2026, 12, 19));
  print('Service: $service');

  final result = severance(
    monthlyWage: 9000000,
    completedYears: service.completedYears,
    reason: TerminationReason.closureAfterLosses,
    unusedLeaveDays: 4,
  );
  for (final line in result.lines) {
    print('  ${line.label}: ${rp(line.amount)}');
  }
  print('Total owed (UU 27/2026): ${rp(result.total)}');
  print('Final tax if lump sum:   ${rp(result.lumpSumTax)}');
  print('Net:                     ${rp(result.netAfterTax)}');

  final delta = regimeDelta(
    monthlyWage: 9000000,
    completedYears: service.completedYears,
    reason: TerminationReason.closureAfterLosses,
    unusedLeaveDays: 4,
  );
  print('A PP 35/2021-era spreadsheet would under-quote by ${rp(delta!)} '
      '(the old 0.5x multiplier is gone).');

  final contributions = bpjs(monthlyWage: 9000000);
  print(
      '\nBPJS on Rp9.000.000: employee ${rp(contributions.employeeTotal)}/month, '
      'employer ${rp(contributions.employerTotal)}/month on top.');
  print(
      'THR after 8 months: ${rp(thr(monthlyWage: 9000000, monthsOfService: 8))}');
  print('3h weekday overtime: '
      '${rp(overtimePay(basis: 9000000, hours: 3, day: OvertimeDay.workingDay))}');
}
