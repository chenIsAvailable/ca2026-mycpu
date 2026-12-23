T3 Q2: measurements

The stamp of the runs with 24 names the prediction: pred=T3.Q2@ad520f29ad.

| irqtrap | TICK_DIVISOR=1 | predicted for 24 | TICK_DIVISOR=24 |
|---|---|---|---|
| cycles | 35528 | 293000 | 292161 |
| instret | 31550 | 220000 | 219200 |
| ticks: | 6 | unchanged | 6 |
| wfi: | 2 more ticks | unchanged | 2 more ticks |
| perf: ticks in the checksum | 6 of 8 | changes | 0 of 8 |

perf: 17028 cycles and 12846 instret with either divisor.
make cosim-programs TICK_DIVISOR=24: every program agrees.
