# CLAUDE.md

Course materials for 多様性生物学特講1 (Chiba Univ., 2026). Owner: Joel Nitta. Overview in [README.md](README.md); syllabus in `syllabus.pdf`.

## Language and style

- Everything students see is **Japanese**. Reply to Joel in English unless asked otherwise.
- Software Carpentry style: live coding, 課題 (exercise) callouts with collapsible 解答例, 重要なポイント (key points) at the end of each episode, green/red sticky notes (`.sticky-green` / `.sticky-red`).
- Wording preferences Joel has given: 「ミス」 not 「間違える」; 「関数のまとまり」 not 「関数のセット」; no 「（小さく、でも本物）」; no Carpentries code of conduct; students may paste long code (e.g. building data frames) but should type short code themselves.
- Slides will be projected, so keep text large and lines short. Check every slide for overflow after edits.

## Day 2 design decisions (don't re-litigate without asking)

- **Time:** 12:50–18:00 only (3限 12:50–14:20, 4限 14:30–16:00, 5限 16:10–17:40, buffer to 18:00), even though the syllabus says 19:20.
- **Data:** GBIF, Japanese *Hymenophyllaceae* specimens from 1980 on (~8,300 records, 39 spp). Everyone uses the same data. Downloaded in class; backup CSV in `data_raw/`.
  - `occ_data()` paging past 10,000 records is extremely slow (minutes per page), so in-class queries must stay under 10k. Large families are flagged in the assignment.
  - `occ_data(taxonKey = ...)` returned 0 records with the new GBIF taxonomy; use `scientificName = "Hymenophyllaceae"`.
  - Write the CSV after `select()`-ing columns; list columns break `write_csv`.
- **PD:** custom `calc_pd()` using `ape::keep.tip()` and `sum(edge.length)` (excludes the root). Tree from `ftolr::ft_tree(drop_og = TRUE)`.
- **Git:** set up early, commit after every episode (「# >>> コミット」 markers in the script). Submission = public GitHub repo URL on Moodle; README must have an 「AI 利用の記録」 section.
- **AI:** students use **Posit Assistant** in RStudio (≥ 2026.04) with Joel's Anthropic API keys: separate Console workspace with a monthly spend cap, one key per student, Claude Haiku 5.5, keys revoked after class. GitHub Copilot Free is optional (completions only in RStudio). Gemini is not possible: Chiba accounts are blocked from AI Studio. Episodes 1–4 are taught *without* AI.
- **Install instructions** live only in `day1-install.qmd` (shown at the end of Day 1, Windows/Mac tabs). There is no separate setup page. `slides.qmd` 「準備の確認」 refers back to step 6 of those slides.
- **`nitta-ferns-data-sci.pptx`** (Day 1) is reused in another class; don't put Day 2 logistics in it.

## Quarto gotchas (these have bitten before)

- **Never put `format:` in `_quarto.yml`.** A project-level `format: html` also applies to `slides.qmd`, giving it two formats, and it can render as one long web page instead of slides. Put `format:` in each document's own frontmatter (`assignment.qmd` has the html format; the slides have `revealjs`).
- **Don't put `####` headings (or any heading) inside divs** (`.box-green`, columns, etc.). They create nested `<section>` elements and break Reveal navigation (slide 53 once jumped back to the start). Use bold text for titles inside boxes.
- A top-level `# Title {background-color=...}` is a section divider slide; `##` is a content slide.
- `freeze: auto` caches code output in `_freeze/`; delete it if output looks stale.
- Long R output overflows slides: pillar options are set in the hidden `setup` chunk; use `output-location: column`, `out-height`, and split slides rather than shrinking fonts.
- Don't use `.smaller` on slides with callouts (callouts become tiny); `styles.scss` has its own callout sizing.
- Footer, slide numbers and the 3限/4限/5限 labels (`.period`) are styled in `styles.scss`.

## Verifying changes

After editing slides, run `quarto render` in `day2/`, then check in a browser:

1. Every slide fits (no content below the footer). Use a headless Chrome / Playwright script that steps `Reveal.slide(i)` and compares `section.scrollHeight` with the slide height; for `.panel-tabset` slides also click each tab.
2. Navigation steps forward through all slides with no jumps back to the start.
3. `grep -c 'reveal.js'` is > 0 for `slides.html` and `day1-install.html`, and 0 for `assignment.html`.

Keep screenshots and helper scripts in a scratch directory, not in the repo.

## Keeping things consistent

- **Don't hard-code per-course values** (dates, room, deadlines, Moodle URL). They live at the top of `day2/_quarto.yml` and are inserted with `{{< meta key >}}`. Add new ones there; see the table in README.md.

- `slides.qmd` and `instructor-script.R` mirror each other (same section numbers and code). Change both, then run the script end to end in a scratch project: it should produce `richness_map.png`, `pd_richness.png`, and `pd_map.png`.
- Expected results (should match Day 1): PD rises with richness; richness peaks in Kii, Kyushu and Yaeyama; the 49°N outlier is removed with `filter(lat < 46)`.
- If the workflow changes, update `assignment.qmd` (deliverables, rubric: 再現性 15 / コードの記録 10 / 解析の正しさ 10 / 考察 10 / 透明性 5 = 50, checklist) to match.
- `_freeze/` is committed; rendered HTML and `*_files/` are not (git-ignored). GitHub Actions (`.github/workflows/pages.yml`) renders with Quarto only (no R) from the frozen output and deploys to Pages. Render locally and commit `_freeze/` before pushing, or CI fails.

## Things not yet verified

- Posit Assistant with the Anthropic key and Haiku 5.5 hasn't been tested end to end.
- Windows steps in `day1-install.qmd` (personal-library prompt, installer behavior) are from documentation, not tried on Windows. Joel uses a Mac.
- Day 1 slide-number references in `slides.qmd` should be checked against the current pptx.

## Privacy

Never commit API keys, `.Renviron`, or student names/keys. The repo may be public.
