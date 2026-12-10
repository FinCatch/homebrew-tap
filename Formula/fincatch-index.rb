class FincatchIndex < Formula
  desc "Build and run your own stock index on FinCatch data, with an optional LLM agent analyst"
  homepage "https://github.com/FinCatch/fincatch-index-app"
  url "https://github.com/FinCatch/fincatch-index-app/archive/refs/tags/v0.1.0.tar.gz"
  sha256 "5864faa3420922dc94806a0f89c1fbb716bd45614ceb2e34163a2904183480e1"

  depends_on "python@3.12"

  def install
    python = Formula["python@3.12"].opt_bin/"python3.12"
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
      Start the app:          fci ui
      Run it automatically:   brew services start fincatch-index
      Your keys, indices and history live in:
        ~/Library/Application Support/FinCatch Index   (macOS)
      and are kept when you upgrade or uninstall.
    EOS
  end

  test do
    assert_match "FinCatch Index app", shell_output("#{bin}/fci --help")
    ENV["FCI_HOME"] = testpath
    system bin/"fci", "status"
    assert_predicate testpath/"books.json", :exist?
  end
end
