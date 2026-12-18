# Eval-level check: programs.tshmux.vigil.enable bridge into the vigil module.
{ pkgs, self, home-manager }:
let
  inherit (pkgs) lib;

  hm = mods: home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [
      self.homeManagerModules.default
      {
        home.username = "tester";
        home.homeDirectory = "/home/tester";
        home.stateVersion = "24.11";
      }
    ] ++ mods;
  };

  on = { programs.tshmux.enable = true; };
  vigilOn = { programs.tshmux.vigil.enable = true; };
  vigilCfg = c: c.config.programs."vigil-tmux".enable;
  line = c: lib.hasInfix "vigil.tmux" c.config.programs.tshmux.extraConfig;

  t1 = hm [ on ];
  t2 = hm [ on vigilOn ];
  t3 = hm [ { programs.tshmux.enable = false; } vigilOn ];
  t4a = hm [ on vigilOn { programs."vigil-tmux".enable = lib.mkForce false; } ];
  t4b = hm [ on { programs."vigil-tmux".enable = true; } ];

  # Fixture: option names declared on main before this change.
  fixture = [
    "enable" "installPackage" "setAsDefaultTmux" "enableShellIntegration"
    "defaultShellCommand" "enableMouse" "enableViCopyMode" "enableSessionRestore"
    "sessionRestoreInterval" "clipboard" "status" "theme" "extraConfig"
  ];
  tshmuxOpts = lib.filter (n: !(lib.hasPrefix "_" n)) (builtins.attrNames t1.options.programs.tshmux);
  baseline = home-manager.lib.homeManagerConfiguration {
    inherit pkgs;
    modules = [{ home.username = "tester"; home.homeDirectory = "/home/tester"; home.stateVersion = "24.11"; }];
  };
  newPrograms = lib.subtractLists
    (builtins.attrNames (baseline.options.programs))
    (builtins.attrNames t1.options.programs);

  results = {
    default-off = !(vigilCfg t1) && !(line t1);
    bridge-on = vigilCfg t2 && line t2;
    cascade-disabled = !(vigilCfg t3) && !(line t3);
    compat-mkforce-off = !(vigilCfg t4a) && !(line t4a);
    compat-direct-on = vigilCfg t4b && line t4b;
    old-options-kept = lib.all (n: builtins.elem n tshmuxOpts) fixture;
    only-vigil-added = lib.subtractLists fixture tshmuxOpts == [ "vigil" ];
    only-expected-namespaces = lib.sort (a: b: a < b) newPrograms == [ "tshmux" "vigil-tmux" ];
  };
in
pkgs.runCommand "tshmux-vigil-tree-check"
  {
    nativeBuildInputs = [ pkgs.jq ];
    results = builtins.toJSON results;
    passAsFile = [ "results" ];
  }
  ''
    fail=0
    for n in $(jq -r 'to_entries[] | select(.value != true) | .key' "$resultsPath"); do
      echo "FALSE: $n"; fail=1
    done
    [ "$(jq length "$resultsPath")" -gt 0 ] || { echo "empty result set"; fail=1; }
    [ "$fail" = 0 ] || exit 1
    touch $out
  ''
