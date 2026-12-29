---
name: frontend-design
description: Design-first frontend work - settle typography, color, spacing, and layout before writing UI code, starting from a quiet, text-first default style when the project has none, with strict anti-slop, accessibility, and responsive checks. Use for UI tasks, styling, components, landing pages, or "make it look good" requests.
compatibility: opencode
---

# Frontend Design

Design first, implement second. Never start writing components before the
visual direction is explicit.

## Which design wins

1. The project's own design: tokens, components, existing pages. Extend it; do
   not restyle it toward the default.
2. What the user asks for in this session.
3. The default style below, for new projects and for whatever 1 and 2 leave open.

## Default style

Quiet and text-first, like a well-set book: the words and the grid do the work,
and decoration has to justify itself.

- One narrow column of text. Hierarchy comes from size, weight, and space, not
  from boxes or color.
- A serif for the page title only, a neutral sans for everything else, at small
  sizes with open line height.
- Black, white, and grays, with no accent color. Links are underlined text.
- Hairline dividers instead of shadows. Lists and rows instead of cards.
- Buttons with a quiet gray fill and no border.
- No motion.
- Light and dark from the start, both neutral gray.

Read `references/default-style.md` for the values before using this style.

## Workflow

1. Read the project's tokens, components, and build config. If it has no tokens,
   state them first in the task output: type scale, palette with contrast
   ratios, spacing, radius, borders.
2. Sketch the layout in text before touching styles.
3. Implement with the existing stack.
4. Look at the result at 375, 768, and 1280 px, in light and dark if both exist.
   Check for sideways scroll, contrast, and keyboard focus. If you cannot
   render it, say so.

## Anti-slop gates

Every visual and textual decision must serve a hierarchy or a user need. Reject
generic AI defaults:

- **Color and decoration**: no blue-purple or neon gradients, glassmorphism,
  glow orbs, or floating shadows. No pill-shaped everything; full rounding is for
  tags.
- **Layout**: no bento grids or 3-card feature columns unless the content has
  that shape. No mock buttons that do nothing. Native controls over heavy custom
  wrappers.
- **Copy**: no empty buzzwords ("seamless", "revolutionary", "unlock the power
  of", "next-generation"). Direct, factual sentences. Never fabricate statistics,
  testimonials, or compliance claims.
- **Accessibility and resilience**: WCAG AA contrast for text, visible keyboard
  focus, reduced motion respected. Handle loading, empty, and error states.
- **Semantics**: `<button>` for actions, `<a href>` for navigation, never a
  clickable `div`. Every control has an accessible name, every field a visible
  label, every image an `alt` (empty if decorative). Dialogs close with Escape. A
  full page has `lang`, a unique title, landmarks, and one `h1`; never disable zoom.
- **Touch**: hit areas of at least 44px on touch screens. Nothing depends on hover
  alone.
- **Performance**: reserve space for images, video, and embeds with dimensions or
  `aspect-ratio`. Do not lazy-load the main image at the top of the page. No
  render-blocking third-party scripts. Never report a performance score you did
  not measure.
