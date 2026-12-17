# Visual style

The look is shared by every course; a course chooses node kinds, icons, its step icons and its `color`, nothing else.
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

## Themes (styles.css, themes.css)

`light` and `dark` (in styles.css; no `data-theme` = follow the system; dark is neutral black: `--bg #050505`, `--panel #111111`, `--panel-2 #1a1a1a`, `--ink #ededed`, `--line #2a2a2a`, soft tints at ~17% over black, set in two identical blocks, `:root[data-theme="dark"]` and the `prefers-color-scheme` one; the tan person node `--k-person` is shared with light), plus `citrus`, `bubblegum`, `synthwave`,
`volt`, `8bit` (themes.css). `Alt+T` / `Alt+Shift+T` cycle; saved in `localStorage['fr.theme']`, shared by all
courses. Each theme sets the same variables (`--bg --panel --ink --accent --good --bad --info --warn --wire --cast
--sheen --floor-a --floor-b --grid --glyph --k-*`). The hub (cfarfan.github.io) has the same seven themes in its
`style.css` with its own landing palette and reads the same `fr.theme` key. Adding a theme touches themes.css,
`THEMES` in app.js, `theme.<id>` in every language of i18n/ui.js, and the hub's style.css, hub.js and i18n.js; only
do it if the user asks.

Lessons must read well in all seven: never rely on a specific color in text ("the yellow box"); say "the model"
instead. Check at least light, dark and 8bit (the 8-bit theme uses a pixel font with wider glyphs).

## Course home (app.js `viewHome`; styles.css `.course-head`, `.step-grid`)

There is no per-course landing page: the site-wide landing is the hub (`hub.md`). A course's `#/` is a plain page in
the normal sidebar layout, top to bottom:

1. **Top bar**: crumb `All courses / <course name>` (the first part links to `FR_SITE.home`; left out when `home` is
   not set), and the usual tools (roadmap link, course picker when ≥ 2 courses, language, theme).
2. **Heading card**, with a thick top stripe in `course.color`: `land.kicker` chip, `land.title`, `land.lede`, a
   Start/Continue button (continues the last lesson) and the overall progress bar.
3. **Steps**: `land.steps.title`/`lede` and one card per roadmap step: number, phase, `course.stepIcons[n]` icon
   (fallback `book`), title, lesson count, progress bar; done steps get a check.
4. **Footer**: keyboard hint (`home.keys`), `land.credit` with `{roadmap}` linked to `ROADMAP.source`, report row.

`course.color` is set as the CSS variable `--course` (heading stripe, the sidebar's diamond mark). Pick a color the
hub does not already use, light enough for dark ink on the hub card. Lesson colors never change per course, so a
green token means the same thing everywhere.

`stepIcons`: one per step, chosen so the grid of cards reads like a table of contents at a glance; avoid repeating
the same icon on neighbouring steps.

Screenshot the course home (`node scripts/shots.mjs <outdir> '#/'`, add `--dark`; or `scripts/shot.sh` in older
copies) and look for: the color stripe visible, title not wrapping awkwardly, step cards' icons distinct.
