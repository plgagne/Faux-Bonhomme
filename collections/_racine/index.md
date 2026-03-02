---
title: "Home"
slug: "index"
layout: "main"
weight: 1
---
<section class="list_publication">
{% assign sorted = site.articles | sort: "publication" | reverse %}
{% for article in sorted %}
  {% include bonhomme.html %}
{% endfor %}