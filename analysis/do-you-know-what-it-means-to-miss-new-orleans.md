# Do You Know What It Means to Miss New Orleans

Status: structure and harmony human-confirmed; IR encoded and schema-valid.

## Source provenance

- Original source:
  `charts/do-you-know-what-it-means-to-miss-new-orleans.HEIC`
- Analysis derivative:
  `charts/do-you-know-what-it-means-to-miss-new-orleans.png`
- Preprocessing: HEIC rendered to PNG with macOS Quick Look at 2250 × 3000.
- The original HEIC remains unchanged and checksum-identical to the supplied
  source file.

## Chart metadata

- Printed title: `DO YOU KNOW WHAT IT MEANS TO MISS NEW ORLEANS`
- Printed attribution: Eddie De Lange / Louis Alter
- Printed style or tempo text: `SLOW SWING`
- Numeric tempo: not present
- Time signature: 4/4
- Printed key signature: no sharps or flats
- Working key interpretation: C major
- Printed rehearsal-section labels: none visible
- Pickup: two eighth notes, totaling one quarter-note beat, with no printed
  harmony

The melody-only pickup is preserved in the chart metadata and excluded from
both written and performed harmonic measure counts.

## Large-scale written structure

The chart begins its harmonic form with a repeat start. Six shared measures are
followed by two-measure first and second endings, after which sixteen measures
continue to the final bar.

1. Play six shared measures.
2. Play the two-measure first ending and take the repeat.
3. Replay the six shared measures.
4. Skip the first ending and play the two-measure second ending.
5. Continue through the remaining sixteen measures.

This gives:

- Unique written measures: 26
- Performed measures: 32
- Interpreted song form: A1-A2-B-A3

Confirmed traversal:

```text
shared opening 1-6
-> first ending 1-2
-> shared opening 1-6
-> second ending 1-2
-> continuation 1-16
```

## Confirmed printed-harmony transcription

Ordinary two-chord measures change on beat 3.

### Shared opening

| ID | Printed harmony | Normalized harmony | Onset |
| --- | --- | --- | --- |
| shared-01 | Cmaj7, G7#5 | Cmaj7, G7#5 | beats 1, 3 |
| shared-02 | Cmaj7, A-7 | Cmaj7, Am7 | beats 1, 3 |
| shared-03 | E-7, A-7 | Em7, Am7 | beats 1, 3 |
| shared-04 | D7 | D7 | beat 1 |
| shared-05 | D-7, D#o7 | Dm7, D#dim7 | beats 1, 3 |
| shared-06 | E-7, A7 | Em7, A7 | beats 1, 3 |

### Alternate endings

| ID | Ending | Printed harmony | Normalized harmony | Onset |
| --- | ---: | --- | --- | --- |
| ending-1-01 | 1 | D-7, Ab7 | Dm7, Ab7 | beats 1, 3 |
| ending-1-02 | 1 | G7 | G7 | beat 1 |
| ending-2-01 | 2 | D-7, G7 | Dm7, G7 | beats 1, 3 |
| ending-2-02 | 2 | C6 | C6 | beat 1 |

### Continuation: bridge

| ID | Printed harmony | Normalized harmony | Onset |
| --- | --- | --- | --- |
| continuation-01 | Bb-7, Eb7 | Bbm7, Eb7 | beats 1, 3 |
| continuation-02 | Ab6, F7 | Ab6, F7 | beats 1, 3 |
| continuation-03 | Bb-7, Eb7 | Bbm7, Eb7 | beats 1, 3 |
| continuation-04 | Ab6 | Ab6 | beat 1 |
| continuation-05 | A-7, D7 | Am7, D7 | beats 1, 3 |
| continuation-06 | Gmaj7, E-7 | Gmaj7, Em7 | beats 1, 3 |
| continuation-07 | A-7, D7 | Am7, D7 | beats 1, 3 |
| continuation-08 | D-7, G7 | Dm7, G7 | beats 1, 3 |

### Continuation: final A section

| ID | Printed harmony | Normalized harmony | Onset |
| --- | --- | --- | --- |
| continuation-09 | Cmaj7, G7#5 | Cmaj7, G7#5 | beats 1, 3 |
| continuation-10 | Cmaj7, A-7 | Cmaj7, Am7 | beats 1, 3 |
| continuation-11 | E-7, A-7 | Em7, Am7 | beats 1, 3 |
| continuation-12 | D7 | D7 | beat 1 |
| continuation-13 | D-7, D#o7 | Dm7, D#dim7 | beats 1, 3 |
| continuation-14 | E-7, A7 | Em7, A7 | beats 1, 3 |
| continuation-15 | D7, G7 | D7, G7 | beats 1, 3 |
| continuation-16 | C6, (D-7 G7) | C6, optional Dm7-G7 | beats 1, 3, 4 |

The parenthesized Dm7-G7 in the final measure is retained as an optional
turnaround group. It may be used when continuing another practice chorus and
omitted when making the final stop on C6.

## Human-readable performed grid

```text
A1
| Cmaj7 G7#5 | Cmaj7 Am7 | Em7 Am7 | D7 |
| Dm7 D#dim7 | Em7 A7    | Dm7 Ab7 | G7 |

A2
| Cmaj7 G7#5 | Cmaj7 Am7 | Em7 Am7 | D7 |
| Dm7 D#dim7 | Em7 A7    | Dm7 G7  | C6 |

B
| Bbm7 Eb7 | Ab6 F7 | Bbm7 Eb7 | Ab6 |
| Am7 D7   | Gmaj7 Em7 | Am7 D7 | Dm7 G7 |

A3
| Cmaj7 G7#5 | Cmaj7 Am7 | Em7 Am7 | D7 |
| Dm7 D#dim7 | Em7 A7    | D7 G7   | C6 (Dm7 G7) |
```

## Review result

- Source provenance, metadata, key, meter, and absence of a printed BPM were
  human-confirmed.
- The one-beat melody pickup was confirmed and is excluded from harmonic
  measure counts.
- The six shared measures, two-measure endings, and sixteen-measure
  continuation were human-confirmed.
- The resulting performed form is 32 measures.
- All chord identities and onset beats were human-confirmed.
- The final parenthesized Dm7-G7 remains optional rather than being silently
  included in the final cadence.

## IR implications exposed by this chart

- A melody-only pickup must be representable without becoming an empty
  harmonic measure.
- A repeat may use multi-measure alternate endings before continuing into
  unrepeated material.
- The written layout can encode the familiar 32-measure A1-A2-B-A3 form without
  printing rehearsal letters.
- A two-chord optional turnaround may divide the second half of the final
  measure into beats 3 and 4.
