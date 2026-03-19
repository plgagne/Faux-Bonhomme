---
title: "Home"
slug: "index"
layout: "main"
weight: 1
---
<section class="list_publication">
{% assign published = site.articles | where: "published", "true" %}
{% assign sorted = published | sort: "publication" | reverse %}
{% for article in sorted %}
  {% include bonhomme.html %}
{% endfor %}