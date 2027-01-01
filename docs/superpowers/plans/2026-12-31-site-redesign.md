# pejlab.org redesign Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Replace the stock minima look of pejlab.org with the approved evergreen design (green header band with sequence-track texture, "What we work on", photo grid, new People page) without changing how people are updated or any existing URL.

**Architecture:** The repo gets its own `default`/`page`/`home` layouts and header/footer includes, and one plain-CSS stylesheet (`assets/css/site.css`, no Sass, so GitHub Pages' old libsass never touches it). `theme: minima` stays in `_config.yml` only as a fallback for unreplaced files (`post.html`, `social.html`); nothing visible uses it. People data still comes only from `_data/members.yml` and `_data/alumni.yml`. Tests are a Ruby Minitest file that reads the built `_site/` and the YAML files.

**Tech Stack:** Jekyll (preview: Jekyll 4.4 via `Gemfile.preview`; production: `github-pages` 232 / Jekyll 3.10 via `Gemfile`), Liquid, plain CSS, Schibsted Grotesk from Google Fonts, Ruby 3.3.11 via rbenv (`.ruby-version`), Minitest (Ruby stdlib).

**Spec:** `docs/superpowers/specs/2026-12-31-site-redesign-design.md`. Mockup: canvas https://claude.ai/artifact/7Ebiv8XYMhdXWQdjp7i3VY, frame "Band idea 1 · Sequence tracks"; a local copy is at `/private/tmp/claude-501/s/001664275633/scratchpad/canvas/project/HeroTracks.dc.html` (inline-styled HTML; treat it as the visual reference for sizes and colours).

## Global Constraints

- Work on branch `redesign`. Never push `main` or merge without Pejman's explicit OK; pushing `main` publishes pejlab.org.
- URLs unchanged: `/`, `/research/`, `/tools-and-data/`, `/join-us/`, `/find-us/`, `/join-us/data-scientist/`, `/join-us/senior-data-scientist/`. New: `/people/`.
- `_includes/head.html` link-preview logic (title, description, `og:*`, `twitter:*`, `image:`/`share_title:` front matter) must keep working unchanged.
- Palette: evergreen `#183A32`, ink `#17302A`, secondary `#3A534B` / `#4B6158`, rule `#2E6B5B`, link `#1E5B4C`, mint on dark `#A9DCCB`, pale ground `#F1F5F3`, white. No orange (`#fcb900`, `#ff6900`, `rgba(252,185,0`, `rgba(255,105,0`) anywhere in the built CSS.
- Type: Schibsted Grotesk 400/500/700/800 for everything. Hero h1 800, ~92px desktop, letter-spacing -0.035em, line-height 0.96; section h2 700 ~36px; body 17px, line-height ~1.55.
- Content column max-width 1240px, 40px side padding (20px on phones), left-aligned.
- Menu, in order: Research, People, Tools and data, Publications (Google Scholar URL from `_config.yml`), Join us. "How to find us" lives in the footer.
- Alumni snapshot note, verbatim: "Where people went next is a snapshot from when we last updated this list, so some of it will be out of date." (no date).
- Page text of Research, Tools and data, Join us, How to find us and both job ads is not reworded.
- No publications page, no news, no group photo on the home page.
- CSS must be plain CSS a browser accepts; no Sass features, because production builds with libsass.

## Review Focus

1. A member with no `image` in `members.yml` (the old template allowed it): home card and People entry must still render name and role, with no broken `<img>`. Test in Task 3 and Task 4.
2. A bio containing HTML with `</p><p>` (Pejman's does): the People page must not produce a stray empty paragraph or break the layout. Test in Task 4.
3. An alumnus with no `bio`: People page shows name and role with no empty "Now" line. Test in Task 4.
4. Phone widths (~375px): nav wraps rather than overflowing, the track texture never sits under body text, grid goes to two columns. Checked by screenshot in Task 6 (no automated test; state this in the review).
5. The hiring flag switched off (`hiring: false`): the home band shows no empty link or gap. Test in Task 3.

---

### Task 1: Toolchain, branch and test harness

**Files:**
- Create: `tests/site_test.rb`, `bin/test`
- Modify: `_config.yml` (add `tests/` to `exclude`)

**Interfaces:**
- Produces: `bin/test` builds `_site/` with the preview stack (`BUNDLE_GEMFILE=Gemfile.preview bundle exec jekyll build`) then runs `ruby tests/site_test.rb`; exits non-zero on failure. `bin/test --baseline` instead writes `tests/baseline/<slug>.txt` for the six inner pages (`research`, `tools-and-data`, `join-us`, `find-us`, `data-scientist`, `senior-data-scientist`): the text of `<main>` with tags stripped and whitespace collapsed, via helper `main_text(html) -> String` in `tests/site_test.rb`. `tests/site_test.rb` defines `class SiteTest < Minitest::Test` and helpers `page(path) -> String` (reads `_site/<path>/index.html`, or `_site/<path>` if it ends in `.html`/`.css`; fails the test if missing), `members -> Array<Hash>` and `alumni -> Array<Hash>` (`YAML.load_file` of the data files). Later tasks add test methods to this class.

- [ ] **Step 1:** `git checkout -b redesign` in the repo.
- [ ] **Step 2:** Install the preview stack: `brew install rbenv ruby-build libyaml`, `rbenv install 3.3.11`, then the README's `bundle install` command for `Gemfile.preview`. Verify: `bin/preview` serves `http://127.0.0.1:4000` and `curl -s 127.0.0.1:4000/ | grep -c member` is > 0. Stop the server.
- [ ] **Step 3:** Try the production stack in a separate install path: `BUNDLE_GEMFILE=Gemfile BUNDLE_PATH=vendor/bundle-prod bundle install` then `BUNDLE_GEMFILE=Gemfile BUNDLE_PATH=vendor/bundle-prod bundle exec jekyll build -d /tmp/pejlab-prod`. Add `vendor/` to `.gitignore` and to `_config.yml` `exclude`. If it installs, later tasks also run this build; if it fails, record the error in the task report and rely on the plain-CSS constraint.
- [ ] **Step 4:** Write `test_existing_urls_build`: for each URL in Global Constraints, `page(url)` is non-empty and contains `<title>`.
- [ ] **Step 5:** Run `bin/test`. Expected: PASS on the current site (this is a baseline, not a red test).
- [ ] **Step 6:** Run `bin/test --baseline` on this unchanged site. Expected: six non-empty files in `tests/baseline/`.
- [ ] **Step 7:** Commit `tests/ bin/test _config.yml .gitignore` — "Add site build test harness".

### Task 2: Shell — layouts, header band, footer, stylesheet, white logo

**Files:**
- Create: `assets/css/site.css`, `assets/images/PejLab_logo_white.png`, `_includes/band.html`
- Modify: `_layouts/default.html`, `_layouts/page.html`, `_includes/header.html`, `_includes/footer.html`, `_includes/head.html` (stylesheet + font links only), `_config.yml` (`header_pages`)
- Delete: `assets/main.scss`
- Test: `tests/site_test.rb`

**Interfaces:**
- Produces: `default.html` renders `{% include band.html %}` then `<main class="content">{{ content }}</main>` then footer. `band.html` is `<div class="band">` containing `header.html`, then, if `page.layout == "home"`, `{% include hero.html %}` (created in Task 3; guard with `{% if page.layout == "home" %}`), else `<div class="band-title wrap"><h1>{{ page.title }}</h1></div>`. `page.html` no longer prints its own `<h1>`. CSS classes later tasks use: `.wrap` (max-width/padding container), `.band`, `.section`, `.section--pale`, `.prose` (long-text pages, measure ~72ch).
- `_config.yml` `header_pages` becomes five `{title, url}` entries in the menu order; the existing loop in `header.html` already supports `title`/`url`.

- [ ] **Step 1: Write failing tests**
  - `test_nav_order`: on `/`, the `<nav>` link texts in order equal `["Research", "People", "Tools and data", "Publications", "Join us"]`, and Publications' href contains `scholar.google.com`.
  - `test_white_logo_in_header`: `/` header contains `src="/assets/images/PejLab_logo_white.png"` and the file exists in `_site`.
  - `test_footer_links`: every page's footer contains `pejmanm@uw.edu`, `github.com/PejLab`, `scholar.google.com`, and `href="/find-us/"`.
  - `test_stylesheet`: every page links `/assets/css/site.css` and the Schibsted Grotesk Google Fonts URL, and does not link `/assets/main.css`; `_site/assets/css/site.css` contains `#183A32` and none of the orange values from Global Constraints.
  - `test_inner_title_band`: `/research/` has exactly one `<h1>`, inside `.band-title`, reading "Research".
  - `test_share_tags_kept`: `/join-us/data-scientist/` contains `og:image` with `hiring-data-scientist-v2.png` and `twitter:card" content="summary_large_image"`.
- [ ] **Step 2:** Run `bin/test`. Expected: the new tests FAIL.
- [ ] **Step 3: White logo.** In a scratch venv (`python3 -m venv` outside the repo, `pip install pillow`), write `assets/images/PejLab_logo_white.png` from `PejLab_logo.png`: every output pixel is white with alpha = `round(a * (255 - luminance) / 255)`, cropped to its bounding box. Do not simply invert. Check it by compositing on `#183A32` and eyeballing that the helix fades toward its pale end as it does on white. Keep the original.
- [ ] **Step 4: Layouts and includes** as in Interfaces. Header: logo (height 64px desktop, 48px phone) links to `/`; nav on the right, wraps below on narrow screens (no hamburger needed). Footer: green band; left "Seattle Children's Research Institute" / "University of Washington School of Medicine"; right email, GitHub, Google Scholar, "How to find us".
- [ ] **Step 5: `site.css`** with the Global Constraints tokens as CSS custom properties, base type, links (`#1E5B4C`, underlined), band, header, footer, `.wrap`, `.section`, `.section--pale`, `.prose`, tables, and minima-free resets. In `head.html` replace the `main.css` link with the Google Fonts `<link>` (with `preconnect`) and `site.css`; change nothing else there.
- [ ] **Step 6:** Run `bin/test` (and the production build if Task 1 got it working). Expected: PASS.
- [ ] **Step 7:** Commit — "Replace minima shell with evergreen layouts, header and footer".

### Task 3: Home page

**Files:**
- Create: `_includes/hero.html`, `_includes/band-tracks.html`, `_includes/people-grid.html`, `_includes/alumni-names.html`
- Modify: `index.md`, `_layouts/home.html`, `_config.yml` (add `hiring: true`)
- Test: `tests/site_test.rb`

**Interfaces:**
- Consumes: `band.html` includes `hero.html` on the home layout (Task 2); `.wrap`, `.section`, `.section--pale`.
- Produces: person anchor ids are `{{ person.name | slugify }}` (e.g. `pejman-mohammadi`). Task 4 must use the same ids.

- [ ] **Step 1: Write failing tests**
  - `test_home_hero`: `/` has one `<h1>` with text "Genomic Data Modeling Lab", and the band contains the sentence "Statistical machine learning for regulatory genomics, transcriptomics and rare disease, at Seattle Children's Research Institute and the University of Washington." and a link to `/join-us/` whose text contains "Data Scientist or Senior Data Scientist".
  - `test_home_tracks_svg`: the band contains an `<svg` with `aria-hidden="true"` and class `band-tracks`.
  - `test_work_areas`: the h3 texts under "What we work on" equal `["Rare disease genomics", "Regulatory genomics", "Multimodal transcriptomics", "Complex trait genetics", "Deep learning and personal genomes"]`, followed by a link to `/research/`.
  - `test_home_people_grid`: the card names in order equal `members.map { _1["name"] }`; each card links to `/people/#<slugified name>`; each card shows that member's `title`.
  - `test_home_alumni_names`: the alumni paragraph lists every `alumni` name in file order, comma-separated, and is followed by a link to `/people/#alumni`.
  - `test_home_dropped_sections`: `/` contains none of `group_pic.jpg`, `Research at a glance`, `Selected tools and data`, `Recent highlights`, `<details`.
  - `test_member_without_image` (Review Focus 1): build once with a temp copy of `members.yml` where the last member's `image` is removed (helper `with_data_override(file, &mutator)` that writes, rebuilds, yields, restores); that card has the name and title and no `<img`.
  - `test_hiring_off` (Review Focus 5): with `_config.yml` `hiring: false` (same override pattern, using `jekyll build --config _config.yml,tests/hiring_off.yml`), the band has no `/join-us/` link and no empty `<p>`.
- [ ] **Step 2:** Run `bin/test`. Expected: new tests FAIL.
- [ ] **Step 3: `band-tracks.html`:** copy the `<svg>` element from the mockup file `HeroTracks.dc.html` verbatim (fixed coordinates; no randomness), add `class="band-tracks"`, drop its inline `style`, position it in CSS (absolute, right 0, from below the header to ~30px above the band's bottom, ~42% of band width). Hide it below 900px viewport width.
- [ ] **Step 4: `hero.html`** per the test copy; the hiring paragraph renders only `{% if site.hiring %}`. **`index.md`**: front matter `layout: home`, `title: Home`, `permalink: /`, then the "What we work on" section as HTML (five columns: h3 over a 3px `#2E6B5B` top rule, one sentence each, wording copied from the mockup), then `{% include people-grid.html %}` and `{% include alumni-names.html %}` inside a `.section--pale`. **`home.html`**: `layout: default`, outputs `{{ content }}`.
- [ ] **Step 5: People grid:** square photos from `/assets/images/people/<image>` with rounded corners (12px), name (700) and role; `repeat(auto-fill, minmax(min(240px, 40%), 1fr))`; `loading="lazy"` and `alt` = name.
- [ ] **Step 6:** Run `bin/test`. Expected: PASS.
- [ ] **Step 7:** Commit — "New home page: hero band with sequence tracks, research areas, people grid".

### Task 4: People page

**Files:**
- Create: `people.md`
- Test: `tests/site_test.rb`

**Interfaces:**
- Consumes: anchor ids `{{ person.name | slugify }}` (Task 3); `page` layout and `.wrap`/`.section` (Task 2).

- [ ] **Step 1: Write failing tests**
  - `test_people_members`: `/people/` has, for each member in file order, an element with `id="<slugified name>"` containing the name, title and the bio's first 40 characters of text.
  - `test_people_alumni`: an element `id="alumni"` contains the snapshot note (verbatim) and, in file order, each alumnus' name and title, and the bio text when present.
  - `test_alumnus_without_bio` (Review Focus 3): for an alumnus with no `bio` (e.g. "Mehreen Mughal"), the entry has no empty bio element.
  - `test_bio_html_paragraphs` (Review Focus 2): Pejman's entry contains no `<p></p>` or `<p>\s*</p>`.
  - `test_member_without_image` is extended to assert the People entry also has no `<img`.
- [ ] **Step 2:** Run `bin/test`. Expected: new tests FAIL.
- [ ] **Step 3:** `people.md`: `layout: page`, `title: People`, `permalink: /people/`. Members: square photo (~180px) beside name, role and bio (`<div class="bio"><p>{{ person.bio }}</p></div>`, then strip empty paragraphs with Liquid `replace` on `<p></p>`); stacked on phones. Alumni: heading "Alumni", the note, then a compact two-column list (name, role, bio line); one column on phones.
- [ ] **Step 4:** Run `bin/test`. Expected: PASS.
- [ ] **Step 5:** Commit — "Add People page with bios and alumni".

### Task 5: Inner pages restyled

**Files:**
- Modify: `assets/css/site.css`, `tools-and-data.md` (delete its inline `<style>` block, lines 35–97, only), `research.md`, `join-us.md`, `find-us.md`, `jobs/*.md` (wrap body in `.prose` only if the layout doesn't already), `404.html` (drop inline `<style>`)
- Test: `tests/site_test.rb`

- [ ] **Step 1: Write failing tests**
  - `test_page_text_unchanged`: for each of the six inner pages, the visible text of the main content (tags stripped, whitespace collapsed) (`main_text`) equals `tests/baseline/<slug>.txt` from Task 1, ignoring the page title that moved from `<main>` into the band.
  - `test_no_inline_styles`: no `<style` in `/tools-and-data/` or `/404.html`.
  - `test_classes_styled`: `site.css` has rules for `.job-note`, `.job-table`, `.research-figure-side`, `.projects-grid`, `.project-card`, `.github-link`.
- [ ] **Step 2:** Run `bin/test`. Expected: new tests FAIL.
- [ ] **Step 3:** Style them: `.job-note` left rule `#2E6B5B` on `#F1F5F3`; `.job-table` as a clean two-column key/value table (header row hidden, as today); `.research-figure-side` keeps its float and phone behaviour; project cards as a grid of plain blocks (image, title 700, description, links) with a top rule rather than boxed cards; GitHub link as a text link with the icon, not a black button; 404 centred in `.wrap`.
- [ ] **Step 4:** Run `bin/test`. Expected: PASS.
- [ ] **Step 5:** Commit — "Restyle research, tools, join-us, job ads and 404".

### Task 6: README, full verification, show Pejman

**Files:**
- Modify: `README.md`

- [ ] **Step 1:** README: replace the header-items note with the new menu (`_config.yml` `header_pages`, all `title`/`url`), add "the home page hiring line is `hiring:` in `_config.yml`", note the People page reads the same two YAML files, mention `bin/test`. Keep the rest.
- [ ] **Step 2:** `bin/test`, plus the production build from Task 1 if available. Expected: all PASS, production build exits 0.
- [ ] **Step 3:** Serve with `bin/preview`; take headless Chrome screenshots of all eight pages at 1280px and 500px (`--window-size`, `--screenshot`), plus the home page at 375px via the in-app browser's mobile preset, and check Review Focus 4 by eye. Fix anything off, re-run Step 2.
- [ ] **Step 4:** Commit — "Update README for the redesign".
- [ ] **Step 5:** Send Pejman the screenshots and the branch summary. Do not push `main`. Pushing the `redesign` branch to GitHub is fine only after asking him; merging waits for his explicit OK.
