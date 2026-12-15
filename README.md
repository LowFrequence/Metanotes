# MetaNotes

**v1.0 · Internal Release**

MetaNotes is a macOS app for validating camera metadata and exporting a CSV Shot Log.

The current runtime is intentionally CSV-native. It reads source metadata, validates raw
values, maps columns into the approved Shot Log template, verifies generated rows, and
exports CSV output without changing source data.

## Requirements

- macOS 13 or later
- Apple Silicon (arm64)
- Swift 6 toolchain for development

## Development

Run the test suite from MetaNotesApp/:

~~~
swift test
~~~

Build the internal team package:

~~~
cd MetaNotesApp
Packaging/internal-release.sh
~~~

The package is created in MetaNotesApp/dist/ and is intentionally ignored by Git.
The current distribution workflow uses an ad-hoc signature for trusted internal use.
It does not use Developer ID signing, notarization, or public distribution credentials.

Product website: https://lowfrequence.github.io/Metanotes/

## Repository boundaries

This public repository contains application source, sanitized test data, the approved CSV
template, packaging metadata, and engineering documentation.

Production metadata, generated release artifacts, local planning state, design reference
screenshots, and credentials are excluded. Tests generate deterministic synthetic metadata
in a temporary directory so a clean clone does not require private production files.

## License

All rights reserved. See LICENSE.
