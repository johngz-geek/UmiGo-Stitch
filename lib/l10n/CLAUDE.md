# Localization (l10n)

Internationalization via flutter_localizations + gen-l10n.

## Files

| File | Purpose |
|------|---------|
| `app_en.arb` | English strings (default/fallback) |
| `app_es.arb` | Spanish strings |
| `app_pt.arb` | Portuguese strings |
| `generated/` | Auto-generated — do not edit by hand |

## Conventions

- All 3 ARB files must have the same keys
- Placeholders: `{placeholderName}` in ARB, `l10n.keyName(param)` in Dart
- Run `flutter gen-l10n` after any ARB change
- Import via `import 'package:umigo/l10n/generated/app_localizations.dart'`
