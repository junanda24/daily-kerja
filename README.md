# daily_kerja — Indonesian worker-rights engine

A pure-Dart package that computes what an Indonesian employee is actually
owed: severance (*uang pesangon*, UPMK, UPH, *uang pisah*), fixed-term (PKWT)
compensation, THR, overtime, BPJS contributions, and the final tax on a
severance lump sum. Zero dependencies, offline, integer rupiah.

Released 19 December 2026 as part of the "1 Hari 1 Project" programme.
Repository: https://github.com/junanda24/daily-kerja

## Why this exists

On 28 October 2026, Law 27/2026 on Labour Protection (*UU Pelindungan
Ketenagakerjaan*) replaced the old manpower regime. The severance tables
stayed the same, but the multipliers moved:

- the **0.5x multiplier is gone** — closure after losses, bankruptcy, force
  majeure and breach-after-warnings now pay full severance;
- **retirement rose from 1.75x to 2x**;
- **long illness now doubles UPMK** as well as severance (2x/2x);
- closure by the owner's decision pays **1.5x UPMK**;
- resignation gained a **separation-pay floor of one month's wage** when
  company rules are silent.

Almost every calculator and HR spreadsheet still encodes the PP 35/2021
multipliers, so people are quietly quoted less than the law now guarantees.
This package encodes the new regime — and can diff it against the old one,
so the gap is a number, not an argument:

```dart
final delta = regimeDelta(
  monthlyWage: 9000000,
  completedYears: 7,
  reason: TerminationReason.closureAfterLosses,
);
// Rp36,000,000 — what a PP 35/2021-era spreadsheet would under-quote.
```

## Install

Not yet published to pub.dev. Use the git dependency:

```yaml
dependencies:
  daily_kerja:
    git:
      url: https://github.com/junanda24/daily-kerja
```

## Usage

```dart
import 'package:daily_kerja/daily_kerja.dart';

void main() {
  // Service period from real dates (month-end and leap-day safe).
  final service =
      servicePeriod(DateTime(2019, 7, 1), DateTime(2026, 12, 19));
  // 7 years, 5 months, 18 days

  final result = severance(
    monthlyWage: 9000000, // basic + fixed allowances
    completedYears: service.completedYears,
    reason: TerminationReason.closureAfterLosses,
    unusedLeaveDays: 4,
  );
  for (final line in result.lines) {
    print(line); // itemised working, sums to the total
  }
  print(result.total); // 100440000
  print(result.lumpSumTax); // final PPh 21, PP 68/2009 layers
  print(result.netAfterTax);

  // THR: pro-rata from 1 month, full month at 12+.
  thr(monthlyWage: 9000000, monthsOfService: 8); // 6000000

  // Overtime: hourly = basis/173; 1.5x then 2x on a working day,
  // 2x/3x/4x tiers on rest days (5-day and 6-day patterns).
  overtimePay(basis: 9000000, hours: 3, day: OvertimeDay.workingDay);

  // BPJS split, December 2026 caps (JP cap re-indexes every March).
  final contributions = bpjs(monthlyWage: 9000000, jkkRiskClass: 1);
  contributions.employeeTotal; // deducted from take-home pay
  contributions.employerTotal; // employer cost on top of the wage

  // Fixed-term contracts.
  pkwtCompensation(monthlyWage: 6000000, monthsWorked: 18);
  pkwtEarlyTermination(monthlyWage: 6000000, remainingMonths: 4);
}
```

Run the worked example: `dart run example/example.dart`.

## What is covered

| Area | Rules encoded |
|---|---|
| Severance | UP table (1–9 months), UPMK table (0–10 months), all 15 UU 27/2026 termination reasons with article references, UPH (unused leave at wage/25 or wage/21, relocation, other rights), *uang pisah* floor |
| Regime diff | `severanceLegacyPP35` / `regimeDelta` against PP 35/2021 multipliers |
| Tax | Final PPh 21 on lump-sum severance, PP 68/2009 layers (0/5/15/25%) |
| THR | Permenaker 6/2016 pro-rata |
| Overtime | 1/173 hourly, working-day and rest-day tiers for 5/6-day weeks incl. shortest-day variant, 75%-of-total basis floor, daily-wage conversion (25x/21x) |
| BPJS | Kesehatan 4%/1% (cap Rp12,000,000, +1% per extra family member), JHT 3.7%/2%, JP 2%/1% (cap Rp11,086,300 from March 2026, parameterised), JKK 0.24%–1.74% by risk class, JKM 0.3% |
| PKWT | End-of-contract compensation (months/12), early-termination wages |
| Dates | Completed years/months from start/end dates, month-end clamped |

Amounts are statutory **minimums** — a contract, company regulation or
collective agreement may pay more, never less. This package is a
calculator, not legal advice; implementing regulations for UU 27/2026 are
due by 28 October 2027 and may change details.

## Develop

```bash
export PATH="$HOME/workspace/.sdks/flutter/bin:$PATH"  # or any Dart SDK 3+
dart pub get
dart analyze   # clean
dart test      # 35 tests, incl. published UU 27/2026 worked examples
dart pub publish --dry-run
```

## Structure

```
lib/
  daily_kerja.dart      public barrel export
  src/severance.dart    tables, reasons, multipliers, UPH, tax, regime diff
  src/payroll.dart      THR, overtime, BPJS, PKWT
  src/service.dart      date -> completed years/months
test/daily_kerja_test.dart
example/example.dart
openspec/               proposal, spec, design, tasks (archived)
```

## Build notes

- Rules researched 19 December 2026 from published UU 27/2026 guides
  (XPND severance guide, updated for the October 2026 law), BPJS
  contribution summaries (JP cap Rp11,086,300 from March 2026 per BPJS
  Ketenagakerjaan circular B/1226/022026), and PP 35/2021 overtime/THR
  provisions that remain in force where they do not conflict.
- The three worked examples in those guides (merger Rp120m, owner closure
  Rp138m, retirement Rp390m with Rp46m tax) are reproduced exactly as tests.
- Deliberately not included: PPh 21 monthly TER withholding (already covered
  by the sibling `pph-21` package), minimum-wage tables by region (they
  change yearly and belong in data, not code), and JKP benefit amounts
  (no extra contribution; benefit depends on claim history).
- Micro/small-business severance by agreement (Art. 250) is out of scope:
  there is no formula to encode.
