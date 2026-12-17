# Verify and ship

All commands run from the ENGINE root. Node is the only dependency (`scripts/*.js` use `fs`, `path`, `vm`);
screenshots need Google Chrome (`google-chrome-stable`, `google-chrome` or `/opt/google/chrome/chrome`; Chromium is only a
fallback, and the user's machine no longer has it). Both scripts run it headless with a throwaway `--user-data-dir`,
so the user's own Chrome profile is never touched.

## Checks

```sh
node scripts/validate.js <id>      # one course; English + every existing i18n/<lang>/ folder
node scripts/validate.js           # every course (run this whenever an engine/shared file changed)
node scripts/i18n.js <id> check    # translations listed in course.translations
node scripts/i18n.js check         # every course
```

`validate.js` errors: lesson id not kebab-case, duplicate ids (lesson/node/edge), missing `title`/`summary`/
`steps`/`nodes`, lesson in the wrong `stepNN.js`, node outside the canvas (it prints the box), two boxes visible
together overlapping or touching, unknown references in `edges`/`focus`/`flows`/`states`/`subs`/`labels`/`callout`,
a flow on an edge not visible at that step, group outside the canvas, quiz `answer` out of range, files that don't
load. Warnings: fewer than 3 steps, no quiz, focus on a hidden node, `readMore` URL not in the roadmap. Last line:
`<id>: N lessons (0:a 1:b ...) · E errors · W warnings`. Ship at 0 errors; treat warnings as to-dos.

## Screenshots (look at them; the validator can't see ugliness)

```sh
COURSE=<id> scripts/shot.sh '#/' /tmp/<id>-home.png                 # course home
COURSE=<id> scripts/shot.sh '#/' /tmp/<id>-home-dark.png dark       # course home, dark
COURSE=<id> scripts/shot.sh '#/m/step-3' /tmp/<id>-step3.png        # a step page (intro + lessons + reading list)
COURSE=<id> scripts/shot.sh '#/l/<lesson-id>/4' /tmp/<lesson-id>-4.png   # step 4 of a lesson (1-based)
```

`shot.sh` renders `index.html` from `file://` at 1440×1000 with 2.5 s of virtual time and prints console errors
(any `Uncaught` line is a bug). `COURSE` is only needed for a course other than the first. Keep screenshots out of the
repo (`*.png` is gitignored except `assets/`); use `/tmp` or the scratchpad, then open them with the Read tool.

For many images, use one browser instead (see the Chromium/Chrome rule in SKILL.md: at most 3 screenshot jobs or
agents at once, delete shots after review):

```sh
node scripts/shots.mjs <scratch>/shots <lesson-id> [more ids] [--course=<id>] [--dark]   # every step, one browser
node scripts/shots.mjs <scratch>/shots '#/' '#/m/step-3' [--course=<id>]                  # given routes
```

For each new lesson, shoot every step. For a theme check, the 8-bit and other themes can't be selected by shot.sh;
judge them in a real browser (Alt+T) or skip if the light/dark shots are clean and no custom colors were used.
Per-language screenshots: see i18n.md (Chrome `--accept-lang=<code>`).

Look for: arrow labels over boxes or arrowheads, callouts covering the active path, text wrapping into tall thin
boxes, nodes crowding the canvas edge, dimmed steps where the focus is unclear, icons that don't match, metrics
chips wrapping into two rows, and on the course home: the color stripe and step-card icons.

Local preview for the user: `xdg-open index.html?course=<id>` doesn't pass the query through some openers; use
`python3 -m http.server` in ENGINE and `http://localhost:8000/?course=<id>`, or open `index.html` and pick the course
in the top bar's course picker.

## Commits

Git identity: the repo is configured with `user.email = 1527222+cfarfan@users.noreply.github.com` (all public history
uses it). Check with `git config user.email` before the first commit; if it differs, commit with
`git -c user.email=1527222+cfarfan@users.noreply.github.com commit ...` and never use the personal address. End
commit messages with the attribution lines the session asks for.

Commit order and messages, as in the FDE history (`git log --oneline`):

1. `Add <Name> course: roadmap, settings and course-home copy` (course.js, ui.js, roadmap.js, gen_roadmap.py, empty
   lesson files, courses/index.js, README row + credits, NOTICE if needed).
2. One commit per lesson: `Add lesson: <Lesson title> (step N)`. Either directly on `main`, or on a branch
   `lesson/<lesson-id>` merged with `git merge --no-ff` (the FDE lessons were built that way, in parallel).
3. Fixes to shared code as separate commits with a plain description (`Validator: ...`, `Layout: ...`).
4. One commit per language: `Add <Language> translation of the roadmap and all N lessons`.

Before each commit: validator clean, `git status` shows only your files (other agents may have uncommitted work in
the same repo; never `git add -A`, add paths explicitly), and the README/CONTENT stay accurate.

## Consistency review (after the last lesson, before translating)

Spawn two review agents (one per half of the steps; that plus you stays within three) with the course's cast and
numbers sheet, asking for a list, not edits: numbers that disagree between text, metrics, subs and callouts, or
between lessons; the same host, person or address drawn with different node kinds; arithmetic that doesn't hold; bold
terms that aren't the step's new term; icons that don't match; claims that are out of date. Then fix each finding as
its own commit `Review: <what>` (or let each agent commit on a branch in a worktree and cherry-pick them:
`git worktree add -b review-a ../wt-a main`, then `git cherry-pick $(git merge-base main review-a)..review-a`, then
remove the worktree and branch). Leave judgment calls (realism vs. simplicity) to the user and say which you left.
The user asks for this review on every course; do it without being asked.

## Push and deploy

- Every course is its own public repo with its own copy of the engine: `fde-roadmap-lessons`, `blind75-lessons`,
  `system-design-lessons`, `cryptography-lessons`, `networking-lessons` (all `cfarfan/`, Pages from `main`). An engine
  fix (quiz, theme, layout) belongs in all five: apply it in each, validate each, one commit per repo.
- Example: GitHub repo `cfarfan/fde-roadmap-lessons`, public; GitHub Pages serves `main` from the repo root (`.nojekyll`
  keeps files as-is). Every push to `main` republishes https://cfarfan.github.io/fde-roadmap-lessons/.
- **Push only when the user asks**, and only what they asked for. Pushing is publishing. When asked:
  `git fetch` first: the user also commits from elsewhere (e.g. a shared engine change); rebase local commits onto
  `origin/main` (stash untracked work with `git stash push -u` first) and re-run the validator before `git push origin main`.
- To publish only some local commits (e.g. an engine fix while translations stay local): branch from `origin/main`,
  cherry-pick those commits, `git push origin <branch>:main`, then rebase `main` onto it and delete the branch.
- After a push, confirm the deploy: `gh run list --repo cfarfan/fde-roadmap-lessons --limit 3` (the
  "pages build and deployment" run) or `gh api repos/cfarfan/fde-roadmap-lessons/pages/builds/latest --jq .status`,
  then load `https://cfarfan.github.io/fde-roadmap-lessons/?course=<id>` (allow a minute for the CDN).
- Give the user the course URL, the lesson count per step (last line of `validate.js`), and anything skipped
  (languages not done, lessons cut, license decisions).

## Definition of done

- `node scripts/validate.js` and `node scripts/i18n.js check`: 0 errors across every course.
- Landing and every lesson step screenshotted and clean; no console errors.
- Course registered, README table and Credits updated, `land.credit` set in every language, `NOTICE` if required.
- Hub updated (`hub.md`): card with badge, color, blurb and stats; kicker and lesson totals; footer credit; all 15
  languages in its `i18n.js`. The hub is its own repo: commit and push it separately (ask first, it is public).
- Consistency review done and its fixes committed; any translation of a fixed string updated too.
- One commit per lesson; nothing pushed unless the user asked.
