# Regression tests for categorical counts in the presence of missing
# values (defect reported 2026-12-18).
#
# Cells were selected with data[cond, ], where cond is NA whenever the
# grouping variable or the covariate is NA. A data-frame row index of NA
# returns a row, so nrow() counted it: rows with a missing group were
# added to every group, and rows with a missing covariate were added to
# every level within their group. Counts and percentages were inflated
# while p-values (computed with table(), which drops NA) were not, so the
# rendered table contradicted itself.
#
# Convention under test: rows with a missing group are excluded from the
# table, with a message; within a group, the percentage denominator is
# the group N, including rows where the covariate is missing.

library(zztable1)

make_na_data <- function() {
  set.seed(1L)
  d <- data.frame(
    group = factor(rep(c("A", "B"), length.out = 40)),
    age = rnorm(40, 50, 10),
    sex = factor(sample(c("F", "M"), 40, replace = TRUE)),
    site = factor(rep(c("S1", "S2"), each = 20))
  )
  d$group[1:3] <- NA
  d$sex[c(4, 6, 9)] <- NA
  d
}

cell_count <- function(x) as.integer(sub(" .*", "", trimws(x)))
cell_pct <- function(x) {
  as.numeric(sub(".*\\(([0-9.]+)%?\\).*", "\\1", trimws(x)))
}

d <- make_na_data()
cc <- d[!is.na(d$group), ]
truth <- table(cc$sex, cc$group)
group_n <- table(cc$group)

## 1. Rows with a missing group are excluded, and the user is told.
expect_message(
  table1(group ~ sex, data = d),
  "3 rows",
  info = "excluding rows with a missing group must be reported"
)
expect_silent(
  table1(group ~ sex, data = cc),
  info = "no message when the grouping variable has no missing values"
)

bp <- suppressMessages(table1(group ~ sex, data = d, totals = TRUE))
df <- as.data.frame(bp)
lv <- trimws(df$Variable)

## 2. Level counts equal table() on rows with a known group.
for (g in c("A", "B")) {
  for (s in c("F", "M")) {
    expect_equal(
      cell_count(df[[g]][lv == s]), as.integer(truth[s, g]),
      info = sprintf("count for sex = %s in group %s", s, g)
    )
    expect_equal(
      cell_pct(df[[g]][lv == s]),
      round(100 * truth[s, g] / group_n[[g]]),
      info = sprintf("percentage for sex = %s in group %s", s, g)
    )
  }
}

## 3. Totals column counts every row with a known group exactly once.
for (s in c("F", "M")) {
  expect_equal(
    cell_count(df$Total[lv == s]), as.integer(sum(truth[s, ])),
    info = sprintf("total count for sex = %s", s)
  )
}

## 4. Level counts within a group never exceed the group N.
for (g in c("A", "B")) {
  expect_true(
    sum(cell_count(df[[g]][lv %in% c("F", "M")])) <= group_n[[g]],
    info = sprintf("level counts in group %s must not exceed its N", g)
  )
}

## 5. Collapsed binary rows (nejm theme) use the same counts.
bp_nejm <- suppressMessages(
  table1(group ~ sex, data = d, theme = "nejm", totals = TRUE)
)
df_nejm <- as.data.frame(bp_nejm)
for (g in c("A", "B")) {
  expect_equal(
    cell_count(df_nejm[[g]][1]), as.integer(truth["M", g]),
    info = sprintf("collapsed binary count in group %s", g)
  )
  expect_equal(
    cell_pct(df_nejm[[g]][1]),
    round(100 * truth["M", g] / group_n[[g]], 1),
    info = sprintf("collapsed binary percentage in group %s", g)
  )
}
expect_equal(
  cell_count(df_nejm$Total[1]), as.integer(sum(truth["M", ])),
  info = "collapsed binary total count"
)

## 6. Stratified tables use the same counts within each stratum.
bp_str <- suppressMessages(table1(group ~ sex | site, data = d))
df_str <- as.data.frame(bp_str)
lv_str <- trimws(df_str$Variable)
stratum_start <- which(grepl("^Site:", lv_str))
for (k in seq_along(stratum_start)) {
  st <- levels(d$site)[k]
  rows <- seq(stratum_start[k], length.out = 4)
  sub_cc <- cc[cc$site == st, ]
  st_truth <- table(sub_cc$sex, sub_cc$group)
  for (g in c("A", "B")) {
    for (s in c("F", "M")) {
      got <- df_str[[g]][rows][lv_str[rows] == s]
      expect_equal(
        cell_count(got), as.integer(st_truth[s, g]),
        info = sprintf("stratum %s: count for sex = %s in group %s",
          st, s, g)
      )
    }
  }
}

## 7. A table with missing groups renders exactly as the same table
## built from the complete cases.
expect_identical(
  render_console(suppressMessages(table1(group ~ age + sex, data = d))),
  render_console(table1(group ~ age + sex, data = cc)),
  info = "missing-group rows must have no effect beyond their exclusion"
)

## 7b. The same holds for every layout, which also covers percentages
## in the totals and stratified paths.
layouts <- list(
  totals = function(x) table1(group ~ age + sex, data = x, totals = TRUE),
  nejm = function(x) table1(group ~ age + sex, data = x, theme = "nejm",
    totals = TRUE),
  stratified = function(x) table1(group ~ age + sex | site, data = x),
  stratified_totals = function(x) table1(group ~ age + sex | site,
    data = x, totals = TRUE)
)
for (nm in names(layouts)) {
  expect_identical(
    render_console(suppressMessages(layouts[[nm]](d))),
    render_console(layouts[[nm]](cc)),
    info = sprintf("layout '%s': missing-group rows only excluded", nm)
  )
}
## 8. A character grouping variable behaves like a factor.
d_chr <- d
d_chr$group <- as.character(d_chr$group)
df_chr <- as.data.frame(suppressMessages(table1(group ~ sex, data = d_chr)))
lv_chr <- trimws(df_chr$Variable)
expect_equal(
  cell_count(df_chr$A[lv_chr == "F"]), as.integer(truth["F", "A"]),
  info = "character grouping variable: count for sex = F in group A"
)

## 9. A grouping variable with no non-missing values is an error.
d_all_na <- d
d_all_na$group <- factor(NA, levels = c("A", "B"))
expect_error(
  suppressWarnings(table1(group ~ sex, data = d_all_na)),
  "missing",
  info = "an entirely missing grouping variable must be rejected"
)
