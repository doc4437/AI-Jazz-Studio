# Drum-Map Calibration

Status: Speakeasy brush profile human-confirmed.

## Purpose

Drum MIDI is instrument-specific. AI Jazz Studio therefore separates semantic
drum voices such as `brush_circle`, `brush_tap`, and `hi_hat_pedal` from the MIDI
notes used by a particular Logic instrument patch.

The first target profile is Logic Pro Drum Kit Designer's `Speakeasy` patch with
GM input mapping. Logic visibly exposes dedicated brush sweeps, circles, accents,
strokes, mutes, and ordinary kit pieces for this patch.

## Calibration artifact

`midi/logic-speakeasy-brushes-calibration.mid` scans MIDI notes 14-55 on channel
1. It reserves one silent bar, then holds each note for nearly one complete bar
at 68 BPM. Every test bar has a marker containing the MIDI note number and Logic
note name.

The full-bar duration is intentional: ordinary drum hits remain one-shots, while
duration-sensitive brush circles have time to reveal their looping,
tempo-synchronized behavior.

## Logic workflow

1. Create or select a software-instrument track using Drum Kit Designer.
2. Load the `Speakeasy` patch.
3. Open Drum Kit Designer's extended parameters and choose GM input mapping.
4. Import the calibration MIDI and move `Speakeasy Note Scan` onto that track if
   Logic initially creates an external MIDI track.
5. Play from bar 1. Bar 1 is silent; one candidate note begins in every later
   bar.
6. Use the marker name and Piano Roll label to record each useful articulation.
7. Pay special attention to circles, sweeps, accents, pedal hi-hat, soft kick,
   ride, and crash or suspended-cymbal color.

## Promotion boundary

The provisional profile becomes human-confirmed only after the preferred
semantic voices have exact MIDI-note assignments and their duration behavior is
auditioned. A song-level drum arrangement must reference a confirmed drum-map
profile rather than embedding unexplained MIDI numbers.

The current `analysis/logic-speakeasy-brushes.drum-map.yaml` profile has crossed
that boundary. Its circle textures, pedal and closed hi-hats, foot splash, kick,
and rimshot mappings have all been exercised in complete Street of Dreams and
Do You Know What It Means to Miss New Orleans sessions.
