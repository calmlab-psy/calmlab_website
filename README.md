# CALM Lab Website

This is a Quarto website. Run `quarto preview` from the project directory to
preview changes, or `quarto render` to render the site.

## Page Layouts

Pages are written in `.qmd` files. Set `page-layout: full` in the page's YAML
header for the full-width layout used by the main site pages.

Use the following classes on a fenced div to lay out content:

- `.grid-2`: two columns on larger screens, one on phones.
- `.grid-3`: three columns on larger screens, two on small tablets, and one on phones.
- `.grid-auto`: as many columns as fit, with a minimum column width of 240px.
- `.section-shell`: adds space below a section; it can be combined with a grid.
- `.section-question`: styles a centered question beneath a section heading.
- `.card-kicker`: styles a short accent line immediately below a card heading.

## Page Headers

For a main site page, set its title and use the `page-title` body class to hide
Quarto's default title block. Add the page header shortcode where the header
should appear:

````qmd
---
title: "Example Page"
body-classes: page-title
page-layout: full
---

{{< page-header "A short description of the page." >}}
````

The header uses the page's title and displays it in uppercase. The subtitle is
optional: use `{{< page-header >}}` when one is not needed.

## Quick Cards

Use `.quick-card` for a simple card with padding. Add `.is-blue`, `.is-yellow`,
or `.is-green` to color its heading and accent elements. Add `.card-interactive`
when the card should have a hover effect; this class does not create a link.

````qmd
::::: {.grid-2 .section-shell}

::: {.quick-card .is-blue}
### First topic

Description of the topic.
:::

::: {.quick-card .is-green}
### Second topic

Description of the topic.
:::

:::::
````

For a linked card, wrap its contents in a link and add the interactive class,
as shown on the home and research pages. Existing combinations that also use
`.card` continue to work. Other card types may still need `.card`.

## Resource Buttons

Use the `resource-buttons` shortcode for groups of links. For example, inside
a task card:

````qmd
{{< resource-buttons demo="https://example.com/demo" download="https://example.com/task" layout="compact" >}}
````

The supported links are `demo`, `download`, `pdf`, `data`, and `code`. Omit
any links that are not needed. `layout="compact"` left-aligns the group and
uses the spacing of the task cards; omit it for the centered publication layout.
PDF links have a download attribute; data and code links open in a new tab.
Demo and generic download links open in the current tab.

With no link arguments, the shortcode uses the page's `pdf`, `data`, and `code`
YAML metadata, omitting empty values. Publication pages already use the shared
`assets/_download-buttons.qmd` include, so their existing markup can stay as is.
When link arguments are supplied, only those arguments are used. Empty explicit
links remain placeholders, as on the attention tasks page; replace them with
real URLs before the buttons are intended for use.

## Listings

For collections such as news, publications, and team members, use Quarto
listings with the existing templates in `assets/listings/` and `assets/cards/`.
The news, publications, and team index pages provide examples of listing
configuration and the metadata expected by each template.

The news grid template shows category filters by default. To use the same grid
without filters, add this under the listing configuration:

```yaml
template-params:
	showFilters: false
```

For `simple-listing.ejs.md`, set `template-params.columns` to `2`, `3`, or `4`
for a grid, or omit it for a single column. Existing filter-free and
column-specific template filenames remain available as compatibility wrappers.

## Checks

Run the regression checks from the project directory:

```sh
Rscript tests/test-shortcodes.R
Rscript tests/test-listings.R
node --test tests/test-listing-navigation.cjs
```

The checks require Quarto, Node.js, and the R packages `testthat` and `xml2`.
The Quarto tests render temporary fixtures without changing the website output;
the JavaScript tests check filtered carousel navigation.
