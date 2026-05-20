---
name: html-slide
description: Generate plain-HTML/CSS presentation decks in the established "slide-card" visual style — 1280×720 white cards on a light gray background, navy/teal/blue gradient bar across the top, badge pills, foundation-grid cards, two-column layouts, dark code blocks with inline syntax highlighting, pure-CSS UI mockups (Grid / Graph / Gantt / Logs), quote and Q&A slides, print-friendly. No frameworks, no JS, no reveal.js. Use this skill whenever the user wants a new HTML slide deck, a talk presentation, an offline pitch deck, or extends an existing deck in this style with new slides.
---

## What this skill produces

A single self-contained HTML file (`.html`) with one `<style>` block and a flat list of `.slide` divs in the body. Each slide is a fixed 1280×720 card. The file opens directly in a browser, prints cleanly to PDF (one slide per page), and uses no JavaScript or external runtime — only the CSS in this skill plus optional remote image URLs the user provides.

This skill is **style only** — content (titles, bullets, code, images) comes from the user's request. Always preserve the design system verbatim; vary only the slide composition.

## How to use this skill

1. **Read the design system first.** Load `reference/base.css` once at the start of the task. The CSS is the contract — paste it verbatim into the deck's `<style>` block. Do not modify color tokens, font sizes, spacing, or component class names. New visual elements should compose existing primitives rather than introduce new ones.
2. **Read `reference/boilerplate.html`** for the document shell (DOCTYPE, head meta, the style-block placeholder, the body wrapper). Drop the CSS from step 1 into the placeholder.
3. **Read `reference/templates.html`** when composing slides. It contains one commented snippet per slide type. Copy the snippet you need and replace the placeholder content (marked `<!-- … -->` or `TITLE`, `BODY`, etc.) with the user's content.
4. **Number every slide.** Each `.slide` ends with `<div class="slide-brand">…</div>` (bottom-left brand tag, can be the deck topic) and `<div class="slide-num">N</div>` (bottom-right slide number). Slides should be numbered sequentially starting at 1. After multiple inserts/moves, renumber in one pass — see the renumber recipe below.
5. **Save with a date-prefixed filename** like `YYYY-MM-DD-deck-topic.html` unless the user specifies otherwise.

## Design system at a glance

### Color tokens (memorize these)

| Role | Hex | Used for |
|---|---|---|
| Primary blue | `#017CEE` | Primary accent, badges, headings, code-token highlights, gradient start |
| Teal | `#00C7B7` | Secondary accent, gradient end, h2 `<em>` highlight |
| Navy | `#0d1b2a` | Title/section background, h2 text, code-block background |
| Navy-2 | `#1b2d45` | Title/section gradient end |
| Page bg | `#f0f2f5` | Body background |
| Card bg | `#f8f9fc` | Foundation-card, stat-card, timeline-step background |
| Card border | `#e8eaf0` | Subtle card borders |
| Body text | `#3a3a4a` | Default text, list items |
| Mute text | `#555` | Card-card label, dimmed copy |
| Strong text | `#0d1b2a` | `<strong>` inside list items |

The 6-px top bar on every content slide is `linear-gradient(90deg, #017CEE 0%, #00C7B7 100%)`. The title/section slides invert to a navy-gradient background.

### Type scale (after the last tuning pass — keep these)

| Element | Size | Notes |
|---|---|---|
| `.slide.title h1` | 56 px | Title slide |
| `.slide.section h1` | 64 px | Part-cover slide |
| `.slide h2` | 36 px | Slide heading; supports `<em>` for blue→teal gradient text |
| `.slide.title .subtitle` | 22 px | White-translucent body under the h1 |
| `.slide .why-text` | 19 px | Italic lead under the why-label |
| `.slide p`, `ul.caps li`, `.callout`, `.foundation-card p` | 17 px | Body text everywhere |
| `.foundation-card h3` | 19 px | Card heading |
| `.slide h3` | 18 px | Uppercase sub-heading inside columns |
| `pre.code-block` | 14 px | Code |
| `.badge` | 12 px | Pill label above the h2 |
| `.slide-num`, `.slide-brand` | 12 px | Corner metadata |

### Slide types and when to use them

| Type | When to use |
|---|---|
| **Title** (`.slide.title`) | Deck opener. Logo + eyebrow + 56-px h1 + subtitle + tag pills + speaker line with contact links. |
| **Section cover** (`.slide.section`) | Between parts of the deck. Logo + small "Part One/Two/Three" kicker + 64-px h1 + one-sentence subtitle. |
| **Content + two-col** (`.two-col`) | Default workhorse. Badge + h2 + why-label + why-text + a 1.1fr / 0.9fr or even 50/50 grid. Common pairings: bullet list + callout, code-block + bullet list, image + bullet list. |
| **Foundation grid** (`.foundation-grid`) | When you have 4–6 parallel ideas to present as visual cards. Default 3 columns; `.cols-2` for 2×N layouts. Each card: icon + h3 + short p. |
| **Stats row** (`.stats-row`) | 3–4 big numbers. Each `.stat-card` has a gradient `.num` and a small `.label`. |
| **Timeline** (`.timeline`) | 5 horizontal milestone steps. Each `.t-step` has `.t-year` + `.t-what`. |
| **Logo grid** (`.logo-grid`) | 6-wide grid of company-name cells; supports a `.more` highlighted cell. |
| **Vendor pills** (`.vendor-pills`) | Inline list of named things (vendors, contributors). Use the `.alt` modifier for contrasting orange. |
| **Code + explainer** | `pre.code-block` on one side of a two-col, `ul.caps` + `.callout` on the other. Hand-roll spans for syntax: `.kw`, `.cls`, `.fn`, `.str`, `.cmt`, `.ann`, `.num`. |
| **UI mockup grid** (`.ui-grid` + `.ui-mockup`) | Pure-CSS recreation of an application UI. Pre-built sub-components: `.grid-mock` (run-status strips), `.graph-mock` (SVG-arrow node graph), `.gantt-mock` (per-task bars), `.logs-mock` (dark terminal block). |
| **Flow graph** (`.flow-graph`) | Producer → resource → consumer diagram with SVG arrows. Use `.flow-node.process` (blue) for steps/services/jobs and `.flow-node.data` (teal) for data/resources/artifacts. |
| **Closing quote** (`.quote-slide`) | Big centered statement. Wrap each visual line in `<span class="line">…</span>` so it never breaks mid-thought. Use `<span class="accent">` for gradient text. |
| **Q&A** (`.qna`) | Giant "Q & A" wordmark + grouped link sections. Use `.label` for small uppercase group titles. |

## Material Symbols (no emojis)

The deck uses **Material Symbols Outlined** as its only icon system. Emojis are forbidden in headings, body copy, and card icons — they render differently per OS, lose color in print, and clash with the otherwise flat design language.

### Loading

`reference/boilerplate.html` already includes the Google Fonts link in the document head:

```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Material+Symbols+Outlined:opsz,wght,FILL,GRAD@24,500,0,0" rel="stylesheet">
```

`reference/base.css` ships with the `.material-symbols-outlined` rule and a `.foundation-card .fc-icon .material-symbols-outlined` size override (32 px). Do not delete either.

### Usage

Render an icon by writing the icon's **ligature name** inside the span — the font replaces the text with the glyph:

```html
<!-- Inside a foundation card -->
<div class="foundation-card">
  <div class="fc-icon"><span class="material-symbols-outlined">inventory_2</span></div>
  <h3>Card title</h3>
  <p>Card body copy goes here ...</p>
</div>

<!-- Inline next to a number (e.g. a star next to a stars stat) -->
<div class="num">
  45k+
  <span class="material-symbols-outlined"
        style="font-size:0.85em; vertical-align:-0.08em; color:#f5b301;">star</span>
</div>

<!-- Plain text/number is also valid inside .fc-icon for agenda-style cards -->
<div class="fc-icon">01</div>
```

### Picking a glyph

Browse names at fonts.google.com/icons. Common picks already used in this style:

| Theme | Glyph names |
|---|---|
| Compute / data | `database`, `dashboard`, `bar_chart`, `extension`, `settings`, `timer` |
| Action / motion | `bolt`, `power`, `directions_run`, `repeat`, `track_changes` |
| Domain | `science`, `engineering`, `balance`, `satellite_alt`, `smart_toy` |
| Knowledge | `menu_book`, `code`, `explore`, `bookmark`, `inventory_2` |
| Community | `group`, `star`, `shield` |

Default `opsz/wght/FILL/GRAD` is `24,500,0,0`. The CSS bumps `.fc-icon` glyphs to `opsz 32`. Do not request additional font variants or weights — keep payload light.

## SVG arrow rule (important)

When drawing arrows between absolutely-positioned nodes (`.graph-mock`, `.flow-graph`), the SVG **must use CSS-pixel coordinates** to align with the nodes:

```html
<svg width="100%" height="100%">
  <defs>
    <marker id="arr" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto">
      <path d="M0,0 L10,5 L0,10 z" fill="#9ca3af" />
    </marker>
  </defs>
  <path d="M 102,42 L 173,42" stroke="#9ca3af" stroke-width="1.5" fill="none" marker-end="url(#arr)" />
</svg>
```

Do **not** add `viewBox="0 0 W H"` or `preserveAspectRatio="none"`. Without a viewBox, 1 SVG user-unit = 1 CSS pixel, which matches the `left:`/`top:` values on the absolutely-positioned node divs. Adding a viewBox will scale the paths independently of the node positions and arrows will drift off their endpoints.

When laying out a graph mockup, compute path endpoints as `(node.left + node.approx_width, node.top + node.approx_height/2)` to land arrows on the right/left edges, midline-aligned.

## Renumbering recipe

After inserting, moving, or deleting slides, renumber the `<!-- SLIDE N: title -->` comments and `<div class="slide-num">N</div>` divs in document order with this one-liner:

```bash
python3 -c '
import re, sys
p = sys.argv[1]
s = open(p).read()
c = [0]
s = re.sub(r"<!-- SLIDE \w+: ([^>]+?) -->", lambda m: f"<!-- SLIDE {(c.__setitem__(0, c[0]+1) or c[0])}: {m.group(1)} -->", s)
n = [0]
s = re.sub(r"<div class=\"slide-num\">\w+</div>", lambda m: f"<div class=\"slide-num\">{(n.__setitem__(0, n[0]+1) or n[0])}</div>", s, flags=re.M)
open(p, "w").write(s)
print(f"renumbered {c[0]} comments, {n[0]} slide-nums")
' path/to/deck.html
```

It accepts placeholder values like `NEW` in either field, so new slides can be inserted with `<div class="slide-num">NEW</div>` and renumbered in the same pass.

## Composition rules

1. **One badge per content slide.** Color it by section (blue/green/purple/orange/teal/gray). The badge sets the tone — pick `blue` for definitions, `green` for "what works", `purple` for "dynamic" or "AI", `orange` for "watch out", `teal` for "new capability", `gray` for meta/agenda.
2. **Lead with why.** Most content slides should have `<div class="why-label">Why</div>` + `<div class="why-text">…italic lead…</div>` between the h2 and the body. It frames the slide for the audience in one sentence.
3. **No deep nesting.** Two columns max. If you need three columns, use `.foundation-grid` (cards), not nested grids.
4. **Code blocks are display-only.** No live syntax highlighter — wrap tokens by hand using `.kw`, `.cls`, `.fn`, `.str`, `.cmt`, `.ann`, `.num` spans. Keep snippets ≤ ~30 lines.
5. **Never use emojis. Use Material Symbols (Outlined) instead.** Emoji render inconsistently across OSes, blow up in print, and break the visual rhythm. Every iconographic anchor — foundation-card `.fc-icon`, stat-card glyphs, callout decorations — must use `<span class="material-symbols-outlined">name</span>`. The `.fc-icon` div can alternatively hold plain numbers (`01`, `02`, `03`) for agenda-style cards. See the "Material Symbols" section below for the load + usage pattern and a starter glyph list.
6. **Always finish a slide with the two corner tags** — `<div class="slide-brand">…</div>` then `<div class="slide-num">N</div>` — before `</div>` of the `.slide`.
7. **Match the user's voice.** Reuse phrasing the user already employed; do not invent jargon, hype, or product claims they didn't ask for.

## Files in this skill

- `reference/base.css` — the full reusable stylesheet. Paste verbatim into the `<style>` block of every deck.
- `reference/boilerplate.html` — the document shell (DOCTYPE, head, body wrapper) with placeholders for the title, the style block, and the slide list.
- `reference/templates.html` — one commented snippet per slide type, ready to copy and fill.
