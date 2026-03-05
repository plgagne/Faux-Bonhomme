#!/usr/bin/ruby

# Méthode de conversion des noms des fichiers et dossiers
def convert_part(part)
  ext = File.extname(part)
  base = File.basename(part, ext)
  base.downcase
      .tr(" ", "_")
      .gsub(/[^a-z0-9._-]/, "")
      .gsub(".", "")
      + ext
end

# Vérifier les dépendances
%w[gs qpdf magick mdl].each do |tool|
  unless system("which #{tool} > /dev/null 2>&1")
    abort "Dépendance manquante: #{tool}"
  end
end


# Retirer les caractères non souhaité pour les fichiers et dossiers
Dir.glob("_temp/**/*", File::FNM_DOTMATCH).sort.reverse_each do |path|
  next if path == "." || path == ".."
  next if path.match?(/\.(txt|md)$/)

  # Saute dotfiles et dossiers cachés
  next if path.split("/").any? { |part| part.start_with?(".") }

  next unless File.exist?(path)

  # Conversion
  new_path = path.split("/").map { |part| convert_part(part) }.join("/")

  # Sauter s'il n'y a pas de changements
  next if path == new_path

  begin
    File.rename(path, new_path)
    puts "Renommé: #{path} -> #{new_path}"
  rescue => e
    warn "A échoué: #{path}: #{e}"
  end

end

# Optimiser les images avec ImageMagick
Dir.glob("_temp/**/*.{jpg,jpeg,png}").each do |img|
  original_size = File.size(img)
  system("magick", img, "-quality", "85", "-strip", img)
  new_size = File.size(img)
  saved = ((1 - new_size.to_f / original_size) * 100).round(1)
  puts "Optimisé: #{img} (#{saved}% réduit)"
end

# Optimiser les PDF avec Ghostscript et QPDF
GS_SETTINGS = "/screen" # /screen, /ebook, /printer, /prepress

Dir.glob("_temp/**/*.pdf").each do |pdf|
  tmp_cropped = "#{pdf}.cropped.pdf"
  tmp_compressed = "#{pdf}.tmp.pdf"
  original_size = File.size(pdf)

  # Étape 1: Convertir le CropBox en MediaBox avec qpdf
  system("qpdf", pdf, tmp_cropped)

  # Étape 2: Compresser avec Ghostscript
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

# Valider le Markdown
failed = Dir.glob("_temp/**/*.{md,txt}").reject { |file| system("mdl #{file}") }
abort "Validation échouée: #{failed.join(", ")}" if failed.any?

# Ouvrir tous les fichiers se terminant par .md ou .txt
Dir.glob("_temp/**/*.{md,txt}").each do |file|
  contents = File.read(file, encoding: "UTF-8")
  original = contents.dup

  # Retirer les caractères non souhaité dans les liens d'images
  contents.gsub!(/!\[(.*?)\]\(([^)]*)\)/) do
    alt  = Regexp.last_match(1)
    # Séparer l'URL, et retirer
    path = Regexp.last_match(2).split("/").map { |part| convert_part(part) }.join("/")
    "{% include figure.html filename=\"/ressources/#{path}\" figcaption=\"#{alt}\" %}"
  end

  # Écrire les changements dans le fichier
  File.write(file, contents) if contents != original
end
puts "Terminé"