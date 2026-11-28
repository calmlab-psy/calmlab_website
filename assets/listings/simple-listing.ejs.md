```{=html}
<%
  const columns = templateParams && templateParams.columns;
  if (columns != null && ![2, 3, 4].includes(columns)) {
    throw new Error("Simple listing columns must be 2, 3, or 4.");
  }
%>
<div class="<% if (columns) { %>listing-simple-grid listing-simple-grid-<%- columns %>col<% } else { %>listing-simple<% } %>">
<% for (const item of items) { %>
  <article class="listing-simple-entry card card-interactive">
    <div class="listing-simple-content">

      <h3 class="listing-simple-title card-title">
        <% if (item.path) { %>
          <a href="<%- item.path %>"><%- item.title %></a>
        <% } else if (item.url) { %>
          <a href="<%- item.url %>" target="_blank" rel="noopener"><%- item.title %></a>
        <% } else { %>
          <%- item.title %>
        <% } %>
      </h3>

      <% if (item.description) { %>
        <% if (item.path) { %>
          <a href="<%- item.path %>">
          <p class="listing-simple-description card-text"><%- item.description %></p>
          </a>
        <% } else if (item.url) { %>
          <a href="<%- item.url %>" target="_blank" rel="noopener">
            <p class="listing-simple-description card-text"><%- item.description %></p>
          </a>
        <% } else { %>
          <p class="listing-simple-description card-text"><%- item.description %></p>
        <% } %>
      <% } %>

      <% if (item.path || item.url) { %>
        <% const href = item.path || item.url; %>
        <% const external = !item.path && item.url; %>
        <a
          class="link-cta listing-simple-cta"
          href="<%- href %>"
          <% if (external) { %>target="_blank" rel="noopener"<% } %>
        >
          Read more <i class="bi bi-arrow-right"></i>
        </a>
      <% } %>

    </div>
  </article>
<% } %>
</div>
```
