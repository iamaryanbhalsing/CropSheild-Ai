# CropShield AI – Design System

**Version:** 1.0  
**Date:** August 2026  
**Team:** Sudo_Rootkit  
**Principle:** Simple, trustworthy, outdoor-readable, voice-first, high-contrast, farmer-centric.

---

## 1. Brand Personality

- **Trustworthy** – Farmers stake their livelihood on the advice
- **Calm & Reliable** – No alarmist design
- **Accessible** – Works for elderly and low-literacy users
- **Rooted in India** – Feels local, not foreign tech
- **Hopeful** – “Detect Early. Treat Precisely. Farm Smarter.”

---

## 2. Color Palette

### Primary Colors
| Name | Hex | Usage |
|------|-----|-------|
| **Crop Green** | `#2E7D32` | Primary actions, success, healthy states |
| **Deep Leaf** | `#1B5E20` | Headers, strong emphasis, dark mode primary |
| **Fresh Sprout** | `#66BB6A` | Secondary accents, progress, light success |

### Supporting Colors
| Name | Hex | Usage |
|------|-----|-------|
| **Soil Brown** | `#5D4037` | Secondary text, icons, earthy grounding |
| **Wheat Gold** | `#F9A825` | Warnings, medium risk, highlights |
| **Alert Red** | `#C62828` | High risk, errors, critical alerts (use sparingly) |
| **Sky Blue** | `#0288D1` | Information, links, weather-related |

### Neutrals
| Name | Hex | Usage |
|------|-----|-------|
| **Background** | `#FAFAF7` | Warm off-white (less eye strain outdoors) |
| **Surface** | `#FFFFFF` | Cards, sheets |
| **Text Primary** | `#1C1B1F` | Main content (near black) |
| **Text Secondary** | `#49454F` | Supporting text |
| **Text Disabled** | `#9E9E9E` | Disabled states |
| **Divider** | `#E0E0E0` | Subtle separators |

### Semantic Colors
- **Success / Healthy** → Crop Green `#2E7D32`
- **Medium Risk / Caution** → Wheat Gold `#F9A825`
- **High Risk / Error** → Alert Red `#C62828`
- **Info** → Sky Blue `#0288D1`

**Outdoor Rule:** All critical text and icons must maintain **minimum 4.5:1 contrast** against background. Prefer higher (7:1) for body text.

---

## 3. Typography

### Font Family
**Primary:** `Inter` or `Roboto` (system default on Android is acceptable and preferred for performance + Indic script support)

**Fallback stack:**  
`Roboto, Noto Sans, Noto Sans Devanagari, Noto Sans Tamil, ... , sans-serif`

**Why:** Excellent readability, good Indic script coverage, free, and already on most Android devices.

### Type Scale (Mobile)

| Style | Size | Weight | Line Height | Usage |
|-------|------|--------|-------------|-------|
| **Display** | 32–36 sp | Bold (700) | 1.2 | Rare – big success/result titles |
| **Headline** | 24–28 sp | SemiBold (600) | 1.25 | Screen titles |
| **Title** | 20–22 sp | Medium (500) | 1.3 | Section headers, disease name |
| **Body Large** | 18 sp | Regular (400) | 1.5 | Primary readable content, guidance steps |
| **Body** | 16 sp | Regular (400) | 1.5 | Standard text |
| **Label** | 14 sp | Medium (500) | 1.4 | Buttons, chips, form labels |
| **Caption** | 12–13 sp | Regular (400) | 1.4 | Secondary info, timestamps, confidence % |

### Rules
- Minimum body text: **16 sp** (18 sp preferred for elderly users)
- Support system font scaling (up to 200%)
- Never use light weight (< 400) for body text
- Disease names and critical advice use **Title** or **Body Large**
- All numbers (dosage, confidence, area) should be clearly legible

---

## 4. Spacing & Layout

- Base unit: **8 dp**
- Preferred padding: 16 / 24 dp
- Card corner radius: **12–16 dp**
- Button height: minimum **48–56 dp** (large touch target)
- Icon size in buttons: 24 dp
- Consistent left/right margin: 16–20 dp on phones

**Layout Principles:**
- One primary action per screen
- Vertical stacking preferred over complex grids
- Generous white space – never cramped
- Results and advice should be scannable in 3 seconds

---

## 5. Components Guidelines

### Buttons
- Primary: Filled Crop Green, white text, 56 dp height
- Secondary: Outlined Deep Leaf
- Destructive: Outlined or text Alert Red
- Always include clear label + optional icon
- Full-width primary buttons on key action screens

### Cards
- White surface, subtle elevation or 1 dp border
- 12–16 dp radius
- Clear visual hierarchy: icon/status → title → body → action

### Result States
- **Healthy** → Green left border / icon
- **Medium Risk** → Gold
- **High Risk / Disease** → Soft red accent (not alarming full red background)
- Always show confidence percentage

### Voice Controls
- Large, obvious microphone / speaker buttons
- Visual feedback when speaking / listening
- Transcript of what was spoken (optional but helpful)

### Camera Overlay
- Simple viewfinder with crop guidance
- Large shutter button
- Tips shown as short text or icons (good light, fill frame, etc.)

---

## 6. Iconography

- Use Material Symbols / Material Icons rounded style
- Prefer filled icons for primary actions
- Custom simple line icons for crop/disease if needed (keep stroke consistent)
- Always pair icons with text labels for critical actions (accessibility)

---

## 7. Imagery & Illustration Style

- Real field photography preferred over heavy illustration
- When using illustrations: flat, simple, friendly, earthy colors
- Avoid cartoonish or overly “techy” robot imagery
- Success states can use subtle plant growth / shield motifs

---

## 8. Dark Mode (Recommended)

- Background: `#121212` or deep green-tinted dark
- Surface: `#1E1E1E`
- Primary remains Crop Green (adjust slightly for contrast)
- Text: high-contrast white / light gray
- Especially useful for outdoor glare reduction and evening use

---

## 9. Motion & Feedback

- Keep animations short and purposeful (200–300 ms)
- Success: subtle scale + color confirmation
- Loading: clear progress indicator (never indefinite spinner without message)
- Voice playback: visual waveform or simple speaking indicator
- Avoid excessive motion that can distract elderly users

---

## 10. Accessibility Checklist

- [ ] Minimum 48×48 dp touch targets
- [ ] Contrast ≥ 4.5:1 (prefer 7:1)
- [ ] Supports system font size
- [ ] All interactive elements have semantic labels
- [ ] Voice guidance available for every critical flow
- [ ] Color is never the only indicator of meaning (icons + text)
- [ ] Focus order is logical
- [ ] Error messages are specific and actionable

---

## 11. Sample Screen Hierarchy (Diagnosis Result)

```
[App Bar – CropShield AI]
[Large Disease Name + Confidence]
[Status Chip: High Risk / Medium / Healthy]
[Infected Area Estimate]
[Weather Risk Insight (if available)]
────────────────────────
[Primary Recommendation Card – Organic first]
[Dosage Calculator Section]
[Step-by-step Guidance – with big Play Voice button]
[Secondary Actions: Save / Share with Expert / Nearby Alerts]
```

---

**Design Owner:** Sudo_Rootkit  
**Living Document:** Update when new components are introduced.  
**Reference Implementation:** Apply tokens in Flutter ThemeData / Material 3 ColorScheme from Phase 0.
