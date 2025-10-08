class Flatter < Formula
  desc "Lattice reduction tooling (flatter) — C++"
  homepage "https://github.com/keeganryan/flatter"
  head "https://github.com/keeganryan/flatter.git", branch: "main"

  depends_on "cmake" => :build
  depends_on "eigen"
  depends_on "fplll"
  depends_on "gmp"
  depends_on "llvm" # OpenMP-capable clang & libomp
  depends_on "mpfr"
  depends_on "openblas"

  def install
    llvm     = Formula["llvm"]
    gmp      = Formula["gmp"]
    mpfr     = Formula["mpfr"]
    fplll    = Formula["fplll"]
    eigen    = Formula["eigen"]
    openblas = Formula["openblas"]

    # Ensure headers/libs are visible in superenv builds
    ENV.append "CPPFLAGS", "-I#{mpfr.opt_include} -I#{gmp.opt_include}"
    ENV.append "LDFLAGS",  "-L#{mpfr.opt_lib} -L#{gmp.opt_lib}"

    prefixes = [
      llvm.opt_prefix, gmp.opt_prefix, mpfr.opt_prefix,
      fplll.opt_prefix, eigen.opt_prefix, openblas.opt_prefix
    ]

    common_inc = "-I#{mpfr.opt_include} -I#{gmp.opt_include}"
    common_ld  = "-L#{mpfr.opt_lib} -L#{gmp.opt_lib}"

    args = std_cmake_args + %W[
      -DCMAKE_C_COMPILER=#{llvm.opt_bin}/clang
      -DCMAKE_CXX_COMPILER=#{llvm.opt_bin}/clang++
      -DCMAKE_PREFIX_PATH=#{prefixes.join(";")}
      -DOpenMP_C_FLAGS=-fopenmp
      -DOpenMP_CXX_FLAGS=-fopenmp
      -DOpenMP_CXX_LIB_NAMES=omp
      -DOpenMP_omp_LIBRARY=#{llvm.opt_lib}/libomp.dylib
      -DCMAKE_CXX_FLAGS=-Wno-error=overloaded-virtual\ #{common_inc}
      -DCMAKE_C_FLAGS=#{common_inc}
      -DCMAKE_EXE_LINKER_FLAGS=#{common_ld}
      -DCMAKE_SHARED_LINKER_FLAGS=#{common_ld}
      -DCMAKE_INSTALL_RPATH=#{lib};#{llvm.opt_lib}
    ]

    system "cmake", "-S", ".", "-B", "build", *args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    assert_match "Usage", shell_output("#{bin}/flatter -h")
  end
end
