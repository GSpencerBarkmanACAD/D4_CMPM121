# builder for sound effects

from pathlib import Path
import math
import random
import struct
import wave

SFX = Path(__file__).resolve().parent.parent / "sfx"

rate = 40000

def make_sounds(name, pitch, duration):
    sounditout = int(rate * duration)
    bites = bytearray()
    for i in range(sounditout):
        ex = int(32767 * 0.5 * math.sin(2 * math.pi * pitch * (i / rate) ))
        bites.extend(struct.pack("<h", ex))
    with wave.open(str(SFX/f"{name}.wav"), mode='wb') as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(rate)
        wf.writeframes(bites)
    

def main():
    make_sounds("eat", 700, 0.12)
    make_sounds("die", 200, 0.4)
    make_sounds("ping", 400, 0.3)


if __name__ == "__main__":
    main()
