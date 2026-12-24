# Splitting ui/table_screen.gd by screen (plan in docs/RECEIPTS.md, session #41)

Ben's own words and card answers only, each with its date, copied word for word from HANDOFF.md and
docs/RECEIPTS.md (#43, plan step 6). tools/plan_sources.py reads only the quoted text here and in HANDOFF.md's decisions.

- 2026-12-20: "Review, then commit it first (Recommended)"
- 2026-12-20: "820 x 1180 points (Recommended)"
- 2026-12-20: "and make the new guard fail if any .gd under ui/ is left out of that scan. Then show me the changed step."
- 2026-12-20: "Yes, in the line-break test (Recommended)"
- 2026-12-20: "We'll need to do a new session before something really heavy like the Baseline"
- 2026-12-20: "Start with the clock fix (Recommended)"
- 2026-12-20: "plan splitting ui/table_screen.gd (about 750 KB) into smaller files by screen, with the game playing and looking exactly the same"
- 2026-12-20, review note: "One gap in the split plan: tests/build038b_test.gd test_no_raw_line_breaks (line 1079) scans only the top of res://ui/ with DirAccess.get_files_at, not subfolders. With the new files in ui/table/, it would skip almost all the screen code and still pass, and your before/after comparison wouldn't notice. Add it to step 3 (the source readers to widen), and make the new guard fail if any .gd under ui/ is left out of that scan. Then show me the changed step."
