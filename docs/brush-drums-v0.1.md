# Brush Drums Arrangement v0.1

Status: human-confirmed layered ballad baseline through v0.4.

## Purpose

V0.1 tests whether a calibrated Logic Drum Kit Designer brush articulation can
provide stable time across a complete practice session without simulating a
fully improvising drummer.

## Inputs

- one human-confirmed performance plan;
- one human-confirmed drum-map profile;
- one reviewed brush-drums arrangement;
- no melody data and no audio analysis.

## Texture

- Hold one `snare_half_note_circles` MIDI event through each complete chorus.
- Release it 1/64 note before the next chorus and restart at the chorus boundary.
- Use Logic's synchronized, duration-sensitive Speakeasy circle behavior rather
  than synthesizing brush texture from repeated hits.

## Timekeeping

- Trigger `hi_hat_foot_close_gm` on beats 2 and 4 of every musical measure.
- Use short 1/32-note MIDI durations.
- Keep head-in and head-out soft; raise the practice chorus modestly.

## Explicit omissions

V0.1 emits no kick, fills, rimshots, foot splashes, closed-hi-hat detail, ride,
crashes, swing displacement, or humanization. These are musical colors for later
versions, not requirements for validating the brush foundation.

## V0.1 acceptance criteria

- No notes during reserved count-in bars.
- Exactly one held circle per performance segment.
- Pedal hi-hat occurs only on beats 2 and 4.
- Circle and hi-hat use mappings from the named confirmed profile.
- Segment boundaries restart the circle cleanly.
- The final circle releases before the MIDI file ends.
- Tempo, meter, markers, and session length match the performance plan.
- Identical inputs produce byte-identical MIDI.

## V0.2 expanded arrangement

V0.2 treats the three choruses as an arc rather than repeating one safe texture:

- head-in and head-out retain smooth half-note circles;
- the practice chorus moves to more active quarter-note circles;
- a very soft kick feathers beats 1 and 3;
- pedal hi-hat continues on beats 2 and 4;
- selected phrase boundaries receive distinct colors: swung closed-hi-hat
  pickups, foot splashes, or sparse rimshots;
- hi-hat pickups and splashes replace the routine beat-4 pedal closure on their
  phrase bars rather than stacking contradictory hi-hat actions;
- a continuing second ending may receive a transition color, while the final
  ending does not;
- the final bar receives one restrained rimshot accent.

Ride, crashes, random fills, and timing humanization remain deferred. The aim is
a shaped ballad performance, not maximal drum activity.

## V0.3 stronger performance

V0.3 is an intentional upper-bound experiment before selecting a baseline. It
retains the phrase-aware v0.2 design while giving the practice chorus a complete
swung closed-hi-hat time pattern and feathering the kick on all four beats. The
outer choruses retain more spacious kick placement, but the head-out keeps the
more active quarter-note circle texture.

Important phrase boundaries may combine a rimshot with a swung pickup, and the
final rimshot is more assertive. Hi-hat splashes still replace conflicting hat
events, the final ending still receives no turnaround fill, and ride, crashes,
randomization, and timing humanization remain deferred.

The full v0.3 arrangement subsequently played with the accepted piano and bass
tracks in Logic and was strongly preferred over both earlier drum versions. Its
dynamic arc, swung practice-chorus time, feathered kick, varied phrase colors,
stronger pickups, and final accent are human-confirmed. V0.3 is the recommended
starting baseline for future ballad brush arrangements.

The baseline is behavioral rather than a demand to copy Street of Dreams bar for
bar. New arrangements should preserve the layered model—calibrated texture,
segment-shaped timekeeping, dynamic arc, and explicitly selected phrase colors—
while declaring phrase boundaries against their own confirmed source measures.

## V0.4 rendered pre-roll

V0.4 preserves the accepted v0.3 musical behavior and adds a played two-bar
count-in. The first segment's brush texture begins at project bar 1, selected
timekeeping and kick events sound throughout the pre-roll, and the groove
continues across the first harmonic downbeat without restarting.

This is now the preferred default for new practice sessions:

- two project bars remain reserved before the chart begins;
- drums establish time during those bars;
- piano and bass remain silent;
- a chart pickup may occur inside the second pre-roll bar;
- phrase colors and fills remain disabled during pre-roll;
- historical v0.1-v0.3 outputs retain their original count-in silence.

Do You Know What It Means to Miss New Orleans is the first v0.4 fixture. Its
complete 96 BPM piano-and-drums pass was accepted in Logic. Nine drum onsets
occur in the two pre-roll bars: one continuous circle-texture start plus soft
kick and hi-hat time. The texture then continues through the head-in rather than
restarting at bar 3.

This confirms that a useful count-in can communicate musical feel rather than
only metronomic position. The bar-2 beat-4 hi-hat also supplies a practical cue
for the chart's melody pickup.

## Moonlight Serenade validation

Moonlight Serenade reuses v0.4 across a longer 44-measure form. Its head-in and
head-out use smooth half-note circles, while the practice chorus moves to
quarter-note circles, four-beat feathered kick, and swung closed-hi-hat time.
Thirteen source-measure phrase colors mark arrivals across the 12-12-8-12 form;
the final-measure pickup is continuing-only and therefore absent from the last
chorus.

The structural audit reports 911 drum onsets across 134 bars, nine pre-roll
onsets including the continuous circle start, and one clean final accent. The
complete trio played successfully with the Speakeasy kit in Logic; its activity
level, phrase colors, dynamic arc, and ending were accepted by ear.

## Georgia Trio Edition validation

Georgia applies v0.4 at the slower accepted tempo of 68 BPM. Half-note circles
frame the session, the middle chorus receives quarter-note circles and swung
time, and eight source-measure colors follow the repeat, alternate endings, and
eight-bar phrase boundaries.

The audit reports 664 drum onsets across 98 bars, including nine pre-roll
onsets and one final accent. The complete trio played successfully through the
Speakeasy kit, and the deliberately lighter 68 BPM activity, phrase colors, and
ending were accepted by ear.

## Tain't Trio Edition provisional application

Tain't applies v0.4 to a separately written 16-bar intro followed by three
passes through its 16-bar head. The played two-bar lead-in uses the intro's soft
half-note-circle texture. The practice chorus moves to quarter-note circles,
four-beat feathered kick, and swung closed-hi-hat time before the head-out
settles back into half-note circles.

Nine source-measure phrase colors mark four-bar boundaries and the final
cadence. The structural audit reports 406 drum onsets across 66 bars, including
nine pre-roll onsets and one clean final accent. Musical acceptance remains
pending a complete Logic playthrough with the Speakeasy kit.

## Nightingale validated creative-brush application

`A Nightingale Sang in Berkeley Square` applies the strong v0.4 vocabulary to
an unusual 10-10-8-10 ballad form at the accepted 72 BPM. The head-in and
head-out use half-note circles, while the practice chorus uses stronger
quarter-note circles, four-beat feathered kick, swung closed-hi-hat time, and
recurring colors at internal phrases, endings, bridge pivots, and the final A.

The structural audit reports 793 onsets across 116 bars, including a two-bar
continuous played lead-in. Because the last E-flat chord begins in bar 115 and
continues through bar 116, the final rimshot is placed at the harmonic arrival
in bar 115 rather than mechanically at the start of the last notated measure.
The creative activity level and phrase colors were accepted in a complete
Logic trio playthrough using the Speakeasy kit.

## Validation contract

The drum-map and brush-arrangement JSON Schemas validate file shape, versioned
renderer contracts, mappings, orchestration fields, patterns, segment settings,
and review state. The renderer additionally rejects arrangements that:

- do not cover every performance-plan segment exactly;
- reference an unconfirmed semantic drum voice;
- contain duplicate or nonexistent phrase-measure references;
- use unsupported phrase-color patterns;
- put phrase colors in v0.1 or omit them from expanded versions;
- declare v0.3 or v0.4 without an active six-hit swung-time velocity profile;
- generate duplicate note triggers, nonpositive durations, unauthorized
  count-in notes, or events extending beyond the session.

At render time, `performance.performed_order` and `sections.<id>` are expanded
through the same traversal contract used by piano and bass. Regression renders
of the accepted Street, New Orleans, and Moonlight drum fixtures remained
byte-identical after named-section support was added.
