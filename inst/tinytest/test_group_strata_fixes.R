# Regression tests for two defects found 2026-12-18:
#
# 1. A logical grouping variable crashed in analyze_groups(): the
#    group-size table was indexed with the logical level vector, which
#    subsets by position rather than by name.
# 2. In stratified tables with totals = TRUE, Total-column percentages
#    were divided by the N of the whole dataset rather than the stratum.

library(zztable1)

cell_count <- function(x) as.integer(sub(" .*", "", trimws(x)))
cell_pct <- function(x) {
  as.numeric(sub(".*\\(([0-9.]+)%?\\).*", "\\1", trimws(x)))
}

set.seed(7L)
d <- data.frame(
  arm = sample(c(TRUE, FALSE), 40, replace = TRUE),
  grp = sample(c("A", "B"), 40, replace = TRUE),
  sex = factor(sample(c("F", "M"), 40, replace = TRUE)),
  site = factor(sample(c("s1", "s2"), 40, replace = TRUE,
    prob = c(0.6, 0.4))),
  age = rnorm(40, 50, 10)
)

## 1. Logical grouping variable.
bp_lgl <- table1(arm ~ sex + age, data = d)
expect_true(inherits(bp_lgl, "table1_blueprint"),
  info = "logical grouping variable builds a table")
df_lgl <- as.data.frame(bp_lgl)
lv_lgl <- trimws(df_lgl$Variable)
truth_lgl <- table(d$sex, d$arm)
n_lgl <- table(d$arm)
for (g in c("TRUE", "FALSE")) {
  expect_true(g %in% names(df_lgl),
    info = sprintf("logical group column '%s' present", g))
  for (s in c("F", "M")) {
    expect_equal(
      cell_count(df_lgl[[g]][lv_lgl == s]), as.integer(truth_lgl[s, g]),
      info = sprintf("logical group %s: count for sex = %s", g, s)
    )
    expect_equal(
      cell_pct(df_lgl[[g]][lv_lgl == s]),
      round(100 * truth_lgl[s, g] / n_lgl[[g]]),
      info = sprintf("logical group %s: percentage for sex = %s", g, s)
    )
  }
}
expect_identical(
  render_console(table1(arm ~ sex + age, data = d)),
  render_console(table1(arm ~ sex + age,
    data = transform(d, arm = as.character(arm)))),
  info = "logical group renders as the equivalent character group"
)

## 2. Stratified Total column uses the stratum N.
bp_str <- table1(grp ~ sex, data = d, strata = "site", totals = TRUE)
df_str <- as.data.frame(bp_str)
lv_str <- trimws(df_str$Variable)
stratum_start <- which(grepl("^Site:", lv_str))
expect_equal(length(stratum_start), 2L,
  info = "two stratum headers")
for (k in seq_along(stratum_start)) {
  st <- as.character(df_str$Variable[stratum_start[k]])
  st <- sub("^Site: ", "", trimws(st))
  rows <- seq(stratum_start[k], length.out = 4)
  sub_d <- d[d$site == st, ]
  st_truth <- table(sub_d$sex)
  for (s in c("F", "M")) {
    got <- df_str$Total[rows][lv_str[rows] == s]
    expect_equal(cell_count(got), as.integer(st_truth[[s]]),
      info = sprintf("stratum %s: total count for sex = %s", st, s))
    expect_equal(cell_pct(got),
      round(100 * st_truth[[s]] / nrow(sub_d)),
      info = sprintf("stratum %s: total percentage for sex = %s", st, s))
  }
  expect_equal(
    sum(cell_count(df_str$Total[rows][lv_str[rows] %in% c("F", "M")])),
    nrow(sub_d),
    info = sprintf("stratum %s: total counts sum to stratum N", st)
  )
}
