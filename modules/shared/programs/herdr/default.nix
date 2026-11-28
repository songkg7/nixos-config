{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  herdrPkg = inputs.herdr.packages.${pkgs.stdenv.hostPlatform.system}.default;
  # This plugin has no release tags, so pin its source commit explicitly.
  herdrUsageCommit = "5ca6e9a5ab23f6787919d5e8c13823c2e82ff6ff";
  herdrSkill = pkgs.runCommand "herdr-skill.md" { } ''
    ${herdrPkg}/bin/herdr --skill > "$out"
  '';
  herdrClientEnvVars = [
    "HERDR_ENV"
    "HERDR_SOCKET_PATH"
    "HERDR_CLIENT_SOCKET_PATH"
    "HERDR_SESSION"
    "HERDR_WORKSPACE_ID"
    "HERDR_TAB_ID"
    "HERDR_PANE_ID"
    "HERDR_BIN_PATH"
    "HERDR_STARTUP_CWD"
  ];
in
{
  home.packages = [
    herdrPkg
    pkgs.nodejs_22
  ]
  ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.libnotify ];

  xdg.configFile."herdr/config.toml".source = (pkgs.formats.toml { }).generate "herdr-config.toml" {
    onboarding = false;
    ui.toast.delivery = "system";
    keys.prefix = "ctrl+a";
    # vim-herdr-navigation: Ctrl+h/j/k/l crosses nvim splits and herdr panes.
    keys.command =
      lib.mapAttrsToList
        (key: dir: {
          inherit key;
          type = "plugin_action";
          command = "vim-herdr-navigation.${dir}";
          description = "navigate ${dir} (vim/herdr)";
        })
        {
          "ctrl+h" = "left";
          "ctrl+j" = "down";
          "ctrl+k" = "up";
          "ctrl+l" = "right";
        };
  };

  # worktree-hooks: built-in defaults already copy .env/.env.local; only carry the
  # gitignored agent config a fresh quant worktree needs to behave like the main checkout.
  xdg.configFile."herdr/plugins/config/m1sk9.worktree-hooks/config.toml".source =
    (pkgs.formats.toml { }).generate "herdr-worktree-hooks-config.toml"
      {
        repos.quant.copy = [
          ".agents/skills"
          ".claude/skills"
          ".claude/hooks"
          ".claude/settings.local.json"
        ];
      };

  home.file.".agents/skills/herdr/SKILL.md".source = herdrSkill;

  home.activation.herdrUsagePlugin = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if [[ -z "''${DRY_RUN:-}" ]]; then
      if ! ${herdrPkg}/bin/herdr plugin list --json \
        | ${pkgs.jq}/bin/jq -e '
            .result.plugins[]
            | select(
                .plugin_id == "herdr-usage"
                and (
                  .source.kind == "local"
                  or (
                    .source.kind == "github"
                    and .source.owner == "itisbryan"
                    and .source.repo == "herdr-usage"
                    and .source.resolved_commit == "${herdrUsageCommit}"
                  )
                )
              )
          ' >/dev/null
      then
        ${herdrPkg}/bin/herdr plugin install itisbryan/herdr-usage \
          --ref ${herdrUsageCommit} \
          --yes
      fi
    fi
  '';

  home.activation.herdrHermesIntegration = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    hermes_cfg="$HOME/.hermes/config.yaml"
    if [[ -z "''${DRY_RUN:-}" ]] && [[ -f "$hermes_cfg" ]]; then
      ${herdrPkg}/bin/herdr integration install hermes
      ${pkgs.yq-go}/bin/yq -i '
        .terminal.client_env_passthrough = (
          (.terminal.client_env_passthrough // []) + ${builtins.toJSON herdrClientEnvVars} | unique
        )
      ' "$hermes_cfg"
      chmod 600 "$hermes_cfg"
    fi
  '';
}
