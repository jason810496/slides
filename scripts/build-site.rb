# frozen_string_literal: true

require "cgi"
require "date"
require "erb"
require "fileutils"
require "set"
require "uri"
require "yaml"

class SiteBuilder
  SLIDE_EXTENSIONS = %w[.html .pdf].freeze
  BRAND_ICON_URLS = {
    "github" => "https://cdn.simpleicons.org/github/ffffff",
    "linkedin" => "https://cdn.simpleicons.org/linkedin/ffffff"
  }.freeze
  DEFAULT_NAVIGATION = [
    { "label" => "Blog", "url" => "https://blog.zhu424.dev/", "icon" => "article" },
    { "label" => "GitHub", "url" => "https://github.com/jason810496", "icon" => "github" },
    { "label" => "LinkedIn", "url" => "http://linkedin.com/in/zhe-you-liu", "icon" => "linkedin" }
  ].freeze
  DEFAULT_SITE = {
    "title" => "Jason(Zhe-You) Liu's Talks",
    "owner" => "Jason(Zhe-You) Liu",
    "icon" => "co_present",
    "heading" => "Talks & presentations",
    "description" => "A library of talks about Apache Airflow, open source, and building reliable software in the AI era."
  }.freeze

  def initialize
    @root = File.expand_path("..", __dir__)
    @output_dir = File.join(@root, "site")
    @config_path = File.join(@root, "slides.yaml")
    @template_path = File.join(@root, "templates", "index.html.erb")
    @stylesheet_path = File.join(@root, "assets", "site.css")
  end

  def build
    config = load_config
    source_files = discover_slides
    raise "No root-level .html or .pdf slides found." if source_files.empty?

    site = normalize_site(config.fetch("site", {}))
    navigation = normalize_navigation(config.fetch("navigation", DEFAULT_NAVIGATION))
    configured_slides = normalize_slide_config(config.fetch("slides", []), source_files)
    deployed_files = copy_slides(source_files, configured_slides)
    slides = order_slides(configured_slides, source_files).map do |file|
      build_slide(file, configured_slides[file], deployed_files.fetch(file))
    end

    render(site, navigation, slides)
  rescue Psych::Exception => error
    warn "Could not read slides.yaml: #{error.message}"
    exit 1
  rescue StandardError => error
    warn error.message
    exit 1
  end

  private

  def load_config
    return {} unless File.file?(@config_path)

    config = YAML.safe_load(
      File.read(@config_path),
      permitted_classes: [Date],
      permitted_symbols: [],
      aliases: false,
      filename: @config_path
    )
    string_hash(config || {}, "slides.yaml")
  end

  def discover_slides
    Dir.children(@root).select do |entry|
      path = File.join(@root, entry)
      File.file?(path) && SLIDE_EXTENSIONS.include?(File.extname(entry).downcase)
    end.sort
  end

  def normalize_site(value)
    site = DEFAULT_SITE.merge(string_hash(value, "site"))
    DEFAULT_SITE.keys.each_with_object(site) do |key, normalized|
      normalized[key] = required_string(site[key], "site.#{key}")
    end
  end

  def normalize_navigation(value)
    array(value, "navigation").each_with_index.map do |item, index|
      link = string_hash(item, "navigation[#{index}]")
      {
        "label" => required_string(link["label"], "navigation[#{index}].label"),
        "url" => web_url(link["url"], "navigation[#{index}].url"),
        "icon" => optional_string(link["icon"]) || "open_in_new"
      }
    end
  end

  def normalize_slide_config(value, source_files)
    known_files = source_files.to_set
    slides = {}

    array(value, "slides").each_with_index do |item, index|
      slide = string_hash(item, "slides[#{index}]")
      file = required_string(slide["file"], "slides[#{index}].file")
      raise "Duplicate slide configuration for #{file}." if slides.key?(file)
      raise "Configured slide does not exist: #{file}." unless known_files.include?(file)

      slides[file] = slide
    end

    slides
  end

  def copy_slides(source_files, configured_slides)
    FileUtils.rm_rf(@output_dir)
    FileUtils.mkdir_p(File.join(@output_dir, "assets"))
    FileUtils.touch(File.join(@output_dir, ".nojekyll"))
    FileUtils.cp(@stylesheet_path, File.join(@output_dir, "assets", "site.css"))

    occupied_names = source_files.to_set
    deployed_files = source_files.each_with_object({}) do |file, deployed|
      configured_slug = optional_string((configured_slides[file] || {})["slug"])
      deployed_name = configured_slug || (file == "index.html" ? available_index_slide_name(occupied_names) : file)
      validate_slug!(deployed_name, file) if configured_slug
      raise "Multiple slides deploy as #{deployed_name}." if deployed.value?(deployed_name)

      occupied_names << deployed_name
      deployed[file] = deployed_name
    end

    source_files.each do |file|
      deployed_name = deployed_files.fetch(file)
      FileUtils.cp(File.join(@root, file), File.join(@output_dir, deployed_name))
    end

    deployed_files
  end

  def validate_slug!(slug, source_file)
    valid_name = slug == File.basename(slug) && !slug.start_with?(".") && slug != "index.html"
    valid_extension = File.extname(slug).downcase == File.extname(source_file).downcase
    raise "slug for #{source_file} must be a filename with the same extension." unless valid_name && valid_extension
  end

  def available_index_slide_name(occupied_names)
    candidate = "index-slide.html"
    suffix = 2

    while occupied_names.include?(candidate)
      candidate = "index-slide-#{suffix}.html"
      suffix += 1
    end

    candidate
  end

  def order_slides(configured_slides, source_files)
    configured_slides.keys + (source_files - configured_slides.keys)
  end

  def build_slide(file, config, deployed_file)
    config ||= {}
    extension = File.extname(file).downcase
    format = extension.delete_prefix(".").upcase

    {
      "file" => file,
      "deployed_file" => deployed_file,
      "title" => optional_string(config["title"]) || title_from_filename(file),
      "description" => optional_string(config["description"]),
      "tags" => normalize_tags(config.fetch("tags", []), file),
      "metadata" => normalize_metadata(config.fetch("metadata", {}), file),
      "link_label" => optional_string(config["link_label"]) || "Open #{format}",
      "links" => normalize_extra_links(config.fetch("links", []), file)
    }
  end

  def normalize_tags(value, file)
    array(value, "tags for #{file}").map.with_index do |tag, index|
      required_string(tag, "tags[#{index}] for #{file}")
    end
  end

  def normalize_metadata(value, file)
    string_hash(value, "metadata for #{file}").each_with_object({}) do |(key, item), metadata|
      next if item.nil? || item.to_s.strip.empty?

      metadata[required_string(key, "metadata key for #{file}")] = metadata_value(item)
    end
  end

  def metadata_value(value)
    value.is_a?(Array) ? value.map(&:to_s).join(" · ") : value.to_s
  end

  def normalize_extra_links(value, file)
    array(value, "links for #{file}").each_with_index.map do |item, index|
      link = string_hash(item, "links[#{index}] for #{file}")
      {
        "label" => required_string(link["label"], "links[#{index}].label for #{file}"),
        "url" => web_url(link["url"], "links[#{index}].url for #{file}"),
        "icon" => optional_string(link["icon"]) || "open_in_new"
      }
    end
  end

  def render(site, navigation, slides)
    template = ERB.new(File.read(@template_path), trim_mode: "-")
    html = template.result(binding)
    File.write(File.join(@output_dir, "index.html"), html)
  end

  def title_from_filename(file)
    basename = File.basename(file, File.extname(file))
    basename = basename.sub(/\A\d{4}-\d{2}-\d{2}-/, "")
    basename.split(/[-_]+/).map(&:capitalize).join(" ")
  end

  def h(value)
    CGI.escapeHTML(value.to_s)
  end

  def file_href(file)
    "./#{CGI.escape(file).gsub("+", "%20")}"
  end

  def brand_icon_url(icon)
    BRAND_ICON_URLS[icon]
  end

  def required_string(value, field)
    string = optional_string(value)
    raise "#{field} must be a non-empty string." unless string

    string
  end

  def optional_string(value)
    return nil if value.nil?

    string = value.to_s.strip
    string.empty? ? nil : string
  end

  def web_url(value, field)
    string = required_string(value, field)
    uri = URI.parse(string)
    valid = uri.is_a?(URI::HTTP) && uri.host && !uri.host.empty?
    raise "#{field} must be an http:// or https:// URL." unless valid

    string
  rescue URI::InvalidURIError
    raise "#{field} must be a valid URL."
  end

  def string_hash(value, field)
    raise "#{field} must be a mapping." unless value.is_a?(Hash)

    value.each_with_object({}) { |(key, item), hash| hash[key.to_s] = item }
  end

  def array(value, field)
    raise "#{field} must be a list." unless value.is_a?(Array)

    value
  end
end

SiteBuilder.new.build
