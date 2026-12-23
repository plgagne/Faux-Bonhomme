require 'fileutils'
require 'jekyll'
require 'digest'
require 'yaml'
require 'mdl'

module Jekyll
  class MediaProcessorHook
    @@already_run = false

    Jekyll::Hooks.register :site, :after_init do |site|
      if !@@already_run
        processor = MediaProcessor.new(site)
        processor.run!
        @@already_run = true
      end
    end
  end
end

class MediaProcessor
  def initialize(site)
    @site_source = site.source
    config = site.config.dig("media_processor")

    @docs_dir       = File.join(@site_source, config["docs_dir"])
    @media_dir      = File.join(@site_source, config["media_dir"])
    @cache_file     = File.join(@site_source, config["cache_file"])
    @resources_base = config["resources_base"]
    @gs_settings    = config["gs_settings"]
    @cache          = YAML.load_file(@cache_file)
  end

  def log(action, message)
    puts "[Combinateur][#{action.upcase.ljust(10)}] #{message}"
  end

  def compute_folder_hash(dir_path)
    files = Dir.glob(File.join(dir_path, "*")).reject { |f| File.directory?(f) }.sort
    return nil if files.empty?

    fingerprint = files.map do |f|
      "#{File.basename(f)}|#{Digest::MD5.file(f).hexdigest}"
    end.join("-")

    Digest::MD5.hexdigest(fingerprint)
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

  def optimize_image(path)
    return unless File.size(path) > 102_400
    orig = File.size(path)
    if system("magick", path, "-quality", "85", "-strip", path)
      new_s = File.size(path)
      saved = ((1 - new_s.to_f / orig) * 100).round(1)
      log("optimize", "#{File.basename(path)} (-#{saved}%)") if saved > 0
    end
  end

  def optimize_pdf(path)
    tmp_cropped = "#{path}.cropped.pdf"
    tmp_compressed = "#{path}.tmp.pdf"
    orig = File.size(path)

    system("qpdf", path, tmp_cropped)
    success = system("gs", "-sDEVICE=pdfwrite", "-dCompatibilityLevel=1.4", "-dPDFSETTINGS=#{@gs_settings}", "-dNOPAUSE", "-dQUIET", "-dBATCH", "-sOutputFile=#{tmp_compressed}", tmp_cropped)

    File.delete(tmp_cropped) if File.exist?(tmp_cropped)

    if success && File.exist?(tmp_compressed)
      new_s = File.size(tmp_compressed)
      if new_s < orig
        File.rename(tmp_compressed, path)
        saved = ((1 - new_s.to_f / orig) * 100).round(1)
        log("optimize", "#{File.basename(path)} (-#{saved}%)")
      else
        File.delete(tmp_compressed)
      end
    end
  end

  def create_webp_version(path)
    return unless File.basename(path, ".*") == "00"

    webp_path = File.join(File.dirname(path), "00.webp")
    return if File.exist?(webp_path) && File.mtime(webp_path) >= File.mtime(path)

    if system("magick", path, "-quality", "85", webp_path)
      log("webp", "#{File.basename(path)} -> #{File.basename(webp_path)}")
    else
      log("erreur", "Échec de la conversion WebP: #{File.basename(path)}")
    end
  end

  def process_files!
    puts "\n--- Étape 2: Renommer et optimiser (Cible: #{@media_dir}) ---"
    unless Dir.exist?(@media_dir)
      log("erreur", "Dossier non trouvé: #{@media_dir}")
      return
    end

    all_dirs = Dir.glob(File.join(@media_dir, "**/")).sort_by(&:length).reverse

    all_dirs.each do |dir|
      dir_rel_path = dir.sub(@site_source, "").downcase
      current_hash = compute_folder_hash(dir)

      next if current_hash.nil?

      if @cache[dir_rel_path] == current_hash
        log("Sauter", "Pas de changements dans #{dir_rel_path}")
        next
      end

      log("process", "Modifications détectés dans #{dir_rel_path}")

      Dir.glob(File.join(dir, "*")).each do |old_path|
        next if File.directory?(old_path) || old_path =~ /\.(md|txt)$/

        new_name = slugify_filename(File.basename(old_path))
        new_path = File.join(dir, new_name)

        if old_path != new_path
          File.rename(old_path, new_path)
          log("rename", "#{File.basename(old_path)} -> #{new_name}")
        end

        case File.extname(new_path).downcase
        when '.jpg', '.jpeg', '.png'
          optimize_image(new_path)
          create_webp_version(new_path)
        when '.pdf' then optimize_pdf(new_path)
        end
      end

      @cache[dir_rel_path] = compute_folder_hash(dir)
    end

    File.write(@cache_file, @cache.to_yaml)
  end

  def update_markdown!
    puts "\n--- Étape 3: Mise à jour des liens de markdown (Cible: #{@docs_dir}) ---"
    Dir.glob("#{@docs_dir}/**/*.{md,txt}").each do |file|
      next if File.basename(file).start_with?('.')
      content = File.read(file, encoding: "UTF-8")
      next unless content =~ /^slug:\s*(.+)$/

      doc_slug = $1.strip
      original_content = content.dup

      content.gsub!(/(\{%\s+include\s+(?:figure|object)\.html\s+.*?filename=")([^"]+)(".*?%\})/) do |m|
        "#{$1}#{@resources_base}/#{doc_slug}/#{slugify_filename(File.basename($2))}#{$3}"
      end

      content.gsub!(/(!?\[.*?\])\((.*?)\)/) do |m|
        tag, path = $1, $2
        if path.start_with?('http', '{%', '/')
          m
        else
          new_link = "#{@resources_base}/#{doc_slug}/#{slugify_filename(File.basename(path))}"
          tag.start_with?('!') ? "{% include figure.html filename=\"#{new_link}\" figcaption=\"#{tag[2..-2]}\" %}" : "#{tag}(#{new_link})"
        end
      end

      if content != original_content
        File.write(file, content)
        log("success", "Les liens ont été mis à jour: #{File.basename(file)}")
      end
    end
  end

  def validate_markdown!
    puts "\n--- Étape 1: Validation du markdown (Cible: #{@site_source}) ---"
    style = File.join(@site_source, "_plugins", ".mdl-style.rb")
    files = `git -C #{@site_source} ls-files -z --cached --others --exclude-standard`.split("\0")
              .select { |f| f.end_with?(".md") }
              .map { |f| File.join(@site_source, f) }
    failed = files.reject do |f|
      result = if File.basename(f) == "index.md"
        system("mdl", "--ignore-front-matter", "-s", style, "--rules", "~MD002,~MD041", f)
      else
        system("mdl", "--ignore-front-matter", "-s", style, f)
      end
      log(result ? "ok" : "Échoué", File.basename(f))
      result
    end

    unless failed.empty?
      raise Jekyll::Errors::FatalException, "La validation du markdown a échoué."
    end
  end

  def run!
    log("Démarrage", "Combinateur amorcé ...")
    validate_markdown!
    process_files!
    update_markdown!
    log("Fin", "Le combinateur a complété toutes ses tâches.")
  end
end