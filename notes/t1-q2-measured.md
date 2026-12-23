T1 Q2: measurements

The stamp of the runs names the prediction: pred=T1.Q2@7a78d5ca19.

```
make verilator RAM_BYTES=65536
make sim RAM_BYTES=65536 ELF=../build/sw/mycpu/rv32i/quicksort.elf SIM_ARGS=+retire-log=q2.log
sim: halted: cause=5 (bad-address) pc=0x80000194 cycles=820 instret=819
make: *** [../sim/task.mk:184: sim] Error 69
```

| | Predicted | Measured |
|---|---|---|
| last instruction | sw ra, 12(sp) | sw s1, 20(sp) |
| address | 0x803FFFFC | 0x803FFFF4 |
| halt cause | 5 | 5 |
| exit code | 69 | 69 |

With LENGTH = 64K and 4K of stack in link.ld:

```
sorted=1 checksum=0xbbb77bac
cycles=31237 instret=31237
```
