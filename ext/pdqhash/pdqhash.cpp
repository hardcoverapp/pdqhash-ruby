#include <ruby.h>
#include <ruby/thread.h>
#include <pdq/cpp/hashing/pdqhashing.h>
#include <stdexcept>
#include <string>
#include <vector>

namespace hashing = facebook::pdq::hashing;

namespace {

struct HashJob {
  std::vector<uint8_t> pixels;
  int rows;
  int cols;
  std::string hex;
  int quality = 0;
  std::string error;
};

void* hash_without_gvl(void* arg) {
  auto* job = static_cast<HashJob*>(arg);
  try {
    std::vector<float> luma(static_cast<size_t>(job->rows) * job->cols);
    std::vector<float> scratch(luma.size());
    uint8_t* p = job->pixels.data();
    hashing::fillFloatLumaFromRGB(p, p + 1, p + 2, job->rows, job->cols, job->cols * 3, 3, luma.data());

    float b64x64[64][64], b16x64[16][64], b16x16[16][16];
    hashing::Hash256 hash;
    hashing::pdqHash256FromFloatLuma(
        luma.data(), scratch.data(), job->rows, job->cols, b64x64, b16x64, b16x16, hash, job->quality);
    job->hex = hash.format();
  } catch (const std::exception& e) {
    job->error = e.what();
  }
  return nullptr;
}

// PdqHash.hash_rgb(rgb, width, height) -> [hex, quality]
VALUE hash_rgb(VALUE, VALUE rgb, VALUE width, VALUE height) {
  StringValue(rgb);
  const int cols = NUM2INT(width);
  const int rows = NUM2INT(height);
  if (cols <= 0 || rows <= 0 || RSTRING_LEN(rgb) != static_cast<long>(rows) * cols * 3) {
    rb_raise(rb_eArgError, "expected %d x %d x 3 bytes of RGB, got %ld", cols, rows, RSTRING_LEN(rgb));
  }

  HashJob job;
  job.rows = rows;
  job.cols = cols;
  const auto* src = reinterpret_cast<const uint8_t*>(RSTRING_PTR(rgb));
  job.pixels.assign(src, src + RSTRING_LEN(rgb));

  rb_thread_call_without_gvl(hash_without_gvl, &job, RUBY_UBF_IO, nullptr);

  if (!job.error.empty()) rb_raise(rb_eRuntimeError, "PDQ failed: %s", job.error.c_str());
  return rb_ary_new_from_args(2, rb_str_new(job.hex.data(), job.hex.size()), INT2NUM(job.quality));
}

} // namespace

extern "C" void Init_pdqhash() {
  VALUE mod = rb_define_module("PdqHash");
  rb_define_singleton_method(mod, "hash_rgb", RUBY_METHOD_FUNC(hash_rgb), 3);
}
