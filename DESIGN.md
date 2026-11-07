# FinLog design direction

This direction was authored for this build. It was not supplied by the product owner, so treat it as a working proposal that can be replaced without changing the API layer.

## Design read

Reading this as a personal monthly budget dashboard for Indonesian households, in a paper-ledger editorial style, dial ENERGY 2 / RHYTHM 2 / MOTION 1.

## What the screen is for

FinLog answers one question before anything else: how much of this month's income is still unspoken for. The dashboard is a ledger, not a wall of metric cards. The user reads the remaining balance, checks which allocation is close to its limit, and records a transaction or adjusts the plan.

## Identity

- The metaphor is a household cash book: paper, ink, ruled rows, and a handwritten-looking display face.
- The wordmark is text only. No generated logo, avatar, or illustration is used.
- The recurring motif is the ledger row: a label on the left, a tabular amount on the right, and a thin rule between entries.

## Palette

| Token | Value | Reason |
| --- | --- | --- |
| Paper | `#F5F1E8` | Warm, low-glare base that separates FinLog from the default white dashboard. |
| Raised paper | `#FFFDF7` | Slight lift for inputs and sheets without shadows. |
| Ink | `#1D2723` | Near-black green ink for primary text. |
| Muted ink | `#55625B` | Secondary text with AA contrast on paper. |
| Ledger green | `#245A43` | Primary action and positive states. Reads as ink, not a tech accent. |
| Amber | `#B46A12` | The one accent. Used for a near-limit allocation and for warnings. |
| Amber text | `#8B4C08` | Darker amber for small text that must reach AA contrast on paper. |
| Amber bar | `#C47A1B` | Progress fill for a near-limit allocation, never used for body text. |
| Danger | `#A63D2F` | Overspent allocations and destructive actions. |
| Rule | `#D9D2C3` | Structural dividers, not decoration. |

The palette stays inside two cores (paper and ink) plus one green and one amber accent. Color carries state, not decoration.

## Typography

- **Newsreader** for display numbers and page headings. A serif face gives the ledger a printed, household-record voice instead of the default product-sans look.
- **Public Sans** for body, labels, and controls. It has an open, plain reading rhythm for dense financial rows.
- Both faces are bundled with the app under the SIL Open Font License. No runtime font fetch.

## Layout

- One focal point per screen: the remaining balance on the dashboard, and the account form on the login screen.
- Mobile: one column, 20 px page padding, 48 px minimum controls.
- Tablet: two columns where content supports it, never a squeezed desktop row.
- Desktop: content capped at 1120 px, with a narrow ledger summary beside the main ledger.
- Sections vary in composition. The balance is a full-width statement, allocations are ruled rows with progress, and transactions are a dated ledger list.

## Surfaces and decoration

- Border radius is deliberate and small: 8 px for controls, 12 px for sheets, 4 px for the month control. Nothing is pill-shaped.
- No gradients, glow, glass, stock patterns, or floating shadows. Sheets and dialogs are separated by a rule and a solid surface.
- Icons are limited to actions whose meaning is obvious: add, previous, next, visibility, delete, and account. Every icon-only control has a tooltip.

## States

- Loading names the period being loaded.
- Empty states explain what is missing and offer the action that fills it.
- Errors state what failed and offer a retry.
- Overspent, near-limit, and on-track allocations are distinguished by both progress color and a text label, never by color alone.

## Motion

MOTION 1. Only press feedback, route transitions, the pull-to-refresh indicator, and the loading spinner move. No endless pulses or decorative animation.

## Accessibility

- All interactive targets are at least 44 px, most are 48 px.
- Text contrast targets WCAG AA. Amber text uses `#8B4C08`; `#C47A1B` is reserved for non-text bars.
- Every form field has a persistent visible label, including the amount and date fields.
- Every icon-only button has a tooltip and a semantic label.
- Focus is visible through Material focus overlays and a 2 px focused input border.
