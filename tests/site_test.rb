# Checks the built site in _site/ against the data files.
# Run with bin/test (builds first). `bin/test --baseline` writes tests/baseline/.
require "yaml"
Encoding.default_external = Encoding::UTF_8
require "tmpdir"
require "fileutils"

ROOT = File.expand_path("..", __dir__)
SITE = File.join(ROOT, "_site")
URLS = ["/", "/research/", "/tools-and-data/", "/join-us/", "/find-us/",
        "/join-us/data-scientist/", "/join-us/senior-data-scientist/"].freeze
INNER = {
  "research" => "/research/", "tools-and-data" => "/tools-and-data/",
  "join-us" => "/join-us/", "find-us" => "/find-us/",
  "data-scientist" => "/join-us/data-scientist/",
  "senior-data-scientist" => "/join-us/senior-data-scientist/"
}.freeze

module SiteHelpers
  module_function

  def file_for(site, path)
    rel = path.sub(%r{\A/}, "")
    rel.end_with?(".html", ".css", ".png", ".svg") ? File.join(site, rel) : File.join(site, rel, "index.html")
  end

  def text(html)
    html.gsub(/<(script|style|svg)\b.*?<\/\1>/m, " ").gsub(/<[^>]+>/, " ")
        .gsub("&amp;", "&").gsub("&#39;", "'").gsub("&rsquo;", "’").gsub(/\s+/, " ").strip
  end

  def main_text(html)
    main = html[/<main\b.*?<\/main>/m] or raise "no <main> element"
    text(main)
  end
end

if ARGV.delete("--baseline")
  dir = File.join(ROOT, "tests", "baseline")
  Dir.mkdir(dir) unless Dir.exist?(dir)
  INNER.each do |slug, url|
    File.write(File.join(dir, "#{slug}.txt"), SiteHelpers.main_text(File.read(SiteHelpers.file_for(SITE, url))) + "\n")
  end
  puts "wrote #{INNER.size} baseline files"
  exit
end

require "minitest/autorun"

class SiteTest < Minitest::Test
  include SiteHelpers

  def page(path, site: SITE)
    f = file_for(site, path)
    assert File.exist?(f), "missing built file for #{path}"
    File.read(f)
  end

  def members = YAML.load_file(File.join(ROOT, "_data/members.yml"))
  def alumni = YAML.load_file(File.join(ROOT, "_data/alumni.yml"))

  # Builds the site into a temp dir with extra config files; returns the dir.
  def build_site(extra_configs = [])
    dest = Dir.mktmpdir("pejlab-site")
    configs = ([File.join(ROOT, "_config.yml")] + extra_configs).join(",")
    ok = system("bundle", "exec", "jekyll", "build", "-q", "-s", ROOT, "-d", dest, "--config", configs)
    assert ok, "jekyll build failed"
    dest
  end

  def test_existing_urls_build
    URLS.each do |url|
      html = page(url)
      assert_match(/<title>/, html, "#{url} has no <title>")
    end
  end

  ORANGE = ["#fcb900", "#ff6900", "rgba(252,185,0", "rgba(255,105,0", "rgba(252, 185, 0", "rgba(255, 105, 0"].freeze
  FONT_URL = "fonts.googleapis.com/css2?family=Schibsted+Grotesk"

  def links(fragment)
    fragment.scan(/<a\b([^>]*)>(.*?)<\/a>/m).map { |attrs, inner| [attrs[/href="([^"]*)"/, 1], text(inner)] }
  end

  def element(html, tag)
    html[/<#{tag}\b.*?<\/#{tag}>/m] or flunk("no <#{tag}> element")
  end

  def test_nav_order
    nav = links(element(page("/"), "nav"))
    assert_equal ["Research", "People", "Tools and data", "Publications", "Join us"], nav.map(&:last)
    assert_includes nav[3].first, "scholar.google.com"
  end

  def test_white_logo_in_header
    header = element(page("/"), "header")
    assert_includes header, 'src="/assets/images/PejLab_logo_white.png"'
    assert File.exist?(File.join(SITE, "assets/images/PejLab_logo_white.png"))
  end

  def test_footer_links
    URLS.each do |url|
      footer = element(page(url), "footer")
      ["pejmanm@uw.edu", "github.com/PejLab", "scholar.google.com", 'href="/find-us/"'].each do |needle|
        assert_includes footer, needle, "#{url} footer lacks #{needle}"
      end
    end
  end

  def test_stylesheet
    URLS.each do |url|
      html = page(url)
      assert_includes html, 'href="/assets/css/site.css"', url
      assert_includes html, FONT_URL, url
      refute_includes html, "/assets/main.css", url
    end
    css = page("/assets/css/site.css").downcase
    assert_includes css, "#183a32"
    ORANGE.each { |o| refute_includes css, o }
  end

  def test_inner_title_band
    html = page("/research/")
    assert_equal 1, html.scan(/<h1\b/).size
    band_title = html[/<div class="band-title[^"]*">.*?<\/div>/m] or flunk("no .band-title")
    assert_equal "Research", text(band_title[/<h1\b.*?<\/h1>/m])
  end

  def test_share_tags_kept
    html = page("/join-us/data-scientist/")
    assert_match(/og:image" content="[^"]*hiring-data-scientist-v2\.png"/, html)
    assert_includes html, 'twitter:card" content="summary_large_image"'
  end

  SHARE_IMAGE = "https://pejlab.org/assets/images/share/pejlab-share.png"

  def test_home_share_card
    html = page("/")
    assert_includes html, %(<title>PejLab | Genomic Data Modeling Lab</title>)
    assert_includes html, %(og:title" content="PejLab | Genomic Data Modeling Lab")
    assert_includes html, %(og:description" content="#{HERO_SENTENCE}")
    assert_includes html, %(og:image" content="#{SHARE_IMAGE}")
    assert_includes html, 'twitter:card" content="summary_large_image"'
    assert_match(/og:image:alt" content="[^"]+"/, html)
    assert File.exist?(File.join(SITE, "assets/images/share/pejlab-share.png"))
  end

  def test_pages_without_their_own_image_use_the_lab_card
    html = page("/research/")
    assert_includes html, %(og:image" content="#{SHARE_IMAGE}")
    assert_includes html, 'twitter:card" content="summary_large_image"'
  end

  HERO_SENTENCE = "Statistical machine learning for regulatory genomics at Seattle Children's Research Institute and the University of Washington."
  AREAS = ["Rare disease genomics", "Regulatory genomics", "Multimodal transcriptomics",
           "Complex trait genetics", "Deep learning and personal genomes"].freeze

  def slugify(name) = name.downcase.gsub(/[^a-z0-9]+/, "-").gsub(/\A-|-\z/, "")

  def hero(html) = html[/<section class="hero\b.*?<\/section>/m] || flunk("no hero section")
  def section_by_id(html, id) = html[/<section\b[^>]*id="#{id}".*?<\/section>/m] || flunk("no section ##{id}")
  def cards(html) = section_by_id(html, "people").scan(/<li class="person-card">(.*?)<\/li>/m).map(&:first)

  # Copies the site source to a temp dir, lets the block change it, builds it; returns the built dir.
  def build_variant
    src = Dir.mktmpdir("pejlab-src")
    Dir.children(ROOT).reject { |c| %w[_site vendor .git .superpowers .jekyll-cache].include?(c) }
       .each { |c| FileUtils.cp_r(File.join(ROOT, c), src) }
    yield src
    dest = Dir.mktmpdir("pejlab-site")
    ok = system("bundle", "exec", "jekyll", "build", "-q", "-s", src, "-d", dest)
    assert ok, "variant build failed"
    dest
  end

  def site_without_last_member_image
    @site_without_image ||= build_variant do |src|
      f = File.join(src, "_data/members.yml")
      data = YAML.load_file(f)
      data.last.delete("image")
      File.write(f, data.to_yaml)
    end
  end

  def test_home_hero
    h = hero(page("/"))
    assert_equal 1, page("/").scan(/<h1\b/).size
    assert_equal "Genomic Data Modeling Lab", text(h[/<h1\b.*?<\/h1>/m])
    assert_includes text(h), HERO_SENTENCE
    hire = links(h).find { |href, _| href == "/join-us/" }
    assert hire, "no hiring link"
    assert_includes hire.last, "Data Scientist or Senior Data Scientist"
  end

  def test_home_tracks_svg
    svg = page("/")[/<svg\b[^>]*class="band-tracks"[^>]*>/] or flunk("no band-tracks svg")
    assert_includes svg, 'aria-hidden="true"'
  end

  def test_work_areas
    sec = section_by_id(page("/"), "what-we-work-on")
    assert_equal AREAS, sec.scan(/<h3\b.*?<\/h3>/m).map { text(_1) }
    assert links(sec).any? { |href, _| href == "/research/" }
  end

  def test_home_people_grid
    c = cards(page("/"))
    assert_equal members.map { _1["name"] }, c.map { text(_1[/<span class="person-card-name">.*?<\/span>/m]) }
    members.zip(c).each do |m, card|
      assert_includes card, %(href="/people/##{slugify(m["name"])}")
      assert_includes text(card), m["title"]
    end
  end

  def test_home_alumni_names
    sec = section_by_id(page("/"), "people")
    para = sec[/<p class="alumni-names">.*?<\/p>/m] or flunk("no alumni names")
    assert_equal alumni.map { _1["name"] }.join(", "), text(para)
    assert links(sec).any? { |href, _| href == "/people/#alumni" }
  end

  def test_home_dropped_sections
    html = page("/")
    ["group_pic.jpg", "Research at a glance", "Selected tools and data", "Recent highlights", "<details"].each do |gone|
      refute_includes html, gone
    end
  end

  def test_member_without_image
    site = site_without_last_member_image
    last = cards(page("/", site: site)).last
    assert_includes text(last), members.last["name"]
    assert_includes text(last), members.last["title"]
    refute_includes last, "<img"
  end

  def test_hiring_off
    site = build_site([File.join(ROOT, "tests/hiring_off.yml")])
    h = hero(page("/", site: site))
    refute links(h).any? { |href, _| href == "/join-us/" }
    refute_match(/<p\b[^>]*>\s*<\/p>/, h)
  end

  ALUMNI_NOTE = "Where people went next is a snapshot from when we last updated this list, so some of it will be out of date."

  def member_entry(html, name) = html[/<article\b[^>]*id="#{slugify(name)}".*?<\/article>/m] || flunk("no People entry for #{name}")
  def alum_entries(html) = (html[/<section\b[^>]*id="alumni".*?<\/section>/m] || flunk("no #alumni")).scan(/<li class="alum">(.*?)<\/li>/m).map(&:first)

  def test_people_members
    html = page("/people/")
    positions = members.map do |m|
      e = member_entry(html, m["name"])
      assert_includes text(e), m["name"]
      assert_includes text(e), m["title"]
      assert_includes text(e), text(m["bio"].to_s)[0, 40]
      html.index(%(id="#{slugify(m["name"])}"))
    end
    assert_equal positions.sort, positions, "members out of file order"
  end

  def test_people_alumni
    html = page("/people/")
    sec = html[/<section\b[^>]*id="alumni".*?<\/section>/m] or flunk("no #alumni")
    assert_includes text(sec), ALUMNI_NOTE
    entries = alum_entries(html)
    assert_equal alumni.size, entries.size
    alumni.zip(entries).each do |a, e|
      assert_includes text(e), a["name"]
      assert_includes text(e), a["title"]
      assert_includes text(e), text(a["bio"]) if a["bio"]
    end
  end

  def test_alumnus_without_bio
    idx = alumni.index { _1["name"] == "Mehreen Mughal" } or flunk("fixture alumnus missing")
    assert_nil alumni[idx]["bio"]
    refute_includes alum_entries(page("/people/"))[idx], "alum-bio"
  end

  def test_bio_html_paragraphs
    e = member_entry(page("/people/"), "Pejman Mohammadi")
    refute_match(/<p\b[^>]*>\s*<\/p>/, e)
  end

  def test_member_without_image_on_people_page
    site = site_without_last_member_image
    e = member_entry(page("/people/", site: site), members.last["name"])
    assert_includes text(e), members.last["name"]
    refute_includes e, "<img"
  end

  def test_page_text_unchanged
    INNER.each do |slug, url|
      html = page(url)
      title = text(html[/<div class="band-title[^"]*">.*?<\/div>/m].to_s)
      baseline = File.read(File.join(ROOT, "tests/baseline/#{slug}.txt")).strip
      expected = baseline.sub(/\A#{Regexp.escape(title)}\s*/i, "")
      assert_equal expected, main_text(html), "#{url} text changed"
    end
  end

  def test_no_inline_styles
    ["/tools-and-data/", "/404.html"].each { |url| refute_includes page(url), "<style", url }
  end

  def test_classes_styled
    css = page("/assets/css/site.css")
    %w[.job-note .job-table .research-figure-side .projects-grid .project-card .github-link].each do |sel|
      assert_match(/#{Regexp.escape(sel)}\b[^{]*\{/, css, "no rule for #{sel}")
    end
  end

  def test_embeds_fit_the_column
    assert_match(/\.prose iframe\s*\{[^}]*max-width:\s*100%/, page("/assets/css/site.css"))
  end

  def css_rule(css, selector) = css[/(?:^|\})\s*#{Regexp.escape(selector)}\s*\{([^}]*)\}/m, 1]

  def test_focus_ring_visible_on_dark
    css = page("/assets/css/site.css")
    rule = css[/\.band a:focus-visible,\s*\.site-footer a:focus-visible\s*\{([^}]*)\}/m, 1] or flunk("no dark focus rule")
    assert_match(/outline-color:\s*var\(--mint\)/, rule)
  end

  def test_tracks_start_after_the_lede
    css = page("/assets/css/site.css")
    rule = css_rule(css, ".band-tracks") or flunk("no .band-tracks rule")
    # lede is max 36em at 21px (756px) from the content edge; tracks start 800px past it
    assert_match(/left:\s*calc\(max\(0px, \(100vw - var\(--wrap\)\) \/ 2\) \+ var\(--pad\) \+ 800px\)/, rule)
    refute_match(/width:\s*\d+%/, rule)
    assert_match(/@media \(max-width: 1099px\)\s*\{\s*\.band-tracks \{ display: none; \}/, css)
  end
end
