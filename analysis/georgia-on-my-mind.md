# Georgia on My Mind

Status: structure and harmony human-confirmed; IR encoded and schema-valid.

## Source provenance

- Original source: `charts/georgia-on-my-mind.HEIC`
- Analysis derivative: `charts/georgia-on-my-mind.png`
- Preprocessing: HEIC converted to PNG and rotated 90 degrees clockwise.
- The original HEIC remains unchanged.

## Chart metadata

- Printed title: `GEORGIA ON MY MIND`
- Printed attribution: Hoagy Carmichael / Stuart Gorrell
- Printed style or tempo text: `BALLAD`
- Numeric tempo: not present
- Time signature: 4/4
- Printed key signature: one flat
- Working key interpretation: F major
- Printed rehearsal-section labels: none visible
- Printed navigation instruction: `FINE`

## Large-scale written structure

The chart uses a repeat with three-measure first and second endings.

1. Repeat start at the beginning of the chart.
2. Five written measures shared by both passes.
3. First ending: three written measures, followed by a repeat end.
4. Return to the beginning and play the same five shared measures.
5. Second ending: three different written measures.
6. Continue through sixteen additional written measures to `FINE`.

This gives:

- Unique written measures: 27
- Performed measures: 32
- First pass through repeated material: 5 shared + 3 first-ending = 8
- Second pass through repeated material: 5 shared + 3 second-ending = 8
- Material after the endings: 16

Provisional traversal:

```text
shared 1-5
-> first ending 1-3
-> shared 1-5
-> second ending 1-3
-> continuation 1-16
-> FINE
```

## IR implications exposed by this chart

- Written and performed measure counts differ.
- Ending measures need stable IDs independent of performed order.
- A performance traversal must revisit shared measures without copying them.
- Repeat dots must be distinguished from double barlines.
- `FINE` is a navigation marker, not a chord or section label.
- Source preprocessing needs to preserve an untouched original and identify the
  normalized analysis derivative.
- Visible marks come from more than one provenance layer. Printed chart content
  and later pencil annotations must be classified separately so practice notes
  are not mistaken for authoritative harmony.

## Human confirmation

- The first and second endings each span three measures.
- Five measures precede the first-ending bracket and are shared by both passes.
- Sixteen measures follow the second ending before `FINE`.
- The resulting performed length is 32 measures.

## Source-layer note

This is a personal practice chart containing pencil annotations added after the
chart was printed. The harmony transcription should treat the printed chart as
the primary source. Pencil marks may be retained as annotations, but must not be
silently promoted into the chord grid. When visual provenance is unclear, the
mark should be flagged for human review.

## Confirmed printed-harmony transcription

The IDs below name unique written measures. They are independent of performed
bar numbers because the five shared measures are played twice.

### Shared opening (played on both passes)

| ID | Printed harmony | Normalized harmony | Provisional onset |
| --- | --- | --- | --- |
| shared-01 | Fmaj7 | Fmaj7 | beat 1 |
| shared-02 | E-7b5, A7 | Em7b5, A7 | beats 1, 3 |
| shared-03 | D-, D7/C | Dm, D7/C | beats 1, 3 |
| shared-04 | G/B, Bb6 | G/B, Bb6 | beats 1, 3 |
| shared-05 | Fmaj7, D7 | Fmaj7, D7 | beats 1, 3 |

### First ending

| ID | Printed harmony | Normalized harmony | Provisional onset |
| --- | --- | --- | --- |
| ending-1-01 | G-7, C7 | Gm7, C7 | beats 1, 3 |
| ending-1-02 | A-7, D7b9 | Am7, D7b9 | beats 1, 3 |
| ending-1-03 | G-7, C7#5 | Gm7, C7#5 | beats 1, 3 |

The repeat end follows `ending-1-03`.

### Second ending

| ID | Printed harmony | Normalized harmony | Provisional onset |
| --- | --- | --- | --- |
| ending-2-01 | G-7, C7 | Gm7, C7 | beats 1, 3 |
| ending-2-02 | F6, Eb9 | F6, Eb9 | beats 1, 3 |
| ending-2-03 | F6 / E-7b5, A7b9 | F6, Em7b5, A7b9 | beats 1, 3, 4 |

The slash printed after F6 in `ending-2-03` is confirmed as a beat-group
separator, not a slash-chord bass note.

### Continuation after the endings

| ID | Printed harmony | Normalized harmony | Provisional onset |
| --- | --- | --- | --- |
| continuation-01 | D-, G-6 | Dm, Gm6 | beats 1, 3 |
| continuation-02 | D-7, Bb7 | Dm7, Bb7 | beats 1, 3 |
| continuation-03 | D-, G-6 | Dm, Gm6 | beats 1, 3 |
| continuation-04 | D-7, G7 | Dm7, G7 | beats 1, 3 |
| continuation-05 | D-, D-/C# | Dm, Dm/C# | beats 1, 3 |
| continuation-06 | D-/C, B-7b5, E7b9 | Dm/C, Bm7b5, E7b9 | beats 1, 3, 4 |
| continuation-07 | A-7, D7b9 | Am7, D7b9 | beats 1, 3 |
| continuation-08 | G-7, C7 | Gm7, C7 | beats 1, 3 |
| continuation-09 | Fmaj7 | Fmaj7 | beat 1 |
| continuation-10 | E-7b5, A7 | Em7b5, A7 | beats 1, 3 |
| continuation-11 | D-, D-/C | Dm, Dm/C | beats 1, 3 |
| continuation-12 | G/B, Bb6 | G/B, Bb6 | beats 1, 3 |
| continuation-13 | Fmaj7, D7 | Fmaj7, D7 | beats 1, 3 |
| continuation-14 | G-7, C7 | Gm7, C7 | beats 1, 3 |
| continuation-15 | F6, Eb9 | F6, Eb9 | beats 1, 3 |
| continuation-16 | F6, (G-7, C7) | F6, optional Gm7, optional C7 | beats 1, 3, 4 |

`FINE` occurs under the F6 in `continuation-16`. The parenthesized Gm7-C7 is an
optional turnaround for another chorus.

Visual system alignment used for this corrected read:

```text
end of second-ending system: continuation-01
next system:              continuation-02 ... continuation-05
next system:              continuation-06 ... continuation-09
next system:              continuation-10 ... continuation-13
final system:             continuation-14 ... continuation-16
```

The earlier read incorrectly split the first bar of the four-measure system into
two measures (`Dm7` and `Bb7`). They are two chord events in
`continuation-02`, on beats 1 and 3. Re-anchoring at the printed barlines also
reveals `continuation-05` as `Dm` to `Dm/C#`.

The corrected continuation measure alignment and measures 1-9 were subsequently
human-confirmed.

## Performed 32-measure harmony map

```text
 1-5   shared-01 ... shared-05
 6-8   ending-1-01 ... ending-1-03
 9-13  shared-01 ... shared-05
14-16  ending-2-01 ... ending-2-03
17-32  continuation-01 ... continuation-16
```

## Pencil annotations excluded from the chord grid

The lighter marks include small letter names, functional-analysis hints, a
circle around `E-7b5`, and curved guide lines. They appear to be later practice
annotations rather than printed chord symbols. They have not been promoted into
the authoritative harmony transcription.

## Harmony review result

- Printed chord identities were human-confirmed.
- Ordinary two-chord measures divide on beats 1 and 3.
- Three-chord measures divide on beats 1, 3, and 4.
- The separator after F6 in `ending-2-03` is rhythmic, not a bass-note slash.
- The final parenthesized Gm7-C7 is an optional turnaround when continuing
  beyond `FINE`.
