---
layout: page
title: Tools and Data
permalink: /tools-and-data/
---

<div class="github-link">
  <a href="https://github.com/PejLab" target="_blank" rel="noopener noreferrer">
    <svg class="svg-icon"><use xlink:href="{{ '/assets/minima-social-icons.svg#github' | relative_url }}"></use></svg>
    Visit our GitHub
  </a>
</div>

<div class="projects-grid">
{% for project in site.data.projects %}
  <div class="project-card">
    {% if project.image %}
      <img src="/assets/images/projects/{{ project.image }}" alt="{{ project.name }}" class="project-image">
    {% endif %}
    <div class="project-content">
      <h3 class="project-title">{{ project.name }}</h3>
      <p class="project-description">{{ project.description }}</p>
      <div class="project-links">
        {% for link in project.links %}
          <a href="{{ link.url }}" target="_blank" rel="noopener noreferrer">{{ link.name }}</a>{% unless forloop.last %} • {% endunless %}
        {% endfor %}
    </div>
    </div>
  </div>
{% endfor %}
</div>
