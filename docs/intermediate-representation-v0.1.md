# Lead-Sheet Intermediate Representation v0.1

Status: accepted v0.1 baseline, validated by six human-confirmed fixtures. This
is a data contract, not a MIDI or Logic Pro format.

Machine-validatable schema:
`templates/lead-sheet-ir.schema.json` (JSON Schema Draft 2020-12). YAML IR files
are validated after parsing them into the equivalent JSON data model.

## Purpose

The IR sits between chart reading and arrangement generation. It must preserve
what the source shows, record musical interpretations without hiding inference,
and describe written structure independently from a later performance plan.

## Top-level fields

- `ir_version`: version of this contract.
- `document_id`: stable project identifier for the chart.
- `source`: provenance of the scanned chart.
- `chart`: normalized chart-level metadata.
- `defaults`: meter and other values inherited by measures unless overridden.
- `sections`: written sections and their measures.
- `performance`: ordered traversal of the written material.
- `review`: human-review state and unresolved questions.

## Source layer

The source layer records visible evidence without normalization:

- source image path;
- printed title and attribution;
- printed tempo text and numeric tempo, if present;
- printed key signature;
- printed section labels.

A missing printed value is `null`; it must not be invented.

## Interpretation layer

Normalized metadata may interpret the source. Examples include converting a
one-sharp key signature to G major in context, or `E-7` to `Em7`. Each material
interpretation includes a confidence value or a review note.

Allowed confidence values are `high`, `medium`, and `low`.

An optional chart-level `pickup` object records a notated anacrusis without
forcing it into the full-measure harmonic count. It records the pickup duration
in quarter-note beats, whether printed harmony is present, whether it is
included in the chart's measure counts, and the reading confidence. A
melody-only pickup does not create an empty harmonic measure.

## Sections and measures

Each section has:

- a stable `id`;
- its printed `label`;
- a `written_measure_count`;
- an ordered list of `measures`.

Each measure has a section-local `number`, a globally unique `id`, zero or more
`chord_events`, and optional `boundary_before` and `boundary_after` values.
Measure numbers describe the written chart and are not duplicated merely because
music is repeated.

`boundary_after` may be `single_bar`, `double_bar`, `final_bar`, `repeat_start`,
or `repeat_end`. A repeat requires repeat dots; a heavy double bar alone is not
a repeat.

## Chord events

Each chord event contains:

- `beat`: one-based onset within the measure;
- `source_symbol`: the printed spelling, or `null` for an inferred continuation;
- `source_layer`: `chart_print`, `handwritten_annotation`, or `uncertain`;
- `source_layer_confidence`: confidence in that provenance classification;
- `normalized_symbol`: a consistent machine-facing chord spelling;
- `confidence`: confidence in the chord identity;
- `onset_confidence`: confidence in its beat placement;
- `optional`: whether the source marks the chord as optional;
- `option_group`: optional ID joining chord events enclosed by the same printed
  parentheses;
- `inferred`: whether the event is supplied by interpretation rather than a new
  printed chord symbol;
- `continues_previous`: whether it explicitly carries the preceding harmony.

Chord duration is derived: an event lasts until the next chord event or the end
of the measure. Harmony continues across a barline when the following measure
contains a continuation event.

Slash-chord bass notes remain part of `normalized_symbol`. Parentheses are not
included in the normalized symbol; they are represented by `optional: true`.
Chord-quality slashes are normalized away when they could be mistaken for an
inversion: printed `Eb6/9` becomes machine-facing `Eb6add9`, while the source
symbol remains unchanged. This denotes an E-flat-major sonority containing the
sixth and an upper ninth; it does not designate a bass note.

Only `chart_print` chord events enter the authoritative chord grid by default.
Handwritten annotations may be stored separately for audit or study. An
`uncertain` source layer blocks automatic promotion into the authoritative grid
until review. For already reviewed sources with no competing annotation layer,
an omitted `source_layer` defaults to `chart_print` for v0.1 compatibility.

## Performance layer

The performance layer references written section and measure IDs. It expresses
repeats, endings, omissions, or other traversal choices without copying the
musical contents of measures.

The five confirmed fixtures exercise straight written order, printed section
labels, repeat traversal, multi-measure alternate endings, post-ending
continuation, Fine navigation, and optional turnarounds. Optional material
remains a performance choice and is not silently enabled or disabled by the IR.

Do You Know What It Means to Miss New Orleans also verifies that a melody-only
pickup can be preserved without becoming an empty harmonic measure or changing
the 32-measure performed count.

Moonlight Serenade verifies single-measure alternate endings after an
eleven-measure shared opening and irregular within-measure chord onsets on beats
1-2-4 and 1-3-4. It also preserves the source distinction between a diminished
symbol with no printed seventh and explicitly notated diminished-seventh
symbols.

## Review rules

- Machine output remains provisional until human review.
- A correction changes the interpretation while retaining source evidence.
- Unresolved questions live in `review.unresolved`.
- MIDI-specific choices such as voicing, octave, velocity, swing, count-in, and
  instrumentation do not belong in this IR.
