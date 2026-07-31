# Verified Project Lessons

Status: durable findings supported by successful Logic Pro playback.

This document records conclusions that have survived both structural validation
and live musical use. It is not a list of every experiment. Provisional ideas
remain in their arrangement fixtures until they are accepted by ear.

## Human playback is the final acceptance boundary

Schema validation proves that an artifact is structurally well formed. Renderer
audits prove counts, timing, range, traversal, and determinism. Neither proves
that an arrangement feels good.

An arrangement becomes `human_confirmed` only after the complete file plays in
Logic through its intended software instrument and its form, balance, register,
and ending are accepted by ear.

## Preserve the four-layer architecture

The following responsibilities remain separate:

1. The lead-sheet IR records what the chart says.
2. The performance plan selects tempo, traversal, choruses, turnarounds, and
   project coordinates.
3. Each arrangement describes one instrument's realization.
4. A renderer creates reproducible MIDI and an audit.

Musical fills, voicing choices, drum intensity, and generated bass approaches
belong in arrangements. They must not leak backward into the chart IR.

## A pickup is not an extra harmonic measure

Do You Know What It Means to Miss New Orleans contains a one-beat, melody-only
pickup before a 32-measure form.

The pickup is represented in the chart IR, placed by the performance plan, and
excluded from written and performed harmonic measure counts. In the verified
session it occupies bar 2, beat 4, immediately before the first harmonic measure
at bar 3.

## Use a two-bar pre-roll, not an assumed silent count-in

New sessions reserve two project bars before the first harmonic measure. The
performance plan calls this `count_in` for schema compatibility, but the musical
concept is a pre-roll whose realization may vary.

The preferred new-session realization is `rendered_drum_groove`:

- the drummer establishes time at bar 1;
- brush texture, hi-hat, and feathered kick continue through bar 2;
- the same head-in groove crosses bar 3 without restarting;
- piano and bass remain silent until bar 3;
- a melody pickup may occur inside bar 2;
- fills and phrase colors remain disabled during the pre-roll.

This proved more useful in practice than relying on Logic's metronome because it
communicates both tempo and musical feel before the entrance. Historical
fixtures retain their original metronome or silent pre-roll behavior so accepted
outputs remain reproducible.

## Arrangement versions should preserve accepted output

New behavior is additive and versioned. Brush arrangement v0.4 adds rendered
pre-roll support without altering the accepted v0.3 Street of Dreams MIDI.
Regression rendering confirmed that the v0.3 MIDI and audit remained
byte-identical.

The same rule applies to chart-specific piano overrides and earlier bass modes:
an accepted fixture remains reproducible while a later version explores new
behavior.

## Generic piano voicing has generalized

The generic root-inclusive voicing engine has now succeeded without
chart-specific overrides on Tain't Nobody's Biz-ness If I Do, Street of Dreams,
and Do You Know What It Means to Miss New Orleans. Georgia remains the
chart-specific byte-regression fixture.

The New Orleans test added meaningful pressure:

- `G7#5` retained its printed alteration;
- `D#dim7` connected chromatically without special handling;
- the bridge moved through A-flat and G-major regions;
- the final `C6` resolved cleanly;
- a 62/74/66 three-chorus velocity arc felt musical at 96 BPM.

Sustained deterministic voicings can remain effective when bass and drums
provide motion. Rhythmic piano complexity is therefore an optional future
layer, not a prerequisite for a useful trio session.

## Bass expressiveness can scale through arrangement data

Bass v0.3 uses one small vocabulary item: a quarter-note chromatic approach from
below on beat 4. Street of Dreams proved the vocabulary. New Orleans proved that
the same renderer can become substantially more expressive by declaring more
transition windows in the arrangement.

The accepted New Orleans bass line contains:

- authoritative roots at every chord event;
- generated fifths on beat 3 of eligible one-chord measures;
- 39 declared phrase approaches;
- no continuous walking;
- no notes during pre-roll;
- a voice-led MIDI 33-47 range;
- a grounded final C2.

The renderer audit exposed an initially valid but musically less grounded final
C3. Tightening the arrangement's preferred upper register to MIDI 47 selected
C2 without hard-coding a chart-specific note. Audits are therefore useful not
only for correctness but for identifying musical policy decisions.

## A three-chorus arc is a useful default

For 32-measure standards, the current successful practice shape is:

1. restrained head-in;
2. stronger practice chorus;
3. warm head-out with a clean final ending.

Optional turnarounds are used after the first two choruses and omitted after the
third. Piano, bass, and drums express the same arc independently through their
own arrangement settings.

## Independent MIDI tracks remain practical

Separate piano, bass, and drum MIDI files have proved easy to import into Logic,
route to software instruments, audition independently, and rebalance. The user
currently assigns:

- an acoustic-piano patch to `Piano Comping`;
- an upright or acoustic-bass patch to `Bass Phrase Transitions`;
- Drum Kit Designer's Speakeasy patch to `Brush Drums`.

A combined-session exporter may become useful later, but independent tracks
remain a successful and debuggable delivery format.
