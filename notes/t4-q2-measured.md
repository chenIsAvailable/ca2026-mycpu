T4 Q2 measured

Program: software/programs/addrstore, 100 iterations.
The sums are the `idle` lines inside the loop, from +retire-log.

| Variant | Stall before sw | Flush after bnez | Sum | Predicted | cycles of the run |
|---|---|---|---|---|---|
| Stall | 200 (2 x 100) | 198 (2 x 99) | 398 | 398 | 1378 |
| Forward | 0 | 198 (2 x 99) | 198 | 198 | 1074 |
| EarlyBranch | 0 | 99 (1 x 99) | 99 | 99 | 917 |

All three agree with the prediction.
