# pejlab.org
 Website for the PejLab

## How to update the website

This site uses [Jekyll](https://jekyllrb.com/) to compile the markdown content and other files into html. The site is hosted on [GitHub Pages](https://pages.github.com/). To update the site, you need to clone the repository, make changes, and push the changes to the repository. You can also submit a pull request if you don't have write access to the repository. GitHub will automatically compile the site and make the changes live.

- Images are in `assets/images`; the one stylesheet is `assets/css/site.css` (plain CSS, no Sass).
- The layouts and includes in `_layouts` and `_includes` are the site's own; the minima theme is only a fallback.
- Basic site info is in `_config.yml`.
  - `header_pages` is the main menu, in order. Each item is a `title` and a `url` (a page path or an external link such as Google Scholar).
  - `hiring: true` shows the hiring line on the home page; set it to `false` when the position is filled.
- The home page text ("What we work on") is in `index.md`. The home page photo grid and the People page (`people.html`) both read the two data files below, so people only need updating there.
- The lab member info is in `_data/members.yml`.
  - The `image` field should be the filename of the image in `assets/images/people`.
  - Any formatting, links, etc. in the `bio` field should be in HTML, not markdown.
- The alumni info is in `_data/alumni.yml`.
  - Currently photos are not included for alumni, and bios should only include their current job.

To check the site after a change, run `bin/test`: it builds the site and checks every page, the menu, the people lists and that the page text of the inner pages hasn't changed (against `tests/baseline/`; after an intended text change, run `bin/test --baseline` to update it).

For local preview on this machine, use `bin/preview` and open `http://127.0.0.1:4000`. This uses the repo's `Gemfile.preview` and leaves the production GitHub Pages dependency stack in `Gemfile` untouched.

If you need to install the local preview gems first, run:

```bash
CPLUS_INCLUDE_PATH="$(xcrun --show-sdk-path)/usr/include/c++/v1" \
MAKE='make CXX=clang++' \
BUNDLE_GEMFILE=Gemfile.preview \
bundle install
```

The older GitHub Pages gem stack in `Gemfile` is still the production source of truth for deployment. The preview setup only exists to make local development smoother on modern macOS/Ruby toolchains.

## Link previews (share images)

`_includes/head.html` sets the page title and the Open Graph and Twitter tags used for link previews. A page can set `description:`, `image:` and `share_title:` (the headline for previews only) (a 1200×630 PNG) in its front matter. Without an `image:`, previews show the small PejLab icon. The hiring cards in `assets/images/share/` come from `docs/share-cards/`: edit `make.py` and run it from that folder with Python Playwright installed. LinkedIn caches images by URL, so bump `VERSION` in `make.py` and the `image:` paths when a card changes.
