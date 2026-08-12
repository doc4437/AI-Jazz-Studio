# A Nightingale Sang in Berkeley Square

Status: structure and harmony human-confirmed; IR encoded and schema-valid.

## Source provenance

- Original source: `charts/a-nightingale-sang-in-berkeley-square.HEIC`
- Supplied file: `/Users/ensodirectcare/Downloads/IMG_4941.HEIC`
- Analysis preprocessing: HEIC converted to PNG and rotated 90 degrees for
  visual inspection; the derivative was temporary and is not a source artifact.
- The original HEIC in `charts/` remains unchanged.

## Chart metadata

- Printed title: `A NIGHTINGALE SANG IN BERKELEY SQUARE`
- Printed attribution: Eric Maschwitz / Manning Sherwin
- Printed style text: `Ballad`
- Numeric tempo: not present
- Printed meter: common time; working interpretation 4/4
- Printed key signature: three flats
- Working key interpretation: E-flat major
- Printed rehearsal-section labels: none visible
- Pickup: one melody eighth note with no printed harmony

The melody-only pickup is excluded from written and performed harmonic measure
counts.

## Large-scale written structure

The chart starts a repeat at the first full measure. Eight shared measures lead
to separate two-measure first and second endings. An eight-measure bridge and a
fully written ten-measure final A section follow the second ending.

```text
shared opening 1-8 -> first ending 1-2
-> shared opening 1-8 -> second ending 1-2
-> bridge 1-8 -> final A 1-10
```

This gives:

- Unique written measures: 30
- Performed measures: 38
- Interpreted song form: A1-A2-B-A3
- Performed section lengths: 10 + 10 + 8 + 10

## Confirmed printed-harmony transcription

Ordinary two-chord measures change on beat 3.

### Shared opening

| ID | Printed harmony | Normalized harmony | Onsets |
| --- | --- | --- | --- |
| shared-01 | Eb△7, Cm7 | Ebmaj7, Cm7 | beats 1, 3 |
| shared-02 | Gm7, Eb7 | Gm7, Eb7 | beats 1, 3 |
| shared-03 | Ab△7, G7 | Abmaj7, G7 | beats 1, 3 |
| shared-04 | Cm7, Db9sus4 | Cm7, Db9sus4 | beats 1, 3 |
| shared-05 | Eb△7, Ab△7 | Ebmaj7, Abmaj7 | beats 1, 3 |
| shared-06 | Gm7, Abm7, Db9 | Gm7, Abm7, Db9 | beats 1, 3, 4 |
| shared-07 | G+7, Cm7 | G7#5, Cm7 | beats 1, 3 |
| shared-08 | B9, Bb7 | B9, Bb7 | beats 1, 3 |

`G+7` is normalized as `G7#5`: a G dominant seventh with an augmented
(raised) fifth. The source spelling remains preserved separately.

### Alternate endings

| ID | Ending | Printed harmony | Normalized harmony | Onsets |
| --- | ---: | --- | --- | --- |
| ending-1-01 | 1 | Eb6/9, Cm7 | Eb6add9, Cm7 | beats 1, 3 |
| ending-1-02 | 1 | Fm7, Bb7 | Fm7, Bb7 | beats 1, 3 |
| ending-2-01 | 2 | Eb6/9 | Eb6add9 | beat 1 |
| ending-2-02 | 2 | Am7b5, D7 | Am7b5, D7 | beats 1, 3 |

### Bridge

| ID | Printed harmony | Normalized harmony | Onsets |
| --- | --- | --- | --- |
| bridge-01 | G△7, Em7 | Gmaj7, Em7 | beats 1, 3 |
| bridge-02 | Am7, D7 | Am7, D7 | beats 1, 3 |
| bridge-03 | Bm7, Bbo7 | Bm7, Bbdim7 | beats 1, 3 |
| bridge-04 | Am7, D7 | Am7, D7 | beats 1, 3 |
| bridge-05 | G△7, Em7 | Gmaj7, Em7 | beats 1, 3 |
| bridge-06 | Am7, D7 | Am7, D7 | beats 1, 3 |
| bridge-07 | Bm7, Em7 | Bm7, Em7 | beats 1, 3 |
| bridge-08 | Fm7, Bb7 | Fm7, Bb7 | beats 1, 3 |

### Final A

| ID | Printed harmony | Normalized harmony | Onsets |
| --- | --- | --- | --- |
| final-a-01 | Eb△7, Cm7 | Ebmaj7, Cm7 | beats 1, 3 |
| final-a-02 | Gm7, Eb7 | Gm7, Eb7 | beats 1, 3 |
| final-a-03 | Ab△7, G7 | Abmaj7, G7 | beats 1, 3 |
| final-a-04 | Cm7, Db9sus4 | Cm7, Db9sus4 | beats 1, 3 |
| final-a-05 | Eb△7, Ab△7 | Ebmaj7, Abmaj7 | beats 1, 3 |
| final-a-06 | Gm7, Abm7, Db9 | Gm7, Abm7, Db9 | beats 1, 3, 4 |
| final-a-07 | G+7, Cm7 | G7#5, Cm7 | beats 1, 3 |
| final-a-08 | B9, Bb7 | B9, Bb7 | beats 1, 3 |
| final-a-09 | Eb6/9 | Eb6add9 | beat 1 |
| final-a-10 | continuation of Eb6/9 | Eb6add9 | no new printed onset |

`Eb6/9` is a chord-quality symbol: E-flat major with an added sixth and ninth,
with the ninth voiced above. It is normalized as `Eb6add9` so the slash cannot
be confused with slash-bass syntax. The final tonic is visibly sustained across
the last two measures. The IR preserves `final-a-10` as a continuation inferred
from the preceding printed symbol rather than inventing a second printed chord
attack.

## Human-readable performed grid

```text
A1
| Ebmaj7 Cm7 | Gm7 Eb7 | Abmaj7 G7 | Cm7 Db9sus4 |
| Ebmaj7 Abmaj7 | Gm7 Abm7 Db9 | G7#5 Cm7 | B9 Bb7 |
| Eb6add9 Cm7 | Fm7 Bb7 |

A2
| Ebmaj7 Cm7 | Gm7 Eb7 | Abmaj7 G7 | Cm7 Db9sus4 |
| Ebmaj7 Abmaj7 | Gm7 Abm7 Db9 | G7#5 Cm7 | B9 Bb7 |
| Eb6add9 | Am7b5 D7 |

B
| Gmaj7 Em7 | Am7 D7 | Bm7 Bbdim7 | Am7 D7 |
| Gmaj7 Em7 | Am7 D7 | Bm7 Em7 | Fm7 Bb7 |

A3
| Ebmaj7 Cm7 | Gm7 Eb7 | Abmaj7 G7 | Cm7 Db9sus4 |
| Ebmaj7 Abmaj7 | Gm7 Abm7 Db9 | G7#5 Cm7 | B9 Bb7 |
| Eb6add9 | Eb6add9 continuation |
```

The compact grid does not encode the three-event onset pattern in shared-06
and final-a-06; the tables remain authoritative for beats 1, 3, and 4.

## Review result

- The source metadata, pickup, repeat, two-measure alternate endings, and
  10-10-8-10 performed form are human-confirmed.
- All printed chord identities and onset beats are human-confirmed.
- `G+7` means G augmented seventh and is normalized as `G7#5`.
- Printed `Eb6/9` means E-flat major with added sixth and upper ninth and is
  normalized as `Eb6add9`, not treated as slash-bass notation.
- The final `Eb6add9` is sustained across two measures with no new printed
  chord attack in the last measure.
- Numeric practice tempo remains an arrangement decision because the chart
  prints only `Ballad`.

## Downstream arrangement direction

This is not source-chart evidence and must remain outside the future IR:

- use a quieter supportive-bass velocity profile;
- prefer roots on beats 1 and 3;
- preserve printed slash basses if encountered;
- treat fifths and chromatic approaches as sparse optional colors;
- leave the two-bar rendered drum pre-roll free of bass;
- keep the final sustained tonic simple.
