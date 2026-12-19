---
version: alpha
name: Dawn Chapter
description: "A calm reading-companion iOS style: warm paper canvas, a soft peach-to-mist dawn haze that lives only behind the hero, and one glowing book cover that casts its own coloured light above a fine tick-mark page ruler. Serif for titles, figures and reading text, SF Pro for UI; cream cards with soft warm shadows, black ink pills for the one primary action, and a single ember orange that marks where you are — the current page, today's streak dot, this week's bar."
colors:
  primary: "#F07A3B"
  ink-pill: "#1C1A17"
  haze-peach: "#F6C9A8"
  haze-mist: "#DCE6EE"
  haze-mint: "#D9EBE1"
  light:
    canvas: "#FAF8F5"
    card: "#FFFDFA"
    chip: "#F1EEE9"
    hairline: "#EBE6DF"
    tick: "#C9C2B8"
    tick-read: "#F2A77A"
    peach-soft: "#FBE3D0"
    peach-tint: "#FDEEE2"
    ink: "#1C1A17"
    text: "#3A3631"
    secondary: "#857E75"
    tertiary: "#ADA69C"
    on-ink: "#FAF8F5"
    shadow: "#5A4632"
  dark:
    canvas: "#15130F"
    card: "#201D18"
    chip: "#2B2721"
    hairline: "#332E27"
    tick: "#4D463D"
    tick-read: "#C9774A"
    peach-soft: "#3A2A1F"
    peach-tint: "#2C221B"
    ink: "#F3EEE6"
    text: "#D9D2C7"
    secondary: "#9C948A"
    tertiary: "#6F685F"
    on-ink: "#15130F"
    shadow: "#000000"
    haze-peach: "#5A3524"
    haze-mist: "#1F2A33"
    haze-mint: "#1D2B24"
typography:
  date-masthead: { fontFamily: New York, fontSize: 30px, fontWeight: 400, lineHeight: 1.1, letterSpacing: -0.4px }
  page-title: { fontFamily: New York, fontSize: 34px, fontWeight: 400, lineHeight: 1.1, letterSpacing: -0.5px }
  book-title: { fontFamily: New York, fontSize: 32px, fontWeight: 400, lineHeight: 1.1, letterSpacing: -0.5px }
  stat-figure: { fontFamily: New York, fontSize: 36px, fontWeight: 400, lineHeight: 1.0, letterSpacing: -0.6px }
  card-figure: { fontFamily: New York, fontSize: 28px, fontWeight: 400, lineHeight: 1.1 }
  section-head: { fontFamily: New York, fontSize: 24px, fontWeight: 400, lineHeight: 1.2 }
  reader-title: { fontFamily: New York, fontSize: 22px, fontWeight: 400, lineHeight: 1.2 }
  reading-body: { fontFamily: New York, fontSize: 20px, fontWeight: 400, lineHeight: 1.55 }
  pull-quote: { fontFamily: New York, fontSize: 19px, fontWeight: 400, fontStyle: italic, lineHeight: 1.45 }
  pill-label: { fontFamily: SF Pro Text, fontSize: 16px, fontWeight: 600, lineHeight: 1.2 }
  ui-body: { fontFamily: SF Pro Text, fontSize: 15px, fontWeight: 400, lineHeight: 1.45 }
  ui-label: { fontFamily: SF Pro Text, fontSize: 14px, fontWeight: 500, lineHeight: 1.2 }
  meta: { fontFamily: SF Pro Text, fontSize: 13px, fontWeight: 400, lineHeight: 1.3 }
  micro: { fontFamily: SF Pro Text, fontSize: 11px, fontWeight: 400, lineHeight: 1.2 }
rounded:
  cover-spine: 2px
  cover-edge: 7px
  heat-cell: 2.5px
  quote: 18px
  card: 26px
  hero-card: 28px
  full: 9999px
spacing:
  gutter: 20px
  reading-margin: 22px
  card-padding: 18px
  card-gap: 12px
  section-gap: 24px
  ruler-height: 32px
  dock-height: 62px
---

# Design System: Dawn Chapter (iOS)

All dimensions are iOS points (front matter writes `px`; 1px = 1pt). Reference device: iPhone 17 Pro, 402pt wide. Example product: **Lanternleaf**, a cozy reading companion with chapter recaps and small private book clubs. Everything here describes the *style*; carry it to any product that has one "current thing" to come back to.

## 1. Visual Theme & Atmosphere

Dawn Chapter feels like opening a book by a window just after sunrise. The page is warm paper (`#FAF8F5`) and stays quiet; the only atmosphere is a **dawn haze** — three very large, heavily blurred discs of peach (`#F6C9A8`), mist blue (`#DCE6EE`) and pale mint (`#D9EBE1`) — floating behind the hero object of the screen and nowhere else. Below the hero the haze fades into plain paper, so lists and cards read cleanly.

The signature is the **glowing cover above a ruler**. The current book's cover is drawn as a physical object — a 2pt spine edge, a faint spine shadow, 7pt corners on the fore-edge — and it casts a soft, wide shadow in *its own dominant colour*, as if lit from inside. Directly beneath it, a **page ruler** of ~96 one-point ticks (taller every 8th) measures the book: ticks already read are peach (`#F2A77A`), ticks ahead are warm grey (`#C9C2B8`), and a small ember caret plus a 1.5pt ember line marks today's page, labelled `p. 184` left and `312 pages` right.

Typography has two voices: a literary **serif** (New York, regular weight, slightly negative tracking) for anything you would read in a book — dates, titles, numbers, quotes, the reading text itself — and **SF Pro Text** at small sizes for everything that is interface. Actions are **black ink capsules** with a light label and a leading glyph; secondary controls are 52pt cream circles. A single **ember orange** (`#F07A3B`) is spent on the "you are here" signal only.

**Key Characteristics:**
- Warm paper canvas `#FAF8F5`, cream cards `#FFFDFA` with soft warm shadows (never grey, never hard)
- Dawn haze of peach / mist / mint blurred discs behind the hero only — never a full-screen gradient wash
- Hero cover rendered as an object with a colour-matched glow; page ruler of 1pt ticks beneath it
- Serif (New York) at regular weight for titles, figures, quotes and body; SF Pro Text for UI
- Black ink capsule for the one primary action per area; cream circle buttons for the rest
- Ember `#F07A3B` only for the current page, today's dot, this week's bar, the AI label
- Floating dock: cream capsule of circle glyphs with the current tab as an ink pill, plus a pearl orb on its right

## 2. Color Palette & Roles

### Accent
- **Ember** (`#F07A3B`): the current position — ruler caret and line, today's streak dot, the current week's bar, the leading vote bar, the AI-note label and sparkle. Never a background fill bigger than a 15pt dot; never body text.
- **Ink Pill** (`#1C1A17`): primary action fill and selected chip/tab fill. Label in `#FAF8F5`.

### Atmosphere
- **Haze Peach** (`#F6C9A8` at 75%), **Haze Mist** (`#DCE6EE` at 90%), **Haze Mint** (`#D9EBE1` at 85%): three discs 70–95% of screen width, blur 70pt. Peach upper-left of the hero, mist lower-left, mint right. On a hero card the same three discs are clipped inside the card.

### Surfaces (Light / Dark)
- **Canvas** `#FAF8F5` / `#15130F` — every screen.
- **Card** `#FFFDFA` / `#201D18` — stat cards, thread cards, poll, assist panel, dock capsule.
- **Chip** `#F1EEE9` / `#2B2721` — unselected chips, segmented control track, empty heat cells, progress tracks.
- **Hairline** `#EBE6DF` / `#332E27` — inner borders and separators.
- **Peach Soft / Peach Tint** `#FBE3D0` → `#FDEEE2` — pull-quote fill, like-chip fill, read streak dots.

### Text
- **Ink** `#1C1A17` / `#F3EEE6` — serif titles, figures, reading text, values.
- **Text** `#3A3631` / `#D9D2C7` — UI body, chip labels.
- **Secondary** `#857E75` / `#9C948A` — greetings, author lines, captions.
- **Tertiary** `#ADA69C` / `#6F685F` — counts, ages, axis labels, weekday letters.

### Data
- **Tick** `#C9C2B8` — ruler ticks ahead, resting chart bars, secondary vote bar.
- **Tick Read** `#F2A77A` — ticks already read.
- **Heat ramp** (minutes per day): `#F1EEE9` (0) → `#FCEBDD` → `#F9D6BC` → `#F5B98F` → `#F29664`.

## 3. Typography Rules

### Font Family
- **Serif**: New York (`Font.system(design: .serif)`), weight 400 (500 for titles printed on covers). Titles, dates, figures, reading body, quotes.
- **UI**: SF Pro Text, 400 / 500 / 600. Labels, meta, chips, pills, axis.
- Tabular digits (`.monospacedDigit()`) for page counters, percentages and like counts.

### Hierarchy

| Role | Font | Size | Weight | Colour | Notes |
|------|------|------|--------|--------|-------|
| Page Title | Serif | 34 | 400 | Ink | −0.5 tracking; "Book clubs", "Reading year" |
| Book Title | Serif | 32 | 400 | Ink | Centred under the cover |
| Date Masthead | Serif | 30 | 400 | Ink | Under a 15pt Secondary greeting |
| Stat Figure | Serif | 36 | 400 | Ink | Over a 13pt Secondary unit |
| Card Figure | Serif | 28 | 400 | Ink | "12 days", "Thursday, 7:30 pm" |
| Section Head | Serif | 24 | 400 | Ink | Trailing 13pt Tertiary count on its baseline |
| Reader Title | Serif | 22 | 400 | Ink | Centred, under a 13pt "Chapter 9" |
| Reading Body | Serif | 20 | 400 | Ink | +7pt line spacing |
| Pull Quote / Thread Quote | Serif Italic | 19 | 400 | Ink | +3–4pt line spacing, curly quotes |
| Pill Label | SF Pro | 16 | 600 | On-ink | |
| UI Body | SF Pro | 15 | 400 | Text | Assist notes, poll options |
| Name / Card Title | SF Pro | 15 | 600 | Ink | |
| Meta | SF Pro | 13 | 400 | Secondary | Card labels ("Reading streak"), ruler labels |
| Micro | SF Pro | 10–11 | 400 | Tertiary | Weekday letters, months, legends |

### Principles
- Serif never goes bold — hierarchy comes from size. UI text never goes above 16pt.
- Sentence case everywhere; the only uppercase is the tiny author line printed on a cover.
- Card labels are small grey SF; the value inside the card is a big serif.

## 4. Component Stylings

### Glowing Cover (signature)
- 2:2.8 aspect; 168pt wide on Today, 88pt in a hero card, 78pt in a shelf row, 32–58pt as thumbnails
- Corners: 2pt on the spine side, 4% of width on the fore-edge; 5%-wide spine shade gradient (black 10% → clear)
- Art: flat vertical three-stop gradient + one simple motif (half-sun over water lines, hill, crescent, leaf, arched window); title in serif 500 at 11.5% of width, warm brown on light art
- Glow: shadow in the art's accent colour at 55%, radius 22% of width, y +10; plus a tight warm shadow (radius 6, 18%). Thumbnails drop the glow and keep a 3pt shadow.

### Page Ruler (signature)
- 32pt tall, full gutter width; ~96 ticks, 1pt wide; 13pt minor, 20pt every 8th
- Read ticks `#F2A77A` (75% minor), unread `#C9C2B8` (70% minor)
- Current: ember line 1.5×24pt + 14×9pt ember downward caret on top
- Labels 8pt below: `p. 184` 13pt 600 Ink left, `312 pages` 13pt Secondary right
- Reuse as a chart: weekly bars are ruler ticks grown tall (2.5pt wide, fully rounded) over a tick baseline, current week ember

### Ink Pill (primary action)
- Capsule, 50pt tall (44 inside cards), 24pt horizontal padding, fill `#1C1A17`
- Leading 16pt glyph, 16pt 600 label, optional trailing chevron; one per card / area
- Listen variant carries a 9-bar waveform in on-ink at 85%

### Circle Button
- 52pt cream circle, 18pt medium glyph in Ink (or serif "Aa"), shadow warm 8% radius 12 y 4
- Used for menu, add, share, back, type settings

### Cards
- Fill `#FFFDFA`, 26pt continuous radius, 18pt padding, shadow `#5A4632` at 6% radius 18 y 6
- Hero card (next meetup): 28pt radius, clipped haze inside, a tilted 88pt cover at the top-right, ink pill bottom-right
- Two half-width stat cards side by side with 12pt gap: label 13pt Secondary → serif figure → detail row

### Streak Dots
- Seven 15pt circles with 10pt weekday letters; done = Peach Soft fill + Peach ring, today = solid Ember, ahead = Chip + hairline

### Chips & Segments
- 34pt capsule, 14pt padding; unselected Chip fill + Text, selected Ink fill + on-ink; the AI chip leads with an ember sparkle
- Club chips are 40pt with a 28pt avatar inside the leading edge; unselected are cream with a soft shadow
- Segmented control: Chip track, selected segment is a small ink capsule

### Thread Card
- Avatar 38 + name 15/600 + "on p. 162 · 2h" 12 Tertiary + a 36pt chip-circle bookmark
- Quote in serif italic 19; actions: peach-tint like chip with ember heart and count, chip "Reply", trailing 26pt avatar stack with "+7"

### Poll
- Rows: 32pt cover thumb, title 15, 5pt capsule bar (leader ember, other tick) on chip track, 15/600 tabular percentage; tapping votes and shows an ember check

### Assist Panel (reader)
- Card 26pt radius, 14pt padding: chip row (Explain / Define / Save quote / Share) above an inner 18pt-radius hairline box with ember label, 15pt UI note, hairline, "Ask a follow-up →"

### Pull Quote
- Peach Soft → Peach Tint horizontal gradient, 18pt radius, 2.5pt ember bar on the leading edge, serif italic 19

### Heat Strip
- 30 cells in one row, 3pt gaps, 34pt tall, 2.5pt radius, heat ramp; today outlined 1.5pt ember; legend Less ▢▢▢▢▢ More

### Navigation
- **Dock** (tab screens): floating 6pt-padded cream capsule (92% opacity, 1pt white edge, warm shadow) holding 50pt circle glyphs on canvas; current tab is an ink pill with filled glyph + label. A 62pt **pearl orb** (radial white → peach → mist → mint, white rim, peach glow, ink sparkle) sits beside it for the assistant.
- **Reader dock**: same capsule with list circle, ink "Listen" pill with waveform, bookmark circle, then the orb.
- Top: no nav bar. Index screens show a serif title (or greeting + date masthead) with one circle button trailing. Pushed screens show back circle — centred two-line title — circle button.
- A 110pt paper fade sits under the dock so scrolling content dissolves before it.

## 5. Layout Principles
- 20pt gutters; reading text 22pt.
- Today: masthead → cover (26 below) → title block (26) → ruler (18) → recap line → ink pill → two stat cards.
- Club: title → chips → hero meetup card → "Discussion" section head → thread card → poll card.
- Year: title → three serif figures in a row → ruler-bars card → "Finished" shelf (horizontal) → heat strip card.
- Reader: back / chapter / Aa → serif prose → pull quote → assist panel → prose → progress line with `184 / 312` and "9 min left in chapter" → reader dock.
- Haze sits behind the top ~640pt of a hero screen, or the lower half of the reader, never behind lists.

## 6. Depth & Elevation

| Level | Treatment | Use |
|-------|-----------|-----|
| Canvas | `#FAF8F5`, haze behind hero | Page |
| Card | `#FFFDFA`, shadow `#5A4632` 6% r18 y6 | Cards, panels |
| Floating | 92% cream, white 1pt rim, shadow 10% r18 y6 | Dock, orb |
| Glow | Art-coloured shadow 55% r≈37 y10 | The hero cover only |

Shadows are always warm brown at low opacity — never neutral grey, never sharp. Motion: 200ms ease-out for chip and tool swaps; the ruler caret glides when the page advances.

## 7. Do's and Don'ts

### Do
- Keep one glowing object per screen (the current cover or the meetup card)
- Measure progress with ticks, not rings
- Set every number and title in regular-weight serif
- Use Ember only for "now" — current page, today, this week, the AI voice
- Let the haze stay soft and pale; it should read as light, not colour

### Don't
- Don't fill headers or bars with colour; no full-screen gradients
- Don't use purple, neon or saturated blues — the haze is peach, mist and mint only
- Don't bold the serif or set UI text in the serif
- Don't put more than one ink pill in a card
- Don't use pure black or pure white; ink is `#1C1A17`, cards are `#FFFDFA`

## 8. Responsive Behavior
- 375–440pt widths: cover width = 42% of screen width (min 150, max 184); ruler tick count scales to keep ~3.6pt pitch.
- Two stat cards stay side by side down to 375pt; below that they stack.
- Dynamic Type: reading body scales from 18 to 26; the ruler and dock never scale.
- Dark mode: canvas `#15130F`, haze discs drop to the dark haze tones at 60%, ink pill inverts to `#F3EEE6` with dark label, ember unchanged.

## 9. Agent Prompt Guide

### Quick Color Reference
- Canvas `#FAF8F5` · Card `#FFFDFA` · Chip `#F1EEE9` · Ink `#1C1A17` · Secondary `#857E75`
- Ember `#F07A3B` · Tick `#C9C2B8` · Tick read `#F2A77A` · Haze `#F6C9A8` / `#DCE6EE` / `#D9EBE1`

### Example Component Prompts
- "A 168pt book cover with a half-sun over water lines, casting a soft peach glow, above a 96-tick page ruler with an ember caret at page 184 of 312."
- "Two cream cards: 'Reading streak' with a 28pt serif '12 days' and seven weekday dots (today ember), and 'Up next' with two tilted thumbnail covers and a serif count."
- "A reader page: serif 20 prose, a peach pull-quote with an ember leading bar, and a cream assist panel with Explain / Define / Save quote / Share chips."

### Iteration Guide
1. Start with paper and the haze behind one hero.
2. Draw the hero as an object with its own coloured glow.
3. Add the tick ruler and put the single ember mark on "now".
4. Build everything else from cream cards, serif figures and ink pills.
5. Finish with the floating dock and pearl orb.
