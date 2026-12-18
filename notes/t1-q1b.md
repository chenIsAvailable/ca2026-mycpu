T1 Q1: second divider

* Divider: 30
* Predicted cycles: 79,074
* Predicted instret: 79,074
* Unchanged: SimCtrl work (33,624 cycles), 234 characters, 9-byte buffer.
* Changed: UART transmit time = 10 × 30 = 300 cycles per character.
* Polling wait: 300 − 98 = 202 cycles per character.
* Extra wait: 225 × 202 cycles.
* Total: 33,624 + 225 × 202 = 79,074 cycles.
* Assumption: Formatting overlap stays at 98 cycles.
