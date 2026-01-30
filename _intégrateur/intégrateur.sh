#!/bin/zsh
echo "Shell is: $ZSH_NAME"
RED='\033[0;31m'

# Remplacer les espaces
# Dossiers
for oldname in **/*(/); do
  [[ "$oldname" == *" "* ]] || continue
  newname="${oldname// /_}"
  mv "$oldname" "$newname"
done

# Fichiers
for oldname in **/*(.); do
  [[ "$oldname" == *" "* ]] || continue
  newname="${oldname// /_}"
  mv "$oldname" "$newname"
done


find . -type f -name "*.md" | while IFS= read -r file; do
  echo
  echo "${RED}Fichier: $file"

done