# AI Jazz Studio

AI Jazz Studio explores a human-reviewable workflow for converting photographed
or scanned Real Book lead sheets into Logic Pro practice sessions.

## Current phase

The lead-sheet discovery and IR-design phase has produced its first verified
end-to-end vertical slice: chart IR to performance plan to piano arrangement to
Standard MIDI playback in Logic Pro. General parser implementation and
multi-instrument arranging have not started.

Completed foundations:

- lead-sheet reading conventions;
- two human-confirmed golden chart fixtures;
- lead-sheet IR v0.1;
- JSON Schema validation for IR v0.1;
- parser architecture and acceptance criteria;
- source-image normalization and provenance rules.

Current downstream milestone:

- performance-plan v0.1 and schema;
- human-confirmed Georgia piano beta performance plan;
- human-confirmed deterministic piano-comping arrangement model;
- generated 68 BPM, 98-bar piano MIDI;
- successful full-length playback in Logic Pro.
- song-agnostic piano renderer with a generic voicing engine;
- byte-identical preservation of the accepted Georgia beta through explicit
  arrangement overrides;
- human-confirmed Tain't piano beta successfully played in Logic without
  chart-specific voicing overrides.

## Conceptual layers

Each layer answers a different question and must remain independently reviewable.

1. **Lead-sheet IR:** What does the chart say?
2. **Performance plan:** What should this practice session play, in what order,
   and under which repeat or turnaround choices?
3. **Arrangement model:** How should the selected instruments realize that plan?
4. **MIDI and Logic export:** How is the realization encoded and loaded?

The lead-sheet IR must not contain voicing, instrumentation, swing, velocity,
count-in, or Logic-specific decisions.

## Directory map

- `charts/` — untouched source charts and recorded analysis derivatives.
- `analysis/` — human-readable chart analysis and confirmed IR fixtures.
- `docs/` — project conventions, specifications, and architecture.
- `templates/` — machine-validatable schemas and future reusable templates.
- `midi/` — future generated MIDI deliverables.
- `generated/` — future generated intermediate artifacts.
- `logic/` — future Logic Pro session artifacts.
- `scripts/` — reproducible renderers and validation utilities.
- `archive/` — retired or superseded project artifacts.

## Normative documents

These define the current data contract and parser behavior:

- `docs/lead-sheet-conventions.md`
- `docs/intermediate-representation-v0.1.md`
- `docs/parser-architecture-v0.1.md`
- `templates/lead-sheet-ir.schema.json`
- `docs/performance-plan-v0.1.md`
- `templates/performance-plan.schema.json`
- `docs/piano-comping-v0.1.md`
- `docs/bass-guide-v0.1.md`
- `docs/drum-map-calibration.md`
- `docs/brush-drums-v0.1.md`
- `templates/drum-map.schema.json`
- `templates/brush-drum-arrangement.schema.json`
- `templates/bass-arrangement.schema.json`
- `docs/logic-beta-workflow.md`

## Golden fixtures

### Tain't Nobody's Biz-ness If I Do

- Human analysis: `analysis/taint-nobodys-biz-ness-if-i-do.md`
- Confirmed IR: `analysis/taint-nobodys-biz-ness-if-i-do.ir.yaml`

### Georgia on My Mind

- Human analysis: `analysis/georgia-on-my-mind.md`
- Confirmed IR: `analysis/georgia-on-my-mind.ir.yaml`

### Street of Dreams

- Human analysis: `analysis/street-of-dreams.md`
- Confirmed IR: `analysis/street-of-dreams.ir.yaml`
- Provisional performance plan: `analysis/street-of-dreams.performance.yaml`
- Provisional arrangement: `analysis/street-of-dreams.piano-comping.yaml`
- Provisional bass guide: `analysis/street-of-dreams.bass-guide.yaml`
- Human-confirmed bass two-feel: `analysis/street-of-dreams.bass-two-feel.yaml`
- Human-confirmed phrase-transition bass: `analysis/street-of-dreams.bass-phrase-transitions.yaml`
- Provisional brush drums: `analysis/street-of-dreams.brush-drums.yaml`
- Provisional expanded brush drums: `analysis/street-of-dreams.brush-drums-expanded.yaml`
- Human-confirmed strong brush drums: `analysis/street-of-dreams.brush-drums-strong.yaml`

## Validation boundary

JSON Schema validation covers field presence, data types, enumerations, allowed
object shapes, and other structural constraints. A later semantic validator will
cover relationships that JSON Schema does not express cleanly, including:

- unique IDs across the entire document;
- section counts matching stored measures;
- traversal ranges resolving to real measures;
- calculated performed length matching the declared count;
- beat values fitting the active meter;
- chord events ordered within each measure;
- optional groups and navigation behavior remaining internally consistent.

Both current IR fixtures pass the v0.1 JSON Schema.

## Verified beta result

On July 16, 2026, the Georgia piano beta MIDI opened in Logic Pro with its tempo,
meter, markers, count-in space, chord events, three-form session structure,
continuing turnarounds, and final ending intact. Logic initially assigned the
MIDI region to an external `GM Device 1` track. Moving the region to a software-
instrument track with an acoustic piano patch produced successful audible
playback through the complete session.

## Next design work

Use future chart tests to continue separating chart-specific voicing choices
from improvements that belong in the generic engine. The sustained-chord path is
now validated on two charts; rhythm refinement or a first independent bass
renderer can be considered as the next experimental layer.
