# Design

Pure Dart, zero runtime dependencies, integer rupiah everywhere (rounded
half-up at each component so line items sum to the total).

```
lib/
  daily_kerja.dart        # public barrel export only
  src/
    severance.dart        # tables, reasons, multipliers, UPH, tax, regime diff
    payroll.dart          # THR, overtime, BPJS, PKWT
    service.dart          # date -> completed years/months
test/daily_kerja_test.dart
example/example.dart
```

State buckets: none persistent. All inputs are value parameters; all outputs
are immutable result objects with a `lines` breakdown so a UI can show the
working, not just the total. No API, no backend, no I/O.

Rules are data, not branches: multiplier tables are const maps keyed by the
`TerminationReason` enum, each entry carrying its article reference, so a
future regulation change is a table edit plus tests.

Verification: `dart test` (worked examples from published UU 27/2026 guides
reproduced exactly), `dart analyze` clean, `dart pub publish --dry-run`.
