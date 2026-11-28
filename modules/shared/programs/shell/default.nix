{
  lib,
  pkgs,
  profileConfig,
  ...
}:
{
  imports = [
    ./atuin.nix
    ./carapace.nix
    ./dev.nix
    ./fzf.nix
    ./starship
    ./mise.nix
    ./vpn.nix
    ./work-start.nix
    ./zoxide.nix
  ];

  home.shell.enableZshIntegration = true;

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    AUTHOR = profileConfig.user.username;
    USE_GKE_GCLOUD_AUTH_PLUGIN = "True";
    _ZO_FZF_OPTS = "--height 40% --border";
    LANG = "en_US.UTF-8";
    GUM_FILTER_REVERSE = "true";
    OMC_SHELL_READY_TIMEOUT_MS = 30000;
  };

  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/.bun/bin"
  ]
  ++ lib.optionals profileConfig.platform.isDarwin [
    "/Applications/Ghostty.app/Contents/MacOS"
    "${profileConfig.darwin.brewPrefix}/bin"
    "${profileConfig.darwin.brewPrefix}/sbin"
  ];

  home.shellAliases = {
    vi = "nvim";
    kc = "kubectl";
    ls = "lsd";
    la = "lsd -al";
    lt = "ls --tree";
    lg = "lazygit";
    cat = "bat --paging=never";
    ch = "chezmoi";
    py = "python";
    vc = "vpn warp";
    vd = "vpn off warp";
    vw = "work-start";
    h = "atsearch";
    hh = "atuin search -i";
    rm = "trash";
    pa = "pueue add --";
  };

  programs.zsh = {
    enable = true;

    # loginExtra = ''
    #   figlet -f mike "Hello $(echo Haril)" | lolcat
    # '';

    initContent = lib.mkMerge [
      (lib.mkOrder 0 ''
        # Warp terminal integration
        printf '\eP$f{"hook": "SourcedRcFileForWarp", "value": { "shell": "zsh" }}\x9c'

        figlet -f mike "Hello $(echo ${profileConfig.user.username})" | lolcat
      '')

      (lib.mkOrder 690 ''
        source <(herdr completion zsh)
        # The hermes launcher is a python wrapper, so herdr's process-name detection
        # misses it; HERDR_AGENT tells herdr which agent manifest to read. Scoped to
        # this call, so codex/claude started elsewhere are untouched.
        hermes() { HERDR_AGENT=hermes command hermes "$@"; }

        if (( $+commands[hermes] )); then
          _hermes_lazy() {
            local completion
            completion="$(command hermes completion zsh)" || return
            eval "$completion" || return
            _hermes "$@"
          }
          compdef _hermes_lazy hermes
        fi

        # Load fzf-tab after compinit, but before plugins that wrap ZLE widgets.
        source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
      '')
    ];

    syntaxHighlighting = {
      enable = true;
    };

    autosuggestion = {
      enable = true;
      strategy = [
        "completion"
        "history"
      ];
    };

    zsh-abbr = {
      enable = true;
    };

    profileExtra = lib.optionalString pkgs.stdenv.isDarwin ''
      if [[ -r "$HOME/.orbstack/shell/init.zsh" ]]; then
        source "$HOME/.orbstack/shell/init.zsh" 2>/dev/null || :
      fi

      toolboxDir="$HOME/Library/Application Support/JetBrains/Toolbox/scripts"
      if [[ -d "$toolboxDir" ]]; then
        path+=("$toolboxDir")
      fi

      # Add Obsidian to PATH for CLI access
      export PATH="$PATH:/Applications/Obsidian.app/Contents/MacOS"
    '';
    siteFunctions = {
      mkcd = ''
        mkdir -p "$1" && cd "$1"
      '';

      lk = ''
        cd "$(walk --icons "$@")"
      '';

      atsearch = ''
        atuin search "$1" --format "{host}\t{command}"
      '';

      sd = ''
        cd "$(fd . --type d | fzf)"
      '';

      prompt_context = ''
        if [[ "$USER" != "$DEFAULT_USER" || -n "$SSH_CLIENT" ]]; then
          prompt_segment black default "%(!.%{%F{yellow}%}.)$USER"
        fi
      '';
    };
  };
}
