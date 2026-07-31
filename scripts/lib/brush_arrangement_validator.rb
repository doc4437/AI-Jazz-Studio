# frozen_string_literal: true

module BrushArrangementValidator
  VERSION_CONTRACTS = {
    "0.1" => "brush_drums_v0.1",
    "0.2" => "brush_drums_v0.2",
    "0.3" => "brush_drums_v0.3",
    "0.4" => "brush_drums_v0.4"
  }.freeze
  PHRASE_PATTERNS = %w[swung_closed_hat_pickup foot_splash rimshot rimshot_swung_pickup].freeze

  module_function

  def validate!(arrangement, plan, ir, profile, plan_path:, project_path:)
    version = arrangement.fetch("arrangement_version")
    expected_renderer = VERSION_CONTRACTS.fetch(version) { raise "unsupported brush arrangement version: #{version}" }
    raise "brush renderer/version mismatch" unless arrangement.fetch("renderer") == expected_renderer
    raise "arrangement references a different plan" unless project_path.call(arrangement.fetch("performance_plan")) == plan_path
    raise "drum map is not human-confirmed" unless profile.dig("review", "status") == "human_confirmed"

    plan_segments = plan.fetch("sequence").map { |segment| segment.fetch("id") }.sort
    arrangement_segments = arrangement.fetch("segments").keys.sort
    raise "drum segment coverage mismatch" unless plan_segments == arrangement_segments

    if version == "0.4"
      pre_roll = arrangement.fetch("pre_roll")
      first_segment = plan.fetch("sequence").first.fetch("id")
      raise "pre-roll must continue the first performance segment" unless pre_roll.fetch("source_segment") == first_segment
      raise "rendered drum pre-roll requires count-in bars" unless plan.dig("count_in", "bars").positive?
      raise "performance plan does not select a rendered drum groove" unless plan.dig("count_in", "realization") == "rendered_drum_groove"
      raise "v0.4 drum track must enter during count-in" unless arrangement.dig("tracks", 0, "include_during_count_in")
    elsif arrangement.dig("tracks", 0, "include_during_count_in")
      raise "count-in drums require arrangement v0.4"
    end

    mapping = profile.fetch("confirmed_mapping")
    required_voices = [arrangement.dig("texture", "voice"), arrangement.dig("timekeeping", "voice")]
    required_voices << arrangement.dig("kick", "voice") if arrangement["kick"]
    required_voices << arrangement.dig("final_accent", "voice") if arrangement["final_accent"]
    arrangement.fetch("segments").each_value { |segment| required_voices << segment["circle_voice"] if segment["circle_voice"] }
    missing_voices = required_voices.compact.uniq.reject { |voice| mapping.key?(voice) }
    raise "unconfirmed drum-map voices: #{missing_voices.join(', ')}" unless missing_voices.empty?

    phrase_colors = arrangement.fetch("phrase_colors", [])
    raise "v0.1 cannot contain phrase colors" if version == "0.1" && !phrase_colors.empty?
    raise "expanded brush arrangement requires phrase colors" if version != "0.1" && phrase_colors.empty?
    measure_ids = ir.fetch("sections").flat_map { |section| section.fetch("measures") }.map { |measure| measure.fetch("id") }
    color_ids = phrase_colors.map { |color| color.fetch("after_source_measure") }
    raise "duplicate drum phrase-color source" unless color_ids.uniq.length == color_ids.length
    phrase_colors.each do |color|
      raise "unknown drum phrase source: #{color.fetch('after_source_measure')}" unless measure_ids.include?(color.fetch("after_source_measure"))
      raise "unsupported drum phrase pattern: #{color.fetch('pattern')}" unless PHRASE_PATTERNS.include?(color.fetch("pattern"))
    end

    if %w[0.3 0.4].include?(version)
      active_segments = arrangement.fetch("segments").values.select { |segment| segment["swing_hat_pattern"] }
      raise "v0.3 requires an active swung-time segment" if active_segments.empty?
      active_segments.each do |segment|
        raise "swung-time segment requires six velocities" unless segment.fetch("swing_hat_velocities").length == 6
      end
    end

    true
  end
end
