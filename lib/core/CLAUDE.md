# Core Module

Shared infrastructure used by all feature modules.

## Structure

| File | Purpose |
|------|---------|
| `errors/exceptions.dart` | `ServerException` class |
| `errors/failures.dart` | `Failure` class (used with dartz `Either`) |
| `network/dio_client.dart` | Dio HTTP client singleton |
| `services/language_service.dart` | Locale persistence (SharedPreferences) |
| `utils/extensions.dart` | Dart/Flutter extensions |
| `usecases/usecase.dart` | `NoParams` class for parameterless usecases |

## Conventions

- Repository methods return `Either<Failure, T>` using dartz
- `getIt<>()` for DI — registered in `lib/injection.dart`
