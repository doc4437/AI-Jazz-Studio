# Lead-Sheet Reading Conventions

Status: accepted working baseline, subject to versioned revision as more charts
are reviewed.

## Preserve source and interpretation

Every reading should distinguish what is printed from how it is normalized.
For example, a printed `E-7` may be normalized to `Em7`. Both forms matter:
the source text supports auditing, while the normalized form supports later
processing.

## Distinguish source layers

- Printed chart content is the primary source for structural and harmonic
  transcription.
- Later handwritten or pencil marks are annotations, even when they contain
  plausible chord names or harmonic analysis.
- An annotation may be preserved without entering the normalized chord grid.
- If print and annotation cannot be distinguished reliably, classify the mark
  as uncertain and require human review rather than silently choosing a layer.
- Darkness alone is supporting evidence, not a complete classification rule;
  line weight, handwriting style, alignment, and musical context may also help.

## Harmony

- A minus sign after a root means minor: `A-` -> `Am`, `E-7` -> `Em7`.
- A slash chord preserves its bass note: `G7/D` is not equivalent to `G7`.
- Parentheses indicate an optional or context-dependent chord, not an ordinary
  required chord.
- If a measure contains no new chord symbol, the preceding harmony normally
  continues. This is an interpretation and should be marked as inferred.
- Multiple chord symbols in one measure become separate chord events. Their
  onset beats should be recorded only when supported by placement or notation;
  otherwise onset remains unresolved.
- `%` may be used in human-readable chord grids to mean "continue the previous
  measure," but it is an internal shorthand and must not be mistaken for text
  printed on the source chart.

## Structure

- Written measure count and performed measure count are separate values.
- A melody-only pickup is recorded explicitly but does not become an empty
  harmonic measure or inflate either measure count.
- Repeat signs are structural instructions and do not create extra written
  measures. They may create additional measures in the performed sequence.
- Printed section labels such as `INTRO` and `HEAD` are preserved.
- Analyst-added phrase labels are identified as interpretations rather than
  printed labels.

## Confidence and provenance

- Readings use `high`, `medium`, or `low` confidence.
- Inferences are stated explicitly, including carried harmony, estimated chord
  onsets, and inferred phrase boundaries.
- An unresolved value remains unresolved instead of being silently guessed.
