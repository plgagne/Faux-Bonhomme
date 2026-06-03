---
title: "Home"
slug: "index"
layout: "main"
weight: 1
---
# Articles

{% if jekyll.environment == 'local_serve' %}
<section class="list_publication">
  <h3>Brouillons</h3>
  {% assign liste = site.brouillons | sort: "publication" | reverse %}
  {% for article in liste %}
    {% include bonhomme.html %}
  {% endfor %}
</section>
{% endif %}
<section class="list_publication">
{% assign published = site.articles | where: "published", "true" %}
{% assign sorted = published | sort: "publication" | reverse %}
{% for article in sorted %}
  {% include bonhomme.html %}
{% endfor %}
</section>
