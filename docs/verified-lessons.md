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

## Correct beat-level harmony once, then propagate it everywhere

Moonlight Serenade exposed a barline-alignment error in the initial human read.
The corrected measures contain Gm-Gdim-Gm on beats 1-2-4, followed by C9-C7#5
on beats 1-3. Once corrected in the lead-sheet IR, piano and bass inherited the
right timing without chart-specific fixes in either renderer.

This confirms the practical value of the intermediate boundary: source-reading
corrections belong in one authoritative representation. Downstream arrangements
must reference that representation rather than maintaining independent chord
grids that can drift out of alignment.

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
Do You Know What It Means to Miss New Orleans, Moonlight Serenade, and the
Georgia Trio Edition. Georgia's original override-based arrangement remains the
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

Moonlight added major ninths, thirteenths, diminished triads, dominant
suspensions, a minor-sixth slash chord, and a combined `7b9#5` quality. The
five-tone altered dominant was preserved without dropping a printed alteration,
and regression renders left all earlier piano fixtures byte-identical.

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

Moonlight confirmed a second reusable bass rule: generated movement must yield
to printed harmonic rhythm. Its Gm-Gdim-Gm measures already change on beat 4,
so the arrangement adds no competing approach note there. The accepted line
still gains 48 phrase approaches elsewhere while preserving every authoritative
onset and remaining monophonic.

Georgia confirmed the same priority in a different setting. Its printed
D-C-sharp-C slash-bass descent remained authoritative, while phrase approaches
were added only at other structural arrivals. The separately rendered generic
piano, v0.3 bass, and v0.4 brushes all worked together at 68 BPM without
changing the accepted legacy piano fixture.

## A three-chorus arc is a useful default

The current successful practice shape is:

1. restrained head-in;
2. stronger practice chorus;
3. warm head-out with a clean final ending.

Optional turnarounds are used after the first two choruses and omitted after the
third. Piano, bass, and drums express the same arc independently through their
own arrangement settings.

Moonlight demonstrates that this model is independent of a 32-bar form. Its
44-measure A1-A2-B-A3 traversal scales to three choruses and 134 project bars
without changing pre-roll, pickup, marker, turnaround, or ending semantics.

Nightingale extends the same result to an asymmetric 38-measure 10-10-8-10
form. Three complete traversals, a half-beat pickup, and a two-bar rendered
lead-in remained aligned across independent piano, bass, and drum files.

## Chord-quality slashes must remain distinct from slash basses

The printed `Eb6/9` in Nightingale means an E-flat major-sixth chord with an
added upper ninth; the slash is part of the chord quality, not an inversion.
The IR therefore preserves `Eb6/9` as `source_symbol` while normalizing the
machine-facing form to `Eb6add9`. This lets bass renderers continue to give
true slash basses precedence without mistaking the numeral `9` for a bass note.

## Sustained harmony and final placement are semantic

Nightingale's final E-flat harmony begins in bar 115 and continues through bar
116 without a new printed attack. The IR represents the final measure as an
explicit continuation so every performed measure remains machine-addressable,
while piano and bass arrangements suppress the redundant retrigger and sustain
their bar-115 notes.

The drum ending follows the same musical event: its final accent lands on the
bar-115 harmonic onset, not mechanically on the last notated measure. Ending
logic should therefore target a final harmonic onset when one is available.

## Bass simplicity is an arrangement style, not a regression

Teacher feedback favored a quieter line built predominantly from roots on
beats 1 and 3. Bass v0.4 encodes that choice as `two_feel_root_root`: every
printed harmonic onset receives its root or authoritative slash bass, eligible
one-chord measures add a beat-3 root, and automatic fifths, approaches, and
walking are disabled.

Nightingale's accepted realization uses a 56/62/56 velocity arc and contains
225 authoritative roots plus only three generated beat-3 roots, with no fifths
or approaches. The complete trio playthrough confirmed that a simpler bass can
provide a stronger foundation while piano and drums carry more arrangement
color. The expressive v0.3 phrase-transition model remains available for songs
that benefit from greater bass motion.

## Generic voicing vocabulary can expand without chart overrides

Nightingale added `6add9` and `9sus4` to the generic piano engine. The accepted
render required no chart-specific voicing override, and regression renders of
earlier accepted fixtures remained byte-identical. New chord vocabulary should
continue to enter through generic quality semantics whenever possible.

## Behavioral instrument models generalize across charts

Moonlight required new phrase decisions but no new bass or drum renderer
version. The accepted bass v0.3 and brush v0.4 behaviors were reused through
chart-specific arrangement data: transition windows, phrase colors, segment
dynamics, and ending policies.

This is the desired extension path. A new chart should first attempt to express
its musical differences as arrangement data. Renderer code should change only
when the required musical vocabulary cannot be represented by an accepted
contract.

## Independent MIDI tracks remain practical

Separate piano, bass, and drum MIDI files have proved easy to import into Logic,
route to software instruments, audition independently, and rebalance. The user
currently assigns:

- an acoustic-piano patch to `Piano Comping`;
- an upright or acoustic-bass patch to `Bass Phrase Transitions`;
- Drum Kit Designer's Speakeasy patch to `Brush Drums`.

A combined-session exporter may become useful later, but independent tracks
remain a successful and debuggable delivery format.
