# Numbers Compatibility Spike

This spike validates the highest-risk part of MetaNotes: filling the current
Shot Log Numbers template through Numbers automation and exporting a CSV that
round-trips back to the expected metadata values.

Run from the MetaNotes workspace:

```sh
python3 spike/run_numbers_compatibility_spike.py
```

The script:

- reads the three fixture metadata CSV files under `Brief/OCF Metadata`;
- rejects exact duplicate full clip names;
- sorts by camera letter, roll number before `C`, then clip number after `C`;
- derives `Camera Angle`, `Camera Name`, and `Q`;
- copies the current `Brief/Shot Log Template.numbers` without changing it;
- fills the copied template using the installed Numbers app;
- sets the generated data range to text before writing so Numbers does not
  normalize source strings such as `2 4/10`;
- exports a CSV with the `Shot Notes X Shot Log v4` title row; and
- compares every exported cell against the expected target matrix.

Results are written under `spike/results/` and are safe to delete and recreate.
The test uses the Numbers version installed on the current Mac. The current
Numbers 14.5 run passes the structural and round-trip checks against both the
authoritative template and the v13-origin `GSK Shot Log Q05.numbers` reference.
Numbers 13.0 runtime testing still requires a separate installed test
environment; the fixture itself has been confirmed to open and round-trip on
Numbers 14.5. The preflight reports a clear remediation message when Numbers
is unavailable or Automation permission is not ready.
