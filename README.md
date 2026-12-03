# 多様性生物学特講1 (Diversity Biology Special Lecture 1): course materials

Materials for the 2026 intensive course 多様性生物学特講1 at Chiba University (instructor: Joel Nitta).
Syllabus: [syllabus.pdf](syllabus.pdf). Moodle link: see `moodle.txt`.

| Day | Date | Content | Materials |
|-----|------|---------|-----------|
| 1 | Dec 4 (Fri) | Lecture: ferns and data science (reproducibility, spatial phylogenetics, FTOL, PPG II) | `nitta-ferns-data-sci.pptx` (176 MB, not tracked in Git) |
| 2 | Dec 10 (Thu), 12:50–18:00 | Hands-on: reproducible data analysis in practice | [day2/](day2/) |

Day 2 is a mini version of the Day 1 case study. Using specimen records of Japanese filmy ferns
(*Hymenophyllaceae*), students download data from GBIF → clean it → map species richness →
calculate phylogenetic diversity (PD) → share the code on GitHub. It is taught in Japanese,
Software Carpentry style (live coding). 50% of the grade is the GitHub repository students
submit after class.

## What's in `day2/`

| File | Purpose | Audience |
|------|---------|----------|
| `slides.qmd` | Main slide deck (revealjs, ~80 slides) | Projected in class |
| `day1-install.qmd` | Install instructions shown at the end of Day 1 (Windows/Mac tabs, 12 slides) | Projected in class |
| `assignment.qmd` | Assignment and rubric (HTML page) | Linked from Moodle |
| `instructor-script.R` | Live-coding script (same section numbers as the slides, with timings) | Instructor only |
| `data_raw/hymenophyllaceae_gbif.csv` | Backup GBIF data (8,280 records), for when the Wi-Fi fails; put it on Moodle | Moodle |
| `styles.scss` | Slide theme (fonts, colors, sticky notes, boxes) | |
| `images/` | Slide images | |
| `_quarto.yml` | Project config | |

`_freeze/` (cached code results) **is committed**. Rendered output (`slides.html`, `*_files/`) is **not**:
GitHub Actions builds it. `day2/results/` (figures written by the code) and `.quarto/` are not committed.

## Building the slides

Requires R ≥ 4.4, [Quarto](https://quarto.org/), and the R packages
`tidyverse`, `sf`, `ape`, `ftolr`, `rnaturalearth`, `rnaturalearthdata`, `rgbif`, `canaper`.

```bash
cd day2
quarto render                 # all three documents
quarto render slides.qmd      # slides only
quarto preview slides.qmd     # live preview while editing
```

- The GBIF, Git, GitHub and AI code chunks are `eval: false`. The only code that actually runs reads the backup CSV in `data_raw/`, so rendering works offline.
- If slide output looks stale after a code change, run `rm -rf _freeze` and render again.

## Publishing (GitHub Pages)

Settings → Pages → Source: **GitHub Actions**. Every push to `main` runs `.github/workflows/pages.yml`,
which installs Quarto (not R), renders `day2/` using the committed `_freeze/`, and deploys.

Before every commit: run `quarto render` in `day2/` and commit the updated `_freeze/`.
If you skip this after editing a `.qmd`, CI tries to run R and the build fails (so stale output never goes live).

- `https://<user>.github.io/<repo>/` (`day2/index.qmd`: landing page with dates and links to the three pages)
- `https://<user>.github.io/<repo>/slides.html`
- `https://<user>.github.io/<repo>/day1-install.html`
- `https://<user>.github.io/<repo>/assignment.html`

## Per-course settings (for reuse)

Values that change each time the course runs are set once in the top of [day2/_quarto.yml](day2/_quarto.yml) and
inserted into the pages with `{{< meta key >}}`; edit them there and run `quarto render`.

| Key | Meaning | Shown in |
|-----|---------|----------|
| `day2-date`, `day2-time`, `day2-room` | Day 2 date, hours, room | `day1-install.qmd` |
| `install-deadline` | Deadline for installing software | `day1-install.qmd` |
| `assignment-deadline` | Assignment deadline | `assignment.qmd`, `slides.qmd` |
| `moodle-url` | Moodle course page | `assignment.qmd` |

Still written directly in the files: the timetable in `slides.qmd` (「今日の予定」), the help hours (12:30) and email on the
last install slide, `instructor-script.R` (date and timings), and `moodle.txt`.

## Instructor to-do before Dec 10

- [ ] Create a workspace for the class in the Anthropic Console, set a **monthly spend limit** (e.g. $20), and issue one API key per student (model: Claude Haiku 5.5). Revoke all keys after class.
- [ ] Test Posit Assistant with the Anthropic provider and a key, and run the AI demo from `instructor-script.R` (**not yet tested**).
- [ ] Upload the backup CSV to Moodle.
- [ ] Set `assignment-deadline` in `day2/_quarto.yml`, then re-render (see "Per-course settings" below).
- [ ] Check that the Day 1 slide references in `slides.qmd` match the current pptx.
- [ ] Optional: a higher-resolution photo of a filmy fern; screenshots of RStudio with the Japanese UI.
- [ ] Show `day1-install.html` at the end of Day 1 (setup deadline: Dec 9).

Design decisions and Quarto pitfalls for future development are in [CLAUDE.md](CLAUDE.md).
