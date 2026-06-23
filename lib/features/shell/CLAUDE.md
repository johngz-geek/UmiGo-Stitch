# Shell Feature

App shell with bottom navigation bar — hosts the 5 main tabs.

## Pages

| Page | Purpose |
|------|---------|
| `shell_page.dart` | Bottom nav bar + child routing (ShellRoute) |

## State

`ShellBloc` manages tab switching (Discover, Live, Game, Message, Me).
`TabPlaceholder` widget for tabs not yet implemented.

## Conventions

- ShellRoute in `app.dart` wraps discover/message/profile tabs
- Bottom nav matches the HTML prototype tab layout
