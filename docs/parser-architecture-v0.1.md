# Lead-Sheet Parser Architecture v0.1

Status: accepted pre-implementation baseline. IR schema and golden fixtures are
complete; parser implementation has not started.

## Objective

Convert a photographed or scanned lead sheet into the project’s lead-sheet IR
without making any MIDI, arrangement, voicing, or Logic Pro decisions.

The first milestone extracts:

- song title;
- key;
- tempo text and numeric tempo, when present;
- written form and performed traversal;
- written and performed measure counts;
- chord grid;
- chord onset beats within measures;
- measures containing multiple chords;
- uncertainty, inference, and source provenance.

The parser succeeds only when its output can be audited against the source.

## Architectural principles

1. Preserve the original source unchanged.
2. Treat image normalization as a recorded transformation, not a replacement.
3. Establish staff systems and barlines before assigning chord symbols.
4. Separate visual evidence from musical interpretation.
5. Separate printed chart content from later annotations.
6. Separate written measures from performed traversal.
7. Preserve uncertainty instead of silently guessing.
8. Keep the IR free of MIDI and arrangement choices.
9. Require human review when structural confidence is insufficient.

The Georgia correction demonstrates the central ordering constraint:

```text
correct chord reading + incorrect barline grouping = incorrect chart
```

Structural geometry therefore precedes harmonic transcription.

## Pipeline overview

```text
source ingestion
-> image normalization
-> page and system detection
-> staff and barline detection
-> structural segmentation
-> source-layer classification
-> text and chord candidate recognition
-> chord-to-measure alignment
-> musical normalization
-> performance traversal construction
-> validation
-> human review
-> confirmed IR
```

Every stage consumes a defined artifact and produces a reviewable artifact. A
later stage must not erase earlier evidence.

## Stage 1: Source ingestion

### Input

A user-provided image such as PNG, JPEG, TIFF, PDF page, or HEIC.

### Output

A source manifest containing:

- original relative path;
- media type;
- byte size and image dimensions when available;
- page count;
- ingestion timestamp;
- stable document ID;
- checksum in a future implementation.

### Rules

- Never modify the original.
- Do not infer chart contents at this stage.
- Unsupported formats fail with a conversion-required status rather than an
  unreadable downstream error.

## Stage 2: Image normalization

### Purpose

Create a consistent analysis image while preserving a transformation record.

### Possible transformations

- format conversion;
- orientation correction;
- page extraction;
- perspective correction;
- crop and border removal;
- contrast normalization;
- mild denoising.

### Output

- normalized analysis image;
- ordered transformation log;
- mapping back to original image coordinates when geometry changes;
- readability confidence.

Aggressive cleanup must not remove faint accidentals, repeat dots, pencil marks,
or thin barlines. The original remains available for comparison.

## Stage 3: Page and system detection

### Purpose

Locate title regions, attribution regions, tempo markings, navigation text, and
ordered music systems.

### Output

- bounding boxes for page regions;
- top-to-bottom system order;
- system-level confidence;
- excluded margins and non-score regions.

The stage identifies regions only. It does not decide chord identity.

## Stage 4: Staff and barline detection

### Purpose

Establish measure geometry before interpreting harmony.

### Output

For each system:

- staff-line geometry;
- left and right system boundaries;
- candidate barline positions;
- barline type: single, double, final, repeat start, or repeat end;
- repeat-dot evidence;
- resulting measure boxes;
- confidence for every boundary.

### Guardrails

- A double bar is not a repeat without repeat-dot evidence.
- Chord positions must not be used to invent missing barlines silently.
- Inconsistent measure widths are allowed but flagged for review.
- Low-confidence boundary detection blocks automatic finalization.

## Stage 5: Structural segmentation

### Purpose

Build the written score structure from measure boxes and navigation symbols.

### Output

- printed section labels;
- stable IDs for every unique written measure;
- first and second endings;
- repeat spans;
- navigation marks such as Fine, D.C., D.S., Coda, or Segno;
- written measure count;
- unresolved structural relationships.

Analyst-added phrase labels are stored separately from printed labels.

## Stage 6: Source-layer classification

### Purpose

Distinguish authoritative chart print from later handwriting or uncertain marks.

### Evidence

- darkness and line weight;
- writing style;
- alignment with printed chord lanes;
- ink or pencil color;
- overlap and erasure patterns;
- consistency across the page;
- musical context as supporting evidence only.

### Output

Each candidate mark is labeled:

- `chart_print`;
- `handwritten_annotation`;
- `uncertain`.

Each classification includes confidence. Uncertain marks cannot enter the
authoritative chord grid without review.

## Stage 7: Text and chord candidate recognition

### Purpose

Recognize metadata and chord-like symbols without yet assigning them to a final
measure or beat.

### Output

Candidate objects containing:

- raw visible text;
- bounding box;
- candidate type: title, attribution, tempo, section label, navigation mark,
  chord, or annotation;
- alternative readings;
- recognition confidence;
- source-layer classification.

Recognition preserves source spelling such as `E-7b5`, `C#o7`, and parentheses.

## Stage 8: Chord-to-measure alignment

### Purpose

Assign printed chord candidates to measure boxes and onset beats.

### Method

1. Assign each chord to a system.
2. Assign it to a measure using barline coordinates.
3. Convert horizontal position within the measure to a beat candidate.
4. Reconcile placement with meter and neighboring chords.
5. Retain geometric and musical confidence separately.

### Output

- ordered chord events per written measure;
- onset beat for each event;
- measures containing multiple chords;
- unresolved placement warnings.

### Guardrails

- Never shift later measures to make a plausible progression fit.
- Ordinary musical plausibility cannot override visible barlines.
- Three-chord measures may use beats 1, 3, and 4, but this is not assumed
  universally.
- Blank measures may inherit prior harmony only as an explicit inference.

## Stage 9: Musical normalization

### Purpose

Convert source chord spelling into consistent machine-facing symbols while
retaining the source spelling.

### Examples

- `E-7` -> `Em7`;
- `F#-7b5` -> `F#m7b5`;
- `C#o7` -> `C#dim7`;
- `C-6` -> `Cm6`;
- `(D7)` -> `D7` with `optional: true`.

Slash-chord bass notes remain part of the normalized symbol. A standalone slash
used as a rhythmic separator must not become a bass note.

### Output

- normalized chord events;
- original symbols;
- optional groups;
- carried-harmony inferences;
- normalization confidence.

## Stage 10: Performance traversal construction

### Purpose

Expand written structure into performed order without copying measure contents.

### Output

- ordered references to written measure IDs;
- performed measure count;
- pass and ending selection;
- optional turnaround policy;
- unresolved navigation choices.

For Georgia, the five shared measures are referenced twice. They remain five
unique written measures.

## Stage 11: Validation

Validation occurs at several levels.

### Schema validation

- required fields exist;
- IDs are unique;
- beat values fit the active meter;
- every traversal reference resolves;
- written counts equal unique stored measures;
- performed counts equal expanded traversal length.

### Geometric validation

- chord bounding boxes fall inside or near their assigned measure;
- measure ordering is monotonic within a system;
- barline types agree with repeat-dot evidence;
- ending brackets cover the referenced measures.

### Musical validation

- chord syntax is recognized;
- chord events are ordered by beat;
- carried harmony has a preceding event;
- optional groups are internally consistent;
- key and chord context may generate warnings but cannot rewrite source facts.

### Cross-layer validation

- handwritten annotations do not enter the authoritative grid automatically;
- normalized symbols retain a traceable source symbol;
- every inference and low-confidence value is visible in review output.

## Stage 12: Human review

The review surface should present:

- normalized page image;
- detected system and measure boxes;
- numbered written measures;
- chord candidates overlaid at assigned beats;
- source-layer classifications;
- confidence and warnings;
- written and performed chord grids side by side;
- proposed corrections that update interpretation without altering source
  evidence.

Review can be scoped: metadata, structure, harmony, beat placement, provenance,
and traversal may be confirmed independently.

## Error and confidence policy

### Blocking errors

- unreadable or unsupported source;
- unknown orientation;
- unresolved system order;
- missing or contradictory barline structure;
- unresolved repeat or ending traversal;
- chord assigned outside any plausible measure;
- invalid IR references.

Blocking errors prevent a `human_confirmed` status.

### Review warnings

- missing numeric tempo;
- inferred key from key signature and harmony;
- carried harmony through a blank measure;
- uncertain chord alteration;
- uncertain onset beat;
- ambiguous print-versus-pencil provenance;
- optional turnaround behavior.

Warnings remain visible but may be human-confirmed.

## Acceptance criteria for the first parser milestone

The two reference charts are golden fixtures. Initial acceptance is strict
because a backing track magnifies small structural errors.

### Structural acceptance

- 100% correct system order.
- 100% correct unique written measure count.
- 100% correct barline classification.
- 100% correct repeat and ending traversal.
- 100% correct performed measure count.
- No chord-event drift caused by a missed barline.

### Metadata acceptance

- Exact title and printed attribution after human-normalized capitalization.
- Exact time signature and printed key signature.
- Preserve tempo text exactly; use `null` when numeric tempo is absent.
- Exact printed section and navigation labels.

### Harmony acceptance

- 100% chord identity after human review on golden fixtures.
- 100% correct chord-to-measure assignment.
- 100% correct count of chord events per measure.
- 100% correct onset beat after human review.
- Original and normalized spellings both preserved.

### Provenance acceptance

- No known pencil annotation promoted into authoritative harmony.
- Every uncertain source-layer classification appears in review output.
- Original and normalized image paths and transformations remain traceable.

### IR acceptance

- Schema-valid output.
- Unique written measure IDs.
- Traversal references resolve without duplicated musical content.
- All optional, inferred, and uncertain values are explicit.
- No MIDI, voicing, instrumentation, or Logic-specific fields appear.

## Golden fixtures

### Tain't Nobody's Biz-ness If I Do

Exercises:

- Intro and Head labels;
- 32 written and performed measures;
- blank-measure chord continuation;
- slash chords;
- diminished chords;
- optional final D7;
- no notated repeats.

### Georgia on My Mind

Exercises:

- HEIC ingestion and orientation normalization;
- pencil-versus-print classification;
- 27 written measures and 32 performed measures;
- repeat dots and alternate endings;
- Fine navigation;
- two- and three-chord measures;
- rhythmic separator versus slash-chord notation;
- grouped optional turnaround.

### Street of Dreams

Exercises:

- HEIC ingestion without required rotation;
- fifteen shared measures with one-measure alternate endings;
- required first-ending turnaround versus optional final turnaround;
- minor-ninth slash-bass harmony;
- 17 unique written measures and 32 performed measures;
- generic chord-vocabulary expansion.

### Do You Know What It Means to Miss New Orleans

Exercises:

- one-beat melody-only pickup outside harmonic measure counts;
- six shared measures with two-measure alternate endings;
- sixteen-measure continuation after the second ending;
- 26 unique written measures and 32 performed measures;
- optional two-chord turnaround on beats 3 and 4;
- analyst-interpreted A1-A2-B-A3 form without printed rehearsal letters.

### Moonlight Serenade

Exercises:

- one-beat melody-only pickup and a 44-measure performed form;
- eleven shared measures with one-measure alternate endings;
- irregular three-chord onsets on beats 1-2-4 and 1-3-4;
- diminished symbols with and without an explicit seventh;
- major ninths, thirteenths, suspended dominants, altered dominants, and a
  minor-sixth slash chord;
- a beat-level human correction that must propagate through every downstream
  arrangement without maintaining duplicate chord grids.

## Foundation status

Completed before parser implementation:

- machine-validatable IR schema defined;
- ingestion and normalization requirements demonstrated with PNG and HEIC;
- five human-confirmed structural and harmonic fixtures produced;
- schema validation passed for all five fixtures;
- acceptance criteria defined.

## Recommended implementation sequence

No implementation is authorized by this document. When implementation begins,
the safest order is:

1. Build ingestion and normalization with transformation manifests.
2. Build a measure-geometry review tool before chord recognition.
3. Produce parser-generated structural IR for the confirmed fixtures.
4. Add chord candidate recognition.
5. Add chord-to-measure and beat alignment.
6. Add musical normalization and provenance classification.
7. Compare output mechanically against the confirmed fixtures and schema.
8. Add performance traversal expansion.
9. Begin broader chart testing only after fixture parity.

## Explicitly deferred work

- melody transcription;
- lyric transcription;
- chord voicing generation;
- bass-line generation;
- drum patterns and swing feel;
- tempo selection when no BPM is printed;
- count-ins and practice-loop controls;
- MIDI export;
- MusicXML export;
- Logic Pro project generation.

These belong downstream of a trustworthy, reviewed lead-sheet IR.
