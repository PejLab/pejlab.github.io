# pejlab.org redesign: design

Date: 2026-12-31. Status: draft for Pejman's approval.
Mockup: private canvas https://claude.ai/artifact/7Ebiv8XYMhdXWQdjp7i3VY, frame "Band idea 1 · Sequence tracks" (`project/HeroTracks.dc.html`), which is "B + A · No photo" plus the band texture Pejman chose. Earlier frames A, B, C and "B + A · Chosen direction" are kept for reference only.

## Intent

The site's content was brought up to date today (alumni, titles, hiring line, restored deep learning text). The look is still Jekyll's stock `minima` theme: a narrow centre column, system font, default link blue, identical pale cards, a home page that repeats the Research page, and eight long bios stacked on the home page. Search committees and promotion reviewers are likely to look at the site soon, and the lab is hiring. The goal is a site that looks deliberate and current, says what the lab does in one glance, and costs no more upkeep than today.

## Goals

- A home page that reads in one screen: who we are, what we work on, who is here.
- One consistent look across every page.
- People and alumni still maintained only by editing `_data/members.yml` and `_data/alumni.yml`.
- Works on phones.

## Non-goals

- No publications page. The Publications menu item keeps linking to Google Scholar.
- No news feed, blog or anything else that needs regular posting.
- No rewrite of page text beyond what the new structure needs (see Home page copy). Research, Tools and data, Join us, How to find us and the two job ads keep their words.
- No group photo on the home page for now.

## Anti-goals (a failure even if it works)

- Anything that makes updating people harder than editing the two YAML files.
- A look that reads as a generic template.
- Breaking the GitHub Pages build or the existing URLs (`/`, `/research/`, `/tools-and-data/`, `/join-us/`, `/find-us/`, `/join-us/data-scientist/`, `/join-us/senior-data-scientist/`). Job-ad URLs are in LinkedIn posts.
- Losing the link-preview metadata and hiring share cards in `_includes/head.html`.

## Constraints

- Jekyll on GitHub Pages with the `github-pages` gem stack in `Gemfile` (production source of truth). No plugins beyond what GitHub Pages allows.
- Local preview (`bin/preview`, `Gemfile.preview`) needs rbenv and gems this Mac doesn't have. Claude's call: install that preview stack as the README describes, build the branch locally, and show Pejman every page (screenshots or the running preview) before merging. No CI is added; classic Pages only builds `main`.
- Pushing to `main` publishes. Work on a branch and get Pejman's OK before merging.

## Approaches considered

1. **Keep `minima`, override more CSS.** Least change, but the stock header, footer and `.wrapper` column fight the new layout, and the result keeps minima's bones.
2. **Own layouts and stylesheet inside the repo (chosen, Claude's call).** Replace `_layouts/default.html`, `home.html`, `page.html` and the header/footer includes with the site's own, and replace `assets/main.scss` with a new stylesheet. `theme: minima` can stay in `_config.yml` so any unreplaced bits (e.g. `post.html`, social icons) still resolve, but nothing visible depends on it.
3. **Switch to another Jekyll theme** (e.g. al-folio). Brings features the lab said it doesn't want (publications, news) and more upkeep.

Pejman talked in outcomes, not tooling, so the approach is Claude's call: option 2.

## The look (decided with Pejman)

Taken from mockup frame "Band idea 1 · Sequence tracks".

- **Palette:** deep evergreen `#183A32` (hero band, footer), ink `#17302A` (text), body grey-green `#3A534B` and `#4B6158` (secondary text), rule/accent green `#2E6B5B`, mint link-on-dark `#A9DCCB`, pale section ground `#F1F5F3`, white.
- **Type:** Schibsted Grotesk (Google Fonts), weights 400/500/700/800, for everything. Hero title 800 weight, about 92px on desktop, tight letter-spacing; section headings 700 at about 36px; body 17px, line-height about 1.55.
- **Header:** sits inside the green band. The existing PejLab logo in white on the left (a white, transparent-background version of `assets/images/PejLab_logo.png` to be made as a new file; the mockup fakes it with a CSS invert). Menu on the right: Research, People, Tools and data, Publications (Google Scholar), Join us. "How to find us" moves to the footer.
- **Band texture (Pejman: "I love the band idea 1"):** faint genome-browser marks on the right of the home page's green band, behind nothing important: thin horizontal tracks, pale rounded bars for reads, short vertical ticks for variants, and one dotted vertical column where variants line up at one locus. Mint `#A9DCCB` at low opacity (tracks ~12%, reads ~8%, ticks ~26%). It starts below the header and stays clear of the menu and headline, taking roughly the right 40% of the band. It is a fixed inline SVG in an include (no random generation at build or load time), marked `aria-hidden`. On narrow screens it is hidden or reduced so it never sits under body text. Inner pages' green title band may use a shorter, fainter slice of the same SVG, or none: builder's call.
- **Footer:** green band; institutions on the left, email, GitHub and Google Scholar links on the right, plus a "How to find us" link.
- **Layout:** content max-width about 1240px with 40px side padding, left-aligned.

## Home page (decided with Pejman)

Top to bottom:
1. Green band with header, then "Genomic Data Modeling Lab" as the h1, one sentence (Statistical machine learning for regulatory genomics, transcriptomics and rare disease, at Seattle Children's Research Institute and the University of Washington), and the hiring link to `/join-us/`. The hiring line must be easy to remove (one include or one front-matter flag).
2. "What we work on": five columns, each a short heading over a thin green rule and one sentence: Rare disease genomics; Regulatory genomics; Multimodal transcriptomics; Complex trait genetics; Deep learning and personal genomes. Then a link to the Research page. Wording as in the mockup. The fifth column was added by Claude; Pejman has seen it.
3. People on the pale ground: grid of photo (square, rounded corners; the existing headshots are square, so no cropping; Claude's call), name, role; four across on desktop, two on phones. Built from `members.yml` in file order (Amy Crowson second is fine, per Pejman); existing photos as they are, including Katharine Chen's small one. Each links to that person's entry on the People page.
4. Alumni: a plain comma-separated list of names from `alumni.yml`, then a link to the alumni section of the People page.
5. Footer.

Removed from home: the banner group photo, the old intro box, "Research at a glance" cards, "Selected tools and data", "Recent highlights", full bios, the collapsed alumni box.

## People page (new, Claude's proposal; Pejman didn't object)

- URL `/people/`, in the menu as People.
- Current members from `members.yml`: photo, name, role, full bio (HTML allowed, as today), each with an anchor id for the home page links.
- Alumni from `alumni.yml`: name, role, and the "Now:"/"Next:" line, with the undated snapshot note above the list ("Where people went next is a snapshot from when we last updated this list, so some of it will be out of date.").
- Order and fields of both YAML files stay as they are; the README's instructions for them stay true.

## Other pages

Research, Tools and data, Join us, How to find us, the two job ads: same text and structure, restyled with the new type, colours, header and footer. Research keeps its floated figures and selected publications. The job ads keep their note box and tables, restyled (the orange gradient `.emphasis-box` and orange `.job-note` get the green palette). Tools and data keeps its project cards from `projects.yml`.

## Left to the builder

- Exact spacing, breakpoints and phone layout, following the mockup.
- How the hiring line is switched off (include vs front-matter flag).
- The white logo: make it from `PejLab_logo.png` (Pejman's logo source folder is damaged, 2026-12-31). Map darkness to white opacity so the helix's light-to-dark fade still reads the same way on dark green; don't simply invert. Keep the original file.
- Whether to keep `theme: minima` or vendor the few files still needed.
- Updating `README.md` if anything about editing the site changes.
