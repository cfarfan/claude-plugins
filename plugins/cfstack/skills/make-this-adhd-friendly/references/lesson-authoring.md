# Lesson authoring

A lesson is one object pushed onto `window.LESSONS` from `courses/<id>/lessons/stepNN.js`. The engine draws the
nodes, edges and groups once, then each step changes what is visible, highlighted, labeled and moving. The canonical
schema is `ENGINE/CONTENT.md`; this file adds the patterns that made the FDE lessons work and the limits the layout
code (`layout.js`) and validator (`scripts/validate.js`) enforce. Read 2–3 FDE lessons before writing the first one:
`courses/fde/lessons/step00.js` (one growing system), `step01.js` (`train-validation-test-split`: a split and a
leak), `step06.js` (`function-calling-round-trip`: one request, in order).

## File shape

```js
// Step 3: <roadmap step title>
window.LESSONS.push({
  id: 'kebab-case-id',            // unique in the course; URL #/l/<id>/<n>; progress key; never rename once published
  step: 3,                        // must equal the file's NN (validator error otherwise)
  title: 'Short title naming the one idea',
  summary: 'One sentence: the scenario and the payoff.',
  // width: 960, height: 540,     // optional canvas; every FDE lesson uses the default
  groups: [ /* optional */ ],
  nodes: [ /* 5–9 typical, 11 max seen */ ],
  edges: [ /* ... */ ],
  steps: [ /* 4–7 */ ],
  quiz: [ /* 1–2; options are shuffled at render (app.js optionOrder, seeded by lesson id), so `answer` is the index in the authored list and its position there does not matter */ ],
  readMore: [ /* 1–3 links from the roadmap */ ],
});

window.LESSONS.push({ /* next lesson of the same step */ });
```

Several lessons per file, in reading order. Plain script: no `import`/`export`, no trailing `module.exports`.

## Fields that exist (and only these)

**Node** `{ id, label, sub, kind, tag, icon, x, y, w, h, appear, hide }`

- `x, y` are the box **center**. `w` defaults to 150; `h` is a minimum; the real height grows to fit tag + label +
  the longest `sub` the node ever shows (including later `subs` overrides).
- `kind`: `user, client, customer, human, app, service, agent, model, tool, data, infra, external, metric, note`.
  It sets the slab color and the small uppercase tag. `note` is a dashed, flat, icon-less text box (rules, legends,
  definitions).
- `tag`: override the tag text (`tag: 'RAG'`, `tag: 'your code'`); `tag: ''` hides it.
- `icon`: a key of `window.ICONS` (see visual-style.md). Set it whenever the label is not FDE vocabulary.

**Edge** `{ id, from, to, label, bend, dashed, appear, hide, both, oneway }`

- `bend` curves the arrow (px, ±). Use opposite bends (e.g. `-30` and `-30` on A→B and B→A) so a request/response
  pair draws as two separate arcs.
- `dashed: true` for config, "every request", or optional paths. `both: true` arrowheads at both ends;
  `oneway: false` no arrowhead.
- Labels place themselves to avoid boxes, arrowheads and other labels. Keep them to 1–3 words.
- An edge hides automatically while either end is hidden.

**Group** `{ id, label, x, y, w, h, appear, hide }`: dashed region behind nodes, `x, y` = top-left corner. Use for
"offline vs online", "inside the customer's network", a matrix. Must lie inside the canvas.

**Step** `{ title, text, focus, flows, states, subs, labels, metrics, callout, takeaway }`

- `text`: array of 1–2 paragraphs (string allowed). Trusted HTML: use `<b>` for the one new term, `<em>`, `<code>`.
- `focus`: node/edge/group ids to highlight; everything else dims (nodes with a `states` entry stay lit). Omit for an
  overview step.
- `flows`: animated tokens on edges, looping: `{ edge, label, tone, delay, duration, count, reverse, pause, once, size }`.
  Defaults: `tone 'accent'`, `duration 1.6` s, `pause 0.6` s between loops, `delay` = index × 0.35 s, `count 1`.
  Tones: `accent | good | bad | info | warn`. The first labeled token of each flow shows a pill; the stage footer
  lists up to 5 distinct labeled tokens as a legend. A flow's edge and both its ends must be visible at that step.
- `states`: `{ nodeId: 'good' | 'bad' | 'warn' | 'pulse' }` (or an array of them). Recolors the slab / pulses it.
  States do not carry forward; repeat them if needed.
- `subs`: `{ nodeId: 'new sub text' }`, **carries forward** to later steps until changed again.
- `labels`: `{ edgeId: 'new label' }`, also carries forward.
- `metrics`: chips across the top of the stage: `[{ label, value, tone }]`, tone `good | bad | warn | info`. 1–3 chips.
- `callout`: speech bubble near a node `{ node, text, below }` or an array of them. Wraps at 34 characters, max 260 px
  wide; keep it under ~80 characters. Use for the concrete payload (a JSON call, an error message, a quote).
- `takeaway`: one line in a highlighted box under the text. FDE uses it on ~40% of steps: the key ones and the last.

**Quiz** `[{ q, options, answer, why }]`: `answer` is the 0-based index; `why` shows when answered right.

**readMore** `[{ title, url }]`: links from the roadmap's reading list for that step (or links inside the step's
intro); other URLs give a validator warning.

`appear: N` shows a node/edge/group from step index N (0-based); `hide: N` removes it from step N on.

## Layout limits (from layout.js and validate.js)

- Canvas 960 × 540. Validator: every box at least 10 px inside the canvas (style guide: keep 20 px), and any two
  boxes visible at the same time at least 12 px apart horizontally / 21 px vertically (slab depth 9 px). Style
  guide: leave ≥ 30 px between boxes so arrows and labels have room; arrows need ~80+ px of gap to carry a label.
- Text capacity of an icon node (characters per line, before wrapping) and typical heights:

  | `w` | label chars/line | sub chars/line | height, 1-line label + 1-line sub |
  |---|---|---|---|
  | 130 | 8 | 9 | ~96 (wraps a lot; avoid) |
  | 150 (default) | 10 | 12 | ~64–81 |
  | 170 | 13 | 15 | ~64 |
  | 190 | 15 | 18 | ~64 |
  | 210 | 18 | 21 | ~64 |
  | 240 | 22 | 26 | ~64 |

  A note of `w` 200 fits ~24 label / 30 sub characters per line. Long words are hyphenated; CJK counts ~1.8 wide.
- FDE widths were 110–690 (mean 180). Most nodes 150–200 wide. Labels 1–3 words; subs ≤ ~35 characters.
- Rule of thumb for a 3-column flow: x ≈ 110–130, 350–450, 650–850; rows y ≈ 90–120, 270, 420–450.
- Room for growth: a node whose `subs` gets longer later is sized for the longest one from step 1, so leave space.
- Translations make boxes taller (German is long, Japanese wide); leave vertical slack.

## Building up one idea at a time

Patterns from the FDE lessons; most lessons combine two or three:

1. **Growing system** (`six-words-first-meeting`): start with 3 boxes; each step adds one (`appear`) that answers the
   customer's next question; last step lights everything `good` and names the whole picture.
2. **One request, in order** (`function-calling-round-trip`): every edge `appear`s on the step where it first
   happens; each step animates one hop with `flows`, `labels` re-words the reused arrow (`'tool call'` → `'answer'`),
   a `callout` shows the actual payload.
3. **Split, then compare** (`train-validation-test-split`): data fans out (three flows with staggered `delay`), then
   versions are compared in `metrics` chips with good/warn/bad tones; `subs` record the result on the box.
4. **The trap, then the fix**: one step shows the naive approach going wrong (`states: { x: 'bad' }`, red metric),
   the next adds the fix (a new node or a `subs` change) and the metric turns green. The contrast is the lesson.
5. **Loop** (`agent-loop-react`): three or four nodes in a cycle; each step sends one token around with a different
   label; a `note` with the stop rules appears near the end.
6. **Matrix / quadrants** (`precision-recall-confusion-matrix`): a `group` with 4 metric nodes, flows sort items into
   cells, `subs` fill in the counts.

Every step must change something visible. Order of preference: a token moves (cause → effect), a box appears, a
number changes, a state color changes. Text explains what the reader just saw, not the other way round.

Step 1 sets the scene: who the customer/learner is, what they want, the one number that matters (`metrics`), and
the trap. The last step names the general rule (`takeaway`) and often lights the whole system.

## Writing

- 2–4 sentences per step, ≤ ~60 words, at most 2 paragraphs. One new term per step, in `<b>`.
- Plain words; second person; say what you would say to the learner's boss or customer.
- Concrete: a named kind of organization, realistic numbers with units (`420 ms`, `€75`, `2% fraud`). Use the same
  numbers in text, `metrics`, `subs` and `callout`, so they agree.
- Titles: step titles are short statements or the customer's question in quotes (`'RAG: "Can it answer from OUR
  policies?"'`). Lesson titles name the idea (`'Why we split data three ways'`).
- Use a no-break space (` `) to keep `84 %`-style pairs together in boxes.
- Escape apostrophes in single-quoted strings (`'customer\'s'`).
- **A course-wide cast and numbers sheet.** Courses reuse a cast (Ana, Ben, Mallory), example hosts
  (`shop.example` = 203.0.113.10), prices and timings across many lessons. Keep a short list of them in the
  scratchpad while authoring and give it to every authoring agent; the same thing drawn twice must be the same node
  kind and the same number (most review fixes so far were these: a host drawn as a person in one lesson and a service
  in another, a 54 ms hop that the next lesson's numbers made 77 ms).
- **Do the arithmetic** for every derived number (sums of round trips, products, differences between hops) and recheck
  it after any edit to one of its inputs.
- Link to a lesson of another course instead of repeating it: an inline `<a href="https://cfarfan.github.io/<repo>/#/l/<lesson-id>">`
  in `text` renders as a link; translators keep the URL and translate the link text.

## Quiz

- 1–2 questions (FDE averaged 1.9), applied to a *new* small scenario, not a recall of a sentence.
- 3–4 options; wrong options are things a smart beginner would pick. The engine shuffles options per question, so
  the right answer's authored position does not show; keep options free of "all of the above" / "both A and B".
- `why`: one or two sentences giving the rule, not "because B is right".

## Skeleton

(This exact layout passes `validate.js` with 0 errors and renders cleanly; replace the `'...'` texts.)

```js
// Step 2: Symmetric encryption
window.LESSONS.push({
  id: 'aes-one-key-both-ways',
  step: 2,
  title: 'One key locks and unlocks',
  summary: 'A clinic sends lab results to a partner lab with AES, and learns why sharing the key is the hard part.',
  nodes: [
    { id: 'clinic', label: 'Clinic', sub: 'sends 2,000 results a day', kind: 'customer', icon: 'health', x: 120, y: 270, w: 170 },
    { id: 'enc', label: 'Encrypt', sub: 'AES-256-GCM', kind: 'service', icon: 'lock', x: 380, y: 270, w: 170 },
    { id: 'net', label: 'Internet', sub: 'anyone can read this', kind: 'external', icon: 'globe', x: 620, y: 120, w: 180, appear: 1 },
    { id: 'lab', label: 'Partner lab', sub: 'needs the same key', kind: 'customer', icon: 'flask', x: 840, y: 270, w: 170 },
    { id: 'key', label: 'Shared key', sub: '256 random bits', kind: 'data', icon: 'key', x: 380, y: 450, w: 170, appear: 2 },
  ],
  edges: [
    { id: 'c-e', from: 'clinic', to: 'enc', label: 'plaintext' },
    { id: 'e-n', from: 'enc', to: 'net', label: 'ciphertext', appear: 1 },
    { id: 'n-l', from: 'net', to: 'lab', label: 'ciphertext', appear: 1 },
    { id: 'k-e', from: 'key', to: 'enc', dashed: true, appear: 2 },
    { id: 'k-l', from: 'key', to: 'lab', label: 'how?', dashed: true, appear: 3 },
  ],
  steps: [
    { title: 'Results must cross the internet', text: ['...'], focus: ['clinic', 'enc', 'c-e'],
      flows: [{ edge: 'c-e', label: 'result' }], metrics: [{ label: 'Results / day', value: '2,000' }] },
    { title: 'Encrypted, it is noise to everyone else', text: ['...'], focus: ['enc', 'net', 'lab', 'e-n', 'n-l'],
      flows: [{ edge: 'e-n', label: '9f3a…' }, { edge: 'n-l', label: '9f3a…', delay: 0.8 }],
      callout: { node: 'net', text: '9f3a 1c77 e0b2 … (unreadable)', below: true } },
    { title: 'The same key opens it', text: ['...'], focus: ['key', 'enc', 'k-e'], states: { lab: 'good' },
      takeaway: 'Symmetric: one key, both directions.' },
    { title: 'The hard part: getting the key there', text: ['...'], focus: ['key', 'lab', 'k-l'], states: { key: 'warn' },
      labels: { 'k-l': 'shared how?' }, takeaway: 'Fast to use, hard to share. That is why key exchange exists.' },
  ],
  quiz: [{ q: '...', options: ['...', '...', '...'], answer: 2, why: '...' }],
  readMore: [{ title: '<a title from the roadmap step>', url: '<its url>' }],
});
```

## Review checklist (per lesson, before committing)

- `node scripts/validate.js <id>`: 0 errors, 0 warnings for this lesson.
- One idea; title names it; 4–7 steps; every step changes the picture.
- ≤ ~60 words per step; one bold term per step; numbers consistent everywhere.
- Every step has `focus` (or deliberately none for an overview); flows run in causal order.
- Screenshots of every step look clean: no label over a box or arrowhead, no callout hiding the action, nothing
  cramped at the edges, icons make sense.
- Quiz answer index right; wrong options plausible; `why` teaches.
- `readMore` URLs come from the roadmap step.
