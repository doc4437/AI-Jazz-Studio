# Performance Plan v0.1

Status: draft baseline for review before MIDI generation.

## Purpose

A performance plan answers: **What should this practice session play?**

It references a confirmed lead-sheet IR and selects tempo, count-in, form order,
chorus roles, turnaround behavior, markers, and the final stopping rule. It does
not decide voicings, instruments, MIDI notes, sounds, or Logic Pro patches.

## Boundary from the lead-sheet IR

The lead-sheet IR remains the authority for what is printed on the chart. The
performance plan may repeat, omit, or select optional chart material, but it
must not rewrite chord symbols or measure contents.

Examples:

- The Georgia IR records a parenthesized Gm7-C7 turnaround as optional.
- A continuing chorus selects that turnaround.
- A final chorus omits it and stops at Fine.

That selection belongs here, not in the lead-sheet IR.

## Required top-level fields

- `plan_version`: contract version.
- `plan_id`: stable plan identifier.
- `source_ir`: relative path and expected document ID of the lead-sheet IR.
- `title`: human-facing practice-session name.
- `tempo`: fixed beta tempo and provenance of that choice.
- `meter`: inherited working meter.
- `count_in`: bars reserved before the first chart measure.
- `sequence`: ordered performance segments.
- `markers`: bar-aligned rehearsal markers.
- `session_summary`: calculated bar and chorus counts.
- `review`: confirmation state and unresolved choices.

## Sequence segments

Each segment contains:

- a stable `id`;
- a semantic `role` such as `head_in`, `practice_chorus`, or `head_out`;
- a reference to a named traversal in the lead-sheet IR;
- a repetition count;
- an optional-chord policy;
- an ending policy;
- a starting bar in the expanded session timeline.

The plan references form; it does not copy chord events.

## Count-in

The beta plan reserves two full bars before the music. The performance plan does
not prescribe how the count-in sounds. Initial Logic testing may use Logic's
metronome, while a later arrangement may render a dedicated click track.

## Tempo

When the chart supplies no BPM, a practice tempo is a user-facing plan choice.
It must not be written back into the source IR as though it were printed.

The beta uses a fixed tempo. Tempo ramps, rubato, fermatas, and ritardandos are
deferred.

## Turnaround and ending behavior

Every segment explicitly chooses:

- `continue`: select optional turnaround material leading to the next segment;
- `final`: omit continuing turnaround material and honor the final stop.

The policy must resolve every optional group that affects form continuity.

## Markers

Markers describe musical navigation and should survive into a Standard MIDI
file when supported:

- COUNT IN
- HEAD IN
- PRACTICE CHORUS
- HEAD OUT
- FINE

Markers are session coordinates, not printed rehearsal labels.

## Validation requirements

- The referenced IR document ID must match.
- Every traversal reference must exist.
- Segment start bars must be monotonic.
- Expanded segment lengths must equal the session summary.
- The first musical segment must begin after the reserved count-in.
- All continuing segments must resolve their turnaround policy.
- The final segment must specify a final ending policy.
- Plan tempo must be positive and clearly identified as printed or selected.
- No instrument, voicing, MIDI-note, or Logic-patch fields may appear.

## Explicitly deferred

- instrument selection;
- chord voicings;
- bass and drum behavior;
- MIDI channels and note events;
- swing and humanization;
- Logic Pro patch selection;
- automation and effects;
- tempo ramps and free-time interpretation.
