# Translator brief template

Fill the `<...>` slots and save one brief per language in the scratchpad (`brief-<lang>.md`); start each translator
with only: "Read and follow the brief at <abs path>/brief-<lang>.md exactly." This is the brief that produced the
14 Networking translations with 0 check errors. Adapt the term list and the special cases to the course.

---

Translate the <Course name> course (course id `<id>`) into <Language> (<Native name>) (code `<lang>`). Repo: <ENGINE>.

Read first: <SKILL_DIR>/references/i18n.md (the format, the source → translate → check loop, the style). For the file
shape and tone, look at an existing translation of a sibling course in the same language:
<other-course-repo>/courses/<other-id>/i18n/<lang>/step01.js and roadmap.js.

Rules:
- Write ONLY files in courses/<id>/i18n/<lang>/: roadmap.js and step00.js … step<NN>.js (<N> step files). Don't edit
  anything else; don't run git. Other agents translate other languages at the same time in sibling folders.
- Get the English source with `node scripts/i18n.js <id> source roadmap` and `node scripts/i18n.js <id> source stepNN`.
  Translate values in place; keep every key, id, list length, null, HTML tag, {placeholder}.
- Natural, short, second person, plain words. Keep the field's standard terms untranslated where practitioners do in
  <Language> (e.g. <term list>); keep code-like values (<examples: IPs, header names, commands, message names>)
  exactly. Keep the cast names (<names>) and example domains. <Lessons with an inline <a href>: keep the tag and URL
  exactly, translate only the link text, using that lesson's title in the other course's <lang> translation.>
- Numbers: use the language's decimal and thousands separators in prose, metrics and quiz text; keep literal tool
  output (timestamps, `curl -w` timings, logs, JSON) exactly as printed. Where a number and its unit or a thousands
  group must not split across lines, use U+00A0 (fr, pl, ru, uk: "2 000", "32 B"); in ru/uk add U+2060 after "/" before
  a unit ("Мбит/⁠с"). Prices keep the English "$" form. <If a string's byte or character count is quoted elsewhere,
  keep that string's length.>
- Box text must fit: keep labels as short as English or shorter (CJK counts ~1.8× width; German runs long). Fix
  overflow by shortening the translation, never by changing positions.
- Course UI strings: translate the English `FR_I18N.courseUi["en"]` block from courses/<id>/ui.js into a JSON object
  with exactly the same keys and placeholders and write it to <scratchpad>/ui-<lang>.json (don't edit ui.js). The
  roadmap name and authors' names stay as they are; translate the rest of land.credit around them.
- `node scripts/i18n.js <id> check <lang>` checks your folder. Errors that courses/<id>/ui.js lacks <lang> keys are
  expected (I merge those); every other error must be fixed. Then `node scripts/validate.js <id>` must show 0 errors
  and 0 warnings (errors in another language's folder are not yours).
- No screenshots (I'll do them; /tmp is tight). Delete any helper files you create in the scratchpad.

Report briefly: files written, check/validate results, and any English string you think is wrong (check the
arithmetic as you go: translators have caught real mistakes).
