#!/usr/bin/ruby

# Retirer les caractères non souhaité pour les fichiers et dossiers
Dir.glob("_temp/**/*", File::FNM_DOTMATCH).sort.reverse_each do |path|
  next if path == "." || path == ".."

  # Saute dotfiles et dossiers cachés
  next if path.split("/").any? { |part| part.start_with?(".") }

  next unless File.exist?(path)

  new_path = path.split("/").map do |part|
    part.downcase
        .tr(" ", "_")
        .gsub(/[^a-z0-9._-]/, "")
  end.join("/")

  # Sauter s'il n'y a pas de changements
  next if path == new_path

  begin
    File.rename(path, new_path)
    puts "Renommé: #{path} -> #{new_path}"
  rescue => e
    warn "A échoué: #{path}: #{e}"
  end

end

# Optimiser les images avec ImageOptim
image_files = Dir.glob("_temp/**/*.{jpg,jpeg,png,gif,svg}")
unless image_files.empty?
  puts "Optimisation des images avec ImageOptim..."
  system("imageoptim", *image_files)
end

# Optimiser les PDFs avec Ghostscript
GS_SETTINGS = "/screen" # /screen, /ebook, /printer, /prepress

Dir.glob("_temp/**/*.pdf").each do |pdf|
  tmp = "#{pdf}.tmp.pdf"
  original_size = File.size(pdf)

  success = system(
    "gs", "-sDEVICE=pdfwrite",
          "-dCompatibilityLevel=1.4",
          "-dPDFSETTINGS=#{GS_SETTINGS}",
          "-dNOPAUSE", "-dQUIET", "-dBATCH",
          "-sOutputFile=#{tmp}",
          pdf
  )

  if success && File.exist?(tmp)
    new_size = File.size(tmp)
    if new_size < original_size
      File.rename(tmp, pdf)
      saved = ((1 - new_size.to_f / original_size) * 100).round(1)
      puts "Optimisé: #{pdf} (#{saved}% réduit)"
    else
      File.delete(tmp)
      puts "Ignoré: #{pdf} (déjà optimisé)"
    end
  else
    File.delete(tmp) if File.exist?(tmp)
    warn "Échec GS: #{pdf}"
  end
end


# Ouvrir tous les fichiers se terminant par .md ou .txt
Dir.glob("_temp/**/*.{md,txt}").each do |file|
  contents = File.read(file, encoding: "UTF-8")
  original = contents.dup

  # Retirer les caractères non souhaité dans les liens d'images
  contents.gsub!(/!\[(.*?)\]\(([^)]*)\)/) do
    alt  = Regexp.last_match(1)
    # Séparer l'URL, et retirer
    path = Regexp.last_match(2).split("/").map do |part|
      part.downcase
        .tr(" ", "_")
        .gsub(/[^a-z0-9._-]/, "")
      end.join("/")
    "{% include figure.html filename=\"/ressources/#{path}\" figcaption=\"#{alt}\" %}"
  end

  # Écrire les changements dans le fichier
  File.write(file, contents) if contents != original
end
