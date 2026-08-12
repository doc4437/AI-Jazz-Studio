# frozen_string_literal: true

module PianoVoicingEngine
  PITCH_CLASSES = {
    "C" => 0, "C#" => 1, "Db" => 1, "D" => 2, "D#" => 3, "Eb" => 3,
    "E" => 4, "F" => 5, "F#" => 6, "Gb" => 6, "G" => 7, "G#" => 8,
    "Ab" => 8, "A" => 9, "A#" => 10, "Bb" => 10, "B" => 11
  }.freeze

  QUALITY_INTERVALS = {
    "" => [0, 4, 7],
    "m" => [0, 3, 7],
    "dim" => [0, 3, 6],
    "7" => [0, 4, 7, 10],
    "m7" => [0, 3, 7, 10],
    "m9" => [0, 3, 10, 14],
    "maj7" => [0, 4, 7, 11],
    "maj9" => [0, 4, 11, 14],
    "m7b5" => [0, 3, 6, 10],
    "dim7" => [0, 3, 6, 9],
    "6" => [0, 4, 7, 9],
    "6add9" => [0, 4, 7, 9, 14],
    "m6" => [0, 3, 7, 9],
    "7b9" => [0, 4, 10, 13],
    "7#5" => [0, 4, 8, 10],
    "7b9#5" => [0, 4, 8, 10, 13],
    "7sus4" => [0, 5, 7, 10],
    "9sus4" => [0, 5, 10, 14],
    "9" => [0, 4, 10, 14],
    "13" => [0, 4, 10, 21]
  }.freeze

  ParsedChord = Struct.new(:root_pc, :quality, :bass_pc, keyword_init: true)

  module_function

  def voice(symbol, previous:, rules:, overrides: {})
    override = overrides[symbol]
    return validate_override(symbol, override, rules) if override

    parsed = parse(symbol)
    candidates = candidates_for(parsed, rules)
    raise "no valid voicing candidates for #{symbol}" if candidates.empty?

    candidates.min_by { |candidate| score(candidate, previous, rules) }
  end

  def parse(symbol)
    chord, slash_bass = symbol.split("/", 2)
    match = chord.match(/\A([A-G](?:#|b)?)(7b9#5|7sus4|9sus4|maj9|maj7|m7b5|dim7|dim|m9|m7|m6|m|7b9|7#5|6add9|13|9|7|6)?\z/)
    raise "unsupported normalized chord symbol: #{symbol}" unless match

    quality = match[2] || ""
    raise "unsupported chord quality in #{symbol}" unless QUALITY_INTERVALS.key?(quality)
    raise "unsupported slash bass in #{symbol}" if slash_bass && !PITCH_CLASSES.key?(slash_bass)

    ParsedChord.new(
      root_pc: PITCH_CLASSES.fetch(match[1]),
      quality: quality,
      bass_pc: slash_bass && PITCH_CLASSES.fetch(slash_bass)
    )
  end

  def candidates_for(parsed, rules)
    low = rules.dig("range", "lowest_midi_note").to_i
    high = rules.dig("range", "highest_midi_note").to_i
    minimum = rules.dig("notes_per_chord", "minimum").to_i
    maximum = rules.dig("notes_per_chord", "maximum").to_i
    chord_pcs = QUALITY_INTERVALS.fetch(parsed.quality).map { |interval| (parsed.root_pc + interval) % 12 }.uniq
    bass_pc = parsed.bass_pc || parsed.root_pc

    # A slash bass is authoritative. If it creates a five-note sonority under
    # the beta's four-note ceiling, omit the chord root before any defining
    # quality tone. Example: Fm9/Bb -> Bb bass with Ab, Eb, and G above.
    if parsed.bass_pc && !chord_pcs.include?(parsed.bass_pc) && chord_pcs.length + 1 > maximum
      chord_pcs = chord_pcs.reject { |pc| pc == parsed.root_pc }
    end

    bass_notes = (low..[high, low + 23].min).select { |note| note % 12 == bass_pc }
    bass_notes.flat_map do |bass|
      required_pcs = chord_pcs.reject { |pc| pc == bass_pc }
      pools = required_pcs.map do |pc|
        ((bass + 1)..high).select { |note| note % 12 == pc }.first(3)
      end
      next [] if pools.any?(&:empty?)

      cartesian(pools).map do |upper|
        notes = ([bass] + upper).sort
        next unless notes.uniq.length == notes.length
        next unless (minimum..maximum).cover?(notes.length)
        next if notes.each_cons(2).any? { |left, right| right <= left }

        notes
      end.compact
    end.uniq
  end

  def cartesian(pools)
    pools.reduce([[]]) { |sets, pool| sets.flat_map { |set| pool.map { |item| set + [item] } } }
  end

  def score(candidate, previous, rules)
    center_low = rules.dig("preferred_center", "lowest_midi_note").to_i
    center_high = rules.dig("preferred_center", "highest_midi_note").to_i
    center = (center_low + center_high) / 2.0
    center_cost = candidate.sum { |note| (note - center).abs }
    spread_cost = candidate.each_cons(2).sum { |left, right| [right - left - 12, 0].max * 2 }
    return center_cost + spread_cost unless previous

    common_tones = candidate.count { |note| previous.any? { |old| old % 12 == note % 12 } }
    motion = candidate.sum { |note| previous.map { |old| (old - note).abs }.min }
    upper_motion = (candidate.last - previous.last).abs
    max_upper = rules.fetch("maximum_preferred_upper_voice_motion_semitones", 7).to_i
    upper_penalty = upper_motion > max_upper ? (upper_motion - max_upper) * 20 : 0
    motion + center_cost * 0.25 + spread_cost + upper_penalty - common_tones * 5
  end

  def validate_override(symbol, notes, rules)
    raise "voicing override for #{symbol} must be an array" unless notes.is_a?(Array)

    low = rules.dig("range", "lowest_midi_note").to_i
    high = rules.dig("range", "highest_midi_note").to_i
    unless notes.all? { |note| note.is_a?(Integer) && (low..high).cover?(note) } && notes == notes.sort
      raise "invalid voicing override for #{symbol}: #{notes.inspect}"
    end

    notes
  end
end
