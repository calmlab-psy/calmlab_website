library(testthat)
library(xml2)

project_dir <- normalizePath(".", mustWork = TRUE)
fixture_dir <- file.path(tempdir(), "calmlab-listing-tests")
dir.create(fixture_dir)
dir.create(file.path(fixture_dir, "assets"))
dir.create(file.path(fixture_dir, "assets", "listings"))
dir.create(file.path(fixture_dir, "items"))
dir.create(file.path(fixture_dir, "items", "example"))

templates <- c(
  "news-listing-grid.ejs.md", "news-listing-grid-notags.ejs.md", "news-listing-scroll.ejs.md",
  "pub-listing-archive.ejs.md", "pub-listing-scroll.ejs.md", "pub-listing-selected.ejs.md",
  "simple-listing.ejs.md", "simple-listing-grid-2col.ejs.md",
  "simple-listing-grid-3col.ejs.md", "simple-listing-grid-4col.ejs.md"
)
if (!all(file.copy(
  file.path(project_dir, "assets", "listings", templates),
  file.path(fixture_dir, "assets", "listings")
))) {
  stop("Could not copy listing templates into the temporary test directory.")
}

writeLines(c("project:", "  type: website"), file.path(fixture_dir, "_quarto.yml"))
writeLines(c(
  "---",
  "title: 'A <b>listing</b> title'",
  "date: 2026-01-01",
  "categories: ['Papers', 'Quote \" onmouseover=\"alert(1)']",
  "description: 'Read <script>alert(1)</script> & more'",
  "pub-authors: ['Author <script>alert(1)</script>']",
  "pub-year: 2026",
  "pub-type: 'Review \" onmouseover=\"alert(1)'",
  "pub-status: Published",
  "venue: Test Journal",
  "pdf: example.pdf",
  "---"
), file.path(fixture_dir, "items", "example", "index.qmd"))

render_listing <- function(name, template, show_filters = NULL, columns = NULL) {
  input <- file.path(fixture_dir, paste0(name, ".qmd"))
  parameters <- c(
    if (!is.null(show_filters)) paste0("    showFilters: ", tolower(show_filters)),
    if (!is.null(columns)) paste0("    columns: ", columns)
  )
  writeLines(c(
    "---",
    'title: "Listing test"',
    "listing:",
    '  contents: "items/*/index.qmd"',
    paste0("  template: assets/listings/", template),
    if (length(parameters)) c("  template-params:", parameters),
    "  fields: [title, date, description, categories, path, pub-authors, pub-year, pub-type, pub-status, venue, pdf]",
    "---"
  ), input)
  result <- system2("quarto", c("render", shQuote(input)), stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(result, "status"))) {
    stop(paste(result, collapse = "\n"))
  }
  read_html(file.path(fixture_dir, "_site", paste0(name, ".html")))
}

listings <- list(
  grid = render_listing("grid", templates[[1]]),
  unfiltered = render_listing("unfiltered", templates[[1]], show_filters = FALSE),
  legacy_unfiltered = render_listing("legacy-unfiltered", templates[[2]]),
  scroll = render_listing("scroll", templates[[3]]),
  pub_archive = render_listing("pub-archive", templates[[4]]),
  pub_scroll = render_listing("pub-scroll", templates[[5]]),
  pub_selected = render_listing("pub-selected", templates[[6]]),
  simple = render_listing("simple", templates[[7]]),
  simple_2 = render_listing("simple-2", templates[[8]]),
  simple_3 = render_listing("simple-3", templates[[9]]),
  simple_4 = render_listing("simple-4", templates[[10]]),
  simple_parameterized = render_listing("simple-parameterized", templates[[7]], columns = 3)
)

test_that("news templates escape metadata in attributes and text", {
  for (listing in listings[c("grid", "unfiltered", "legacy_unfiltered", "scroll")]) {
    card <- xml_find_first(listing, '//article[contains(@class, "listing-card")]')
    description <- xml_find_first(card, './/p[contains(@class, "listing-summary")]')
    expect_equal(xml_attr(card, "data-categories"), 'papers,quote " onmouseover="alert(1)')
    expect_true(is.na(xml_attr(card, "onmouseover")))
    expect_equal(trimws(xml_text(description)), "Read <script>alert(1)</script> & more")
    expect_length(xml_find_all(description, ".//script"), 0)
  }
})

test_that("publication templates escape metadata in attributes and text", {
  for (listing in listings[c("pub_archive", "pub_scroll", "pub_selected")]) {
    title <- xml_find_first(listing, '//*[contains(@class, "publication-title") or contains(@class, "listing-title")]')
    authors <- xml_find_first(listing, '//*[contains(@class, "publication-authors")]')
    expect_equal(trimws(xml_text(title)), "A <b>listing</b> title")
    expect_length(xml_find_all(title, ".//b"), 0)
    expect_equal(trimws(xml_text(authors)), "Author <script>alert(1)</script>")
    expect_length(xml_find_all(authors, ".//script"), 0)
  }
  for (listing in listings[c("pub_archive", "pub_scroll")]) {
    card <- xml_find_first(listing, '//*[@data-pub-type]')
    expect_equal(xml_attr(card, "data-pub-type"), 'Review " onmouseover="alert(1)')
    expect_true(is.na(xml_attr(card, "onmouseover")))
    expect_equal(xml_attr(card, "data-categories"), 'Papers,Quote " onmouseover="alert(1)')
  }
})

test_that("Papers filters use the documented category", {
  for (listing in listings[c("grid", "scroll")]) {
    expect_length(xml_find_all(listing, '//button[@data-filter="papers"]'), 1)
  }
})

test_that("simple listing titles are escaped", {
  for (listing in listings[c("simple", "simple_2", "simple_3", "simple_4")]) {
    title <- xml_find_first(listing, '//*[contains(@class, "listing-simple-title")]')
    expect_equal(trimws(xml_text(title)), "A <b>listing</b> title")
    expect_length(xml_find_all(title, ".//b"), 0)
  }
})

test_that("simple listing layouts keep their original classes", {
  expect_length(xml_find_all(listings$simple, '//div[@class="listing-simple"]'), 1)
  expect_length(xml_find_all(listings$simple_2, '//div[@class="listing-simple-grid listing-simple-grid-2col"]'), 1)
  expect_length(xml_find_all(listings$simple_3, '//div[@class="listing-simple-grid listing-simple-grid-3col"]'), 1)
  expect_length(xml_find_all(listings$simple_4, '//div[@class="listing-simple-grid listing-simple-grid-4col"]'), 1)
  expect_length(xml_find_all(listings$simple_parameterized, '//div[@class="listing-simple-grid listing-simple-grid-3col"]'), 1)
})

test_that("the unfiltered grids have cards without filter buttons", {
  for (listing in listings[c("unfiltered", "legacy_unfiltered")]) {
    expect_length(xml_find_all(listing, '//article[contains(@class, "listing-card")]'), 1)
    expect_length(xml_find_all(listing, '//div[contains(@class, "listing-toolbar")]'), 0)
  }
})

test_that("grid variants render the same card content", {
  cards <- lapply(listings[c("grid", "unfiltered", "legacy_unfiltered")], function(listing) {
    xml_find_first(listing, '//article[contains(@class, "listing-card")]')
  })
  expect_equal(as.character(cards$grid), as.character(cards$unfiltered))
  expect_equal(as.character(cards$grid), as.character(cards$legacy_unfiltered))
})
