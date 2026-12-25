# Default style values

Derived from https://frappe.io (home, a product page, blog, design page),
measured on 2026-12-25 at 375, 768, and 1280 px. Take the approach, not the site:
never copy its logo, icons, images, text, or CSS files.

Values marked (ours) differ from the site or fill a gap in it.

## Type

- Title: Newsreader 500, 32-36px, line height 1.3; 30px on phones, line height 1.2.
- Everything else: Inter. Both fonts are under the SIL Open Font License, so they
  can be self-hosted. Fallbacks: `Georgia, serif` and `system-ui, sans-serif`.

| Role | Size | Weight | Line height |
| --- | --- | --- | --- |
| Section heading | 20px | 600 | 1.3 |
| Lead under the title | 17px | 400 | 1.5 |
| Body, button, list item | 15px | 420 (variable font), else 400 | 1.55 |
| Item heading | 15px | 600 | 1.5 |
| Secondary, navigation | 13-14px | 420 | 1.5 |
| Label above a heading | 11px uppercase, 0.09em tracking | 600 | 1.15 |

Letter spacing on body text is slightly open, 0.01-0.02em. An index or contents
list may use the serif for its headings (20px, 600) and numbers (14px).

## Color

| Role | Light | Dark |
| --- | --- | --- |
| Page | `#ffffff` | `#171717` |
| Side panel | `#f8f8f8` | `#1f1f1f` |
| Quiet fill: input, selected tab | `#f3f3f3` | `#262626` (ours) |
| Border, divider | `#ededed` | `#333333` |
| Stronger border: dashed or dotted line | `#c7c7c7` | `#424242` |
| Heading, primary button fill | `#171717` | `#ffffff` |
| Body text | `#383838` | `#f8f8f8` |
| Secondary text, labels | `#6b6b6b` (ours) | `#a4a4a4` |

- The site sets secondary text in `#7c7c7c` and labels in `#999999`. On white
  those are 4.2:1 and 2.9:1, below WCAG AA, hence the darker gray here.
- Accent: one color that belongs to the product, on its mark and on the marker of
  the active tab. Links in text stay in the text color with an underline.

## Layout

- Content column 600px, centered in the space beside the side panel. A wider
  column needs a reason, such as a table or an app screen.
- Side margin 20px on phones.
- Top bar 40px high: breadcrumb left, one action right, 1px bottom border.
- Many sections: a 52px icon rail with labels in tooltips, replaced by a menu
  button below 1024px.
- Spacing steps: 4, 8, 10, 16, 20, 24, 32, 48, 80px. 80px between sections, about
  24px from a heading to its text (ours, rounded).
- A short centered hairline, about 200px, can separate the intro from the content.
- On phones, drop the descriptions from index rows instead of wrapping them.

## Components

- Button: 32px high, 10px side padding, radius 8px. Primary: heading color with
  page color text. Secondary: page color with a 1px `#e2e2e2` border.
  On touch screens extend the hit area to 44px (ours).
- Input: 28-32px high, quiet fill, radius 8px, no border. Font size at least 16px
  on phones, or iOS zooms in (ours).
- Card, only when the content is one object: 1px border, radius 10-12px, 16-20px
  padding, no shadow. A dashed border marks an announcement.
- Rows: 1px divider between them, 14px vertical padding.
- Images: 1px border, radius 8px.
- Shadow: only `0 1px 2px rgb(0 0 0 / 0.2)`, on the selected item of the rail.
- Focus: 2px outline in the heading color, 2px offset (ours).

## Motion

0.2s for a panel that opens, 0.3s for a tab marker, `ease`. No entrance or scroll
animation. Hover changes a fill or an underline, never size or position (ours).
