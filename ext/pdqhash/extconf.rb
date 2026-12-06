require "mkmf"

vendor = File.join(__dir__, "vendor")
dirs = Dir.glob(File.join(vendor, "pdq/cpp/*"))

$INCFLAGS << " -I#{vendor}"
$CXXFLAGS << " -std=c++14 -O2"
$VPATH.concat(dirs)
$srcs = ["pdqhash.cpp"] + dirs.flat_map { |dir| Dir.glob("#{dir}/*.cpp").map { File.basename(_1) } }

create_makefile("pdqhash/pdqhash")
