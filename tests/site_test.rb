# Checks the built site in _site/ against the data files.
# Run with bin/test (builds first). `bin/test --baseline` writes tests/baseline/.
require "yaml"
Encoding.default_external = Encoding::UTF_8
require "tmpdir"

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
end
