# MetaNotes Stage 6 Performance Report

วันที่ตรวจ: 2026-12-08 09:24 +0700
Runtime: macOS, Numbers 14.5

## Baseline Results

| Workload | Measurement | Result | Correctness |
|---|---|---:|---|
| Production import/validation, 221 rows | Swift test body | 0.074 s | Passed |
| High-row validation, 1,105 rows | Swift test body | 0.161 s | Passed |
| Production Numbers spike, 221 rows | Full process wall time | 42.70 s | Round-trip passed |
| High-row Numbers write/save/CSV export, 1,105 rows | Numbers automation section | 208.346 s | Round-trip passed |
| High-row CSV readback/inspection, 1,105 rows | Verification section | 1.795 s | Hash matched |

## Interpretation

- Swift import and validation remain fast at 1,105 rows.
- Numbers automation write/save/export is the dominant cost and scales close to linearly from 221 to 1,105 rows.
- The 1,105-row run takes about 3.5 minutes; this is recorded as a release watchpoint, not a failure, because no performance threshold was locked before S6-T06.
- Further optimization should wait for an approved target or a measured user-facing bottleneck.

## Evidence

- Production spike: `spike/results/s6-t06-performance-production-221/metanotes-spike-report-14.5.json`
- High-row report: `spike/results/s6-t06-performance-high-row-count/metanotes-s6-t06-performance-report.json`
- Swift benchmark: `WorkflowStoreTests.testHighRowCountImportValidationPerformance`
- Regression suite: `swift test` passed 56 tests, 0 failures

## Limitations

- These measurements use Numbers 14.5 only; Numbers v13.0 runtime remains outside the current release scope.
- The 1,105-row fixture is derived from production metadata with unique parse-compatible suffixes; it is a scaling fixture, not a new production dataset.
