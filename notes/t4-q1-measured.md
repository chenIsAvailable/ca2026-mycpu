T4 Q1: measurements

The stamp of the run names the prediction: pred=T4.Q1@92cfcd2aa9.

```
make bench-one I_WAIT=3 D_WAIT=1 VARIANT=EarlyBranch BENCH_OUT=../build/q1.csv
make sim I_WAIT=3 D_WAIT=1 VARIANT=EarlyBranch ELF=../build/sw/mycpu/rv32im_zicsr/dhrystone.elf SIM_ARGS=+retire-log=../build/logs/t4-q1.retire
```

Dhrystone, rv32im_zicsr, counter region of 243041 instructions:

| | no wait states | predicted | measured |
|---|---|---|---|
| cycles | 321582 | 548612 | 529108 |
| cycles per instruction | 1.323 | 2.26 | 2.177 |
| event 2, taken branches | 43509 | 43509 | 43509 |
| event 4, load-use stalls | 35000 | - | 35000 |
| event 5, flush bubbles | 43509 | - | 23009 |
| event 6, I-side wait | 0 | 130527 | 131527 |
| event 7, D-side wait | 0 | 96503 | 96503 |
| event 8, other | 32 | - | 28 |

From the retire log: 21500 taken branches follow directly after a memory
access. In runs of instructions without a memory access nearby, the
fifth instruction after a redirect waits one more cycle 500 times.
