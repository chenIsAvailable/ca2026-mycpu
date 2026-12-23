T1 Q1: measurements

The stamp of both runs names the prediction: pred=T1.Q1@407d6999c3.

```
make verilator UART_DIVIDER=55
make sim UART_DIVIDER=55 ELF=../build/uart/sw/mycpu/rv32i/strings.elf
```

| UART_DIVIDER | head of the run | predicted | cycles | instret |
|---|---|---|---|---|
| 55 | f162c8deddae | 157374 | 135297 | 135297 |
| 30 | 8103a7cf0ef9 | 79074 | 84043 | 84043 |

SimCtrl console, for reference: 33624 cycles, 33624 instret.
