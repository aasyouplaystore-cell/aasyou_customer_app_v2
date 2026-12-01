# AasYou — Phase 4 "design batch" brief (every agent reads this first)

The invisible batch is done and merged into this branch. Now handle the items the previous
batch marked **DESIGN** (and the OWNER items listed in your task) — see `audit/FIXLOG.md` and
`audit/REPORT-*.md` in this folder. The app is LIVE; the owner will compare before/after
screenshots before anything ships, so:

## Rules for visible changes
1. **Keep the brand look.** Contrast fixes change a colour only as much as WCAG AA needs
   (4.5:1 normal text, 3:1 large text ≥ 18.66px bold / 24px, 3:1 UI borders/icons). Prefer a
   slightly darker/lighter shade of the SAME hue. Change the colour in ONE place (theme token /
   CSS variable / Tailwind config / ThemeData) instead of per widget when possible. Write the
   old hex, new hex and the measured ratio for every colour you change in FIXLOG-DESIGN.md.
2. Never change a colour that already passes. Never change backgrounds of large areas, logos,
   images, or the primary brand fill of big buttons unless the text on it fails — then darken
   the button fill minimally OR make the label text darker/white, whichever is smaller.
3. Sizes: tap targets ≥ 48dp (apps) / 24px (web, WCAG 2.5.8) by adding padding/min size;
   keep the visual icon size unchanged.
4. New visible controls (e.g. carousel pause button) must use existing components/styles and
   sit where users expect (corner of the carousel), small and unobtrusive.
5. **Behaviour changes** (auto-lock, manager approval, session expiry, new prompts) go behind a
   setting that defaults to OFF, so deploying changes nothing until the owner switches it on.
   Use the project's existing settings mechanism.
6. Same hard rules as before: edit only inside this folder, no shell, no secrets, no new
   packages, no lockfile/deploy/CI edits, minimal diffs, every change traced to a finding id.
7. Add/adjust tests where the project has them (e.g. a contrast unit test computing the ratio of
   the theme colours, a settings-flag-default test).

## Output
Write `audit/FIXLOG-DESIGN.md`: table finding id | status (DONE / SKIPPED / NEEDS-OWNER / NEEDS-DEPS)
| files | what a user will SEE change (be concrete: "price text #F97316 -> #C2410C on white") |.
Reply with: done N, needs-owner N, skipped N.
