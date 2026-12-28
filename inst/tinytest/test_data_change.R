# Regression tests for rendering a blueprint whose data was replaced
# (defect reported 2026-12-18).
#
# The cache was validated against a fingerprint of nrow, ncol, and
# column names only, so a same-shape frame with different values was
# rendered from stale cached results. Emptying the cache does not help:
# group sizes, percentage denominators, factor levels, strata, and the
# stratified cells are fixed at construction. A data change is
# therefore an error, at every render entry point and whether it occurs
# before or after the first render.

library(zztable1)

mk <- function(seed, n = 60) {
  set.seed(seed)
  data.frame(
    group = factor(sample(c("A", "B"), n, TRUE)),
    age = rnorm(n, 50, 10),
    sex = factor(sample(c("F", "M"), n, TRUE)),
    site = factor(sample(c("s1", "s2"), n, TRUE))
  )
}
d1 <- mk(1)
d2 <- mk(2)
msg <- "Call table1\\(\\) again"

layouts <- list(
  plain = function(d) table1(group ~ age + sex, data = d),
  totals = function(d) table1(group ~ age + sex, data = d, totals = TRUE),
  nejm = function(d) table1(group ~ age + sex, data = d, theme = "nejm",
    totals = TRUE),
  stratified = function(d) table1(group ~ age + sex, data = d,
    strata = "site", totals = TRUE),
  stratified_bare = function(d) table1(group ~ age + sex, data = d,
    strata = "site", pvalue = FALSE)
)

for (nm in names(layouts)) {
  ## Swap after the first render.
  bp <- layouts[[nm]](d1)
  invisible(render_console(bp))
  bp$metadata$data <- d2
  expect_error(render_console(bp), msg,
    info = sprintf("%s: swap after first render is refused", nm))

  ## Swap before any render.
  bp <- layouts[[nm]](d1)
  bp$metadata$data <- d2
  expect_error(render_console(bp), msg,
    info = sprintf("%s: swap before first render is refused", nm))
  expect_error(as.data.frame(bp), msg,
    info = sprintf("%s: as.data.frame() also refuses", nm))
}

## Same shape, values shifted: the case the old fingerprint missed.
bp <- table1(group ~ age + sex, data = d1)
invisible(render_console(bp))
shifted <- d1
shifted$age <- shifted$age + 100
bp$metadata$data <- shifted
expect_error(render_console(bp), msg,
  info = "same-shape frame with different values is refused")

## Unchanged data: repeated renders work and are served from the cache.
bp <- table1(group ~ age + sex, data = d1, totals = TRUE)
first <- render_console(bp)
expect_identical(render_console(bp), first,
  info = "repeated render of unchanged data")
key <- setdiff(ls(bp$metadata$stat_cache, all.names = TRUE),
  ".data_fingerprint")[1]
bp$metadata$stat_cache[[key]] <- "SENTINEL"
expect_true(any(grepl("SENTINEL", render_console(bp), fixed = TRUE)),
  info = "unchanged data still reads from the cache")

## A different object with equal values is accepted.
bp <- table1(group ~ age + sex, data = d1)
bp$metadata$data <- mk(1)
expect_identical(render_console(bp),
  render_console(table1(group ~ age + sex, data = d1)),
  info = "an equal copy of the data is not a change")

## Direct cell evaluation against other data with the blueprint is
## refused; against the blueprint's own data it works.
bp <- table1(group ~ age + sex, data = d1)
cells <- mget(ls(bp$cells), envir = bp$cells)
comp <- Filter(function(z) inherits(z, "cell_computation"), cells)[[1]]
expect_error(evaluate_cell(comp, d2, blueprint = bp), msg,
  info = "evaluate_cell() with other data and a blueprint is refused")
expect_silent(evaluate_cell(comp, bp$metadata$data, blueprint = bp))

## Copies made by copy-on-write keep the record.
bp <- table1(group ~ age + sex, data = d1)
bp_copy <- bp
bp_copy[1, 1] <- Cell(type = "content", content = "edited")
bp_copy$metadata$data <- d2
expect_error(render_console(bp_copy), msg,
  info = "a copy-on-write copy still detects a data change")
expect_true(is.character(render_console(bp)),
  info = "the original blueprint is unaffected")
