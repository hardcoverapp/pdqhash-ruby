# pdqhash

Ruby bindings for [PDQ](https://github.com/facebook/ThreatExchange/tree/main/pdq), Meta's perceptual image hash, built from Meta's C++.

```ruby
gem "pdqhash", github: "hardcoverapp/pdqhash-ruby"
```

Needs a C++ compiler at install time.

## Usage

```ruby
hex, quality = PdqHash.hash_rgb(rgb_bytes, width, height)
PdqHash.distance(hex, other_hex) # 0..256
```

- Input is 8-bit RGB, row-major. Decode it yourself. Squash anything larger than 512×512 to exactly 512×512, ignoring the aspect ratio, as the reference hasher does.
- `hex` is 64 hex characters. `quality` is 0–100.
- Meta's starting thresholds: a match at distance ≤ 31 (`META_MATCH_DISTANCE`), and ignore quality ≤ 49 (`META_MIN_QUALITY`).
- Different decoders shift hashes by a few bits. Meta's conformance bar is 10 bits at quality ≥ 80.

## Development

```sh
bundle install
bundle exec rake            # compile and test
```

`ext/pdqhash/vendor/` is an unmodified copy of the upstream files the hasher needs. `vendor/REVISION` holds the upstream commit.

```sh
./update_vendor.py [ref]    # copy from upstream (default: main)
./update_vendor.py --check  # fail if vendor/ differs from REVISION
```
