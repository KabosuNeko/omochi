# Default style values

Taken from the CSS of the author's own site, https://nainne.living-the.life, on
2026-12-29. Take the style, not the content: its name, avatar, drawings, photos,
and writing stay there.

Values marked (extra) are not on the site. They fill a gap for other projects.

## Type

- Title: Newsreader 500. Everything else: Inter. Both are under the SIL Open Font
  License: self-host them with every subset the content needs, such as Vietnamese.
- Fallbacks: `Georgia, serif` and `system-ui, sans-serif`. Code: `ui-monospace`.
- Sizes in `rem`. The table gives them in px at the default 16px.

| Role | Size | Weight | Line height |
| --- | --- | --- | --- |
| Title | 34px, 30px on phones | 500 | 1.3, 1.2 on phones |
| Section heading | 20px | 600 | 1.3 |
| Lead under the title | 17px | 400 | 1.5 |
| Body, list item | 15px | 420 (variable font), else 400 | 1.55 |
| Item name | 15px | 600 | 1.55 |
| Navigation, date, tag, table header | 13px | 420 | 1.55 |
| One large number, such as a temperature | 34px, Inter | 600 | 1.3 |

Letter spacing is 0.01em, and 0 on the title.

Long text is larger: body 17.6px at line height 1.7, lead 19.2px, headings 21.6px.
Use it for articles and for any paragraph of three lines or more on desktop.

13px is for short labels only, never for a full sentence (extra).

## Color

| Role | Light | Dark |
| --- | --- | --- |
| Page | `#ffffff` | `#171717` |
| Quiet fill: button, select, input | `#f3f3f3` | `#262626` |
| Divider, image border | `#ededed` | `#333333` |
| Heading, item name, current link, focus | `#171717` | `#ffffff` |
| Body text | `#383838` | `#dedede` |
| Secondary text | `#6b6b6b` | `#a4a4a4` |

- No accent color. The current page is the link in the heading color without an
  underline.
- Every text color passes WCAG AA on the page and on the quiet fill.
- Follow the system setting: `color-scheme: light dark`, CSS variables, and
  `prefers-color-scheme`.
- Error text (extra): `#b42318` light, `#ff9a8f` dark, always with words.

## Layout

- One column, `max-width: 640px` with 20px side padding, so 600px of text,
  centered. A wider column needs a reason, such as an app screen.
- 80px above and below the page and between sections, 48px at 600px and below.
- Navigation: one row of plain underlined text links above the title, 20px apart,
  wrapping on phones. No bar, logo, icons, or menu button.
- Order: navigation, title, lead, then sections or text.
- Section heading to its rows: 10px. Title to lead: 16px.
- Long text: 20px between paragraphs, 56px above a heading, 12px between list items.
- The footer is small secondary text, at the bottom even on a short page.

## Components

- Rows, the default for any list: name left, short tag or date right, description
  below in secondary text. 14px vertical padding, 1px divider between rows, and the
  whole row is the link.
- Button and select: quiet fill, no border, 44px high, 12px side padding, radius 8px,
  16px text. Inputs the same (extra); 16px also stops iOS from zooming in.
- Main action beside others (extra): heading color fill with page color text.
- Links: underlined, in the color of the text around them. Small links get padding up
  to a 44px hit area.
- Table: 1px line under each row, 10px vertical padding, numbers right-aligned with
  `tabular-nums`. It scrolls sideways in its own container on phones.
- Images: radius 8px, 1px border on photos. Photo grid: 2 columns, 8px gap, 16px from
  640px.
- Photo viewer: a `<dialog>` that fills the screen in the page color, with text
  buttons.
- Focus: 2px outline in the heading color, 2px offset.
- No shadows and no cards.

## Motion

None. Hover underlines a link or row name (3px offset) or darkens an image border. It
never changes size or position.
