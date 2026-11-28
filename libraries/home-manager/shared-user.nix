{
  inputs,
  pkgs,
  profileConfig,
  ...
}:
{
  imports = [
    inputs.nixvim.homeModules.nixvim
    inputs.agenix.homeManagerModules.default
    ../../modules/shared/programs/vim
    ../../modules/shared/programs/ai
    ../../modules/shared/programs/git
    ../../modules/shared/programs/bat
    ../../modules/shared/programs/yazi
    ../../modules/shared/programs/shell
    ../../modules/shared/programs/nix
    ../../modules/shared/programs/direnv
    ../../modules/shared/programs/kubernetes
    ../../modules/shared/programs/aws
    ../../modules/shared/programs/age
    ../../modules/shared/programs/bitwarden
    ../../modules/shared/programs/gpg
    ../../modules/shared/programs/tmux
    ../../modules/shared/programs/zellij
    ../../modules/shared/programs/herdr
  ];

  home.username = profileConfig.user.username;
  home.homeDirectory = profileConfig.user.homeDirectory;
  home.stateVersion = profileConfig.home.stateVersion;

  home.packages = with pkgs; [
    inputs.herdr.packages.${stdenv.hostPlatform.system}.default
    duckdb
    mongosh
    ngrok
    ripgrep
    fd
    glow
    tokei
    semgrep
    gitleaks
    marp-cli
    rtk
  ];

  programs.bitwarden-cli.enable = profileConfig.passwordManager.enableBitwardenCli;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
  };
}
