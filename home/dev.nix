# Research and writing toolchains: Python, Julia, LaTeX, presenterm
{
  lib,
  pkgs,
  ...
}: {
  home.packages = [
    (pkgs.python3Packages.toPythonApplication pkgs.python3Packages.weasyprint)
    (pkgs.python3.withPackages (ps: [
      ps.dbus-python
    ]))
    pkgs.julia-bin
    pkgs.presenterm
  ];

  # --- Python ---

  programs.uv = {
    enable = true;
    package = pkgs.unstable.uv;

    # Needs home-manager > release-26.05: these options landed in
    # nix-community/home-manager#9507, merged to master 2026-06-17, after
    # 26.05 branched.
    # https://github.com/nix-community/home-manager/pull/9507
    # python = {
    #   versions = ["3.14"];
    #   default = ["3.14"];
    #   prune = true;
    # };
    #
    # tool = {
    #   packages = [];
    #   prune = true;
    # };
  };

  # --- Julia ---
  home.sessionVariables = {
    JULIA_EDITOR = "nvim";
    JULIA_PKG_PRESERVE_TIERED_INSTALLED = "true";
    JULIA_STACKTRACE_ABBREVIATED = "true";
    # juliacall (Python interop) should reuse the system julia
    PYTHON_JULIAPKG_EXE = "${pkgs.julia-bin}/bin/julia";
  };

  home.file.".julia/config/startup.jl".text = ''
    try
        using Pkg

        STARTUP_PKGS = ["Revise", "OhMyREPL", "AbbreviatedStackTraces"]

        missing_pkgs = [pkg for pkg in STARTUP_PKGS if Base.identify_package(pkg) === nothing]

        if !isempty(missing_pkgs)
            @info "Installing missing startup packages to default environment: $(missing_pkgs)..."
            saved_active_project = Base.ACTIVE_PROJECT[]
            try
                Base.ACTIVE_PROJECT[] = first(Base.load_path())
                Pkg.add(missing_pkgs)
            finally
                Base.ACTIVE_PROJECT[] = saved_active_project
            end
        end

        using Revise
        using OhMyREPL

        saved_stderr = stderr
        redirect_stderr(devnull)
        try
            using AbbreviatedStackTraces
        finally
            redirect_stderr(saved_stderr)
        end

    catch e
        @warn "Failed to load startup packages" exception=(e, catch_backtrace())
    end
  '';

  # --- LaTeX ---
  programs.texlive = {
    enable = true;
    packageSet = pkgs.texlive;
    extraPackages = tpkgs: {
      inherit
        (tpkgs)
        scheme-medium
        latexmk
        beamertheme-metropolis
        fira
        biblatex
        biber
        ;
    };
  };

  xdg.configFile."latexmk/latexmkrc".text = ''
    $pdf_mode = 1;
    set_tex_cmds('-interaction=nonstopmode -synctex=1 %O %S');
    $aux_dir = ".build";
    $out_dir = ".";
    $bibtex_use = 2;
    $clean_ext = "bbl synctex.gz run.xml %R-blx.bib";
  '';

  # PDF viewer for latex usage
  programs.zathura = {
    enable = true;

    options = {
      synctex = true;
      synctex-editor-command = "${lib.getExe pkgs.texlab} inverse-search -i %{input} -l %{line}";
      database = "sqlite";
      pages-per-row = 1;
    };
  };

  # --- Presentations ---
  xdg.configFile = {
    "presenterm/themes/dark-transparent.yaml".source = ./presenterm/dark-transparent.yaml;
    "presenterm/themes/light-transparent.yaml".source = ./presenterm/light-transparent.yaml;

    "presenterm/config.yaml".text = ''
      defaults:
        theme: light-transparent
        max_columns: 80
        max_columns_alignment: center
        max_rows: 20
        max_rows_alignment: center
      export:
        pauses: new_slide
        dimensions:
          columns: 80
          rows: 20
    '';
  };
}
