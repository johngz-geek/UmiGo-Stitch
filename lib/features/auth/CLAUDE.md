# Auth Feature

Onboarding and authentication flow.

## Pages

| Page | Route |
|------|-------|
| `sign_in_page.dart` | `/auth/login` |
| `sign_up_page.dart` | `/auth/register` |
| `otp_page.dart` | `/auth/otp` |

## State

`AuthBloc` manages login/register/OTP logic. Events and states defined with freezed.

## Conventions

- Phone-based auth flow (SMS OTP)
- Dark theme, Spanish UI
