-- ==
-- compiled input @ smvm_data/smvm_tst1.in
-- auto output
-- compiled input @ smvm_data/smvm_tst2.in
-- auto output
-- compiled input @ smvm_data/smvm_tst3.in
-- auto output
-- compiled input @ smvm_data/smvm_tst4.in
-- auto output
-- compiled input @ smvm_data/smvm_tst5.in
-- auto output
-- compiled input @ smvm_data/smvm_tst10.in
-- auto output
-- compiled input @ smvm_data/smvm_tst15.in
-- auto output
-- compiled input @ smvm_data/smvm_tst20.in
-- auto output

import "lib/github.com/diku-dk/segmented/segmented"

type~ csr 't = {row_off: []i64, col_idx: []i64, vals: []t}

let smvm ({row_off, col_idx, vals}: csr f32)
         (v: []f32) : []f32 =
  let rows =
    map (\i -> (i, row_off[i], row_off[i+1] - row_off[i]))
        (iota (length row_off - 1))

  let size row = row.2 + 1

  let get row i =
    if i == 0i64 then
      0f32
    else
      let j = row.1 + i - 1
      in vals[j] * v[col_idx[j]]

  in expand_reduce size get (+) 0f32 rows

entry main (row_off: []i64)
           (col_idx: []i64)
           (vals: []f32)
           (v: []f32) : []f32 =
  smvm {row_off, col_idx, vals} v
