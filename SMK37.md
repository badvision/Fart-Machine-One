# Fart Machine One on the SMK-37 (beta)

FMO also builds for the SMK-37, a 37-key controller with the same chip as the FM-1. The FM-1 build
is unchanged; everything for the SMK-37 is behind `BOARD_SMK37`.

## Supported models

- **SMK-37 Pro**: the default build (package identity `SMK-37 Pro_900`), also for the Starrykey 37 Play.
- **SMK-37 Elite**: `MODEL=elite` (identity `SMK-37 Elite_900`).
- **MKE-P37**: `MODEL=mke` (identity `MKE-P37_900`).

All of them are the same hardware. Each build carries its model's name, so the stock updater still takes that
unit's stock package later: install the package for your model. The installers take a package only for exactly
the connected model (an Elite package is refused on a Pro, an FM-1 package on any SMK, an SMK package on an FM-1);
the unit's own stock package is the same model, so the way back to stock is always open.

## Controls

The FM-1's manual still applies; the SMK-37's controls map onto the FM-1's like this.

| SMK-37 | FMO |
| --- | --- |
| Keys F3..G5 (the middle 27) | the FM-1's 27 keys: one-shot samples, with velocity from the unit's factory curves |
| Keys C3..E3 and G#5..C6 (the outer 10) | play samples through the normal key path (the first ten sounds of the cycle), with velocity |
| 16 pads | the 16-step sequencer grid: a pad hit lands on its own step (record or trigger), the playhead pad lights bright, a recorded step lights dim; low steps on the bottom row |
| Faders 1..4 | the four dials, soft takeover: REVERB, DELAY, DELAY TIME, DELAY REPEATS |
| Pitch wheel | playback-rate bend, +-2 semitones, self-calibrating |
| Mod wheel | vibrato on playback rate |
| K1 | MASTER (volume), one detent a step |
| K2 / K3 / K4 | SELECT (tempo) / ALGORITHM / PRESETS (K3, K4 unused by FMO) |
| K5..K8 | KNOB 1..4: REVERB, DELAY, DELAY TIME, DELAY REPEATS |
| FX, SEQ, SEQ PLAY, SEQ REC | FX, SEQ, PLAY, REC |
| OCTAVE-, OCTAVE+ | OCT-, OCT+ (both held at power-on: hardware calibration; both held 5 s: update mode) |
| SCALE, CHORD, NOTE REPEAT, PARA, GLOBE, PATCH, BT | SEL, ENV, LFO, EDIT, GLO, HOME, SAVE (FMO does not use them) |
| KNOB BANK, FADER BANK, <, > | unused (FMO has no pages) |

The screen is FMO's own, unchanged. MIDI channel 1 notes 53..79 and the CCs work as on the FM-1.
The SMK-37 has no TRS MIDI IN (its PH8 pin is a key row), so MIDI clock in over TRS is gone; USB MIDI is
unchanged.

## Build

```sh
BOARD=smk37 sh build.sh                 # build/fart-machine-one-smk37.fwsc, identity SMK-37 Pro_900
BOARD=smk37 MODEL=elite sh build.sh     # build/fart-machine-one-smk37-elite.fwsc
BOARD=smk37 MODEL=mke sh build.sh       # build/fart-machine-one-smk37-mke.fwsc
sh build.sh                             # the FM-1 build, byte for byte as before: build it last, the
                                        # intermediates (build/omni.bin, build/loader/ota.bin) are shared
```

## Install

`tools/fm1_install.py` takes the SMK packages like the FM-1's (`--port` as usual); the web installer does
too. Before the first install, make a full flash backup (docs of the porting kit, fm1-to-smk37): start an
install of any custom SMK package, send the loader the soft key `F0 22 24 35 7D F7`, read the 1 MiB twice
with jl-uboot-tool and compare.

## The way back

Install the stock `.fwsc` for your model (M-Vave's M-UPGRADE, or the same installer): the port never writes
the flash head, the Bluetooth pairing, the factory calibration (USRTRIM) or the chip key, so the stock
firmware comes back with your calibration intact.

## Safety

The port writes only the app area, the update staging (0xBB000..0xBFFFF) and its own store window
(0x9D000..0xA0FFF plus the owner tag at 0xAF000, family `FRTMACH`). The first boot clears any store that is
not tagged FRTMACH. Nothing in the protected ranges is ever erased or programmed; the flash driver and the
package layout check it at compile time and at run time.