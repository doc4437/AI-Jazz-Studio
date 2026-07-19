# Street of Dreams

Status: structure and harmony human-confirmed; IR encoded and schema-valid.

## Source provenance

- Original source: `charts/street-of-dreams.HEIC`
- Analysis derivative: `charts/street-of-dreams.png`
- Preprocessing: HEIC rendered to PNG with macOS Quick Look at 2250 × 3000.
- The original HEIC remains unchanged and checksum-identical to the supplied
  source file.

## Chart metadata

- Printed title: `STREET OF DREAMS`
- Printed attribution: Sam M. Lewis / Victor Young
- Printed style or tempo text: `BALLAD`
- Numeric tempo: not present
- Time signature: 4/4
- Printed key signature: three flats
- Working key interpretation: E-flat major
- Printed rehearsal-section labels: none visible

## Large-scale written structure

The chart begins with a repeat start and uses one-measure first and second
endings.

1. Play fifteen common measures.
2. Play the one-measure first ending and take the repeat.
3. Return to the beginning and replay the fifteen common measures.
4. Skip the first ending and play the one-measure second ending.

This gives:

- Unique written measures: 17
- Common repeated measures: 15
- First ending: 1 measure
- Second ending: 1 measure
- Performed measures: 32

Confirmed traversal:

```text
common 1-15
-> first ending 16
-> common 1-15
-> second ending 17
```

The repeat signs include dots and are navigation instructions, not merely heavy
double barlines.

## Confirmed printed-harmony transcription

The IDs below name unique written measures. Beat-3 placement is used for the
second symbol in ordinary two-chord measures.

### Common body

| ID | Printed harmony | Normalized harmony | Onset |
| --- | --- | --- | --- |
| common-01 | F9 | F9 | beat 1 |
| common-02 | F-9/Bb, Bb7 | Fm9/Bb, Bb7 | beats 1, 3 |
| common-03 | Ebmaj7, Abmaj7 | Ebmaj7, Abmaj7 | beats 1, 3 |
| common-04 | G-7, C7 | Gm7, C7 | beats 1, 3 |
| common-05 | F9 | F9 | beat 1 |
| common-06 | F-9/Bb, Bb7 | Fm9/Bb, Bb7 | beats 1, 3 |
| common-07 | Ebmaj7 | Ebmaj7 | beat 1 |
| common-08 | Bb-7, Eb7 | Bbm7, Eb7 | beats 1, 3 |
| common-09 | Ab6 | Ab6 | beat 1 |
| common-10 | Db7 | Db7 | beat 1 |
| common-11 | Ebmaj7 | Ebmaj7 | beat 1 |
| common-12 | Db7, C7 | Db7, C7 | beats 1, 3 |
| common-13 | F9 | F9 | beat 1 |
| common-14 | B7#5 | B7#5 | beat 1 |
| common-15 | F-7, Bb7 | Fm7, Bb7 | beats 1, 3 |

### Alternate endings

| ID | Ending | Printed harmony | Normalized harmony | Onset |
| --- | ---: | --- | --- | --- |
| ending-1-01 | 1 | Eb6, C7 | Eb6, C7 | beats 1, 3 |
| ending-2-01 | 2 | Eb6, (C7) | Eb6, optional C7 | beats 1, 3 |

The first-ending C7 is an ordinary printed chord leading into the repeated form.
The second-ending C7 is parenthesized and remains represented as optional. It
may serve as a turnaround when continuing another practice chorus, while Eb6 is
the final resolving harmony when ending.

## Human-readable grid

```text
| F9        | Fm9/Bb Bb7 | Ebmaj7 Abmaj7 | Gm7 C7 |
| F9        | Fm9/Bb Bb7 | Ebmaj7        | Bbm7 Eb7 |
| Ab6       | Db7        | Ebmaj7        | Db7 C7 |
| F9        | B7#5       | Fm7 Bb7       |

1st ending: | Eb6 C7   :||
2nd ending: | Eb6 (C7)  ||
```

## Review result

- Metadata, key, meter, and absence of a printed BPM were human-confirmed.
- The fifteen-measure common body and one-measure alternate endings were
  human-confirmed.
- The resulting performed length is 32 measures.
- Printed chord identities and beat-3 changes were human-confirmed.
- The parenthesized final C7 remains optional rather than being silently added
  to the final cadence.

## IR implications exposed by this chart

- A repeat can encompass nearly the complete written chart.
- A one-measure first ending can contain a required turnaround while the
  corresponding second ending contains a visually similar optional turnaround.
- Slash-bass harmony (`Fm9/Bb`) must remain distinct from measure or beat-group
  separators.
- Written measure count, performed measure count, and performed occurrence count
  remain separate concepts.
