import "lib/github.com/diku-dk/cpprandom/random"
import "lib/github.com/diku-dk/sorts/merge_sort"

module RNG = xorshift128plus
module RD = uniform_real_distribution f32 RNG
type rng = RNG.rng

let genrow (n: i64) (d: i64) (rng: rng) : [d]i64 =
  let rngs = RNG.split_rng n rng
  let (_, vals) = unzip <| map (RD.rand (0f32, 1f32)) rngs
  let vals_idx = zip vals (iota n)
  let sorted = merge_sort_by_key (.0) (<=) vals_idx
  let idxs = (map (.1) sorted)[:d]
  in merge_sort (<=) idxs

entry generate (seed: i32)
               (rows: i64)
               (cols: i64)
               (pct: i32)
  : ([]i64, []i64, []f32, []f32) =
  let rng = RNG.rng_from_seed [seed]
  -- vector
  let rngs = RNG.split_rng cols rng
  let (rngs, vector) = unzip <| map (RD.rand (0f32, 1f32)) rngs
  let rng = RNG.join_rng rngs
  -- 100x100 10% sparse => 1000 elements => 10 elements per row.
  let elems_total = rows * cols * i64.i32 pct / 100
  let elems_row = elems_total / rows
  let row_off = map (\i -> i * elems_row) (iota (rows + 1))
  -- values
  let rngs = RNG.split_rng row_off[length row_off - 1] rng
  let (rngs, vals) = unzip <| map (RD.rand (0f32, 1f32)) rngs
  let rng = RNG.join_rng rngs
  -- column indices
  let rngs = RNG.split_rng rows rng
  let col_idx =
    map (genrow cols elems_row) rngs
    |> flatten

  in (row_off, col_idx, vals, vector)
