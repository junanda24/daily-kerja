import 'package:daily_kerja/daily_kerja.dart';
import 'package:test/test.dart';

void main() {
  group('severance tables', () {
    test('uang pesangon months', () {
      expect(severanceMonths(0), 1);
      expect(severanceMonths(1), 2);
      expect(severanceMonths(7), 8);
      expect(severanceMonths(8), 9);
      expect(severanceMonths(30), 9);
    });
    test('UPMK months', () {
      expect(longServiceMonths(2), 0);
      expect(longServiceMonths(3), 2);
      expect(longServiceMonths(5), 2);
      expect(longServiceMonths(6), 3);
      expect(longServiceMonths(21), 8);
      expect(longServiceMonths(23), 8);
      expect(longServiceMonths(24), 10);
    });
    test('negative years throw', () {
      expect(() => severanceMonths(-1), throwsArgumentError);
      expect(() => longServiceMonths(-1), throwsArgumentError);
    });
  });

  group('UU 27/2026 worked examples (published guides)', () {
    test('merger, employee does not continue: 6y, Rp12m -> Rp120m', () {
      final r = severance(
        monthlyWage: 12000000,
        completedYears: 6,
        reason: TerminationReason.mergerEmployeeRefuses,
      );
      expect(r.severancePay, 84000000);
      expect(r.longServicePay, 36000000);
      expect(r.total, 120000000);
    });
    test('closure by owner: same employee -> Rp138m (UPMK 1.5x)', () {
      final r = severance(
        monthlyWage: 12000000,
        completedYears: 6,
        reason: TerminationReason.closureByOwner,
      );
      expect(r.longServicePay, 54000000);
      expect(r.total, 138000000);
    });
    test('retirement 22y, Rp15m -> Rp390m, tax Rp46m, net Rp344m', () {
      final r = severance(
        monthlyWage: 15000000,
        completedYears: 22,
        reason: TerminationReason.retirement,
      );
      expect(r.severancePay, 270000000);
      expect(r.longServicePay, 120000000);
      expect(r.total, 390000000);
      expect(r.lumpSumTax, 46000000);
      expect(r.netAfterTax, 344000000);
    });
  });

  group('multiplier changes vs PP 35/2021', () {
    test('no 0.5x left: closure after losses pays full severance', () {
      final r = severance(
        monthlyWage: 9000000,
        completedYears: 7,
        reason: TerminationReason.closureAfterLosses,
      );
      expect(r.severancePay, 8 * 9000000);
      expect(
        regimeDelta(
          monthlyWage: 9000000,
          completedYears: 7,
          reason: TerminationReason.closureAfterLosses,
        ),
        4 * 9000000,
      );
    });
    test('retirement delta is the old 1.75x gap', () {
      expect(
        regimeDelta(
          monthlyWage: 15000000,
          completedYears: 22,
          reason: TerminationReason.retirement,
        ),
        33750000,
      );
    });
    test('long illness now doubles UPMK too', () {
      final r = severance(
        monthlyWage: 10000000,
        completedYears: 12,
        reason: TerminationReason.longIllness,
      );
      expect(r.severancePay, 9 * 2 * 10000000);
      expect(r.longServicePay, 5 * 2 * 10000000);
    });
    test('breach after warnings: 1x now, 0.5x before', () {
      expect(
        regimeDelta(
          monthlyWage: 6000000,
          completedYears: 4,
          reason: TerminationReason.breachAfterWarnings,
        ),
        (5 * 6000000) ~/ 2,
      );
    });
    test('no legacy equivalent returns null', () {
      expect(
        severanceLegacyPP35(
          monthlyWage: 6000000,
          completedYears: 4,
          reason: TerminationReason.detainedNoLoss,
        ),
        isNull,
      );
    });
  });

  group('uang pisah and UPH', () {
    test('resignation floor is one month when company rules are silent', () {
      final r = severance(
        monthlyWage: 8000000,
        completedYears: 5,
        reason: TerminationReason.resignation,
      );
      expect(r.severancePay, 0);
      expect(r.separationPay, 8000000);
    });
    test('higher company amount wins over the floor', () {
      final r = severance(
        monthlyWage: 8000000,
        completedYears: 5,
        reason: TerminationReason.resignation,
        companySeparationPay: 20000000,
      );
      expect(r.separationPay, 20000000);
    });
    test('old regime had no floor', () {
      final r = severanceLegacyPP35(
        monthlyWage: 8000000,
        completedYears: 5,
        reason: TerminationReason.resignation,
      );
      expect(r!.separationPay, 0);
    });
    test('unused leave valued at wage/25 (6-day) and wage/21 (5-day)', () {
      final six = severance(
        monthlyWage: 7500000,
        completedYears: 3,
        reason: TerminationReason.bankruptcy,
        unusedLeaveDays: 5,
      );
      expect(six.compensationForRights, 1500000);
      final five = severance(
        monthlyWage: 6300000,
        completedYears: 3,
        reason: TerminationReason.bankruptcy,
        unusedLeaveDays: 7,
        workDaysPerWeek: 5,
      );
      expect(five.compensationForRights, 2100000);
    });
    test('lines sum to total', () {
      final r = severance(
        monthlyWage: 9000000,
        completedYears: 10,
        reason: TerminationReason.death,
        unusedLeaveDays: 4,
        relocationCost: 2500000,
        otherRights: 1000000,
      );
      expect(r.lines.fold(0, (s, l) => s + l.amount), r.total);
    });
    test('detained without loss: UPMK only', () {
      final r = severance(
        monthlyWage: 7000000,
        completedYears: 9,
        reason: TerminationReason.detainedNoLoss,
      );
      expect(r.severancePay, 0);
      expect(r.longServicePay, 4 * 7000000);
    });
  });

  group('severance tax PP 68/2009', () {
    test('layers', () {
      expect(severanceTax(50000000), 0);
      expect(severanceTax(100000000), 2500000);
      expect(severanceTax(500000000), 2500000 + 60000000);
      expect(severanceTax(600000000), 2500000 + 60000000 + 25000000);
      expect(severanceTax(0), 0);
    });
  });

  group('THR', () {
    test('pro-rata and full', () {
      expect(thr(monthlyWage: 6000000, monthsOfService: 0), 0);
      expect(thr(monthlyWage: 6000000, monthsOfService: 6), 3000000);
      expect(thr(monthlyWage: 6000000, monthsOfService: 12), 6000000);
      expect(thr(monthlyWage: 6000000, monthsOfService: 36), 6000000);
    });
  });

  group('overtime', () {
    test('working day 3 hours = 5.5 hourly rates', () {
      expect(
        overtimeMultiplier(hours: 3, day: OvertimeDay.workingDay),
        5.5,
      );
      // Wage Rp5,190,000 -> hourly Rp30,000 -> Rp165,000.
      expect(
        overtimePay(basis: 5190000, hours: 3, day: OvertimeDay.workingDay),
        165000,
      );
    });
    test('rest day tiers by pattern', () {
      // 5-day, 10 hours: 8x2 + 1x3 + 1x4 = 23.
      expect(
        overtimeMultiplier(
            hours: 10, day: OvertimeDay.restDayOrHoliday, workDaysPerWeek: 5),
        23,
      );
      // 6-day, 11 hours: 7x2 + 1x3 + 3x4 = 29.
      expect(
        overtimeMultiplier(
            hours: 11, day: OvertimeDay.restDayOrHoliday, workDaysPerWeek: 6),
        29,
      );
      // 6-day shortest day, 9 hours: 5x2 + 1x3 + 3x4 = 25.
      expect(
        overtimeMultiplier(
            hours: 9,
            day: OvertimeDay.restDayOrHoliday,
            workDaysPerWeek: 6,
            shortestDay: true),
        25,
      );
    });
    test('basis raised to 75% of total when variable pay dominates', () {
      expect(
        overtimeBasis(
            basicWage: 4000000,
            fixedAllowances: 0,
            variableAllowances: 4000000),
        6000000,
      );
      expect(
        overtimeBasis(
            basicWage: 6000000,
            fixedAllowances: 500000,
            variableAllowances: 500000),
        6500000,
      );
    });
    test('daily wage conversion', () {
      expect(monthlyFromDaily(dailyWage: 200000), 5000000);
      expect(monthlyFromDaily(dailyWage: 200000, workDaysPerWeek: 5), 4200000);
    });
  });

  group('BPJS December 2026', () {
    test('caps bite at high wage', () {
      final r = bpjs(monthlyWage: 14000000);
      final byName = {for (final l in r.lines) l.programme: l};
      expect(byName['BPJS Kesehatan']!.employee, 120000);
      expect(byName['BPJS Kesehatan']!.employer, 480000);
      expect(byName['JP']!.employee, 110863);
      expect(byName['JP']!.employer, 221726);
      expect(byName['JHT']!.employee, 280000);
      expect(byName['JHT']!.employer, 518000);
      expect(byName['JKK']!.employer, 33600);
      expect(byName['JKM']!.employer, 42000);
      expect(r.employeeTotal, 120000 + 110863 + 280000);
    });
    test('below caps everything is proportional; employee pays ~4%', () {
      final r = bpjs(monthlyWage: 5000000);
      expect(r.employeeTotal, 200000);
      expect(r.employerTotal, 200000 + 185000 + 100000 + 12000 + 15000);
    });
    test('extra family member adds 1% employee health share', () {
      final r = bpjs(monthlyWage: 5000000, extraFamilyMembers: 2);
      expect(r.lines.first.employee, 150000);
    });
    test('JKK risk classes', () {
      expect(jkkRate(1), 0.0024);
      expect(jkkRate(5), 0.0174);
      expect(() => jkkRate(6), throwsArgumentError);
    });
  });

  group('PKWT', () {
    test('compensation months/12', () {
      expect(pkwtCompensation(monthlyWage: 6000000, monthsWorked: 12), 6000000);
      expect(pkwtCompensation(monthlyWage: 6000000, monthsWorked: 6), 3000000);
      expect(pkwtCompensation(monthlyWage: 6000000, monthsWorked: 0), 0);
    });
    test('early termination pays remaining months', () {
      expect(pkwtEarlyTermination(monthlyWage: 6000000, remainingMonths: 4),
          24000000);
    });
  });

  group('service period', () {
    test('anniversary completes the year', () {
      final p = servicePeriod(DateTime(2019, 7, 1), DateTime(2026, 7, 1));
      expect(p.completedYears, 7);
      expect(p.completedMonths, 84);
      expect(p.extraDays, 0);
    });
    test('day before anniversary does not', () {
      final p = servicePeriod(DateTime(2019, 7, 1), DateTime(2026, 6, 30));
      expect(p.completedYears, 6);
      expect(p.completedMonths, 83);
    });
    test('month-end clamp: 31 Jan + 1 month completes 28 Feb', () {
      final p = servicePeriod(DateTime(2026, 1, 31), DateTime(2026, 2, 28));
      expect(p.completedMonths, 1);
    });
    test('leap day start', () {
      final p = servicePeriod(DateTime(2024, 2, 29), DateTime(2025, 2, 28));
      expect(p.completedYears, 1);
    });
    test('end before start throws', () {
      expect(() => servicePeriod(DateTime(2026, 1, 2), DateTime(2026, 1, 1)),
          throwsArgumentError);
    });
  });

  group('validation', () {
    test('negative wage throws', () {
      expect(
        () => severance(
            monthlyWage: -1,
            completedYears: 1,
            reason: TerminationReason.death),
        throwsArgumentError,
      );
      expect(() => bpjs(monthlyWage: -1), throwsArgumentError);
      expect(
          () => thr(monthlyWage: -1, monthsOfService: 3), throwsArgumentError);
    });
  });
}
