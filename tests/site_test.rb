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
end
