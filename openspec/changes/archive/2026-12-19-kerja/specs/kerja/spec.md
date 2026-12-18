# Spec: daily_kerja

## Severance

- The package SHALL compute uang pesangon from completed years of service:
  1 month under 1 year, +1 per year, capped at 9 months from 8 years.
- The package SHALL compute UPMK: 0 under 3 years, 2 months from 3 years,
  +1 every 3 years, 8 months at 21 years, 10 months from 24 years.
- The package SHALL apply UU 27/2026 multipliers per termination reason
  (15 reasons), including 2x/2x for long illness, 1x/1.5x for closure by
  owner's decision, and no 0.5x anywhere.
- WHEN the reason is resignation or 5-day absence, the package SHALL return
  uang pisah with a floor of one month's wage when no company amount is given,
  and the higher of the two when one is.
- The package SHALL add UPH from unused leave days (wage/25 per day on a
  6-day week, wage/21 on a 5-day week), relocation cost, and other rights.
- The package SHALL diff the new regime against PP 35/2021 multipliers where
  a legacy equivalent exists, and report the delta in rupiah.
- The package SHALL compute final PPh 21 on a severance lump sum per
  PP 68/2009 layers (0% to Rp50m, 5% to Rp100m, 15% to Rp500m, 25% above).

## Payroll rights

- THR SHALL be one month's wage at 12+ months of service, pro-rata
  (months/12) from 1 month, and zero under 1 month.
- Overtime SHALL use hourly wage = basis/173; working day 1.5x then 2x;
  rest day/holiday 2x/3x/4x tiers differing for 5-day and 6-day patterns,
  including the shortest-day variant.
- The overtime basis SHALL be basic + fixed allowances, raised to 75% of
  total wage when basic + fixed is below that.
- BPJS SHALL split employer/employee shares for Kesehatan (4%/1%, cap
  Rp12,000,000, +1% employee per extra family member), JHT (3.7%/2%, no cap),
  JP (2%/1%, cap parameter defaulting to Rp11,086,300 from March 2026),
  JKK (0.24%–1.74% by risk class, employer only), JKM (0.3%, employer only).
- PKWT compensation SHALL be months/12 x one month's wage; early termination
  SHALL return wages owed for the remaining contract months.

## Service period

- The package SHALL derive completed years and total months from start/end
  dates, handling month-end and leap-day edges without drifting.
- Invalid input (negative wage, end before start, risk class outside 1–5)
  SHALL throw ArgumentError.
