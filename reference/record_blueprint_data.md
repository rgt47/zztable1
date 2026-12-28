# Record the Data a Blueprint Was Built From

Stores a reference to the blueprint's data in the cache environment,
under the reserved name \`.data_fingerprint\`. A reference, not a copy:
R values are immutable, so the stored binding keeps the original data
and costs no memory beyond it. Called once, at the end of construction,
so that a data change made before the first render is also detected.

## Usage

``` r
record_blueprint_data(blueprint)
```

## Arguments

- blueprint:

  Table1Blueprint object

## Value

The blueprint, invisibly
