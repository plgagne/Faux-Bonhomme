#!/usr/bin/ruby

def convert_part(part)
  ext = File.extname(part)
  ext = ".jpg" if ext == ".jpeg"
  base = File.basename(part, ext)
  base.downcase
      .tr("àáâãäåèéêëìíîïòóôõöùúûüýÿçñ", "aaaaaaeeeeiiiioooooouuuuyyçn")
      .tr(" ", "_")
      .gsub(/[^a-z0-9_\-]/, "") + ext
end

checks = {
  'gs' => 'gs --version',
  'qpdf' => 'qpdf --version',
  'magick' => 'magick --version',
  'mdl' => 'mdl --version'
}

checks.each do |tool, command|
  unless system("#{command} > /dev/null 2>&1")
    abort "Dépendance manquante: #{tool}"
  end
end

# Vérifier le Markdown
failed = Dir.glob("_temp/**/*.{md,txt}").reject do |file|
  system("bundle exec mdl -r '~MD002,~MD013,~MD022,~MD033' #{file}")
end
abort "Validation échouée: #{failed.join(", ")}" if failed.any?

Dir.glob("_temp/**/*", File::FNM_DOTMATCH).sort_by { |path| path.count("/") }.each do |path|
  next if path == "." || path == ".."
  next if path.match?(/\.(txt|md)$/)
  next if path.split("/").any? { |part| part.start_with?(".") }
  next unless File.exist?(path)

  new_path = path.split("/").map { |part| convert_part(part) }.join("/")
  next if path == new_path

  begin
    File.rename(path, new_path)
    puts "Renommé: #{path} -> #{new_path}"
  rescue => e
    warn "A échoué: #{path}: #{e}"
  end
end

Dir.glob("_temp/**/*.{jpg,jpeg,png}").each do |img|
  original_size = File.size(img)
  system("magick", img, "-quality", "85", "-strip", img)
  new_size = File.size(img)
  saved = ((1 - new_size.to_f / original_size) * 100).round(1)
  puts "Optimisé: #{img} (#{saved}% réduit)"
end

GS_SETTINGS = "/screen"
Dir.glob("_temp/**/*.pdf").each do |pdf|
  tmp_cropped    = "#{pdf}.cropped.pdf"
  tmp_compressed = "#{pdf}.tmp.pdf"
  original_size  = File.size(pdf)

  system("qpdf", pdf, tmp_cropped)
  success = system(
    "gs", "-sDEVICE=pdfwrite",
          "-dCompatibilityLevel=1.4",
          "-dPDFSETTINGS=#{GS_SETTINGS}",
          "-dNOPAUSE", "-dQUIET", "-dBATCH",
          "-sOutputFile=#{tmp_compressed}",
          tmp_cropped
  )
  File.delete(tmp_cropped) if File.exist?(tmp_cropped)

  if success && File.exist?(tmp_compressed)
    new_size = File.size(tmp_compressed)
    if new_size < original_size
      File.rename(tmp_compressed, pdf)
      saved = ((1 - new_size.to_f / original_size) * 100).round(1)
      puts "Optimisé: #{pdf} (#{saved}% réduit)"
    else
      File.delete(tmp_compressed)
      puts "Ignoré: #{pdf} (déjà optimisé)"
    end
  else
    File.delete(tmp_compressed) if File.exist?(tmp_compressed)
    warn "Échec GS: #{pdf}"
  end
end

Dir.glob("_temp/**/*.{md,txt}").each do |file|
  contents = File.read(file, encoding: "UTF-8")
  original = contents.dup

  # Convertir les liens PDF (une seule fois)
  contents.gsub!(/!?\[(.*?)\]\(([^)]*\.pdf)\)/) do
    path = Regexp.last_match(2).split("/").map { |part| convert_part(part) }.join("/")
    "{% include object.html type=\"pdf\" filename=\"/ressources/#{path}\" %}"
  end

  # Convertir les images
  contents.gsub!(/!\[(.*?)\]\(([^)]*)\)/) do
    alt  = Regexp.last_match(1)
    path = Regexp.last_match(2).split("/").map { |part| convert_part(part) }.join("/")
    "{% include figure.html filename=\"/ressources/#{path}\" figcaption=\"#{alt}\" %}"
  end

  File.write(file, contents) if contents != original
end

puts "Terminé"