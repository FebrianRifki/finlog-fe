# FinLog interface

FinLog is a monthly budget tracker in Indonesian. The dashboard leads with the amount left after expenses. The plan shows how much of the month's income still needs a category. These values answer different questions.

## Monthly figures

- **Sisa pemasukan** adds the selected month's income transactions to the starting income and subtracts that month's expenses. The spending percentage uses the same total income.
- **Belum dialokasikan** subtracts allocation targets from the starting income in the plan. Editing the plan only changes that starting amount.
- **Alokasi** compares each item's spending with its own target. A label accompanies the progress color at 80% and above the limit. When no target exists, show that state instead of a percentage.
- Show amounts in Indonesian rupiah with tabular figures. Keep the unit and digits together, and align amounts to the right in rows.

## Visual identity

The FinLog mark combines a sailboat with an open ledger. The three strips of sail echo transaction rows. Use `web/mark.svg` as the source for the splash images. Keep the mark centered at 112 logical pixels on mint (`#DCF3EC`) while Flutter loads. Android uses the same mark on a transparent 288 dp canvas to fit the system splash screen.

The login and registration screens use an original lakeside illustration. The small version on the budget card connects these screens to the dashboard and plan. Draw it with `LakeScene` and keep the main amount readable over the dark background.

Use the bundled Newsreader face for the FinLog wordmark and Public Sans for labels, values and controls. Both fonts ship under the SIL Open Font License.

| Role | Color |
| --- | --- |
| Page | `#F4F8F7` |
| Form and list surfaces | `#FFFFFF` |
| Main text | `#112F32` |
| Secondary text | `#53696C` |
| Primary actions | `#007568` |
| Budget card | `#073E3D` |
| Progress on the dark card | `#91F3CE` |
| Near-limit progress | `#E88336` |
| Near-limit text on white | `#91420B` |
| Overspending and destructive actions | `#B23C34` |

## Layout and behavior

The phone layout puts the month selector above the budget card. Keep **Catat transaksi** directly underneath, including when income has yet to be entered. Open forms as scrollable bottom sheets on phones and dialogs on larger screens. On wide screens, the monthly summary sits beside the dashboard.

Keep the selected month when moving between the dashboard and plan. Refresh the dashboard when the plan closes. Preserve the visible list during a same-month refresh. Show a loading state when switching months so that the previous month's figures are never labeled with the new month.

Use the layout tests in `test/finance_layout_test.dart` to exercise the main screens at 320, 390 and 1280 logical pixels with sample data.
