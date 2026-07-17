#!/usr/bin/env ruby

require "fileutils"
require "yaml"

ROOT = File.expand_path("..", __dir__)
IR_PATH = File.join(ROOT, "analysis/georgia-on-my-mind.ir.yaml")
PLAN_PATH = File.join(ROOT, "analysis/georgia-on-my-mind.performance.yaml")
ARRANGEMENT_PATH = File.join(ROOT, "analysis/georgia-on-my-mind.piano-comping.yaml")
MIDI_PATH = File.join(ROOT, "midi/georgia-on-my-mind-piano-beta.mid")
AUDIT_PATH = File.join(ROOT, "generated/georgia-on-my-mind-piano-beta-audit.txt")

PPQ = 480
BEATS_PER_BAR = 4
TICKS_PER_BAR = PPQ * BEATS_PER_BAR
RELEASE_GAP_TICKS = PPQ / 16 # 1/64 note

VOICINGS = {
  "Fmaj7" => [53, 57, 60, 64],
  "Em7b5" => [52, 55, 58, 62],
  "A7" => [57, 61, 64, 67],
  "Dm" => [50, 53, 57],
  "D7/C" => [48, 50, 54, 57],
  "G/B" => [59, 62, 67],
  "Bb6" => [58, 62, 65, 67],
  "D7" => [50, 54, 57, 60],
  "Gm7" => [55, 58, 62, 65],
  "C7" => [48, 52, 55, 58],
  "Am7" => [57, 60, 64, 67],
  "D7b9" => [50, 54, 60, 63],
  "C7#5" => [48, 52, 56, 58],
  "F6" => [53, 57, 60, 62],
  "Eb9" => [51, 55, 61, 65],
  "A7b9" => [57, 61, 67, 70],
  "Gm6" => [55, 58, 62, 64],
  "Dm7" => [50, 53, 57, 60],
  "Bb7" => [58, 62, 65, 68],
  "G7" => [55, 59, 62, 65],
  "Dm/C#" => [49, 50, 53, 57],
  "Dm/C" => [48, 50, 53, 57],
  "Bm7b5" => [59, 62, 65, 69],
  "E7b9" => [52, 56, 62, 65]
}.freeze

def vlq(value)
  raise "negative delta time" if value.negative?

  bytes = [value & 0x7f]
  while (value >>= 7).positive?
    bytes.unshift((value & 0x7f) | 0x80)
  end
  bytes.pack("C*")
end

def meta(type, data)
  "\xff".b + [type].pack("C") + vlq(data.bytesize) + data.b
end

def track_chunk(events, end_tick)
  ordered = events.sort_by { |event| [event.fetch(:tick), event.fetch(:priority, 10)] }
  stream = +"".b
  previous_tick = 0
  ordered.each do |event|
    tick = event.fetch(:tick)
    stream << vlq(tick - previous_tick)
    stream << event.fetch(:data)
    previous_tick = tick
  end
  stream << vlq(end_tick - previous_tick)
  stream << meta(0x2f, "".b)
  "MTrk".b + [stream.bytesize].pack("N") + stream
end

def parse_range(text)
  first, last = text.split("-").map(&:to_i)
  first..last
end

ir = YAML.safe_load(File.read(IR_PATH))
plan = YAML.safe_load(File.read(PLAN_PATH))
arrangement = YAML.safe_load(File.read(ARRANGEMENT_PATH))

raise "IR is not human-confirmed" unless ir.dig("review", "status") == "human_confirmed"
raise "plan is not human-confirmed" unless plan.dig("review", "status") == "human_confirmed"
raise "arrangement is not human-confirmed" unless arrangement.dig("review", "status") == "human_confirmed"
raise "unexpected tempo" unless plan.dig("tempo", "bpm") == 68
raise "unexpected meter" unless plan.fetch("meter") == "4/4"
raise "unexpected release gap" unless arrangement.dig("rhythm", "release_gap_note_value") == "1/64"

sections = ir.fetch("sections").to_h { |section| [section.fetch("id"), section] }
written_measures = sections.transform_values do |section|
  section.fetch("measures").to_h { |measure| [measure.fetch("number"), measure] }
end

form = []
ir.dig("performance", "performed_order").each do |reference|
  section_id = reference.fetch("section")
  parse_range(reference.fetch("measures")).each do |number|
    form << written_measures.fetch(section_id).fetch(number)
  end
end
raise "expected 32-bar performed form" unless form.length == 32

count_in_bars = plan.dig("count_in", "bars")
chord_onsets = []

plan.fetch("sequence").each do |segment|
  start_bar = segment.fetch("start_bar")
  velocity = arrangement.dig("segments", segment.fetch("id"), "velocity")
  include_turnaround = segment.fetch("optional_chord_policy") == "use_final_turnaround"

  form.each_with_index do |measure, form_index|
    absolute_bar = start_bar + form_index
    measure.fetch("chord_events").each do |chord|
      next if chord["optional"] && !include_turnaround

      symbol = chord.fetch("normalized_symbol")
      notes = VOICINGS.fetch(symbol) { raise "missing voicing for #{symbol}" }
      beat = chord.fetch("beat")
      tick = (absolute_bar - 1) * TICKS_PER_BAR + ((beat - 1) * PPQ).to_i
      chord_onsets << {
        tick: tick,
        bar: absolute_bar,
        beat: beat,
        segment: segment.fetch("id"),
        source_measure: measure.fetch("id"),
        symbol: symbol,
        notes: notes,
        velocity: velocity
      }
    end
  end
end

chord_onsets.sort_by! { |onset| onset.fetch(:tick) }
total_bars = plan.dig("session_summary", "total_bars")
end_tick = total_bars * TICKS_PER_BAR

raise "piano entered during count-in" unless chord_onsets.first.fetch(:tick) == count_in_bars * TICKS_PER_BAR
raise "unexpected chord-onset count" unless chord_onsets.length == 190
expected_segment_counts = {"head-in" => 64, "practice-chorus-1" => 64, "head-out" => 62}
actual_segment_counts = chord_onsets.group_by { |onset| onset.fetch(:segment) }.transform_values(&:length)
raise "unexpected segment counts: #{actual_segment_counts}" unless actual_segment_counts == expected_segment_counts
raise "final chord must be F6" unless chord_onsets.last.fetch(:symbol) == "F6"
raise "note outside C3-C6" unless chord_onsets.flat_map { |onset| onset.fetch(:notes) }.all? { |note| (48..84).cover?(note) }

piano_events = [{tick: 0, priority: 0, data: meta(0x03, "Piano Comping")}]
chord_onsets.each_with_index do |onset, index|
  next_tick = chord_onsets[index + 1]&.fetch(:tick) || end_tick
  off_tick = [next_tick - RELEASE_GAP_TICKS, onset.fetch(:tick) + 1].max
  onset.fetch(:notes).each do |note|
    piano_events << {tick: onset.fetch(:tick), priority: 2, data: [0x90, note, onset.fetch(:velocity)].pack("C*")}
    piano_events << {tick: off_tick, priority: 1, data: [0x80, note, 0].pack("C*")}
  end
end

tempo_events = [{tick: 0, priority: 0, data: meta(0x03, "Tempo and Markers")}]
microseconds_per_quarter = (60_000_000.0 / plan.dig("tempo", "bpm")).round
tempo_events << {tick: 0, priority: 1, data: meta(0x51, [microseconds_per_quarter].pack("N")[1, 3])}
tempo_events << {tick: 0, priority: 2, data: meta(0x58, [4, 2, 24, 8].pack("C*"))}
# MIDI key-signature meta event: -1 flat, major.
tempo_events << {tick: 0, priority: 2, data: meta(0x59, [0xff, 0x00].pack("C*"))}
plan.fetch("markers").each do |marker|
  tempo_events << {
    tick: (marker.fetch("bar") - 1) * TICKS_PER_BAR,
    priority: 3,
    data: meta(0x06, marker.fetch("name"))
  }
end

header = "MThd".b + [6, 1, 2, PPQ].pack("Nnnn")
midi = header + track_chunk(tempo_events, end_tick) + track_chunk(piano_events, end_tick)

FileUtils.mkdir_p(File.dirname(MIDI_PATH))
FileUtils.mkdir_p(File.dirname(AUDIT_PATH))
File.binwrite(MIDI_PATH, midi)

note_events = chord_onsets.sum { |onset| onset.fetch(:notes).length }
audit = <<~TEXT
  AI Jazz Studio MIDI Audit
  =========================
  File: midi/georgia-on-my-mind-piano-beta.mid
  Format: Standard MIDI File type 1
  Tracks: 2 (tempo/markers, Piano Comping)
  PPQ: #{PPQ}
  Tempo: #{plan.dig("tempo", "bpm")} BPM
  Meter: #{plan.fetch("meter")}
  Key signature: F major (1 flat)
  Total bars: #{total_bars}
  Count-in bars: #{count_in_bars}
  Musical bars: #{total_bars - count_in_bars}
  Chord onsets: #{chord_onsets.length}
  Note-on events: #{note_events}
  Release gap: #{RELEASE_GAP_TICKS} ticks (1/64 note)
  First piano onset: bar #{chord_onsets.first.fetch(:bar)}, beat #{chord_onsets.first.fetch(:beat)}
  Last piano onset: bar #{chord_onsets.last.fetch(:bar)}, beat #{chord_onsets.last.fetch(:beat)}
  Final chord: #{chord_onsets.last.fetch(:symbol)}
  Optional final turnaround omitted: #{chord_onsets.last.fetch(:symbol) == "F6"}

  Markers
  -------
  #{plan.fetch("markers").map { |marker| "bar #{marker.fetch("bar")}: #{marker.fetch("name")}" }.join("\n")}

  Segment onset counts
  --------------------
  #{chord_onsets.group_by { |onset| onset.fetch(:segment) }.map { |segment, events| "#{segment}: #{events.length}" }.join("\n")}
TEXT
File.write(AUDIT_PATH, audit)

puts "WROTE #{MIDI_PATH}"
puts "WROTE #{AUDIT_PATH}"
puts "#{chord_onsets.length} chord onsets, #{note_events} note-on events, #{total_bars} bars"
