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

type~ csr 't = {row_off: []i64, col_idx: []i64, vals: []t}

let smvm ({row_off, col_idx, vals}: csr f32)
         (v: []f32) : []f32 =
  map (\i ->
    let start = row_off[i]
    let end = row_off[i+1]
    let diff = end - start
    in reduce (+) 0f32
         (map (\j -> vals[j+start] * v[col_idx[j+start]])
              (iota diff)))
    (iota (length row_off - 1))

entry main (row_off: []i64)
           (col_idx: []i64)
           (vals: []f32)
           (v: []f32) : []f32 =
  smvm {row_off, col_idx, vals} v
