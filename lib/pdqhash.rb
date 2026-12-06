require_relative "pdqhash/version"
require_relative "pdqhash/pdqhash"

module PdqHash
  # Larger images go to exactly 512x512, aspect ignored, as the reference hasher does.
  MAX_DIMENSION = 512
  META_MATCH_DISTANCE = 31
  META_MIN_QUALITY = 50

  def self.distance(hex_a, hex_b)
    (hex_a.to_i(16) ^ hex_b.to_i(16)).to_s(2).count("1")
  end
end
