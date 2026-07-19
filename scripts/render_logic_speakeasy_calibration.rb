#!/usr/bin/env ruby

require "fileutils"
require "yaml"

ROOT = File.expand_path("..", __dir__)
PROFILE_PATH = File.join(ROOT, "analysis/logic-speakeasy-brushes.drum-map.yaml")
PPQ = 480
BEATS_PER_BAR = 4
TICKS_PER_BAR = PPQ * BEATS_PER_BAR

NOTE_NAMES = %w[C C# D D# E F F# G G# A A# B].freeze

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

def logic_note_name(midi_note)
  octave = (midi_note / 12) - 2
  "#{NOTE_NAMES.fetch(midi_note % 12)}#{octave}"
end

profile = YAML.safe_load(File.read(PROFILE_PATH))
calibration = profile.fetch("calibration")
first_note = calibration.fetch("first_midi_note")
last_note = calibration.fetch("last_midi_note")
count_in_bars = calibration.fetch("count_in_bars")
velocity = calibration.fetch("velocity")
channel = calibration.fetch("midi_channel") - 1
notes = (first_note..last_note).to_a
total_bars = count_in_bars + notes.length
end_tick = total_bars * TICKS_PER_BAR

tempo_events = [{tick: 0, priority: 0, data: meta(0x03, "Speakeasy Calibration Markers")}]
mpq = (60_000_000.0 / calibration.fetch("tempo_bpm")).round
tempo_events << {tick: 0, priority: 1, data: meta(0x51, [mpq].pack("N")[1, 3])}
tempo_events << {tick: 0, priority: 2, data: meta(0x58, [4, 2, 24, 8].pack("C*"))}
tempo_events << {tick: 0, priority: 3, data: meta(0x06, "COUNT IN / SILENCE")}

drum_events = [{tick: 0, priority: 0, data: meta(0x03, "Speakeasy Note Scan")}]
notes.each_with_index do |note, index|
  bar = count_in_bars + index + 1
  start_tick = (bar - 1) * TICKS_PER_BAR
  stop_tick = start_tick + TICKS_PER_BAR - 30
  label = "MIDI #{note} / #{logic_note_name(note)}"
  tempo_events << {tick: start_tick, priority: 3, data: meta(0x06, label)}
  drum_events << {tick: start_tick, priority: 2, data: [0x90 | channel, note, velocity].pack("C*")}
  drum_events << {tick: stop_tick, priority: 1, data: [0x80 | channel, note, 0].pack("C*")}
end

header = "MThd".b + [6, 1, 2, PPQ].pack("Nnnn")
midi = header + track_chunk(tempo_events, end_tick) + track_chunk(drum_events, end_tick)
midi_path = File.join(ROOT, calibration.fetch("midi"))
audit_path = File.join(ROOT, calibration.fetch("audit"))
FileUtils.mkdir_p(File.dirname(midi_path))
FileUtils.mkdir_p(File.dirname(audit_path))
File.binwrite(midi_path, midi)

audit = <<~TEXT
  AI Jazz Studio Drum-Map Calibration Audit
  =========================================
  Profile: #{profile.fetch("profile_id")}
  Target: #{profile.dig("target", "application")} / #{profile.dig("target", "instrument")} / #{profile.dig("target", "patch")}
  Expected input mapping: #{profile.dig("target", "input_mapping")}
  File: #{calibration.fetch("midi")}
  Format: Standard MIDI File type 1
  Tracks: 2 (tempo/markers, Speakeasy Note Scan)
  Tempo: #{calibration.fetch("tempo_bpm")} BPM
  Meter: 4/4
  MIDI channel: #{calibration.fetch("midi_channel")}
  Count-in/silence: #{count_in_bars} bar
  Test range: MIDI #{first_note}-#{last_note}
  Test count: #{notes.length}
  Duration: one nearly complete bar per note
  Velocity: #{velocity}

  Test sequence
  -------------
  #{notes.each_with_index.map { |note, index| "bar #{count_in_bars + index + 1}: MIDI #{note} / #{logic_note_name(note)}" }.join("\n")}

  Listening record
  ----------------
  For each useful sound, record the marker's MIDI number, Logic note name,
  articulation label, and whether the sound depends on note duration.
TEXT
File.write(audit_path, audit)

puts "WROTE #{midi_path}"
puts "WROTE #{audit_path}"
puts "#{notes.length} calibration notes across #{total_bars} bars"
