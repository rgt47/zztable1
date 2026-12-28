# Check That a Blueprint's Data Is Unchanged

A blueprint is a specification computed from one data frame: group
sizes, percentage denominators, factor levels, strata, and the
stratified cells are fixed at construction. Rendering it against other
data cannot give a correct table, whether or not the result cache is
emptied, so a data change is an error rather than a cache invalidation.

## Usage

``` r
validate_stat_cache(blueprint, data)
```

## Arguments

- blueprint:

  Table1Blueprint object

- data:

  Data frame about to be evaluated

## Value

TRUE, invisibly; otherwise an error

## Details

The comparison uses \`identical()\`, which returns at once when both
arguments are the same object (the usual case, so the check is
constant-time per cell) and otherwise compares values exactly. A
different object with equal values is accepted and becomes the stored
reference, so later checks are again constant-time.
