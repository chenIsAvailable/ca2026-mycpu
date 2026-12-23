T1 Q3: measurements

| LOOPS | perf: cycles | perf: instret | perf: cycles/loop | cycles = instret of the run |
|---|---|---|---|---|
| 800 | 391283 | 391282 | 489 | 423535 |
| 1100 | 537983 | 537982 | 489 | 570523 |

| | Predicted | Measured |
|---|---|---|
| perf cycles - instret | +1 | +1 for both |
| a = cycles per loop | (c1100 - c800) / 300 | 489 |
| b = cycles outside the loop | c800 - 800 a | 83 |
| records from the CYCLE read to the INSTRET read, start and end | 3 and 2 | 40 and 39 |
