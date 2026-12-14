# Visual style

The look is shared by every course; a course chooses node kinds, icons, and its landing picture, nothing else.
Don't restyle the engine for one course.

## The diagram look (styles.css, app.js `buildDiagram`)

- **2.5D / isometric**: the stage floor is an isometric grid (two 30°/150° line patterns over a soft gradient,
  `--floor-a`/`--floor-b`/`--grid`). Each node is a raised slab: a top face, a side 9 px deep (`DEPTH = 9` in
  app.js), a blurred cast shadow, a glossy sheen, and an app-style icon tile (38 px) on its left.
- **Focus = lift**: a focused node rises 5 px with an accent outline (springy easing); unfocused nodes fade to 30%.
- **States**: `good`/`bad`/`warn` recolor the slab with `--good`/`--bad`/`--warn`; `pulse` throbs the outline.
- **Tokens**: circles (squares hopping on a 6 px grid in the 8-bit theme) colored by `tone`, with a pill label.
- **Arrow labels** are outlined pills placed automatically; **callouts** are speech boxes with a hard shadow;
  **metrics** are chips with a colored left bar across the top of the stage.
- Nodes `kind: 'note'` are flat dashed boxes without icon or shadow: use for rules, definitions, legends.

### Kind → color variable (per theme)

| kind | color var | default tag |
|---|---|---|
| `user`, `human`, `customer`, `client` | `--k-person` | user / human / customer / client |
| `app`, `service` | `--k-app` | app / service |
| `agent` | `--k-agent` | agent |
| `model` | `--k-model` | model |
| `tool` | `--k-tool` | tool |
| `data` | `--k-data` | data |
| `infra`, `external` | `--k-infra` | infra / external |
| `metric` | `--k-metric` | metric |
| `note` | none (dashed) | none |

Pick kinds by role, even outside software: a person → `user`/`customer`; a process or mechanism → `service`; a
store of facts → `data`; an instrument → `tool`; a measured outcome → `metric`; an outside party → `external`.
Rename the tag with `tag:` when the default word is wrong for the domain (`tag: 'attacker'`, `tag: 'cipher'`).

## Icons (icons.js)

85 names, keys of `window.ICONS` (24×24 stroke icons; class `d` parts get a light fill):

```
user users headset phone building briefcase shield lock alert mask mail inbox laptop mobile chat question answer
bot sparkles brain chip server cloud database vectors file book ticket table tag scissors search scatter filter
rank merge route gauge chart trend down check cross target wrench plug api code repo terminal edit flask layers
network split mic speaker wave clock zap key scale cap list bulb globe plane car health card token dice trace
receipt usercheck eye box cart memory steps letter queue gpu vote sum
```

Refresh the list from the code if in doubt:
`node -e "global.window=global;require('./icons.js');console.log(Object.keys(ICONS).join(' '))"` (run in ENGINE).

`pickIcon(node)`: `icon:` if set (unknown name → no icon); else regex `RULES` over the label (then the tag, except
for people kinds); else a per-kind default (`user`→user, `customer`→building, `client`→laptop, `app`→chat,
`service`→server, `agent`→bot, `model`→sparkles, `tool`→wrench, `data`→database, `infra`→chip, `external`→globe,
`metric`→gauge). The `RULES` are tuned to FDE words (loan, claims, rerank, MCP, ...) and can misfire on new domains
(any label containing "label" gets a tag icon, "plan" gets steps, "set" gets table). **Set `icon:` on every node in a
new course** unless the screenshot shows the auto-pick is right. Adding icons or rules is an engine change (shared by
all courses): keep the same 24×24 stroke style, and re-check FDE screenshots afterwards.

## Themes (themes.css, landing.css)

`light` and `dark` (in styles.css; no `data-theme` = follow the system), plus `citrus`, `bubblegum`, `synthwave`,
`volt`, `8bit` (themes.css). `Alt+T` / `Alt+Shift+T` cycle; saved in `localStorage['fr.theme']`, shared by all
courses. Each theme sets the same variables (`--bg --panel --ink --accent --good --bad --info --warn --wire --cast
--sheen --floor-a --floor-b --grid --glyph --k-*`) and a landing palette (`--hero --hero-2 --hero-3 --hero-ink --deep
--deep-ink --pop --card*`). Adding a theme touches themes.css, landing.css, `THEMES` in app.js and `theme.<id>` in
every language of i18n/ui.js; only do it if the user asks.

Lessons must read well in all seven: never rely on a specific color in text ("the yellow box"); say "the model"
instead. Check at least light, dark and 8bit (the 8-bit theme uses a pixel font with wider glyphs).

## Landing page (app.js `viewHome`, `heroArt`; landing.css)

Bold, grainy, hard-shadow course-site look. Top to bottom:

1. **Hero** (`--hero` color): nav (steps, how it works, roadmap link, course picker when ≥ 2 courses, language,
   theme, "Start learning"), `land.kicker` pill, `land.title` headline, `land.lede`, a Start/Continue button
   (continues the last lesson), and the **hero picture**:
   - an app window holding four icon boxes from `course.art` (slots: three in a row, the fourth under the third;
     animated tokens run 1→2, 2→3, 2→4), each labeled with `t(labelKey)`;
   - a 3D block printing `course.badge` (34 px display font, squeezed to ≤ 70 px: 3 letters fit naturally);
   - a star and motion lines. `land.art` is its alt text.
   Choose the four art icons to tell the course's core story left to right (FDE: customer → agent → model → data).
2. **Steps** (dark band): `land.steps.title`/`lede`, four stats (lessons, steps, readings, languages), and one card
   per roadmap step: number, `course.stepIcons[step.number]` icon (fallback `book`), phase, title, counts, and a
   progress bar from saved progress.
3. **How it works**: three cards from shared `land.how.*` keys (override per course in `ui.js` if the wording does
   not fit the topic).
4. **Footer**: keyboard hint and `land.credit` with `{roadmap}` linked to `ROADMAP.source`.

`stepIcons`: one per step, chosen so the grid of cards reads like a table of contents at a glance; avoid repeating
the same icon on neighbouring steps.

Screenshot the landing (`COURSE=<id> scripts/shot.sh '#/' /tmp/<id>-home.png`, add `dark` as a third argument for
dark mode) and look for: badge legible, four art boxes meaningful, kicker/title not wrapping awkwardly, step cards'
icons distinct.
