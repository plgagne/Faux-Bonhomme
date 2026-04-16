#!/usr/bin/ruby
require 'fileutils'

class MediaProcessor
  TEMP_DIR = "_temp"
  RESOURCES_BASE = "/ressources"

  def log(action, message)
    puts "[#{action.upcase.ljust(10)}] #{message}"
  end

  def slugify_filename(part)
    return part if part =~ /^\.\.?$/ || part.nil? || part.empty?
    ext = File.extname(part).downcase
    ext = ".jpg" if ext == ".jpeg"
    base = File.basename(part, File.extname(part))

    clean_base = base.unicode_normalize(:nfkd)
                     .gsub(/\p{Mn}/, '')
                     .downcase
                     .gsub(/[^\w\s-]/, '')
                     .gsub(/\s+/, '_')
                     .gsub(/-+/, '-')
    "#{clean_base}#{ext}"
  end

  def process_files!
    puts "\n--- STEP 1: PHYSICAL FILE RENAMING ---"
    items = Dir.glob("#{TEMP_DIR}/**/*", File::FNM_DOTMATCH).reject do |p|
      is_hidden = File.basename(p).start_with?('.') || p =~ %r{/\.\.?$}
      log("skip", "Hidden file: #{p}") if is_hidden && p != "#{TEMP_DIR}/."
      is_hidden
    end

    items.sort_by { |p| -p.length }.each do |old_path|
      next if old_path =~ /\.(md|txt)$/
      next unless File.exist?(old_path)

      dir = File.dirname(old_path)
      base = File.basename(old_path)
      new_name = slugify_filename(base)
      new_path = File.join(dir, new_name)

      if old_path != new_path
        File.rename(old_path, new_path)
        log("rename", "#{base} -> #{new_name}")
      else
        log("info", "Filename already clean: #{base}")
      end
    end
  end

  def update_markdown!
    puts "\n--- STEP 2: MARKDOWN LINK TRANSFORMATIONS ---"

    Dir.glob("#{TEMP_DIR}/**/*.{md,txt}").each do |file|
      next if File.basename(file).start_with?('.')

      log("reading", file)
      content = File.read(file, encoding: "UTF-8")

      # Extract slug
      if content =~ /^slug:\s*(.+)$/
        doc_slug = $1.strip
        log("slug", "Found '#{doc_slug}' in frontmatter")
      else
        log("warning", "No 'slug:' key in #{file}. Skipping links.")
        next
      end

      original_content = content.dup

      # Update Liquid tags
      content.gsub!(/(\{%\s+include\s+(?:figure|object)\.html\s+.*?filename=")([^"]+)(".*?%\})/) do |match|
        prefix, raw_path, suffix = $1, $2, $3
        filename = File.basename(raw_path)
        clean_name = slugify_filename(filename)
        new_link = "#{RESOURCES_BASE}/#{doc_slug}/#{clean_name}"

        log("liquid", "Path: ...#{filename} -> #{new_link}")
        "#{prefix}#{new_link}#{suffix}"
      end

      # Update standard Markdown links
      content.gsub!(/(!?\[.*?\])\((.*?)\)/) do |match|
        tag_part, path_part = $1, $2

        if path_part.start_with?('http', '{%', '/')
          log("ignore", "External/Absolute link: #{path_part}")
          match
        else
          filename = File.basename(path_part)
          clean_name = slugify_filename(filename)
          new_link = "#{RESOURCES_BASE}/#{doc_slug}/#{clean_name}"

          log("markdown", "Link: #{filename} -> #{new_link}")

          if tag_part.start_with?('!')
            "{% include figure.html filename=\"#{new_link}\" figcaption=\"#{tag_part[2..-2]}\" %}"
          else
            "#{tag_part}(#{new_link})"
          end
        end
      end

      if content != original_content
        File.write(file, content)
        log("success", "Saved changes to #{file}")
      else
        log("info", "No links needed updating in #{file}")
      end
    end
  end

  def run!
    log("start", "Processing directory: #{TEMP_DIR}")
    process_files!
    update_markdown!
    log("finish", "All tasks complete.")
  end
end

MediaProcessor.new.run!
