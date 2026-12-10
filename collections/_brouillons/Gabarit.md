---
Manquablement: "Ayoye s'il-vous-plaît"
published: false
---
# Gabarit

Tous les articles doivent commencer par exactement aves ses lignes avec les tirets. Pose pas de question pis t'aura pas de menterie.

## Introduction

Utilise toujours un astérique avec le titre souhaité de l'article pour débuter l'article.

## Titre et sous-titre

Tu peux utiliser des astériques, avec un espace, pour spécifier des titres et des sous-titres. Tu peux te rendre jusqu'à trois.

### Sous-sous titre

Voici un exemple de sous-sous titre.

## Italique

Pour mettre du texte en *italique*, tu dois inclure *un astérique de chaque côté* du texte souhaité.

## Gras

Pour mettre du texte en **gras**, tu dois inclure **deux astériques de chaque côté** du texte souhaité.

## Images

Chaque image doit être spécifié de la façon suivante:

{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="" %}

### Classes

À l'intérieur de l'espace désigné aux classes, tu as trois options:

- L'image se trouvera à gauche et utilisera 32% de l'espace de l'article sur un écran de pleine taille:
{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="float left" %}
- L'image se trouvera à droite et utilisera 32% de l'espace de l'article sur un écran de pleine taille.
{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="float right" %}
- L'image se trouvera au centre et utilisera 50% de la largeur de l'article.
{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="portrait" %}

### Gallerie

Tu peux spécifier que les images doivent être dans une gallerie en procédant de la façon suivante:

<div class="gallery">
{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="" %}
{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="" %}
{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="" %}
</div>

### Carrousel

Tu peux également spécifier les images à inclure dans un carrousel.

<!-- carrousel -->
{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="" %}
{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="" %}
{% include figure.html filename="emplacement sur le disque" figcaption="Légende" class="" %}
<!-- fin-carrousel -->

## Objets

Tu peux également inclure des vidéos et des fichiers audio. Utilise la même structure que les images pour le moment.

## Liens

Tu dois évidemment inclure des liens dans tes articles. Tu le fais de la façon suivante, qui diffère des images du fait qu'il n'y a pas de point d'exclamation.

[Texte](URL)

Tu dois exclure le point de la phrase du lien, sauf quand celui-ci est dans une liste. C'est un détail qui relève de la typographie française, et non du gabarit du site.

## Notes de bas de page

Tu as besoin de notes de bas de page. C'est essentiel. Pour simplement les inclure dans un paragraphe, tu n'as qu'à les inclure de cette façon[^1]. Tu peux répéter le numéro si la référence est la même[^1], ou écrire ce que tu veux[^Bonhomme]. Les notes de bas de pages sont sensibles à la casse. Donc [^Bonhomme] et [^bonhomme] seront deux notes distinctes. Fais attention. Tu n'as pas l'obligation d'utiliser des chiffres séquentiels. Le numéro exact de tes notes n'importe pas; seul la différentiation est importante. Tu peux donc sauter des chiffres[^7] ou te créer des codes pour t'aider[^histoire-04] et le site web va s'assurer qu'elle soit toute en ordre séquentiel parfait[^histoire-04]. Pour les inclure avec une image, suffit de le faire de la même façon.

{% include figure.html filename="emplacement sur le disque" figcaption="Légende[^histoire-04]" class="" %}

[^1]: [Game Boy Essentials](https://gameboyessentials.com)

La référence des notes de bas de page peut être au bas du document, mais ce n'est pas obligatoire. Elles peuvent être ou tu le souhaite dans le document et elles seront placé au bas de celui-ci automatiquement. Comme c'est le cas pour la référence 1 placé plus haut. Assures-toi de bien inclure les URL comme hyperlien de tes références, et non séparément. C'est tellement plus joli!

[^7]: Exemple.
[^histoire-04]: Un autre exemple.
[^2]: [Pointe à Gatineau, comté de Hull, photo de 1941 par Herménégilde Lavoie, Bibliothèque et archives nationales, BAnQ numérique.](http://numerique.banq.qc.ca/patrimoine/details/52327/3021401)
[^Bonhomme]: Bonhomme dit toujours rien que la vérité.
[^bonhomme]: Bonhomme ment toujours.

## Liste à point-bulle

- item 1
- item 2
- item 3

## Liste à numéro

1. item 1
2. item 2
3. item 3

## Tableau

| First Header | Second Header | Third Header | Fourth Header |
|-|-|-|-|
| First row     | Data          | Very long data entry | Last |
| Second row    | **Cell**      | *Cell*               ||
| Third row     ||||

Tu peux inclure des tableaux. Compliqué, mais faisable.

## Citation

Une citation peut être très utile pour *citer* quelqu'un, évidemment, mais également pour mettre en évidence du texte que tu présente séparément comme une chanson.

> La citation souhaité.
> Si elle doit être sur plusieurs lignes, le chevron doit être présent sur chaque ligne.

## Chansons

>C’est l’Carnaval d’un p’tit village plein de fierté\
>Qui prend une semaine de l’année pour s’amuser\
>Viens danser, chanter, rigoler\
>Laisse de côté tes préjugés\
>À Brébeuf viens fêter et rire à volonté
>
>Bienvenue à toi qui nous visites\
>Notre amitié t’est déjà assurée\
>Ton séjour sera plus bénéfique\
>Si tu veux participer
>
>C’est l’Carnaval d’un p’tit village plein de fierté\
>Qui prend une semaine de l’année pour s’amuser\
>Viens danser, chanter, rigoler\
>Laisse de côté tes préjugés\
>À Brébeuf viens fêter et rire à volonté

## Références complètes

[Le convertisseur qui traite ton Markdow est Kramdown, et ce gabarit est basé sur leur référence.](https://kramdown.gettalong.org/quickref.html)
