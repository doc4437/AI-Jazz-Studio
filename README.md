# AI Jazz Studio

AI Jazz Studio explores a human-reviewable workflow for converting photographed
or scanned Real Book lead sheets into Logic Pro practice sessions.

## Current phase

The project now has a verified, human-reviewed path from photographed lead sheet
to a multi-track Logic Pro practice session:

```text
source chart
-> lead-sheet IR
-> performance plan
-> independent piano, bass, and drum arrangements
-> deterministic Standard MIDI files
-> software-instrument tracks in Logic Pro
-> live practice acceptance
```

Completed foundations and verified behavior:

- lead-sheet reading conventions;
- six human-confirmed golden chart fixtures;
- machine-validatable lead-sheet IR and performance-plan contracts;
- parser architecture and acceptance criteria;
- source-image normalization, HEIC handling, and provenance rules;
- song-agnostic piano renderer with a generic voicing engine;
- byte-identical preservation of the accepted Georgia beta through explicit
  arrangement overrides;
- human-confirmed phrase-aware upright-bass renderer;
- calibrated Logic Speakeasy brush map and layered brush-drum renderer;
- full piano, bass, and drum playback for Street of Dreams;
- full piano, bass, and drum playback for Do You Know What It Means to Miss New
  Orleans;
- a human-confirmed two-bar rendered drum pre-roll that flows into the first
  chorus while piano and bass remain silent.

General image-to-IR parser implementation has not started. The current parser
fixtures and schemas define the target that an automated parser must reproduce.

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
- `templates/` — machine-validatable schemas and reusable data contracts.
- `midi/` — deterministic generated MIDI deliverables.
- `generated/` — renderer audits and other generated artifacts.
- `logic/` — Logic Pro session artifacts when retained.
- `scripts/` — reproducible renderers and validation utilities.
- `archive/` — retired or superseded project artifacts.

## Project documents

These define the current data contracts, parser target, arrangement behavior,
verified workflow, and durable lessons:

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
- `docs/verified-lessons.md`

## Golden fixtures

### Tain't Nobody's Biz-ness If I Do

- Human analysis: `analysis/taint-nobodys-biz-ness-if-i-do.md`
- Confirmed IR: `analysis/taint-nobodys-biz-ness-if-i-do.ir.yaml`
- Legacy metronome performance plan:
  `analysis/taint-nobodys-biz-ness-if-i-do.performance.yaml`
- Legacy human-confirmed piano arrangement:
  `analysis/taint-nobodys-biz-ness-if-i-do.piano-comping.yaml`
- Human-confirmed 80 BPM trio performance plan:
  `analysis/taint-nobodys-biz-ness-if-i-do.trio.performance.yaml`
- Provisional trio piano:
  `analysis/taint-nobodys-biz-ness-if-i-do.trio-piano.yaml`
- Provisional Speakeasy trio brushes:
  `analysis/taint-nobodys-biz-ness-if-i-do.trio-brush-drums.yaml`
- Provisional phrase-transition trio bass:
  `analysis/taint-nobodys-biz-ness-if-i-do.trio-bass-phrase-transitions.yaml`

### Georgia on My Mind

- Human analysis: `analysis/georgia-on-my-mind.md`
- Confirmed IR: `analysis/georgia-on-my-mind.ir.yaml`
- Legacy metronome performance plan: `analysis/georgia-on-my-mind.performance.yaml`
- Legacy override-based piano arrangement: `analysis/georgia-on-my-mind.piano-comping.yaml`
- Human-confirmed 68 BPM trio performance plan:
  `analysis/georgia-on-my-mind.trio.performance.yaml`
- Human-confirmed override-free trio piano:
  `analysis/georgia-on-my-mind.trio-piano.yaml`
- Human-confirmed Speakeasy trio brushes:
  `analysis/georgia-on-my-mind.trio-brush-drums.yaml`
- Human-confirmed phrase-transition trio bass:
  `analysis/georgia-on-my-mind.trio-bass-phrase-transitions.yaml`

### Street of Dreams

- Human analysis: `analysis/street-of-dreams.md`
- Confirmed IR: `analysis/street-of-dreams.ir.yaml`
- Human-confirmed performance plan: `analysis/street-of-dreams.performance.yaml`
- Human-confirmed piano arrangement: `analysis/street-of-dreams.piano-comping.yaml`
- Human-confirmed diagnostic bass guide: `analysis/street-of-dreams.bass-guide.yaml`
- Human-confirmed bass two-feel: `analysis/street-of-dreams.bass-two-feel.yaml`
- Human-confirmed phrase-transition bass: `analysis/street-of-dreams.bass-phrase-transitions.yaml`
- Provisional brush drums: `analysis/street-of-dreams.brush-drums.yaml`
- Provisional expanded brush drums: `analysis/street-of-dreams.brush-drums-expanded.yaml`
- Human-confirmed strong brush drums: `analysis/street-of-dreams.brush-drums-strong.yaml`

### Do You Know What It Means to Miss New Orleans

- Human analysis:
  `analysis/do-you-know-what-it-means-to-miss-new-orleans.md`
- Confirmed IR:
  `analysis/do-you-know-what-it-means-to-miss-new-orleans.ir.yaml`
- Human-confirmed 96 BPM three-chorus performance plan:
  `analysis/do-you-know-what-it-means-to-miss-new-orleans.performance.yaml`
- Human-confirmed generic piano arrangement:
  `analysis/do-you-know-what-it-means-to-miss-new-orleans.piano-comping.yaml`
- Human-confirmed v0.4 brush arrangement with continuous two-bar pre-roll:
  `analysis/do-you-know-what-it-means-to-miss-new-orleans.brush-drums.yaml`
- Human-confirmed phrase-transition upright-bass arrangement:
  `analysis/do-you-know-what-it-means-to-miss-new-orleans.bass-phrase-transitions.yaml`

### Moonlight Serenade

- Human analysis: `analysis/moonlight-serenade.md`
- Confirmed IR: `analysis/moonlight-serenade.ir.yaml`
- Human-confirmed 80 BPM three-chorus performance plan:
  `analysis/moonlight-serenade.performance.yaml`
- Human-confirmed generic piano arrangement:
  `analysis/moonlight-serenade.piano-comping.yaml`
- Human-confirmed piano MIDI: `midi/moonlight-serenade-piano-beta.mid`
- Human-confirmed Speakeasy brush arrangement:
  `analysis/moonlight-serenade.brush-drums.yaml`
- Human-confirmed brush MIDI: `midi/moonlight-serenade-brush-drums-beta.mid`
- Human-confirmed phrase-transition upright-bass arrangement:
  `analysis/moonlight-serenade.bass-phrase-transitions.yaml`
- Human-confirmed bass MIDI:
  `midi/moonlight-serenade-bass-phrase-transitions-beta.mid`

### A Nightingale Sang in Berkeley Square

- Human analysis: `analysis/a-nightingale-sang-in-berkeley-square.md`
- Human-confirmed IR:
  `analysis/a-nightingale-sang-in-berkeley-square.ir.yaml`
- Human-confirmed three-chorus form plan at the accepted 72 BPM tempo:
  `analysis/a-nightingale-sang-in-berkeley-square.performance.yaml`
- Human-confirmed generic piano arrangement:
  `analysis/a-nightingale-sang-in-berkeley-square.piano-comping.yaml`
- Human-confirmed creative Speakeasy brush arrangement:
  `analysis/a-nightingale-sang-in-berkeley-square.brush-drums.yaml`
- Human-confirmed quieter root-two-feel bass arrangement:
  `analysis/a-nightingale-sang-in-berkeley-square.supportive-bass.yaml`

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

All six current IR fixtures pass the v0.1 JSON Schema.

## Verified results

- Georgia established the first complete IR-to-piano-to-Logic path and the
  external-`GM Device 1` recovery workflow; its later Trio Edition validated
  the generic piano, v0.3 bass, and v0.4 brush models at 68 BPM.
- Tain't validated generic piano voicing without chart-specific overrides.
- Street of Dreams validated the phrase-aware upright-bass baseline and strong
  Speakeasy brush baseline in a complete trio session.
- Do You Know What It Means to Miss New Orleans validated a melody-only pickup,
  multi-measure alternate endings, generic piano voicing, denser bass transition
  windows, and a continuously played two-bar drum pre-roll at 96 BPM.
- Moonlight Serenade validates a longer eleven-measure shared repeat, single-bar
  alternate endings, chord onsets on beats 1-2-4 and 1-3-4, dominant
  suspensions, a minor-sixth slash chord, and diminished symbols both with and
  without an explicit seventh.

New Orleans established the current three-chorus practice-session reference;
Moonlight confirms that it scales beyond a 32-bar form. The shared behavior is
a restrained head-in, stronger practice chorus, warm head-out, continuing
turnarounds between choruses, and a clean final resolution.

## Next design work

- Continue testing unrelated charts before automating image-to-IR parsing.
- Explore trio-aware or root-light piano voicings without weakening standalone
  piano usefulness.
- Add rhythmic piano comping only when it can remain deterministic and leave
  space for the practicing musician.
- Expand bass transition vocabulary beyond the accepted single chromatic
  approach without turning every chorus into continuous walking.
- Preserve independent per-instrument MIDI files until a combined-session export
  provides a clear usability advantage.
