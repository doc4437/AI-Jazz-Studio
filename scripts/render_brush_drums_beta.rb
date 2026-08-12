#!/usr/bin/env ruby

require "fileutils"
require "yaml"
require_relative "lib/brush_arrangement_validator"

ROOT = File.expand_path("..", __dir__)
PPQ = 480
BEATS_PER_BAR = 4
TICKS_PER_BAR = PPQ * BEATS_PER_BAR
RELEASE_GAP_TICKS = PPQ / 16
HIT_LENGTH_TICKS = PPQ / 8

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

def key_signature_bytes(key)
  signatures = {
    "C major" => 0, "G major" => 1, "D major" => 2, "A major" => 3,
    "E major" => 4, "B major" => 5, "F# major" => 6, "C# major" => 7,
    "F major" => -1, "Bb major" => -2, "Eb major" => -3, "Ab major" => -4,
    "Db major" => -5, "Gb major" => -6, "Cb major" => -7
  }
  [signatures.fetch(key) & 0xff, 0].pack("C*")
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

plan_path = project_path(ARGV[0] || abort("usage: #{$PROGRAM_NAME} PERFORMANCE_PLAN DRUM_ARRANGEMENT"))
arrangement_path = project_path(ARGV[1] || abort("usage: #{$PROGRAM_NAME} PERFORMANCE_PLAN DRUM_ARRANGEMENT"))
plan = YAML.safe_load(File.read(plan_path))
arrangement = YAML.safe_load(File.read(arrangement_path))
profile = YAML.safe_load(File.read(project_path(arrangement.fetch("drum_map_profile"))))
ir = YAML.safe_load(File.read(project_path(plan.dig("source_ir", "path"))))

BrushArrangementValidator.validate!(arrangement, plan, ir, profile, plan_path: plan_path, project_path: method(:project_path))
version = arrangement.fetch("arrangement_version")
expected_renderer = {
  "0.1" => "brush_drums_v0.1",
  "0.2" => "brush_drums_v0.2",
  "0.3" => "brush_drums_v0.3",
  "0.4" => "brush_drums_v0.4"
}.fetch(version) do
  raise "unsupported brush arrangement version: #{version}"
end
raise "brush renderer/version mismatch" unless arrangement.fetch("renderer") == expected_renderer
raise "performance plan is not human-confirmed" unless plan.dig("review", "status") == "human_confirmed"
raise "unsupported meter" unless plan.fetch("meter") == "4/4"
raise "unexpected texture mode" unless arrangement.dig("texture", "realization") == "one_held_note_per_segment"
raise "unexpected circle release gap" unless arrangement.dig("texture", "release_gap_note_value") == "1/64"
raise "unexpected hi-hat length" unless arrangement.dig("timekeeping", "note_length_note_value") == "1/32"
raise "v0.1 hi-hat beats changed" unless arrangement.dig("timekeeping", "beats") == [2, 4]
if version == "0.1"
  raise "v0.1 orchestration must remain minimal" unless arrangement.fetch("orchestration").values.all? { |value| value == false }
end

mapping = profile.fetch("confirmed_mapping")
hi_hat_note = mapping.fetch(arrangement.dig("timekeeping", "voice"))
channel = arrangement.dig("tracks", 0, "midi_channel") - 1
count_in_bars = plan.dig("count_in", "bars")
total_bars = plan.dig("session_summary", "total_bars")
end_tick = total_bars * TICKS_PER_BAR
events = []
measure_occurrences = []
expected_start_bar = count_in_bars + 1
rendered_bars = 0
pre_roll = arrangement["pre_roll"]

if pre_roll
  source_segment = pre_roll.fetch("source_segment")
  settings = arrangement.dig("segments", source_segment) || raise("missing pre-roll source settings")

  (1..count_in_bars).each do |absolute_bar|
    if pre_roll.fetch("include_timekeeping")
      arrangement.dig("timekeeping", "beats").each do |beat|
        tick = (absolute_bar - 1) * TICKS_PER_BAR + (beat - 1) * PPQ
        events << {
          tick: tick, off_tick: tick + HIT_LENGTH_TICKS,
          note: hi_hat_note, velocity: settings.fetch("hi_hat_velocity"),
          kind: "hi_hat_foot_close", segment: "pre-roll", bar: absolute_bar, beat: beat
        }
      end
    end

    if pre_roll.fetch("include_kick")
      kick_beats = settings["kick_beats"] || arrangement.dig("kick", "beats")
      kick_beats.each do |beat|
        tick = (absolute_bar - 1) * TICKS_PER_BAR + (beat - 1) * PPQ
        velocity = settings.fetch("kick_velocities")[beat - 1] if settings["kick_velocities"]
        velocity ||= settings.fetch(beat == 1 ? "beat_1_velocity" : "beat_3_velocity")
        events << {
          tick: tick, off_tick: tick + HIT_LENGTH_TICKS,
          note: mapping.fetch(arrangement.dig("kick", "voice")),
          velocity: velocity, kind: "feathered_kick",
          segment: "pre-roll", bar: absolute_bar, beat: beat
        }
      end
    end

    if pre_roll.fetch("include_swing_hat_pattern") && settings["swing_hat_pattern"]
      swing_positions = [[1, 0], [2, 0], [2, PPQ * 2 / 3], [3, 0], [4, 0], [4, PPQ * 2 / 3]]
      swing_positions.each_with_index do |(beat, offset), hit_index|
        tick = (absolute_bar - 1) * TICKS_PER_BAR + (beat - 1) * PPQ + offset
        events << {
          tick: tick, off_tick: tick + HIT_LENGTH_TICKS,
          note: mapping.fetch("hi_hat_closed"),
          velocity: settings.fetch("swing_hat_velocities").fetch(hit_index),
          kind: "swing_hat_time", segment: "pre-roll",
          bar: absolute_bar, beat: offset.zero? ? beat : "#{beat}-triplet-and"
        }
      end
    end
  end
end

plan.fetch("sequence").each do |segment|
  measures = traversal(ir, segment.fetch("source_traversal")) * segment.fetch("repetitions")
  form_bars = measures.length
  raise "noncontiguous segment start" unless segment.fetch("start_bar") == expected_start_bar
  expected_start_bar += form_bars
  rendered_bars += form_bars
  settings = arrangement.dig("segments", segment.fetch("id")) || raise("missing drum segment settings")
  start_tick = (segment.fetch("start_bar") - 1) * TICKS_PER_BAR
  segment_end_tick = start_tick + form_bars * TICKS_PER_BAR
  circle_voice = settings["circle_voice"] || arrangement.dig("texture", "voice")
  circle_note = mapping.fetch(circle_voice)

  circle_start_tick = if pre_roll && pre_roll.fetch("source_segment") == segment.fetch("id")
                        0
                      else
                        start_tick
                      end
  circle_start_bar = circle_start_tick.zero? ? 1 : segment.fetch("start_bar")
  events << {
    tick: circle_start_tick, off_tick: segment_end_tick - RELEASE_GAP_TICKS,
    note: circle_note, velocity: settings.fetch("circle_velocity"),
    kind: "held_circle", voice: circle_voice,
    segment: segment.fetch("id"), bar: circle_start_bar, beat: 1
  }

  measures.each_with_index do |measure, bar_offset|
    absolute_bar = segment.fetch("start_bar") + bar_offset
    measure_occurrences << {
      source_measure: measure.fetch("id"), bar: absolute_bar,
      segment: segment.fetch("id"), ending_policy: segment.fetch("ending_policy")
    }
    arrangement.dig("timekeeping", "beats").each do |beat|
      tick = (absolute_bar - 1) * TICKS_PER_BAR + (beat - 1) * PPQ
      events << {
        tick: tick, off_tick: tick + HIT_LENGTH_TICKS,
        note: hi_hat_note, velocity: settings.fetch("hi_hat_velocity"),
        kind: "hi_hat_foot_close", segment: segment.fetch("id"), bar: absolute_bar, beat: beat
      }
    end

    if %w[0.2 0.3 0.4].include?(version)
      kick_beats = settings["kick_beats"] || arrangement.dig("kick", "beats")
      kick_beats.each do |beat|
        tick = (absolute_bar - 1) * TICKS_PER_BAR + (beat - 1) * PPQ
        velocity = settings.fetch("kick_velocities")[beat - 1] if settings["kick_velocities"]
        velocity ||= settings.fetch(beat == 1 ? "beat_1_velocity" : "beat_3_velocity")
        events << {
          tick: tick, off_tick: tick + HIT_LENGTH_TICKS,
          note: mapping.fetch(arrangement.dig("kick", "voice")),
          velocity: velocity, kind: "feathered_kick",
          segment: segment.fetch("id"), bar: absolute_bar, beat: beat
        }
      end

      if %w[0.3 0.4].include?(version) && settings["swing_hat_pattern"]
        swing_positions = [[1, 0], [2, 0], [2, PPQ * 2 / 3], [3, 0], [4, 0], [4, PPQ * 2 / 3]]
        swing_positions.each_with_index do |(beat, offset), hit_index|
          tick = (absolute_bar - 1) * TICKS_PER_BAR + (beat - 1) * PPQ + offset
          events << {
            tick: tick, off_tick: tick + HIT_LENGTH_TICKS,
            note: mapping.fetch("hi_hat_closed"),
            velocity: settings.fetch("swing_hat_velocities").fetch(hit_index),
            kind: "swing_hat_time", segment: segment.fetch("id"),
            bar: absolute_bar, beat: offset.zero? ? beat : "#{beat}-triplet-and"
          }
        end
      end
    end
  end
end

if %w[0.2 0.3 0.4].include?(version)
  arrangement.fetch("phrase_colors").each do |color|
    measure_occurrences.each do |occurrence|
      next unless occurrence.fetch(:source_measure) == color.fetch("after_source_measure")
      next if color["continuing_only"] && occurrence.fetch(:ending_policy) == "final"

      tick = (occurrence.fetch(:bar) - 1) * TICKS_PER_BAR + 3 * PPQ
      settings = arrangement.dig("segments", occurrence.fetch(:segment))
      if %w[swung_closed_hat_pickup foot_splash].include?(color.fetch("pattern"))
        events.reject! do |event|
          event.fetch(:kind) == "hi_hat_foot_close" &&
            event.fetch(:segment) == occurrence.fetch(:segment) &&
            event.fetch(:bar) == occurrence.fetch(:bar) && event.fetch(:beat) == 4
        end
      end
      if %w[foot_splash rimshot_swung_pickup swung_closed_hat_pickup].include?(color.fetch("pattern"))
        events.reject! do |event|
          event.fetch(:kind) == "swing_hat_time" &&
            event.fetch(:segment) == occurrence.fetch(:segment) &&
            event.fetch(:bar) == occurrence.fetch(:bar) &&
            event.fetch(:tick) >= tick
        end
      end
      case color.fetch("pattern")
      when "swung_closed_hat_pickup"
        [tick, tick + (PPQ * 2 / 3)].each_with_index do |hit_tick, index|
          events << {
            tick: hit_tick, off_tick: hit_tick + HIT_LENGTH_TICKS,
            note: mapping.fetch("hi_hat_closed"),
            velocity: settings.fetch("color_velocity") - index * 3,
            kind: "swung_closed_hat_pickup", segment: occurrence.fetch(:segment),
            bar: occurrence.fetch(:bar), beat: index.zero? ? 4 : "4-triplet-and"
          }
        end
      when "foot_splash"
        events << {
          tick: tick, off_tick: tick + HIT_LENGTH_TICKS,
          note: mapping.fetch("hi_hat_foot_splash"), velocity: settings.fetch("color_velocity"),
          kind: "foot_splash", segment: occurrence.fetch(:segment), bar: occurrence.fetch(:bar), beat: 4
        }
      when "rimshot"
        events << {
          tick: tick, off_tick: tick + HIT_LENGTH_TICKS,
          note: mapping.fetch("snare_rimshot"), velocity: settings.fetch("rimshot_velocity"),
          kind: "rimshot", segment: occurrence.fetch(:segment), bar: occurrence.fetch(:bar), beat: 4
        }
      when "rimshot_swung_pickup"
        events << {
          tick: tick, off_tick: tick + HIT_LENGTH_TICKS,
          note: mapping.fetch("snare_rimshot"), velocity: settings.fetch("rimshot_velocity"),
          kind: "rimshot", segment: occurrence.fetch(:segment), bar: occurrence.fetch(:bar), beat: 4
        }
        events << {
          tick: tick + (PPQ * 2 / 3), off_tick: tick + (PPQ * 2 / 3) + HIT_LENGTH_TICKS,
          note: mapping.fetch("hi_hat_closed"), velocity: settings.fetch("color_velocity"),
          kind: "swung_closed_hat_pickup", segment: occurrence.fetch(:segment),
          bar: occurrence.fetch(:bar), beat: "4-triplet-and"
        }
      else
        raise "unsupported phrase color: #{color.fetch('pattern')}"
      end
    end
  end

  final_bar = total_bars
  final_settings = arrangement.dig("segments", plan.fetch("sequence").last.fetch("id"))
  final_accent_placement = arrangement.dig("final_accent", "placement")
  final_accent_bar = if final_accent_placement == "final_harmonic_onset"
                       final_segment_id = plan.fetch("sequence").last.fetch("id")
                       final_occurrences = measure_occurrences.select { |occurrence| occurrence.fetch(:segment) == final_segment_id }
                       final_occurrences.reverse_each.find do |occurrence|
                         section = ir.fetch("sections").find do |candidate|
                           candidate.fetch("measures").any? { |measure| measure.fetch("id") == occurrence.fetch(:source_measure) }
                         end
                         measure = section.fetch("measures").find { |candidate| candidate.fetch("id") == occurrence.fetch(:source_measure) }
                         measure.fetch("chord_events").any? { |chord| !chord["continues_previous"] }
                       end.fetch(:bar)
                     else
                       final_bar
                     end
  final_tick = (final_accent_bar - 1) * TICKS_PER_BAR
  events << {
    tick: final_tick, off_tick: final_tick + HIT_LENGTH_TICKS,
    note: mapping.fetch(arrangement.dig("final_accent", "voice")),
    velocity: final_settings.fetch("final_accent_velocity"), kind: "final_accent",
    segment: plan.fetch("sequence").last.fetch("id"), bar: final_accent_bar, beat: 1
  }
end

raise "musical-bar summary mismatch" unless rendered_bars == plan.dig("session_summary", "musical_bars")
expected_first_drum_tick = pre_roll ? 0 : count_in_bars * TICKS_PER_BAR
raise "unexpected first drum onset" unless events.map { |event| event.fetch(:tick) }.min == expected_first_drum_tick
raise "event exceeds session" unless events.all? { |event| event.fetch(:off_tick) <= end_tick }
raise "nonpositive drum duration" unless events.all? { |event| event.fetch(:off_tick) > event.fetch(:tick) }
duplicate_triggers = events.group_by { |event| [event.fetch(:tick), event.fetch(:note)] }.select { |_key, same| same.length > 1 }
raise "duplicate drum trigger at identical tick and note: #{duplicate_triggers.keys.inspect}" unless duplicate_triggers.empty?

track_name = arrangement.dig("tracks", 0, "track_name")
drum_events = [{tick: 0, priority: 0, data: meta(0x03, track_name)}]
events.each do |event|
  drum_events << {tick: event.fetch(:tick), priority: 2, data: [0x90 | channel, event.fetch(:note), event.fetch(:velocity)].pack("C*")}
  drum_events << {tick: event.fetch(:off_tick), priority: 1, data: [0x80 | channel, event.fetch(:note), 0].pack("C*")}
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
midi = header + track_chunk(tempo_events, end_tick) + track_chunk(drum_events, end_tick)
midi_path = project_path(arrangement.dig("output", "midi"))
audit_path = project_path(arrangement.dig("output", "audit"))
FileUtils.mkdir_p(File.dirname(midi_path))
FileUtils.mkdir_p(File.dirname(audit_path))
File.binwrite(midi_path, midi)

count_in_audit = ["Count-in bars: #{count_in_bars}"]
if pre_roll
  count_in_audit << "Count-in realization: #{plan.dig('count_in', 'realization')}"
  count_in_audit << "Pre-roll onsets: #{events.count { |event| event.fetch(:bar) <= count_in_bars }}"
end

audit = <<~TEXT
  AI Jazz Studio Brush Drum MIDI Audit
  ===================================
  Title: #{plan.fetch("title")}
  File: #{arrangement.dig("output", "midi")}
  Drum map: #{profile.fetch("profile_id")}
  Target patch: #{profile.dig("target", "patch")}
  Format: Standard MIDI File type 1
  Tracks: 2 (tempo/markers, #{track_name})
  Tempo: #{plan.dig("tempo", "bpm")} BPM
  Meter: #{plan.fetch("meter")}
  Total bars: #{total_bars}
  #{count_in_audit.join("\n")}
  Held-circle events: #{events.count { |event| event.fetch(:kind) == "held_circle" }}
  Pedal-hi-hat events: #{events.count { |event| event.fetch(:kind) == "hi_hat_foot_close" }}
  Feathered-kick events: #{events.count { |event| event.fetch(:kind) == "feathered_kick" }}
  Swing-time events: #{events.count { |event| event.fetch(:kind) == "swing_hat_time" }}
  Phrase-color events: #{events.count { |event| %w[swung_closed_hat_pickup foot_splash rimshot].include?(event.fetch(:kind)) }}
  Final-accent events: #{events.count { |event| event.fetch(:kind) == "final_accent" }}
  Total drum onsets: #{events.length}
  Hi-hat mapping: #{arrangement.dig("timekeeping", "voice")} -> MIDI #{hi_hat_note}
  First onset: bar #{events.min_by { |event| event.fetch(:tick) }.fetch(:bar)}, beat 1
  Final circle release gap: #{RELEASE_GAP_TICKS} ticks

  Segment event counts
  --------------------
  #{events.group_by { |event| event.fetch(:segment) }.map { |segment, segment_events| "#{segment}: #{segment_events.length}" }.join("\n")}

  Event-kind counts
  -----------------
  #{events.group_by { |event| event.fetch(:kind) }.map { |kind, kind_events| "#{kind}: #{kind_events.length}" }.join("\n")}
TEXT
File.write(audit_path, audit)

puts "WROTE #{midi_path}"
puts "WROTE #{audit_path}"
puts "#{events.length} drum onsets across #{total_bars} bars"
