---
name: "Astromett Cosmic Match"
description: "A luminous, romantic matchmaking design system pairing soft off-white and lavender surfaces with deep purple, pinkish-violet accents, and editorial serif typography."
---

## Overview

Astromett is a modern, global pre-launch matchmaking platform where astrology informs genuine human connection without feeling like a traditional horoscope portal. The visual language balances editorial romance and startup clarity: generous soft off-white and lavender surfaces create breathing room, while deep purple and pinkish-violet carry interactive focus, compatibility highlights, and emotional warmth.

The target audience is modern adults seeking meaningful, compatible relationships. Every surface feels calm, trustworthy, and intentional—using rounded profile cards, subtle cosmic starfield accents, and crisp typographic hierarchy.

## Colors

The palette pairs **Deep Purple** (`#6200A9`) as the primary interactive anchor and **Pinkish Violet** (`#A400B7`) as the secondary romantic accent, grounded on **Soft Off-white** (`#FBF8FD`) and **Lavender** (`#ECDEF3`) tonal surfaces. Warm coral from the Astromett emblem is reserved sparingly for celestial highlights.

- **Primary & Secondary:** Deep Purple drives primary CTAs (`Find My Cosmic Match`, `I'm Interested`), while Pinkish Violet highlights compatibility badges and romantic accents.
- **Surfaces:** Soft Off-white (`surface`) and layered Lavender containers (`surface-container-low`, `surface-variant`) establish depth without heavy borders.
- **Status:** Semantic success and error tokens are used strictly for registration feedback, consent confirmation, and validation.

```yaml
colors:
  lavender-mist: "#F0DBFF"
  pinkish-violet: "#C42CD7"
  deep-purple: "#490080"
  cosmic-coral: "#F66018"
  success: "#15803D"
  on-success: "#FFFFFF"
  light:
    primary: "#6200A9"
    on-primary: "#FFFFFF"
    primary-container: "#7E22CE"
    on-primary-container: "#F0DBFF"
    secondary: "#A400B7"
    on-secondary: "#FFFFFF"
    secondary-container: "#FFD6FB"
    on-secondary-container: "#580063"
    tertiary: "#772700"
    on-tertiary: "#FFFFFF"
    tertiary-container: "#FFDBCE"
    on-tertiary-container: "#5A1C00"
    error: "#BA1A1A"
    on-error: "#FFFFFF"
    error-container: "#FFDAD6"
    on-error-container: "#93000A"
    background: "#FBF8FD"
    on-background: "#1B1B1F"
    surface: "#FBF8FD"
    surface-dim: "#DCD9DE"
    surface-bright: "#FFFFFF"
    surface-container-lowest: "#FFFFFF"
    surface-container-low: "#F5F2F7"
    surface-container: "#F0EDF2"
    surface-container-high: "#EAE7EC"
    surface-container-highest: "#E4E1E6"
    on-surface: "#1B1B1F"
    surface-variant: "#ECDEF3"
    on-surface-variant: "#4C4354"
    outline: "#7E7385"
    outline-variant: "#CFC2D6"
    inverse-surface: "#303034"
    inverse-on-surface: "#F2F0F5"
    inverse-primary: "#DDB8FF"
    shadow: "#000000"
    scrim: "#000000"
  dark:
    primary: "#DDB8FF"
    on-primary: "#490080"
    primary-container: "#7E22CE"
    on-primary-container: "#F0DBFF"
    secondary: "#FDA9FF"
    on-secondary: "#580063"
    secondary-container: "#7D008C"
    on-secondary-container: "#FFD6FB"
    tertiary: "#FFB599"
    on-tertiary: "#5A1C00"
    tertiary-container: "#7F2B00"
    on-tertiary-container: "#FFDBCE"
    error: "#FFB4AB"
    on-error: "#690005"
    error-container: "#93000A"
    on-error-container: "#FFDAD6"
    background: "#131317"
    on-background: "#E4E1E6"
    surface: "#131317"
    surface-dim: "#131317"
    surface-bright: "#39393D"
    surface-container-lowest: "#0E0E11"
    surface-container-low: "#1B1B1F"
    surface-container: "#1F1F23"
    surface-container-high: "#2A2A2D"
    surface-container-highest: "#353438"
    on-surface: "#E4E1E6"
    surface-variant: "#4C4354"
    on-surface-variant: "#CFC2D6"
    outline: "#988D9F"
    outline-variant: "#4C4354"
    inverse-surface: "#E4E1E6"
    inverse-on-surface: "#303034"
    inverse-primary: "#832AD3"
    shadow: "#000000"
    scrim: "#000000"
```

## Typography

Astromett pairs **Playfair Display** for editorial, romantic headlines with **Raleway** for clean, geometric body copy and **Red Hat Mono** for compatibility percentages and structured metadata. Every display and headline level above `32px` includes a `-mobile` counterpart for responsive scaling.

```yaml
typography:
  display-lg:
    fontFamily: "Playfair Display"
    fontSize: 56px
    fontWeight: 700
    lineHeight: 64px
    letterSpacing: -0.5px
  display-lg-mobile:
    fontFamily: "Playfair Display"
    fontSize: 32px
    fontWeight: 700
    lineHeight: 40px
    letterSpacing: -0.25px
  headline-lg:
    fontFamily: "Playfair Display"
    fontSize: 40px
    fontWeight: 600
    lineHeight: 48px
    letterSpacing: -0.25px
  headline-lg-mobile:
    fontFamily: "Playfair Display"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 34px
    letterSpacing: -0.15px
  headline-md:
    fontFamily: "Playfair Display"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 36px
    letterSpacing: 0px
  title-lg:
    fontFamily: "Raleway"
    fontSize: 22px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0px
  title-md:
    fontFamily: "Raleway"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0.1px
  body-lg:
    fontFamily: "Raleway"
    fontSize: 18px
    fontWeight: 400
    lineHeight: 28px
    letterSpacing: 0.1px
  body-md:
    fontFamily: "Raleway"
    fontSize: 15px
    fontWeight: 400
    lineHeight: 24px
    letterSpacing: 0.15px
  label-lg:
    fontFamily: "Raleway"
    fontSize: 14px
    fontWeight: 600
    lineHeight: 20px
    letterSpacing: 0.25px
  label-sm:
    fontFamily: "Raleway"
    fontSize: 12px
    fontWeight: 600
    lineHeight: 16px
    letterSpacing: 0.4px
  mono-md:
    fontFamily: "Red Hat Mono"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0px
```

## Layout & Spacing

The website uses a **Fixed-Max-Width Responsive Grid** (max `1200px` centered container) on desktop and a single-column **Fluid Grid** on mobile, built on an 8px spacing scale with a 4px half-step. Generous vertical section padding (`64px`) and card padding (`24px`) keep focus on the hero message, registration form, and the top 3 match cards.

```yaml
spacing:
  gutter-xs: 4px
  gutter-sm: 8px
  gutter-md: 16px
  gutter-lg: 24px
  gutter-xl: 32px
  section: 64px
  page-margin: 24px
```

## Elevation & Depth

Hierarchy is conveyed through **Tonal Layers** and **Soft Ambient Shadows** tinted with deep purple (`rgba(73, 0, 128, 0.08)`), paired with subtle `1px` `outline-variant` borders on cards and inputs. Modals and popups sit on `surface-container-lowest` (`#FFFFFF`) over a dimmed `scrim` backdrop (`45%` opacity) with a soft lavender outer glow.

## Shapes

The shape language is soft, welcoming, and rounded—reflecting human warmth and celestial orbits. Primary buttons and status pills use `full` pill radii; match cards, registration containers, and modals use `xl` (`24px`); form inputs and secondary chips use `md` (`12px`).

```yaml
rounded:
  sm: 6px
  DEFAULT: 12px
  md: 12px
  lg: 16px
  xl: 24px
  full: 9999px
```

## Motion & Micro-interaction

Motion is gentle, romantic, and purposeful. Hover states on buttons and match cards respond within `150ms`, while the Coming Soon modal enters smoothly over `280ms` with a decelerating curve. Only `transform`, `opacity`, and color properties animate, honoring `prefers-reduced-motion`.

```yaml
motion:
  state-change:
    duration: 150ms
    delay: 0ms
    timingFunction: ease-out
  surface-enter:
    duration: 280ms
    delay: 0ms
    timingFunction: cubic-bezier(0.2, 0, 0, 1)
  surface-exit:
    duration: 180ms
    delay: 0ms
    timingFunction: cubic-bezier(0.3, 0, 1, 1)
```

## Voice & Content Strategy

- **Tone of voice:** Warm, sincere, and quietly optimistic—romantic without being cheesy or mystical. Speaks to real people looking for meaningful connections.
- **Capitalisation:** Sentence case for body copy, form labels, and descriptions; Title Case for navigation items, page titles, and primary CTA buttons (`Find My Cosmic Match`, `Notify Me When We Launch`).
- **Terminology:** Use "Cosmic Match", "Compatibility", and "Early Access". Never use horoscope jargon like "daily readings", "tarot", or "psychic".
- **Privacy & Trust:** Never expose private contact details (email, phone, exact birth time/place) on match cards. Always pair data collection with clear, plain-language consent.

## Components

Component implementations live as individual HTML sticker sheet files in
`components/`. Each file contains the canonical, styled HTML components with
`<!-- COMPONENT: name -->` comment markers. Read each file before use.

- **Button** → `@components/button.html` — `button-primary`, `button-icon`, `button-with-icon`
- **Card** → `@components/card.html` — `card-elevated`, `card-action`, `card-interactive`, `card-interactive-2`
- **Input Field** → `@components/input-field.html` — `input-field-text`, `input-field-icon`
- **Modal** → `@components/modal.html` — `modal-standard`, `modal-alert`, `modal-drawer`
- **Typography** → `@components/typography.html` — `typography-display`, `typography-body`, `typography-label`
