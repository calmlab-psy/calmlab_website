library(testthat)
library(xml2)

project_dir <- normalizePath(".", mustWork = TRUE)
fixture_dir <- file.path(tempdir(), "calmlab-shortcode-tests")
dir.create(fixture_dir)
dir.create(file.path(fixture_dir, "_extensions"))
dir.create(file.path(fixture_dir, "assets"))

extensions <- file.path(project_dir, "_extensions", c("page-header", "resource-buttons"))
if (!all(file.copy(extensions, file.path(fixture_dir, "_extensions"), recursive = TRUE))) {
  stop("Could not copy shortcode extensions into the temporary test directory.")
}
if (!file.copy(
  file.path(project_dir, "assets", "_download-buttons.qmd"),
  file.path(fixture_dir, "assets")
)) {
  stop("Could not copy the publication button include.")
}

render_fixture <- function(name, content) {
  input <- file.path(fixture_dir, paste0(name, ".qmd"))
  output <- file.path(fixture_dir, paste0(name, ".html"))
  writeLines(content, input, useBytes = TRUE)
  result <- system2("quarto", c("render", shQuote(input), "--to", "html"), stdout = TRUE, stderr = TRUE)
  if (!is.null(attr(result, "status"))) {
    stop(paste(result, collapse = "\n"))
  }
  read_html(output)
}

fixture <- render_fixture("shortcodes", c(
  "---",
  'title: "Example & More"',
  'pdf: "https://example.com/paper.pdf"',
  'data: "https://example.com/data"',
  'code: "https://example.com/code"',
  "---",
  "",
  "::: {#header-with-subtitle}",
  '{{< page-header "A helpful subtitle." >}}',
  ":::",
  "",
  "::: {#header-without-subtitle}",
  "{{< page-header >}}",
  ":::",
  "",
  "::: {#publication-buttons}",
  "{{< include assets/_download-buttons.qmd >}}",
  ":::",
  "",
  "::: {#task-buttons}",
  '{{< resource-buttons demo="https://example.com/demo?a=1&b=2" download="" layout="compact" >}}',
  ":::"
))

empty_fixture <- render_fixture("empty-resources", c(
  "---",
  'title: "No resources"',
  'pdf: ""',
  "data:",
  'code: ""',
  "---",
  "",
  "{{< resource-buttons >}}"
))

test_that("page headers use the title and optional subtitle", {
  title <- xml_find_first(fixture, '//*[@id="header-with-subtitle"]//*[contains(@class, "header-title")]')
  subtitle <- xml_find_first(fixture, '//*[@id="header-with-subtitle"]//*[contains(@class, "header-subtitle")]')
  no_subtitle <- xml_find_all(fixture, '//*[@id="header-without-subtitle"]//*[contains(@class, "header-subtitle")]')

  expect_equal(trimws(xml_text(title)), "Example & More")
  expect_equal(trimws(xml_text(subtitle)), "A helpful subtitle.")
  expect_length(no_subtitle, 0)
})

test_that("publication buttons preserve metadata links and attributes", {
  links <- xml_find_all(fixture, '//*[@id="publication-buttons"]//a[contains(@class, "download-btn")]')

  expect_equal(trimws(xml_text(links)), c("Download PDF", "Data", "Code"))
  expect_equal(xml_attr(links, "href"), c(
    "https://example.com/paper.pdf", "https://example.com/data", "https://example.com/code"
  ))
  expect_false(is.na(xml_attr(links[[1]], "download")))
  expect_equal(xml_attr(links[-1], "target"), c("_blank", "_blank"))
  expect_equal(xml_attr(links[-1], "rel"), c("noopener", "noopener"))
})

test_that("explicit task links override metadata and preserve placeholders", {
  group <- xml_find_first(fixture, '//*[@id="task-buttons"]//*[contains(@class, "download-buttons")]')
  links <- xml_find_all(group, './/a[contains(@class, "download-btn")]')

  expect_match(xml_attr(group, "class"), "download-buttons-compact")
  expect_equal(trimws(xml_text(links)), c("Demo", "Download"))
  expect_equal(xml_attr(links, "href"), c("https://example.com/demo?a=1&b=2", ""))
  expect_length(xml_find_all(group, "./p/a"), 2)
  expect_true(all(is.na(xml_attr(links, "target"))))
})

test_that("empty metadata does not produce resource buttons", {
  expect_length(xml_find_all(empty_fixture, '//a[contains(@class, "download-btn")]'), 0)
})
