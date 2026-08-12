# frozen_string_literal: true

require "minitest/autorun"
require_relative "../scripts/lib/piano_voicing_engine"

class PianoVoicingEngineTest < Minitest::Test
  RULES = {
    "notes_per_chord" => {"minimum" => 3, "maximum" => 5},
    "range" => {"lowest_midi_note" => 48, "highest_midi_note" => 84},
    "preferred_center" => {"lowest_midi_note" => 60, "highest_midi_note" => 72},
    "maximum_preferred_upper_voice_motion_semitones" => 7
  }.freeze

  NEW_VOCABULARY = {
    "Fmaj9" => [0, 4, 11, 14],
    "Gdim" => [0, 3, 6],
    "Eb13" => [0, 4, 10, 21],
    "D7sus4" => [0, 5, 7, 10],
    "C7b9#5" => [0, 4, 8, 10, 13],
    "Eb6add9" => [0, 4, 7, 9, 14],
    "Db9sus4" => [0, 5, 10, 14]
  }.freeze

  def test_new_chord_families_retain_their_defined_pitch_classes
    NEW_VOCABULARY.each do |symbol, intervals|
      parsed = PianoVoicingEngine.parse(symbol)
      voicing = PianoVoicingEngine.voice(symbol, previous: nil, rules: RULES)
      expected = intervals.map { |interval| (parsed.root_pc + interval) % 12 }.uniq.sort

      assert_equal expected, voicing.map { |note| note % 12 }.uniq.sort, symbol
      assert voicing.all? { |note| (48..84).cover?(note) }, symbol
    end
  end

  def test_combined_altered_dominant_uses_five_notes
    voicing = PianoVoicingEngine.voice("C7b9#5", previous: nil, rules: RULES)

    assert_equal 5, voicing.length
  end

  def test_minor_sixth_slash_chord_keeps_printed_bass
    voicing = PianoVoicingEngine.voice("Cm6/Eb", previous: nil, rules: RULES)

    assert_equal PianoVoicingEngine::PITCH_CLASSES.fetch("Eb"), voicing.first % 12
    assert_equal [0, 3, 7, 9], voicing.map { |note| note % 12 }.uniq.sort
  end

  def test_six_nine_quality_is_not_parsed_as_a_slash_bass
    parsed = PianoVoicingEngine.parse("Eb6add9")

    assert_nil parsed.bass_pc
    assert_equal PianoVoicingEngine::PITCH_CLASSES.fetch("Eb"), parsed.root_pc
  end
end
