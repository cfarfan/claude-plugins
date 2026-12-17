# The hub: cfarfan.github.io

https://cfarfan.github.io/ is the user's site root and the **only landing page** for all courses. Repo
`cfarfan/cfarfan.github.io`, local `~/repositories/cfarfan.github.io`, Pages from `main`, plain HTML/CSS/JS, no build:

```
index.html            hero, "Pick a course" cards, "How a lesson works", the user's Tools section, footer credits (English text + data-i18n keys)
style.css             bold grainy landing look; the main yellow (#f7e52a, light and dark), black bands; course colors .c-<id>; the seven themes
hub.js                language (saved, else browser language, else English) and theme (Alt+T / Alt+Shift+T, button)
i18n.js               HUB_LANGS (same list as the engine's LANGS) and HUB_I18N[lang] for all 15 languages
assets/pixel-font.css the 8-bit theme's font (copied from the engine)
```

The user also works on the hub directly (a browser-tools section with its own bundle and commits), so **`git fetch`
first and fast-forward** (`git merge --ff-only origin/main`) before editing; never rewrite their commits. Courses are
listed in the order they were added: FDE, Blind 75, System Design, Cryptography, Networking.

The hub's dark theme sets `--deep: #050505; --deep-ink: #ededed` (black bands, matching the courses' dark `--bg` and
`--ink`); the yellow hero stays yellow in every theme.

It shares `localStorage` keys with the course sites (same origin): `fr.lang` and `fr.theme`, so a choice made on the
hub carries into every course and back. Course progress (`fr.<id>.*`) stays in the courses.

Course sites link back through `FR_SITE.home` in their `courses/index.js` (`home: 'https://cfarfan.github.io/'`):
the course home's crumb reads "All courses" (`land.allCourses`, in all 15 languages of the engine's `i18n/ui.js`).

## Adding a course to the hub

1. **Color**: add `--<id>` / `--<id>-2` (a lighter tint) to `:root` in `style.css` and a class
   `.c-<id> { --c: var(--<id>); --c2: var(--<id>-2); }`, next to `.c-fde` and `.c-b75`. Use the same value as the
   course's `COURSE.color`. Course colors are fixed: cards keep dark ink (`#141414`) on the color in every theme, so
   pick something light enough for that.
2. **Card** in `#courses` (copy an existing `<a class="course c-...">`): badge (2–4 capitals), `course-tag`
   (a two-word field), name, two-sentence description, three stats (`<b>N</b> <span data-i18n="stat.*">`), and the
   open button. Add the languages stat (`stat.langs`, 15) only once the translations are pushed. Give every text a `data-i18n` key (`<id>.tag`, `<id>.name`, `<id>.desc`, `<id>.open`).
3. **Hero**: update the kicker counts (`hero.kicker`: courses and total lessons), add a hero button
   `<a class="lbtn c-<id>" data-i18n="hero.<id>">`, and if it fits, a cube for the course in the hero SVG.
4. **Footer credit** (`foot.credit`): name the source with a `{<id>}` placeholder link, and add that link in
   `hub.js` where `{fde}` and `{b75}` are filled in.
5. **i18n.js**: add every new key to `HUB_I18N.en`, then to the other 14 languages (one subagent can do all 14;
   check that no key is missing and placeholders survive:
   `node -e "global.window=global;require('./i18n.js');const en=Object.keys(HUB_I18N.en);for(const [c,b] of Object.entries(HUB_I18N))console.log(c,en.filter(k=>!(k in b)).length)"`).
   Update changed numbers (kicker, stats) in every language too. Russian, Ukrainian and Polish pick the noun form by
   the number, so recheck the kicker's wording whenever the lesson total changes (232: "232 анимированных урока",
   "232 анімовані уроки", "232 animowane lekcje"; 281: "281 анимированный урок", "281 анімований урок",
   "281 animowanych lekcji"). Use the vm context when syntax-checking i18n.js:
   `node -e "const vm=require('vm'),c={window:{}};vm.runInNewContext(require('fs').readFileSync('i18n.js','utf8'),c);console.log(Object.keys(c.window.HUB_I18N||c.HUB_I18N).length)"`.
6. **Check**: screenshot the hub in light and dark (`node <engine>/scripts/shots.mjs <outdir> --root=$HOME/repositories/cfarfan.github.io '#/'`,
   add `--dark`), and try Alt+T in a browser for the loud themes.
7. **Commit** in the hub repo (noreply email, as everywhere), separately from the course. Pushing publishes the
   user's site root: ask first, unless the user already asked to publish.
