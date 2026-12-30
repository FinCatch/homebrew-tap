class FincatchIndex < Formula
  desc "FinCatch Portfolio Builder: build rules-based portfolios on FinCatch evidence, with an optional AI analyst"
  homepage "https://github.com/FinCatch/fincatch-portfolio-builder"
  url "https://github.com/FinCatch/fincatch-portfolio-builder/archive/refs/tags/v0.16.0.tar.gz"
  sha256 "05d144a35535208498c3add8e852bfacadf276e97dbfe39d5edb843a09125196"
  license "MIT"

  depends_on "python@3.12"

  def install
    python = formula_opt_bin("python@3.12")/"python3.12"
    system python, "-m", "venv", libexec
    # wheels from PyPI (pandas, numpy, scipy, pyarrow); building them from source is not practical
    system libexec/"bin/pip", "install", "--no-cache-dir", "--upgrade", "pip"
    system libexec/"bin/pip", "install", "--no-cache-dir", buildpath
    bin.install_symlink libexec/"bin/fci"
  end

  # `brew services start fincatch-index`: every 2 hours, bring the indices up to date. `fci daily` only runs
  # completed US sessions it hasn't run yet, so most firings do nothing and a laptop that slept catches up.
  service do
    run [opt_bin/"fci", "daily"]
    run_type :interval
    interval 7200
    log_path var/"log/fincatch-index.log"
    error_log_path var/"log/fincatch-index.log"
  end

  def caveats
    <<~EOS
      Add the Mac app:        fci install-app   (then open FinCatch Portfolio Builder from Launchpad or Spotlight)
      Or open it directly:    fci app           (or fci ui for a browser tab)
      Run it automatically:   brew services start fincatch-index
      Your keys, portfolios and history live in:
        ~/Library/Application Support/FinCatch Index   (macOS)
      and are kept when you upgrade or uninstall.
    EOS
  end

  test do
    assert_match "FinCatch Portfolio Builder", shell_output("#{bin}/fci --help")
    ENV["FCI_HOME"] = testpath
    system bin/"fci", "status"
    assert_path_exists testpath/"books.json"
  end
end
