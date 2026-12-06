RSpec.describe PdqHash do
  # Raw pixels, no decoder: this hash only changes if the vendored code does.
  let(:pattern) do
    (0...64).flat_map do |y|
      (0...64).flat_map { |x| [(x * 4) % 256, (y * 4) % 256, ((x * y) / 8) % 256] }
    end.pack("C*")
  end

  describe ".hash_rgb" do
    it "pins the hash of a fixed pattern" do
      expect(described_class.hash_rgb(pattern, 64, 64))
        .to eq(["52aab54a6955da9534aa495b925564a9996a66d589b5366bcd923265cc9b3376", 42])
    end

    it "gives a solid colour quality 0" do
      _hex, quality = described_class.hash_rgb("\x80".b * (64 * 64 * 3), 64, 64)

      expect(quality).to eq(0)
    end

    it "rejects a buffer of the wrong length" do
      expect { described_class.hash_rgb("\x00" * 10, 2, 2) }.to raise_error(ArgumentError, /2 x 2 x 3/)
    end

    it "rejects a non-positive size" do
      expect { described_class.hash_rgb("", 0, 0) }.to raise_error(ArgumentError)
    end

    it "gives the same hash across threads" do
      hashes = Array.new(4) { Thread.new { described_class.hash_rgb(pattern, 64, 64) } }.map(&:value)

      expect(hashes.uniq.size).to eq(1)
    end
  end

  describe ".distance" do
    it "counts differing bits" do
      expect(described_class.distance("f" * 64, "f" * 64)).to eq(0)
      expect(described_class.distance("0" * 64, "#{'0' * 63}7")).to eq(3)
    end
  end
end
