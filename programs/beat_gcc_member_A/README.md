# Beat GCC: popcount32 (Member A: Marwan Aboelnour)

x & (x - 1) removes the lowest 1 bit so the loop runs once per 1 bit.
GCC's loop runs once per bit position.

Size: GCC 22 bytes, mine 16 bytes
Instructions run (10 inputs): GCC 1044, mine 495

Mine uses fewer instructions for every input. Same output and trace on our simulator and refiss v1.1.

## Run

make
./iss programs/beat_gcc_member_A/popcount32.dump

The program measures both functions with INSTRET (svc #0x30).
