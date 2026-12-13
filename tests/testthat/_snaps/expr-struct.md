# struct$rename_fields

    Code
      df$select(pl$col("struct_col")$struct$field("aaa"))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! not found: "aaa" not found
      
      This error occurred in the following expression:
      	col("struct_col").struct.field()

# struct$json_encode

    Code
      df$with_columns(encoded = pl$col("a")$struct$json_encode())
    Output
      shape: (2, 2)
      ┌──────────────────────────┬────────────────────────────────┐
      │ a                        ┆ encoded                        │
      │ ---                      ┆ ---                            │
      │ struct[2]                ┆ str                            │
      ╞══════════════════════════╪════════════════════════════════╡
      │ {[1.0, 2.0],[45.0]}      ┆ {"a":[1.0,2.0],"b":[45.0]}     │
      │ {[9.0, 1.0, 3.0],[null]} ┆ {"a":[9.0,1.0,3.0],"b":[null]} │
      └──────────────────────────┴────────────────────────────────┘

# strict cast to Struct requires the same field names in the same order

    Code
      df$select(pl$col("s")$cast(pl$Struct(b = pl$String, a = pl$Int64)))
    Condition
      Error in `df$select()`:
      ! Evaluation failed in `$select()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! cast from `struct[2]` to `struct[2]` failed in column 's': structs field name mismatch: a vs b
      
      A strict cast requires the output struct to have the same field names as the input, in the same order.
      Use `strict=False` to match fields by name: output fields missing from the input become null, and extra input fields are dropped.
      
      This error occurred in the following expression:
      	col("s").strict_cast(Struct({'b': String, 'a': Int64}))

---

    Code
      df$cast(s = pl$Struct(a = pl$Int64, b = pl$String, c = pl$Int8))
    Condition
      Error in `df$cast()`:
      ! Evaluation failed in `$cast()`.
      Caused by error:
      ! Evaluation failed in `$collect()`.
      Caused by error:
      ! cast from `struct[2]` to `struct[3]` failed in column 's': structs do not have the same number of fields: 2 vs 3
      
      A strict cast requires the output struct to have the same field names as the input, in the same order.
      Use `strict=False` to match fields by name: output fields missing from the input become null, and extra input fields are dropped.
      
      This error occurred in the following expression:
      	col("s").strict_cast(Struct({'a': Int64, 'b': String, 'c': Int8}))

