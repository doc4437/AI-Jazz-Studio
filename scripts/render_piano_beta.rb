#!/usr/bin/env ruby

require "fileutils"
require "yaml"
require_relative "lib/piano_voicing_engine"

ROOT = File.expand_path("..", __dir__)
PPQ = 480
RELEASE_GAP_TICKS = PPQ / 16

def project_path(path)
  File.expand_path(path, ROOT)
end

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
    stream << vlq(event.fetch(:tick) - previous_tick) << event.fetch(:data)
    previous_tick = event.fetch(:tick)
  end
  stream << vlq(end_tick - previous_tick) << meta(0x2f, "".b)
  "MTrk".b + [stream.bytesize].pack("N") + stream
end

def parse_range(text)
  first, last = text.split("-").map(&:to_i)
  first..(last || first)
end

def traversal(ir, reference)
  sections = ir.fetch("sections").to_h { |section| [section.fetch("id"), section] }
  measure_maps = sections.transform_values do |section|
    section.fetch("measures").to_h { |measure| [measure.fetch("number"), measure] }
  end

  references = if reference.start_with?("sections.")
                 section_id = reference.delete_prefix("sections.")
                 section = sections.fetch(section_id) { raise "unknown traversal #{reference}" }
                 [{"section" => section_id, "measures" => "1-#{section.fetch('written_measure_count')}", "repetitions" => 1}]
               elsif reference == "performance.performed_order"
                 ir.dig("performance", "performed_order") || ir.dig("performance", "written_order") ||
                   raise("IR has no performed_order or written_order")
               else
                 raise "unsupported source traversal: #{reference}"
               end

  references.flat_map do |item|
    measures = parse_range(item.fetch("measures")).map do |number|
      measure_maps.fetch(item.fetch("section")).fetch(number)
    end
    measures * item.fetch("repetitions", 1)
  end
end

def key_signature_bytes(key)
  signatures = {
    "C major" => 0, "G major" => 1, "D major" => 2, "A major" => 3,
    "E major" => 4, "B major" => 5, "F# major" => 6, "C# major" => 7,
    "F major" => -1, "Bb major" => -2, "Eb major" => -3, "Ab major" => -4,
    "Db major" => -5, "Gb major" => -6, "Cb major" => -7
  }
  value = signatures.fetch(key) { raise "unsupported MIDI key signature: #{key}" }
  [value & 0xff, 0].pack("C*")
end

plan_path = project_path(ARGV[0] || abort("usage: #{$PROGRAM_NAME} PERFORMANCE_PLAN ARRANGEMENT"))
arrangement_path = project_path(ARGV[1] || abort("usage: #{$PROGRAM_NAME} PERFORMANCE_PLAN ARRANGEMENT"))
plan = YAML.safe_load(File.read(plan_path))
arrangement = YAML.safe_load(File.read(arrangement_path))
ir = YAML.safe_load(File.read(project_path(plan.dig("source_ir", "path"))))

declared_plan = project_path(arrangement.fetch("performance_plan"))
raise "arrangement references a different performance plan" unless declared_plan == plan_path
raise "IR is not human-confirmed" unless ir.dig("review", "status") == "human_confirmed"
raise "plan must be reviewed" unless %w[partially_confirmed human_confirmed].include?(plan.dig("review", "status"))
raise "arrangement must be reviewed" unless %w[partially_confirmed human_confirmed].include?(arrangement.dig("review", "status"))
raise "unsupported meter" unless plan.fetch("meter") == "4/4"
raise "unexpected release gap" unless arrangement.dig("rhythm", "release_gap_note_value") == "1/64"

ticks_per_bar = PPQ * 4
count_in_bars = plan.dig("count_in", "bars")
rules = arrangement.fetch("voicing")
overrides = arrangement.dig("voicing_overrides", "symbols") || {}
chord_onsets = []
previous_voicing = nil
rendered_bars = 0
expected_start_bar = count_in_bars + 1

plan.fetch("sequence").each do |segment|
  measures = traversal(ir, segment.fetch("source_traversal")) * segment.fetch("repetitions")
  raise "noncontiguous segment start for #{segment.fetch('id')}" unless segment.fetch("start_bar") == expected_start_bar
  expected_start_bar += measures.length
  rendered_bars += measures.length
  velocity = arrangement.dig("segments", segment.fetch("id"), "velocity") ||
             raise("missing velocity for segment #{segment.fetch('id')}")
  include_turnaround = segment.fetch("optional_chord_policy") == "use_final_turnaround"

  measures.each_with_index do |measure, index|
    absolute_bar = segment.fetch("start_bar") + index
    measure.fetch("chord_events").each do |chord|
      next if chord["optional"] && !include_turnaround
      next if chord["continues_previous"] && arrangement.dig("rhythm", "retrigger_continuations") == false

      symbol = chord.fetch("normalized_symbol")
      notes = PianoVoicingEngine.voice(symbol, previous: previous_voicing, rules: rules, overrides: overrides)
      previous_voicing = notes
      beat = chord.fetch("beat")
      chord_onsets << {
        tick: (absolute_bar - 1) * ticks_per_bar + ((beat - 1) * PPQ).to_i,
        bar: absolute_bar, beat: beat, segment: segment.fetch("id"),
        source_measure: measure.fetch("id"), symbol: symbol, notes: notes, velocity: velocity
      }
    end
  end
end

chord_onsets.sort_by! { |onset| onset.fetch(:tick) }
total_bars = plan.dig("session_summary", "total_bars")
end_tick = total_bars * ticks_per_bar
summary = plan.fetch("session_summary")
raise "count-in summary mismatch" unless summary.fetch("count_in_bars") == count_in_bars
raise "musical-bar summary mismatch" unless summary.fetch("musical_bars") == rendered_bars
raise "total-bar summary mismatch" unless total_bars == count_in_bars + rendered_bars
raise "no rendered chord events" if chord_onsets.empty?
raise "piano entered during count-in" unless chord_onsets.first.fetch(:tick) == count_in_bars * ticks_per_bar
raise "event beyond session end" unless chord_onsets.last.fetch(:tick) < end_tick
raise "note outside arrangement range" unless chord_onsets.flat_map { |onset| onset.fetch(:notes) }.all? do |note|
  (rules.dig("range", "lowest_midi_note")..rules.dig("range", "highest_midi_note")).cover?(note)
end

piano_events = [{tick: 0, priority: 0, data: meta(0x03, arrangement.dig("tracks", 0, "track_name"))}]
chord_onsets.each_with_index do |onset, index|
  next_tick = chord_onsets[index + 1]&.fetch(:tick) || end_tick
  off_tick = [next_tick - RELEASE_GAP_TICKS, onset.fetch(:tick) + 1].max
  onset.fetch(:notes).each do |note|
    piano_events << {tick: onset.fetch(:tick), priority: 2, data: [0x90, note, onset.fetch(:velocity)].pack("C*")}
    piano_events << {tick: off_tick, priority: 1, data: [0x80, note, 0].pack("C*")}
  end
end

tempo_events = [{tick: 0, priority: 0, data: meta(0x03, "Tempo and Markers")}]
mpq = (60_000_000.0 / plan.dig("tempo", "bpm")).round
tempo_events << {tick: 0, priority: 1, data: meta(0x51, [mpq].pack("N")[1, 3])}
tempo_events << {tick: 0, priority: 2, data: meta(0x58, [4, 2, 24, 8].pack("C*"))}
tempo_events << {tick: 0, priority: 2, data: meta(0x59, key_signature_bytes(ir.dig("chart", "interpreted_key")))}
plan.fetch("markers").each do |marker|
  tempo_events << {tick: (marker.fetch("bar") - 1) * ticks_per_bar, priority: 3, data: meta(0x06, marker.fetch("name"))}
end

header = "MThd".b + [6, 1, 2, PPQ].pack("Nnnn")
midi = header + track_chunk(tempo_events, end_tick) + track_chunk(piano_events, end_tick)
midi_path = project_path(arrangement.dig("output", "midi"))
audit_path = project_path(arrangement.dig("output", "audit"))
FileUtils.mkdir_p(File.dirname(midi_path))
FileUtils.mkdir_p(File.dirname(audit_path))
File.binwrite(midi_path, midi)

note_events = chord_onsets.sum { |onset| onset.fetch(:notes).length }
audit = <<~TEXT
  AI Jazz Studio MIDI Audit
  =========================
  Title: #{plan.fetch("title")}
  File: #{arrangement.dig("output", "midi")}
  Format: Standard MIDI File type 1
  Tracks: 2 (tempo/markers, #{arrangement.dig("tracks", 0, "track_name")})
  PPQ: #{PPQ}
  Tempo: #{plan.dig("tempo", "bpm")} BPM (#{plan.dig("tempo", "source")})
  Meter: #{plan.fetch("meter")}
  Key signature: #{ir.dig("chart", "interpreted_key")}
  Total bars: #{total_bars}
  Count-in bars: #{count_in_bars}
  Musical bars: #{total_bars - count_in_bars}
  Chord onsets: #{chord_onsets.length}
  Note-on events: #{note_events}
  Release gap: #{RELEASE_GAP_TICKS} ticks (1/64 note)
  First piano onset: bar #{chord_onsets.first.fetch(:bar)}, beat #{chord_onsets.first.fetch(:beat)}
  Last piano onset: bar #{chord_onsets.last.fetch(:bar)}, beat #{chord_onsets.last.fetch(:beat)}
  Final chord: #{chord_onsets.last.fetch(:symbol)}

  Markers
  -------
  #{plan.fetch("markers").map { |marker| "bar #{marker.fetch('bar')}: #{marker.fetch('name')}" }.join("\n")}

  Segment onset counts
  --------------------
  #{chord_onsets.group_by { |onset| onset.fetch(:segment) }.map { |segment, events| "#{segment}: #{events.length}" }.join("\n")}

  Selected voicings (first occurrence)
  ------------------------------------
  #{chord_onsets.each_with_object({}) { |onset, found| found[onset.fetch(:symbol)] ||= onset.fetch(:notes) }.map { |symbol, notes| "#{symbol}: #{notes.join(', ')}" }.join("\n")}
TEXT
File.write(audit_path, audit)

puts "WROTE #{midi_path}"
puts "WROTE #{audit_path}"
puts "#{chord_onsets.length} chord onsets, #{note_events} note-on events, #{total_bars} bars"
