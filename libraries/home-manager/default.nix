{ pkgs, ... }:
{
  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  # shortcut: release-26.05 check-link-targets.sh runs this with no args via stray backticks (fixed on master in deeb6b7eb7); drop the guard once backported.
  home-manager.backupCommand = "${pkgs.writeShellScript "hm-backup" ''
    [ $# -eq 0 ] || exec ${pkgs.trash-cli}/bin/trash-put "$@"
  ''}";
  home-manager.sharedModules = [ ./shared-user.nix ];
}
