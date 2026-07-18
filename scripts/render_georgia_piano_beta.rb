#!/usr/bin/env ruby

# Backward-compatible convenience entry point for the first verified beta.
ARGV.replace([
  "analysis/georgia-on-my-mind.performance.yaml",
  "analysis/georgia-on-my-mind.piano-comping.yaml"
])
load File.expand_path("render_piano_beta.rb", __dir__)
