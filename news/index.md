# Changelog

## zztable1 (development version)

### Breaking changes

- [`table1()`](https://rgt47.github.io/zztable1/reference/table1.md) now
  validates `layout` (one of “console”, “latex”, “html”),
  `continuous_test` (one of “ttest”, “anova”, “welch”, “kruskal”), and
  `categorical_test` (one of “fisher”, “chisq”) and stops with an
  informative error for any other value. Previously an unknown layout
  was accepted silently, and an unknown test name (for example
  `continuous_test = "wilcox"`) silently ran the t-test. Matching is
  exact; abbreviations are not expanded.

- Rendering a blueprint (`render_*()`,
  [`print()`](https://rdrr.io/r/base/print.html),
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html), or
  `evaluate_cell(..., blueprint = )`) whose stored data differs from the
  data it was built from is now an error. Previously the result cache
  was checked only against the number of rows, the number of columns,
  and the column names, so a same-shape data frame with different values
  was rendered from stale cached results. Emptying the cache would not
  have been enough: group sizes, percentage denominators, levels, and
  strata are fixed when the blueprint is built. The check costs nothing
  measurable when the data are unchanged. A copy of the data with equal
  values is accepted.

### Bug fixes

- Categorical counts and percentages were wrong whenever the data
  contained missing values. A row with a missing grouping variable was
  counted in every group, and a row with a missing categorical variable
  was counted under every level of that variable within its group, so
  level counts could exceed the group size. P-values were computed
  correctly, so the printed counts contradicted them. The error affected
  ordinary, collapsed-binary (`nejm`), totals, and stratified layouts.
  Rows with a missing grouping variable are now excluded once, at
  construction, with a message giving the number excluded, and an
  entirely missing grouping variable is an error. Tables built from data
  with no missing grouping or categorical values are unchanged.

- A logical (`TRUE`/`FALSE`) grouping variable caused
  [`table1()`](https://rgt47.github.io/zztable1/reference/table1.md) to
  fail with “‘names’ attribute \[2\] must be the same length as the
  vector \[1\]”. It now produces the same table as the equivalent
  character grouping variable.

- In stratified tables with `totals = TRUE`, Total-column percentages
  were divided by the size of the whole dataset rather than the stratum,
  so they summed to less than 100% within each stratum. They now use the
  stratum size.

- `footnotes$general` given as a list of strings, as in the package
  guide vignette, was silently dropped; only a character vector was
  used. Both forms are now accepted and give the same output.

- Footnote types other than `variables`, `columns`, and `general` (for
  example `cells`) were ignored without notice. They are still
  unsupported, but
  [`table1()`](https://rgt47.github.io/zztable1/reference/table1.md) now
  warns that they are ignored.

- [`knit_print.table1_blueprint()`](https://rgt47.github.io/zztable1/reference/knit_print.table1_blueprint.md)
  was exported but not registered as an S3 method, so since R 4.0.0
  `knitr` never dispatched to it and the automatic HTML/LaTeX output in
  R Markdown described in DESCRIPTION did not occur. The method is now
  registered for
  [`knitr::knit_print`](https://rdrr.io/pkg/knitr/man/knit_print.html)
  when `knitr` is loaded; `knitr` remains in Suggests. A blueprint
  auto-printed in a knitted document now renders as an HTML or LaTeX
  table instead of console text.

- [`list_custom_themes()`](https://rgt47.github.io/zztable1/reference/list_custom_themes.md)
  reported the built-in “simple” theme as a custom theme, and
  `unregister_theme("simple")` removed it. Both now take the built-in
  set from the theme definitions, so “simple” is treated as built-in.

- [`register_theme()`](https://rgt47.github.io/zztable1/reference/register_theme.md)
  and
  [`unregister_theme()`](https://rgt47.github.io/zztable1/reference/unregister_theme.md)
  failed on any installed copy of the package with “cannot change value
  of locked binding for ‘.theme_registry’”; they worked only under
  [`devtools::load_all()`](https://devtools.r-lib.org/reference/load_all.html).
  The theme registry now lives in a package-level environment whose
  contents are updated in place, and every reader
  ([`get_theme()`](https://rgt47.github.io/zztable1/reference/get_theme.md),
  [`list_available_themes()`](https://rgt47.github.io/zztable1/reference/list_available_themes.md),
  [`list_custom_themes()`](https://rgt47.github.io/zztable1/reference/list_custom_themes.md),
  and the theme check in
  [`table1()`](https://rgt47.github.io/zztable1/reference/table1.md))
  uses that store. A registered theme can now be selected with
  `table1(..., theme = "<name>")` without the “Unknown theme” warning
  and console fallback.

- [`create_custom_theme()`](https://rgt47.github.io/zztable1/reference/create_custom_theme.md)
  kept the base theme’s `theme_name`, so
  `register_theme(create_custom_theme("MyTheme", base_theme = "nejm"))`
  reported “Theme ‘nejm’ already registered” and registered nothing
  (with `overwrite = TRUE` it would have replaced the built-in theme).
  `theme_name` is now set to `name`. The generated `css_class` also
  lowercased the name after stripping non-lowercase characters, which
  turned “MyTheme” into “table1-yheme”; it is now “table1-mytheme”.

  A custom theme derived from `"nejm"` is registered under its own name,
  so the NEJM-specific formatting that is keyed on the theme name (for
  example, mean ± SD) does not carry over to it.

### Packaging

- The source tarball exceeded CRAN’s 5 MB limit (5.85 MB) because all 12
  vignettes used `html_document`, which embeds about 0.9 MB of Bootstrap
  and jQuery in every built HTML file. The vignettes now use
  [`rmarkdown::html_vignette`](https://pkgs.rstudio.com/rmarkdown/reference/html_vignette.html),
  which reduces the tarball to 2.28 MB and the installed `doc/`
  directory from 12.3 MB to 1.8 MB. No vignette content was removed. The
  floating table of contents and the ‘flatly’ Bootstrap theme are no
  longer applied; code folding is retained. `rmarkdown (>= 2.14)` is now
  required in Suggests, the first version whose `html_vignette()`
  supports `code_folding`.

## zztable1 0.7.0

### Breaking changes

- [`add_spanner()`](https://rgt47.github.io/zztable1/reference/add_spanner.md),
  [`add_spanner_delim()`](https://rgt47.github.io/zztable1/reference/add_spanner_delim.md),
  [`add_summary_rows()`](https://rgt47.github.io/zztable1/reference/add_summary_rows.md),
  and
  [`add_grand_summary_rows()`](https://rgt47.github.io/zztable1/reference/add_grand_summary_rows.md)
  no longer modify their input. They return a modified blueprint, which
  must be assigned:

  ``` r

  # before (0.6.0)
  add_spanner(bp, label = "Treatment", columns = 2:3)

  # now
  bp <- add_spanner(bp, label = "Treatment", columns = 2:3)
  ```

  Code written in the old style still runs without error, but the
  spanner or summary row is discarded. This brings every function that
  modifies a blueprint under the same value semantics as `[<-` (below),
  matching the convention of `gt` and `gtsummary`. The return value is
  now visible rather than invisible.

### Correctness fixes

- [`add_spanner_delim()`](https://rgt47.github.io/zztable1/reference/add_spanner_delim.md)
  lost its column relabeling. It renamed the grouped columns on a local
  copy of the blueprint and returned that copy invisibly, while its
  spanners were written to the shared store. Called in the documented
  in-place style, it added the spanners but left the original column
  names. Callers now assign the result, which carries both.

- **Editing a copy of a blueprint changed the original.** A blueprint
  keeps its cells, result cache, and spanner and summary stores in
  environments, and R does not copy environments on assignment. After
  `bp2 <- bp; bp2[i, j] <- cell`, both names showed the edit, and a
  function that edited a blueprint it was given altered the caller’s
  object. Because `metadata` is an ordinary list, adding or removing a
  cell through one name also left the other name’s `cell_count` out of
  step with its cells. `[<-.table1_blueprint` and the four functions
  above now give the blueprint being modified its own copies of those
  environments before writing (copy-on-write), carrying cached results
  over so that only the edited cell is recomputed.
  [`table1()`](https://rgt47.github.io/zztable1/reference/table1.md)
  disables the copy while it populates cells and enables it before
  returning, so construction cost is unchanged. An edit on a 450-cell
  blueprint costs about 0.19 ms with the copy against 0.012 ms without
  it (compiled package, mean of 500 edits).

- Two blueprints with identical content still compare unequal with
  [`identical()`](https://rdrr.io/r/base/identical.html) and
  [`all.equal()`](https://rdrr.io/r/base/all.equal.html), because
  environments are compared by identity. Compare rendered output
  instead.

## zztable1 0.6.0

### Correctness fixes

- **The result cache was never populated, so every render recomputed
  from the data.** Two independent faults disabled it. First,
  [`evaluate_computation_cell()`](https://rgt47.github.io/zztable1/reference/evaluate_computation_cell.md)
  gates both the cache read and the cache write on `cell$cache_key`, but
  no code ever assigned that field;
  [`create_stat_cache_key()`](https://rgt47.github.io/zztable1/reference/create_stat_cache_key.md)
  existed and was never called, and the cell constructors did not accept
  a key. The guard was therefore always false and
  [`get_cached()`](https://rgt47.github.io/zztable1/reference/get_cached.md)/[`set_cached()`](https://rgt47.github.io/zztable1/reference/set_cached.md)
  were unreachable. Second, the cell-level fallback stored its result
  with `cell$cached_result <- result`. A cell is a plain list, so that
  assignment mutated a local copy that was discarded when the function
  returned. Cells are now stamped with their position key as they enter
  the blueprint, in `[<-.table1_blueprint`, which covers every
  construction path; results are written once into the blueprint’s
  `stat_cache` environment, which persists because it is an environment.
  Re-rendering a blueprint of 60 computation cells at 200,000 rows now
  costs 0.06 s against 0.81 s for the first render, where previously
  every render cost the same.

- **Repeated renders of one blueprint could print different p-values.**
  Categorical comparisons fall back to
  `fisher.test(simulate.p.value = TRUE, B = 10000)` when the exact test
  fails, which draws on the RNG. Because nothing was cached, each render
  re-ran the simulation, so rendering the same table to console and then
  to LaTeX could report two different p-values for the same cell. With
  the cache repaired, a blueprint evaluates each cell once and every
  later render reproduces it. Note that two separately constructed
  blueprints over the same data can still differ in these p-values;
  seeding remains the user’s responsibility.

- **Cache invalidation.** Replacing or removing a cell now drops the
  result cached at that position, and a blueprint whose data is swapped
  for a frame of different shape clears the cache rather than serving
  values computed from the previous data.
  [`is_cached()`](https://rgt47.github.io/zztable1/reference/is_cached.md)
  now uses a hash lookup instead of scanning
  [`ls()`](https://rdrr.io/r/base/ls.html), which was linear in the
  number of cached entries and so quadratic over a full render.

- **`continuous_test = "ttest"` reported a single contrast when there
  were more than two groups.** The p-value was taken as
  `summary(fit)$coefficients[2, 4]`, which is the second group against
  the first and nothing else, carrying the pooled error term from all
  groups. The guard admitted any number of groups at or above two, so
  with three arms a variable whose overall F-test was 1e-16 appeared in
  the table as `p = 0.013`, because the difference sat in the third arm.
  That number went into the column a reader scans as the test of whether
  the variable differs across groups. With more than two groups the
  overall F is now used; it is the correct generalisation and reduces to
  the pooled t-test exactly when there are two groups, which is
  unchanged.

- **The chi-square guard tested observed counts rather than expected
  ones.** `all(tab >= 5)` checks the wrong quantity: the approximation
  is a condition on expected cell counts. A table with cells 6, 6, 6 and
  30 has every observed count at or above 5 while one expected count is
  3, so the chi-square branch was taken on a table where R itself warns
  that the approximation may be incorrect; it returned 0.054 against the
  exact test’s 0.049, on opposite sides of the conventional threshold.
  The guard now computes the expected counts and falls back to Fisher’s
  exact test when any is below 5, which is what the surrounding code
  already intended.

### Tests

- `test_basic.R` held a single `expect_true(TRUE)`. It now asserts what
  goes in the p-value column against the test it claims to be: that
  three groups give the overall F rather than the first contrast, that
  two groups still give the pooled t-test, and that the expected-count
  rule is what decides between chi-square and Fisher.
- Suite grows from 579 assertions to 585.

## zztable1 v0.5.0

- Initial public release.
