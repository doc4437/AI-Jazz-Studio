# Moonlight Serenade

Status: structure and harmony human-confirmed; IR encoded and schema-valid.

## Source provenance

- Original source: `charts/moonlight-serenade.HEIC`
- Analysis derivative: `charts/moonlight-serenade.png`
- Preprocessing: HEIC rendered to PNG with macOS Quick Look at 2250 × 3000.
- The original HEIC remains unchanged and checksum-identical to the supplied
  source file.

## Chart metadata

- Printed title: `MOONLIGHT SERENADE`
- Printed attribution: Mitchell Parish / Glenn Miller
- Printed tempo text: `MED. SLOW`
- Numeric tempo: not present
- Time signature: 4/4
- Printed key signature: one flat
- Working key interpretation: F major
- Printed rehearsal-section labels: none visible
- Pickup: one quarter-note beat of melody with no printed harmony

The melody-only pickup is excluded from the written and performed harmonic
measure counts.

## Large-scale structure

The chart prints eleven shared opening measures followed by one-measure first
and second endings. After the second ending, an eight-measure bridge and a
twelve-measure final A section continue to the final bar.

```text
shared opening 1-11 -> first ending
-> shared opening 1-11 -> second ending
-> bridge 1-8 -> final A 1-12
```

This gives:

- Unique written measures: 33
- Performed measures: 44
- Interpreted form: A1-A2-B-A3
- Performed section lengths: 12 + 12 + 8 + 12

The barline itself does not duplicate the shared material in the IR; the
performed traversal supplies the repeat.

## Confirmed printed-harmony transcription

### Shared opening

| ID | Printed harmony | Normalized harmony | Onsets |
| --- | --- | --- | --- |
| shared-01 | F6 | F6 | beat 1 |
| shared-02 | Abo7 | Abdim7 | beat 1 |
| shared-03 | G-7 | Gm7 | beat 1 |
| shared-04 | Co7, C7, C7#5 | Cdim7, C7, C7#5 | beats 1, 3, 4 |
| shared-05 | Fmaj9, F6 | Fmaj9, F6 | beats 1, 3 |
| shared-06 | Fmaj9, F6 | Fmaj9, F6 | beats 1, 3 |
| shared-07 | Fmaj9, F7 | Fmaj9, F7 | beats 1, 3 |
| shared-08 | D7, G- | D7, Gm | beats 1, 3 |
| shared-09 | F/A, Abo7 | F/A, Abdim7 | beats 1, 3 |
| shared-10 | G-, Go, G- | Gm, Gdim, Gm | beats 1, 2, 4 |
| shared-11 | C9, C7#5 | C9, C7#5 | beats 1, 3 |

### Alternate endings

| ID | Ending | Printed harmony | Normalized harmony | Onsets |
| --- | ---: | --- | --- | --- |
| ending-1-01 | 1 | Fmaj9, C7(b9/#5) | Fmaj9, C7b9#5 | beats 1, 3 |
| ending-2-01 | 2 | Fmaj9 | Fmaj9 | beat 1 |

### Bridge

| ID | Printed harmony | Normalized harmony | Onsets |
| --- | --- | --- | --- |
| bridge-01 | Bbmaj7 | Bbmaj7 | beat 1 |
| bridge-02 | Eb13 | Eb13 | beat 1 |
| bridge-03 | E-7, A7 | Em7, A7 | beats 1, 3 |
| bridge-04 | C-6/Eb, D7sus4, D7#5 | Cm6/Eb, D7sus4, D7#5 | beats 1, 3, 4 |
| bridge-05 | B-7b5, E7 | Bm7b5, E7 | beats 1, 3 |
| bridge-06 | E7sus4, E7 | E7sus4, E7 | beats 1, 3 |
| bridge-07 | A-7b5, D7 | Am7b5, D7 | beats 1, 3 |
| bridge-08 | G-7, C7(b9/#5) | Gm7, C7b9#5 | beats 1, 3 |

### Final A

| ID | Printed harmony | Normalized harmony | Onsets |
| --- | --- | --- | --- |
| final-a-01 | F6 | F6 | beat 1 |
| final-a-02 | Abo7 | Abdim7 | beat 1 |
| final-a-03 | G-7 | Gm7 | beat 1 |
| final-a-04 | Co7, C7, C7#5 | Cdim7, C7, C7#5 | beats 1, 3, 4 |
| final-a-05 | Fmaj9, F6 | Fmaj9, F6 | beats 1, 3 |
| final-a-06 | Fmaj9, F6 | Fmaj9, F6 | beats 1, 3 |
| final-a-07 | Fmaj9, F7 | Fmaj9, F7 | beats 1, 3 |
| final-a-08 | D7, G- | D7, Gm | beats 1, 3 |
| final-a-09 | F/A, Abo7 | F/A, Abdim7 | beats 1, 3 |
| final-a-10 | G-, Go, G- | Gm, Gdim, Gm | beats 1, 2, 4 |
| final-a-11 | C9, C7#5 | C9, C7#5 | beats 1, 3 |
| final-a-12 | Fmaj9, (G-7 C7) | Fmaj9, optional Gm7-C7 | beats 1, 3, 4 |

The corrected reading keeps the beat-4 G minor inside `shared-10` and
`final-a-10`. The C9 begins the following measure on beat 1; it is not the tail
of the preceding bar.

## Human-readable performed grid

```text
A1
| F6 | Abdim7 | Gm7 | Cdim7 C7 C7#5 |
| Fmaj9 F6 | Fmaj9 F6 | Fmaj9 F7 | D7 Gm |
| F/A Abdim7 | Gm Gdim Gm | C9 C7#5 | Fmaj9 C7b9#5 |

A2
| F6 | Abdim7 | Gm7 | Cdim7 C7 C7#5 |
| Fmaj9 F6 | Fmaj9 F6 | Fmaj9 F7 | D7 Gm |
| F/A Abdim7 | Gm Gdim Gm | C9 C7#5 | Fmaj9 |

B
| Bbmaj7 | Eb13 | Em7 A7 | Cm6/Eb D7sus4 D7#5 |
| Bm7b5 E7 | E7sus4 E7 | Am7b5 D7 | Gm7 C7b9#5 |

A3
| F6 | Abdim7 | Gm7 | Cdim7 C7 C7#5 |
| Fmaj9 F6 | Fmaj9 F6 | Fmaj9 F7 | D7 Gm |
| F/A Abdim7 | Gm Gdim Gm | C9 C7#5 | Fmaj9 (Gm7 C7) |
```

For measures with three events, the compact grid alone is insufficient; the
tables and IR carry the authoritative beat positions.

## Review result

- The source metadata, one-beat pickup, repeat, alternate endings, and
  12-12-8-12 performed form were human-confirmed.
- Chord identities and onsets were human-confirmed after correcting the two
  repeated Gm-Gdim-Gm measures and their following C9-C7#5 measures.
- The final parenthesized Gm7-C7 remains an optional turnaround: use it when
  continuing another practice chorus and omit it on the final stop.

## Vocabulary exposed by this chart

- Three chord events may occur on beats 1, 2, and 4 rather than on a regular
  half-bar division.
- A separate three-event pattern may occur on beats 1, 3, and 4.
- A diminished symbol without a printed seventh (`Go`) must remain distinct
  from explicitly printed diminished-seventh symbols (`Abo7`, `Co7`).
- The bridge introduces a minor-sixth slash chord, dominant suspensions,
  thirteenth harmony, half-diminished chords, and altered dominants.
- Alternate endings may each contain a single measure after a longer shared
  opening.
