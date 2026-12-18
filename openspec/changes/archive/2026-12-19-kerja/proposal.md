# Proposal: daily_kerja — Indonesian worker-rights engine (UU 27/2026)

## What and why

A pure-Dart package that computes what an Indonesian employee is actually
owed: severance (uang pesangon, UPMK, UPH, uang pisah), fixed-term (PKWT)
compensation, THR, overtime, BPJS contributions, and the final tax on a
severance lump sum.

The hook: on 28 October 2026, Law 27/2026 on Labour Protection replaced the
old manpower regime. The severance tables stayed, but the multipliers moved —
the 0.5x multiplier is gone, retirement rose from 1.75x to 2x, long illness now
pays 2x long-service pay, and resignation gained a one-month separation-pay
floor. Almost every calculator and HR spreadsheet still encodes the PP 35/2021
multipliers, so workers are quietly quoted less than the law now guarantees.
This package encodes the new regime and can diff it against the old one
(`compareRegimes`), so the gap is a number, not an argument.

## Output shape

Dart package (`daily_kerja`), zero runtime dependencies. Rotation check:
16 Dec game, 17 Dec web app, 18 Dec npm — Dart is due, and a typed library is
the shape an HR/payroll app would actually embed. No backend: every rule is a
deterministic table or formula; caps that change yearly (JP wage cap) are
parameters with the March 2026 value as default.

## Standards

- Anti-slop copy: plain English, every figure traceable to a cited rule.
- IP: no third-party assets; rules paraphrased from public regulations and
  the sources listed in the README.
- Architecture: feature modules under `lib/src/` (severance, payroll,
  service), single public barrel export, immutable result objects, no global
  state. Amounts are integer rupiah.
- Not legal advice; README says so.
