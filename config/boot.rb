# config/boot.rb

ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)

require "bundler/setup" # Set up gems listed in the Gemfile.

# 🔽 Add this block to load .env just once
require 'dotenv'
Dotenv.load

require "bootsnap/setup" # Speed up boot time by caching expensive operations.
