# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

UmiGo is a LATAM social app prototype built as a static HTML/CSS/JS site. It is a single-page application (SPA) prototype showcasing onboarding flows, live voice rooms, 1-on-1 calls, chat, games, and a coin store. All screens are embedded in `index.html` and toggled via JavaScript.

## Tech Stack

- **Vanilla HTML/CSS/JS** — no framework, no build step
- **Tailwind CSS** loaded via CDN (`https://cdn.tailwindcss.com`) with a custom config in `index.html` defining primary purple (`#8B5CF6`), secondary orange (`#F97316`), and dark theme colors
- **Google Fonts**: Plus Jakarta Sans, Spline Sans, Material Icons Round
- **No package manager scripts** — `.opencode/package.json` only exists for the `@opencode-ai/plugin` dependency and is unrelated to the app runtime

## Running the Prototype

Open `index.html` directly in a browser, or serve via a local static server:

```bash
# Using Python
python3 -m http.server 8000

# Using Node.js (if npx serve is available)
npx serve .
```

Then navigate to `http://localhost:8000`.

## Architecture

### Main Entry Point (`index.html`)

- Contains a **Control Panel** (developer scenario selector) and a **phone mockup** container (`phone-mockup`) styled to look like an iPhone (390×844 px, notch, rounded corners).
- All app screens are embedded as sibling `<div>` sections inside the phone mockup:
  - Onboarding: `screen-splash`, `screen-login`, `screen-signup`, `screen-otp`
  - Main app shell: `main-app-shell` with tab panels `tab-discover`, `tab-live`, `tab-game`, `tab-message`, `tab-me`
  - Overlays: `overlay-radar`, `overlay-match-success`, `overlay-1on1`, `overlay-call-summary`, `overlay-party-room`, `overlay-private-chat`, `overlay-coin-store`, `overlay-level-hub`, `overlay-map-detail`, plus a gift animation container
- Visibility is toggled with the `hidden` class. `showScenario()`, `showTab()`, and `closeAllOverlays()` in `index.js` manage navigation.

### State & Logic (`index.js`)

- Global mutable state object `currentUser` holds `username`, `level`, `coins`, `bondPoints`, `hasActiveRoom`, `micEnabled`.
- `showTab(tabId)` switches the five main bottom-nav tabs and updates nav icon colors.
- `showScenario(screenId)` swaps onboarding screens.
- `closeAllOverlays()` hides every overlay by ID — call this before opening a new overlay to avoid layering conflicts.
- Toast notifications use `showToast(title, body)`, which animates `#global-toast` via CSS classes.
- `updateUIBalances()` syncs coin balances across the Me tab and party room UI.

### Styles (`index.css`)

- CSS custom properties for the brand color palette (`--primary`, `--secondary`, `--accent-blue`, `--accent-magenta`, `--bg-dark`, `--surface-dark`).
- `phone-mockup` and `phone-notch` classes define the device frame.
- Animation keyframes for gift effects, floating reactions, swipe cards, radar pulses, and speaker borders.
- `hide-scrollbar` utility class removes scrollbars.

### Individual Screen Library (`project_ug/`)

- `project_ug/` contains ~277 subdirectories, each representing a single designed screen.
- Each subdirectory has:
  - `code.html` — standalone HTML file for that screen (also uses Tailwind CDN, same fonts)
  - `screen.png` — exported screenshot of the design

## Key Conventions

- **Dark mode only** — the `<html>` tag has `class="dark"` and all designs assume a dark theme (`bg-[#0b0f19]`, `text-slate-100`).
- **Spanish UI copy** — user-facing text is in Spanish (e.g., "Bienvenida", "Sala abandonada").
- **User-select disabled** globally (`user-select: none`) to mimic a native mobile app.
- **Unsplash images** are used for avatars and mock map backgrounds.
- **Tailwind arbitrary values** are used heavily (e.g., `bg-[#0b0f19]`, `text-[10px]`).

## Adding a New Screen

1. Create the screen markup inside `index.html` as a top-level sibling within the `phone-mockup` div (or as an overlay if it should appear above the main shell).
2. Add a `hidden` class by default so it does not render on load.
3. Add an entry point function in `index.js` to toggle it (removing `hidden` and calling `closeAllOverlays()` if needed).
4. Wire any buttons in the UI to that function via `onclick` handlers.
