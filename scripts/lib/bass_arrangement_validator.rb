# frozen_string_literal: true

module BassArrangementValidator
  VERSION_CONTRACTS = {
    "0.1" => ["bass_guide_v0.1", "sustain_to_next_chord", false],
    "0.2" => ["bass_guide_v0.2", "two_feel_root_fifth", false],
    "0.3" => ["bass_guide_v0.3", "two_feel_root_fifth", true],
    "0.4" => ["bass_guide_v0.4", "two_feel_root_root", false]
  }.freeze
  TRANSITION_PATTERNS = ["chromatic_below_quarter"].freeze

  module_function

  def validate!(arrangement, plan, ir, plan_path:, project_path:)
    version = arrangement.fetch("arrangement_version")
    renderer, rhythm_mode, transitions_required = VERSION_CONTRACTS.fetch(version) do
      raise "unsupported bass arrangement version: #{version}"
    end
    raise "renderer/version mismatch" unless arrangement.fetch("renderer") == renderer
    raise "rhythm/version mismatch" unless arrangement.dig("rhythm", "mode") == rhythm_mode
    raise "arrangement references a different plan" unless project_path.call(arrangement.fetch("performance_plan")) == plan_path
    raise "slash-bass precedence is required" unless arrangement.dig("pitch", "slash_bass_precedence")
    raise "unexpected release gap" unless arrangement.dig("rhythm", "release_gap_note_value") == "1/64"

    low = arrangement.dig("pitch", "lowest_midi_note")
    high = arrangement.dig("pitch", "highest_midi_note")
    raise "invalid bass range" unless low.is_a?(Integer) && high.is_a?(Integer) && (0..127).cover?(low) && (0..127).cover?(high) && low < high
    preferred_low = arrangement.dig("pitch", "preferred_lowest_midi_note") || low
    preferred_high = arrangement.dig("pitch", "preferred_highest_midi_note") || high
    raise "invalid preferred bass range" unless low <= preferred_low && preferred_low <= preferred_high && preferred_high <= high

    plan_segments = plan.fetch("sequence").map { |segment| segment.fetch("id") }.sort
    arrangement_segments = arrangement.fetch("segments").keys.sort
    raise "bass segment coverage mismatch" unless plan_segments == arrangement_segments

    windows = arrangement.fetch("transition_windows", [])
    raise "v0.3 requires transition windows" if transitions_required && windows.empty?
    raise "transition windows are not allowed before v0.3" if !transitions_required && !windows.empty?
    measure_ids = ir.fetch("sections").flat_map { |section| section.fetch("measures") }.map { |measure| measure.fetch("id") }
    window_ids = windows.map { |window| window.fetch("after_source_measure") }
    raise "duplicate transition window" unless window_ids.uniq.length == window_ids.length
    windows.each do |window|
      raise "unknown transition source measure: #{window.fetch('after_source_measure')}" unless measure_ids.include?(window.fetch("after_source_measure"))
      raise "unsupported transition pattern: #{window.fetch('pattern')}" unless TRANSITION_PATTERNS.include?(window.fetch("pattern"))
    end

    true
  end
end
