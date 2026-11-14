{ flake, mutation ? "" }:
let
  host = flake.nixosConfigurations.rincewind.config;
  user = host.users.users.homelab-admin;
  observed = {
    inherit (user) isNormalUser createHome home homeMode group extraGroups;
    shell = user.shell.outPath;
    dedicatedGroup = builtins.hasAttr "homelab-admin" host.users.groups;
    supplementaryMembership = builtins.filter (name:
      builtins.elem "homelab-admin" host.users.groups.${name}.members
    ) (builtins.attrNames host.users.groups);
    trusted = builtins.elem "homelab-admin" host.nix.settings.trusted-users;
    integratedHome = builtins.hasAttr "homelab-admin" host.home-manager.users;
    standaloneHome = builtins.hasAttr "homelab-admin@rincewind" flake.homeConfigurations;
  };
  expected = {
    isNormalUser = true;
    createHome = true;
    home = "/home/homelab-admin";
    homeMode = "0700";
    group = "homelab-admin";
    extraGroups = [ ];
    shell = flake.nixosConfigurations.rincewind.pkgs.bashInteractive.outPath;
    dedicatedGroup = true;
    supplementaryMembership = [ ];
    trusted = false;
    integratedHome = false;
    standaloneHome = false;
  };
  broken = {
    isNormalUser = false;
    createHome = false;
    home = "/home/matt";
    homeMode = "0755";
    group = "users";
    extraGroups = [ "wheel" ];
    shell = "/bin/false";
    dedicatedGroup = false;
    supplementaryMembership = [ "wheel" ];
    trusted = true;
    integratedHome = true;
    standaloneHome = true;
  };
  actual = observed // (if mutation == "" then { } else { ${mutation} = broken.${mutation}; });
in
assert builtins.all (field:
  if actual.${field} == expected.${field} then true else throw "homelab-admin: ${field} mismatch"
) (builtins.attrNames expected);
true
