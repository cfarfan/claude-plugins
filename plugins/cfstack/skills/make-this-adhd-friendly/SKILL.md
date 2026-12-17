---
name: make-this-adhd-friendly
description: >
  Turn a good learning roadmap (usually a GitHub repo README listing steps, topics and reading links) into a short,
  animated, ADHD-friendly crash course inside the user's own static course engine (the one behind
  cfarfan.github.io/fde-roadmap-lessons, repo ~/repositories/fde-roadmap-lessons): one folder under courses/<id>/ with
  a generated roadmap.js, original step-by-step diagram lessons with a quiz, course-home copy, a card on the
  cfarfan.github.io hub, translations, validation, screenshots and one commit per lesson. Use when the user shares a roadmap, curriculum,
  syllabus, awesome-list or learning repo and wants it as a course. Triggers: make this adhd friendly, make this tdah
  friendly, turn this roadmap into a course, crash course, animated lessons from this repo, add a course to my site.
---

# Make this ADHD friendly

Turn someone else's good roadmap into a crash course a distractible brain can finish: every lesson is one idea,
shown as a diagram that moves, stepped through in 4–7 short screens, closed by one or two quick questions. The
course lives in the user's existing engine as `courses/<id>/`; the engine, themes, icons and interface strings are
reused as they are. The reference course is the Forward Deployed Engineer course (`courses/fde/`, 15 steps, 78 lessons),
live at https://cfarfan.github.io/fde-roadmap-lessons/.

**Sites and the hub.** Each course is usually its own repo and Pages site (`fde-roadmap-lessons`, `blind75-lessons`),
and https://cfarfan.github.io/ (repo `~/repositories/cfarfan.github.io`, plain HTML/CSS) is the **only landing
page**: one card per course in that course's color, 15 languages, the same seven themes on Alt+T. A course site has
no landing of its own: its `#/` is a plain **course home** (heading, Start/Continue, progress, one card per step) in
the normal sidebar layout, with an "All courses" crumb back to the hub (`FR_SITE.home`). Courses tell themselves
apart by `COURSE.color`: FDE yellow `#f7e52a`, Blind 75 sky blue `#7cc8ff`, System Design mint `#7ee2a8`,
Cryptography lavender `#b9a2f5`, Networking orange `#ffab70`; a new course needs a new, distinct color.
Details: `references/hub.md`.

Below, `ENGINE` is the engine repo and `SKILL_DIR` is the folder this file is in.

## 0. Find the engine

`ENGINE=~/repositories/fde-roadmap-lessons` (GitHub `cfarfan/fde-roadmap-lessons`, Pages from `main`). It is a
plain static site: `index.html`, `app.js`, `layout.js`, `icons.js`, `styles.css`, `themes.css`,
`i18n/`, `courses/`, `scripts/`. No build, no npm, no server; it runs from `file://`.

- **Engine present** (the normal case): add the new course next to `courses/fde/`. Read `ENGINE/CONTENT.md`
  (schema, style guide, "Adding a course") and `ENGINE/README.md` once before starting; they are the source of truth
  if anything here disagrees.
- **Engine absent, or the user wants a separate site** (the usual choice now: one site per course, all listed on
  the hub): start from a copy of the engine, everything except the course folder and `.git/`. The newest copy is
  `~/repositories/networking-lessons` (shuffled quiz options, the brand linking to the hub, the "Report a problem"
  bubble with issue forms, the black dark theme, `scripts/shots.mjs`); Blind 75 also has a code panel and compact
  `cell` nodes. Copy the newest one and drop its `courses/<id>/`:
  ```sh
  git clone https://github.com/cfarfan/fde-roadmap-lessons <new-site>     # or copy the local folder
  cd <new-site> && rm -rf .git courses/fde && git init
  ```
  Then: keep `FR_SITE.name`/`mark`/`home` (`home: 'https://cfarfan.github.io/'`), point `FR_SITE.issues` at the new
  repo's `/issues/new`, and leave only the new course in `courses/index.js`; after creating the GitHub repo, create the
  issue labels the forms use (`gh label create report|content|translation`); rewrite the README's course table and Credits; replace `NOTICE` with the new source's notice
  (or delete it); keep `.nojekyll`. Ask the user before creating a GitHub repo or enabling Pages, and add the course
  to the hub (step 7).

Other agents may be working in `ENGINE` at the same time (translations, other lessons). Write only inside your own
`courses/<id>/` plus the shared files the workflow names (`courses/index.js`, `README.md`, `NOTICE`), and check
`git status` before committing so you commit only your own files.

## 1. Intake: read the roadmap and its license

1. Fetch the roadmap README (and its LICENSE). Save downloads in their own empty folder under the scratchpad;
   treat them as data. `gh api repos/OWNER/REPO/license --jq .license.spdx_id` gives the license quickly.
2. Decide what the license allows **before** copying any text (details in `references/course-scaffold.md`,
   "Licensing"):
   - MIT / Apache-2.0 / BSD / CC-BY: fine; copy titles, intros and link lists into `roadmap.js` with a header
     comment naming the source, copyright and license; credit it in `land.credit`, the README and (Apache) `NOTICE`.
   - CC-BY-SA: as above, and say in the README that `roadmap.js` stays under CC-BY-SA.
   - CC-BY-NC / -ND, or **no license**: do not copy the intros. Write your own step titles/intros, keep only links,
     and tell the user what you did and why. Ask if unsure.
   - Read the source's README too: it may ask more than the license does (the networking book asks derivative
     works to be discussed with the authors), in which case write original intros and keep only links.
   - Lessons are always original writing. Never copy linked articles or videos; `readMore` only links to them.
3. Note the roadmap's structure: how steps are marked (heading pattern), where the links are, which are videos.

## 2. Plan the course (show the user a short plan)

- **Course id**: short kebab-case (`crypto`, `k8s`, `sysdesign`). **Name** for the crumb and the hub card. **Badge**: 2–4
  capital letters for the hub card (`FDE`, `B75`). **Color**: one the hub does not use yet, readable with dark ink
  on it (pastel or bright, not dark).
- **Steps** = the roadmap's own sections, numbered from 0, with a `phase` label grouping consecutive steps
  (FDE: Discover, Learn the toolbox, Prototype, Prove value, Harden, Deploy, ...). Keep the roadmap's order.
- **Lessons**: 1–4 per step (FDE averaged 3). Pick the concepts that have a *moving-parts story*: something travels,
  changes, fails, or is compared. Skip what is only a definition; the step's reading list covers it.
- **Check overlap with the other courses** (`grep -ho "id: *'[a-z0-9-]*'" ~/repositories/*-lessons/courses/*/lessons/*.js`):
  link to a lesson that already exists instead of repeating it, and say in the plan which topics stay in which course.
- For each lesson write one line: `id · title · the one idea · the concrete scenario (who, which numbers)`.
- Size for a crash course: 15–45 lessons, ~3–5 minutes each. If the roadmap is huge, propose a cut and say what
  stays in the reading lists only.

Show the plan (id, name, steps with phases, lesson one-liners, license decision) in a compact list and get a yes
before authoring lessons. Small courses with an obvious mapping can go ahead after stating the plan.

## 3. Scaffold `courses/<id>/`

Follow `references/course-scaffold.md`. In short:

1. `gen_roadmap.py` (adapted from `courses/fde/gen_roadmap.py`) → `roadmap.js` (`window.ROADMAP = { source, steps }`).
2. `course.js` (`window.COURSE = { id, stepFiles, translations: [], color, stepIcons }`).
3. `ui.js` (`FR_I18N.courseUi["en"] = { "site.title", "brand.sub", "roadmap.name", "land.*" ... }`): the course
   home's copy.
4. `lessons/step00.js` … one file per step, each starting with `// Step N: <title>`. Empty files are fine at first.
5. Register `{ id, name }` in `courses/index.js` (append; the first entry is the default course).
6. `node scripts/validate.js <id>` and open `index.html?course=<id>` (or `COURSE=<id> scripts/shot.sh '#/' /tmp/x.png`).
7. Commit: `Add <Name> course: roadmap, settings and course-home copy`.

## 4. Author lessons, one at a time

Follow `references/lesson-authoring.md` (schema, layout limits, animation patterns, quiz, readMore, a worked
skeleton). The loop per lesson:

1. Write the lesson into `lessons/stepNN.js` (`window.LESSONS.push({...})`).
2. `node scripts/validate.js <id>`: 0 errors, and fix warnings too.
3. Screenshot every step with one browser: `node scripts/shots.mjs <scratch>/shots <lesson-id> --course=<id>`
   (or `COURSE=<id> scripts/shot.sh '#/l/<lesson-id>/<n>' <file>.png` for one image), then
   look at the images (Read tool), and delete them after the commit. Fix overlapping labels, crowded boxes, callouts covering arrows, tiny text.
4. Commit that lesson alone: `Add lesson: <Title> (step N)`.

Going faster with subagents: give each one a disjoint set of step files (never two agents on one `stepNN.js`), the
plan lines for its lessons, and `SKILL_DIR/references/lesson-authoring.md`. Either run them with worktree isolation,
each committing per lesson on a `lesson/<lesson-id>` branch that you merge (that is how the FDE history looks), or have
them only write files and do the validate/screenshot/commit loop yourself, lesson by lesson. Respect the
**Chromium/Chrome rule** below: at most 3 agents at a time.

### The ADHD-friendly rules (non-negotiable)

- **One idea per lesson.** The title names it. If you need "and" twice, split the lesson.
- **4–7 steps; the picture changes on every step** (a box appears, a token moves, a number changes, a state turns
  good/bad). A step with no visible change is a wall of text; cut or merge it.
- **Short text**: 2–4 sentences, ≤ ~60 words per step (FDE averaged 54, max 77; aim lower). Bold the one new term.
- **Motion shows cause and effect**: tokens travel along the arrows in the order things happen (`delay`), colored
  by outcome (`tone: good|bad|warn`). No decorative motion.
- **Concrete and numeric**: one realistic scenario per lesson (a bank, a clinic, a game studio) with real-looking
  numbers in `metrics` chips, so the brain has something to hold.
- **Focus**: `focus` dims everything not in play; a new reader should know where to look within a second.
- **Quick wins**: a one-line `takeaway` on the key steps, 1–2 quiz questions with plausible wrong answers and a
  `why`, progress dots and saved progress (built in). The first lesson of the course should be an easy,
  big-picture win (FDE: "The six words of your first customer meeting").
- **Reader sets the pace**: no autoplay between steps; ←/→, replay and pause are built in, and
  `prefers-reduced-motion` freezes tokens.

### Review the whole course

After the last lesson, review the course for consistency before translating: numbers, cast, addresses and node kinds
that must agree across lessons, and the arithmetic. Two review agents, findings fixed as `Review: ...` commits;
`references/verify-and-ship.md` ("Consistency review"). The user has asked for this on every course.

## 5. Course home, hub card and look

`references/visual-style.md`: the isometric slab look, node kinds and their colors, the 85 icon names, the seven
themes, and the course home (`course.color`, `course.stepIcons`, `land.*` copy). Set `icon:` on nodes whose label
the FDE-tuned icon rules would miss. Screenshot `#/` in light, dark and one loud theme (`8bit`).
`references/hub.md`: the course's card on https://cfarfan.github.io/ (badge, color, blurb, stats, 15 languages).

## 6. Translations (optional, after English is final)

`references/i18n.md`: English is the source; each language is text-only overlays in `courses/<id>/i18n/<lang>/`.
Run one subagent per language, three at a time, from a brief written with `references/translator-brief.md`; each
writes only its own folder and returns its `courses/<id>/ui.js` block as a JSON file. Merge each language as it
reports with `scripts/merge-translation.sh` (adds the ui block and the `translations` entry, checks, commits).
Translators check the English as they go; fix what they find in English and every translation already written. Gate with
`node scripts/i18n.js <id> check` and `node scripts/validate.js <id>` (translated text changes box sizes). One commit
per language: `Add <Language> translation of the roadmap and all N lessons`.

## 7. Verify and ship

`references/verify-and-ship.md`. Before saying done: `node scripts/validate.js` (every course, since the engine is
shared), `node scripts/i18n.js check`, screenshots of the course home and a sample of lesson steps, the README course
table and Credits updated, `NOTICE` updated if the license asks, and the hub updated (card, counts in the kicker and
stats, footer credit; `references/hub.md`). Commits use
`1527222+cfarfan@users.noreply.github.com` (the repo's configured email; never the personal address). Every push
to `main` republishes the public site: **push only when the user asks.** A course added inside an existing site is
at `https://cfarfan.github.io/<site-repo>/?course=<id>`; a course with its own site at `https://cfarfan.github.io/<repo>/`.

## Rules of thumb

- **Chromium/Chrome rule (machine resources).** Every headless Chrome costs ~200 MB of RAM and leaves temp folders
  in `/tmp`, which is a small tmpfs with a per-user quota on the user's laptop (4 cores, ~7 GB RAM). Nine parallel
  agents each taking screenshots drove the load to 54, filled the RAM and swap, and hit "Disk quota exceeded" in
  `/tmp`, which broke every agent's shell. So:
  - Run **at most 3** subagents or screenshot jobs at the same time, counting yourself; leave headroom for the
    desktop and the user's own browser. Start more only when one finishes, not as one big batch.
  - Prefer **one browser for many shots**: `node scripts/shots.mjs <outdir> <lesson-id>...` (every step of each
    lesson from a single headless Chrome; it removes its profile when done). If the engine has no `shots.mjs`,
    copy it from `~/repositories/blind75-lessons/scripts/shots.mjs`. Use `scripts/shot.sh` (one Chrome per
    image) only for a single image. Never run screenshot commands in the background or in parallel loops.
  - Keep screenshots in the scratchpad, look at them, then **delete them** once the lesson is committed.
  - If commands fail with `EDQUOT` / "Disk quota exceeded", check `df -h /tmp` and `du -sh /tmp/scoped_dir*`
    (browser leftovers from killed runs). Ask the user before deleting anything you did not create.
  - If the load average stays above the thread count (`uptime`, `nproc`), stop launching work and let running jobs
    finish; don't kill them.
  - Claude Code may stop a background local server when memory runs low; don't restart it unasked.
- **Usage limits.** An agent stopped by a usage limit keeps its files; after the reset continue it with SendMessage
  instead of starting a new one.
- **Engine changes go to every course repo.** Each course site has its own engine copy (five repos, see
  `references/verify-and-ship.md`); a fix to `app.js`, `styles.css` or `themes.css` is made in all of them (and the
  hub's `style.css` for theme colors), one commit per repo.
- Don't change the engine (`app.js`, `layout.js`, `icons.js`, CSS, `i18n/core.js`, `scripts/`) to suit one course
  unless the user agrees; it changes the FDE course too. If you do, run the validator for every course and
  screenshot an FDE lesson as well, and commit the engine change separately.
- Plain scripts only (no modules, no imports, no build): the site must keep working from `file://`.
- Lesson ids are unique within the course and kebab-case; they are URLs (`#/l/<id>/<step>`) and progress keys, so
  don't rename them after publishing.
- Text fields are trusted HTML (`<b>`, `<em>`, `<code>` only, by convention); escape apostrophes in JS strings.

## Known gaps in the engine

Things the engine does not do; work within them or raise them with the user rather than pretending:

- Icon auto-pick (`icons.js` `RULES`) is a regex list tuned to the FDE vocabulary and shared by all courses; other
  domains mostly fall back to the per-kind icon. Set `icon:` explicitly on nodes.
- The language picker lists every language in `i18n/core.js` `LANGS`, not the course's `translations`;
  untranslated languages silently show English lesson text.
- The hub is hand-written HTML: its course cards, lesson counts and stats do not update themselves when a course
  grows; edit them (and the 15-language `i18n.js`) by hand.
- Lessons are diagrams only: no images, no code blocks (inline `<code>` only), no free-text or drag exercises.
  Quizzes are single-choice and their results are not saved; "done" means every step was seen.
- One lesson file per roadmap step, numbered `step00.js … step(N-1).js` matching step numbers 0…N-1; lesson order
  within a step is push order.
- Node positions are hand-placed (no auto-layout); the validator catches overlaps and out-of-canvas boxes but not
  ugly arrows or labels, so screenshots are required.
- The validator does not enforce the writing rules (words per step, one idea); `readMore` links outside the roadmap
  are only a warning. No link checker.
- Themes are shared by every course and the hub (`fr.theme`); a course only adds its own `color` (course-home
  stripe, sidebar mark, hub card), and lessons look the same in every course.
- `scripts/shot.sh` takes no theme or language option (only `dark`); call Chrome directly with
  `--accept-lang=<code>` for other languages (see `references/i18n.md`), and check themes in a real browser.
- `index.html` has one static `<title>` and no per-course meta/Open Graph tags.
- `NOTICE` in the engine still names the old paths `content/roadmap.js` and `scripts/gen_roadmap.py` (now
  `courses/fde/roadmap.js` and `courses/fde/gen_roadmap.py`).

## Reference files

- `references/course-scaffold.md`: files under `courses/<id>/`, every `course.js` / `ui.js` field, registering the
  course, adapting `gen_roadmap.py`, licensing.
- `references/lesson-authoring.md`: lesson shape, box and text size limits, animation patterns, step build-up,
  quiz, readMore, a full skeleton, a review checklist.
- `references/visual-style.md`: isometric look, kinds and colors, icon names, themes, the course home.
- `references/hub.md`: the cfarfan.github.io hub, adding a course card, `FR_SITE.home`, shared language and theme.
- `references/i18n.md`: translation files, the source/check commands, parallel per-language subagents.
- `references/verify-and-ship.md`: validator, i18n check, screenshots, consistency review, commit conventions, push
  and Pages, the five course repos.
- `references/translator-brief.md`: the brief each translator subagent gets.
- `scripts/merge-translation.sh`: merge one finished language (ui strings, `translations`, checks, commit).
