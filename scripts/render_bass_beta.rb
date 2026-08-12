#!/usr/bin/env ruby

require "fileutils"
require "yaml"
require_relative "lib/bass_arrangement_validator"

ROOT = File.expand_path("..", __dir__)
PPQ = 480
BEATS_PER_BAR = 4
TICKS_PER_BAR = PPQ * BEATS_PER_BAR
RELEASE_GAP_TICKS = PPQ / 16

PITCH_CLASSES = {
  "C" => 0, "C#" => 1, "Db" => 1, "D" => 2, "D#" => 3, "Eb" => 3,
  "E" => 4, "F" => 5, "F#" => 6, "Gb" => 6, "G" => 7, "G#" => 8,
  "Ab" => 8, "A" => 9, "A#" => 10, "Bb" => 10, "B" => 11
}.freeze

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
  measures = sections.transform_values do |section|
    section.fetch("measures").to_h { |measure| [measure.fetch("number"), measure] }
  end

  references = if reference.start_with?("sections.")
                 section_id = reference.delete_prefix("sections.")
                 section = sections.fetch(section_id) { raise "unknown traversal #{reference}" }
                 [{"section" => section_id, "measures" => "1-#{section.fetch('written_measure_count')}", "repetitions" => 1}]
               elsif reference == "performance.performed_order"
                 ir.dig("performance", "performed_order") || raise("IR has no performed_order")
               else
                 raise "unsupported source traversal: #{reference}"
               end

  references.flat_map do |item|
    selected = parse_range(item.fetch("measures")).map do |number|
      measures.fetch(item.fetch("section")).fetch(number)
    end
    selected * item.fetch("repetitions", 1)
  end
end

def authoritative_pitch_class(symbol)
  chord, slash_bass = symbol.split("/", 2)
  target = slash_bass || chord[/\A[A-G](?:#|b)?/]
  PITCH_CLASSES.fetch(target) { raise "unsupported bass spelling in #{symbol}" }
end

def chord_root_pitch_class(symbol)
  root = symbol[/\A[A-G](?:#|b)?/]
  PITCH_CLASSES.fetch(root) { raise "unsupported chord root in #{symbol}" }
end

def choose_note(pitch_class, low:, high:, preferred_low:, preferred_high:, previous:, octave_policy:)
  candidates = (low..high).select { |note| note % 12 == pitch_class }
  raise "no pitch-class #{pitch_class} available in bass range #{low}-#{high}" if candidates.empty?
  return candidates.first if octave_policy == "lowest_available_pitch"

  center = (preferred_low + preferred_high) / 2.0
  candidates.min_by do |note|
    register_penalty = if note < preferred_low
                         (preferred_low - note) * 5
                       elsif note > preferred_high
                         (note - preferred_high) * 5
                       else
                         0
                       end
    motion = previous ? (note - previous).abs : 0
    register_penalty + (note - center).abs + motion * 0.75
  end
end

def key_signature_bytes(key)
  signatures = {
    "C major" => 0, "G major" => 1, "D major" => 2, "A major" => 3,
    "E major" => 4, "B major" => 5, "F# major" => 6, "C# major" => 7,
    "F major" => -1, "Bb major" => -2, "Eb major" => -3, "Ab major" => -4,
    "Db major" => -5, "Gb major" => -6, "Cb major" => -7
  }
  [signatures.fetch(key) & 0xff, 0].pack("C*")
end

plan_path = project_path(ARGV[0] || abort("usage: #{$PROGRAM_NAME} PERFORMANCE_PLAN BASS_ARRANGEMENT"))
arrangement_path = project_path(ARGV[1] || abort("usage: #{$PROGRAM_NAME} PERFORMANCE_PLAN BASS_ARRANGEMENT"))
plan = YAML.safe_load(File.read(plan_path))
arrangement = YAML.safe_load(File.read(arrangement_path))
ir = YAML.safe_load(File.read(project_path(plan.dig("source_ir", "path"))))

BassArrangementValidator.validate!(arrangement, plan, ir, plan_path: plan_path, project_path: method(:project_path))
raise "IR is not human-confirmed" unless ir.dig("review", "status") == "human_confirmed"
raise "plan must be reviewed" unless %w[partially_confirmed human_confirmed].include?(plan.dig("review", "status"))
raise "arrangement must be reviewed" unless %w[partially_confirmed human_confirmed].include?(arrangement.dig("review", "status"))
raise "unsupported meter" unless plan.fetch("meter") == "4/4"

low = arrangement.dig("pitch", "lowest_midi_note")
high = arrangement.dig("pitch", "highest_midi_note")
preferred_low = arrangement.dig("pitch", "preferred_lowest_midi_note") || low
preferred_high = arrangement.dig("pitch", "preferred_highest_midi_note") || high
octave_policy = arrangement.dig("pitch", "octave_policy")
rhythm_mode = arrangement.dig("rhythm", "mode")
unless %w[sustain_to_next_chord two_feel_root_fifth two_feel_root_root].include?(rhythm_mode)
  raise "unsupported bass rhythm mode: #{rhythm_mode}"
end
count_in_bars = plan.dig("count_in", "bars")
events = []
rendered_bars = 0
expected_start_bar = count_in_bars + 1

plan.fetch("sequence").each do |segment|
  measures = traversal(ir, segment.fetch("source_traversal")) * segment.fetch("repetitions")
  raise "noncontiguous segment start" unless segment.fetch("start_bar") == expected_start_bar
  expected_start_bar += measures.length
  rendered_bars += measures.length
  velocity = arrangement.dig("segments", segment.fetch("id"), "velocity") || raise("missing segment velocity")
  include_turnaround = segment.fetch("optional_chord_policy") == "use_final_turnaround"

  measures.each_with_index do |measure, index|
    absolute_bar = segment.fetch("start_bar") + index
    selected_chords = measure.fetch("chord_events").reject { |chord| chord["optional"] && !include_turnaround }
    selected_chords = selected_chords.reject { |chord| chord["continues_previous"] } if arrangement.dig("rhythm", "retrigger_continuations") == false
    next_measure_continues = measures[index + 1]&.fetch("chord_events")&.all? { |chord| chord["continues_previous"] }
    selected_chords.each do |chord|

      symbol = chord.fetch("normalized_symbol")
      beat = chord.fetch("beat")
      events << {
        tick: (absolute_bar - 1) * TICKS_PER_BAR + ((beat - 1) * PPQ).to_i,
        bar: absolute_bar,
        beat: beat,
        segment: segment.fetch("id"),
        source_measure: measure.fetch("id"),
        symbol: symbol,
        slash_bass: symbol.include?("/"),
        pitch_class: authoritative_pitch_class(symbol),
        event_kind: "authoritative",
        velocity: velocity
      }
    end

    final_measure = segment.fetch("ending_policy") == "final" && index == measures.length - 1
    if rhythm_mode == "two_feel_root_fifth" && selected_chords.length == 1 && selected_chords.first.fetch("beat") == 1 && !final_measure
      symbol = selected_chords.first.fetch("normalized_symbol")
      events << {
        tick: (absolute_bar - 1) * TICKS_PER_BAR + 2 * PPQ,
        bar: absolute_bar,
        beat: 3,
        segment: segment.fetch("id"),
        source_measure: measure.fetch("id"),
        symbol: symbol,
        slash_bass: false,
        pitch_class: (chord_root_pitch_class(symbol) + 7) % 12,
        event_kind: "generated_fifth",
        velocity: [velocity - 4, 1].max
      }
    end

    if rhythm_mode == "two_feel_root_root" && selected_chords.length == 1 && selected_chords.first.fetch("beat") == 1 && !final_measure && !next_measure_continues
      symbol = selected_chords.first.fetch("normalized_symbol")
      events << {
        tick: (absolute_bar - 1) * TICKS_PER_BAR + 2 * PPQ,
        bar: absolute_bar,
        beat: 3,
        segment: segment.fetch("id"),
        source_measure: measure.fetch("id"),
        symbol: symbol,
        slash_bass: symbol.include?("/"),
        pitch_class: authoritative_pitch_class(symbol),
        event_kind: "generated_root",
        velocity: [velocity - 4, 1].max
      }
    end
  end
end

# Phrase-aware transitions are arrangement decisions, not lead-sheet facts.
# Each configured source measure receives a beat-4 approach into the next
# authoritative bass event when one actually follows. A final ending therefore
# remains untouched without requiring chart-specific stop logic in the renderer.
transition_windows = arrangement.fetch("transition_windows", [])
unless transition_windows.empty?
  authoritative = events.select { |event| event.fetch(:event_kind) == "authoritative" }.sort_by { |event| event.fetch(:tick) }
  transition_windows.each do |window|
    raise "unsupported transition pattern" unless window.fetch("pattern") == "chromatic_below_quarter"

    authoritative.each_with_index do |event, index|
      next unless event.fetch(:source_measure) == window.fetch("after_source_measure")

      same_measure_events = authoritative.select do |candidate|
        candidate.fetch(:segment) == event.fetch(:segment) && candidate.fetch(:bar) == event.fetch(:bar)
      end
      next unless event.equal?(same_measure_events.max_by { |candidate| candidate.fetch(:tick) })

      next_event = authoritative[index + 1]
      next unless next_event
      approach_tick = (event.fetch(:bar) - 1) * TICKS_PER_BAR + 3 * PPQ
      next unless approach_tick > event.fetch(:tick) && approach_tick < next_event.fetch(:tick)

      events << {
        tick: approach_tick,
        bar: event.fetch(:bar),
        beat: 4,
        segment: event.fetch(:segment),
        source_measure: event.fetch(:source_measure),
        symbol: "approach->#{next_event.fetch(:symbol)}",
        slash_bass: false,
        pitch_class: (next_event.fetch(:pitch_class) - 1) % 12,
        event_kind: "generated_chromatic_approach",
        velocity: [event.fetch(:velocity) - 6, 1].max
      }
    end
  end
end

events.sort_by! { |event| event.fetch(:tick) }
previous_note = nil
events.each do |event|
  event[:note] = choose_note(
    event.fetch(:pitch_class), low: low, high: high,
    preferred_low: preferred_low, preferred_high: preferred_high,
    previous: previous_note, octave_policy: octave_policy
  )
  previous_note = event.fetch(:note)
end
summary = plan.fetch("session_summary")
total_bars = summary.fetch("total_bars")
end_tick = total_bars * TICKS_PER_BAR
raise "musical-bar summary mismatch" unless summary.fetch("musical_bars") == rendered_bars
raise "total-bar summary mismatch" unless total_bars == count_in_bars + rendered_bars
raise "bass entered during count-in" unless events.first.fetch(:tick) == count_in_bars * TICKS_PER_BAR
raise "bass is not monophonic" unless events.group_by { |event| event.fetch(:tick) }.values.all? { |same_tick| same_tick.length == 1 }
raise "bass outside configured range" unless events.all? { |event| (low..high).cover?(event.fetch(:note)) }

track_name = arrangement.dig("tracks", 0, "track_name")
bass_events = [{tick: 0, priority: 0, data: meta(0x03, track_name)}]
channel = arrangement.dig("tracks", 0, "midi_channel") - 1
events.each_with_index do |event, index|
  next_tick = events[index + 1]&.fetch(:tick) || end_tick
  off_tick = [next_tick - RELEASE_GAP_TICKS, event.fetch(:tick) + 1].max
  bass_events << {tick: event.fetch(:tick), priority: 2, data: [0x90 | channel, event.fetch(:note), event.fetch(:velocity)].pack("C*")}
  bass_events << {tick: off_tick, priority: 1, data: [0x80 | channel, event.fetch(:note), 0].pack("C*")}
end

tempo_events = [{tick: 0, priority: 0, data: meta(0x03, "Tempo and Markers")}]
mpq = (60_000_000.0 / plan.dig("tempo", "bpm")).round
tempo_events << {tick: 0, priority: 1, data: meta(0x51, [mpq].pack("N")[1, 3])}
tempo_events << {tick: 0, priority: 2, data: meta(0x58, [4, 2, 24, 8].pack("C*"))}
tempo_events << {tick: 0, priority: 2, data: meta(0x59, key_signature_bytes(ir.dig("chart", "interpreted_key")))}
plan.fetch("markers").each do |marker|
  tempo_events << {tick: (marker.fetch("bar") - 1) * TICKS_PER_BAR, priority: 3, data: meta(0x06, marker.fetch("name"))}
end

header = "MThd".b + [6, 1, 2, PPQ].pack("Nnnn")
midi = header + track_chunk(tempo_events, end_tick) + track_chunk(bass_events, end_tick)
midi_path = project_path(arrangement.dig("output", "midi"))
audit_path = project_path(arrangement.dig("output", "audit"))
FileUtils.mkdir_p(File.dirname(midi_path))
FileUtils.mkdir_p(File.dirname(audit_path))
File.binwrite(midi_path, midi)

generated_event_audit = [
  "Generated beat-3 fifths: #{events.count { |event| event.fetch(:event_kind) == 'generated_fifth' }}"
]
if rhythm_mode == "two_feel_root_root"
  generated_event_audit << "Generated beat-3 roots: #{events.count { |event| event.fetch(:event_kind) == 'generated_root' }}"
end
generated_event_audit << "Generated phrase approaches: #{events.count { |event| event.fetch(:event_kind) == 'generated_chromatic_approach' }}"

audit = <<~TEXT
  AI Jazz Studio Bass MIDI Audit
  =============================
  Title: #{plan.fetch("title")}
  File: #{arrangement.dig("output", "midi")}
  Format: Standard MIDI File type 1
  Tracks: 2 (tempo/markers, #{track_name})
  PPQ: #{PPQ}
  Tempo: #{plan.dig("tempo", "bpm")} BPM (#{plan.dig("tempo", "source")})
  Meter: #{plan.fetch("meter")}
  Key signature: #{ir.dig("chart", "interpreted_key")}
  Total bars: #{total_bars}
  Count-in bars: #{count_in_bars}
  Bass onsets: #{events.length}
  Authoritative onsets: #{events.count { |event| event.fetch(:event_kind) == "authoritative" }}
  #{generated_event_audit.join("\n")}
  Slash-bass onsets: #{events.count { |event| event.fetch(:slash_bass) }}
  Range: MIDI #{events.map { |event| event.fetch(:note) }.min}-#{events.map { |event| event.fetch(:note) }.max}
  First bass onset: bar #{events.first.fetch(:bar)}, beat #{events.first.fetch(:beat)}
  Last bass onset: bar #{events.last.fetch(:bar)}, beat #{events.last.fetch(:beat)}
  Final bass target: #{events.last.fetch(:symbol)} -> MIDI #{events.last.fetch(:note)}

  Segment onset counts
  --------------------
  #{events.group_by { |event| event.fetch(:segment) }.map { |segment, notes| "#{segment}: #{notes.length}" }.join("\n")}

  Phrase approaches by source measure
  -----------------------------------
  #{events.select { |event| event.fetch(:event_kind) == "generated_chromatic_approach" }.group_by { |event| event.fetch(:source_measure) }.map { |measure, notes| "#{measure}: #{notes.length}" }.join("\n")}

  Bass targets (first authoritative occurrence)
  ---------------------------------------------
  #{events.select { |event| event.fetch(:event_kind) == "authoritative" }.each_with_object({}) { |event, found| found[event.fetch(:symbol)] ||= event.fetch(:note) }.map { |symbol, note| "#{symbol}: MIDI #{note}" }.join("\n")}
TEXT
File.write(audit_path, audit)

puts "WROTE #{midi_path}"
puts "WROTE #{audit_path}"
puts "#{events.length} monophonic bass onsets, #{total_bars} bars"
