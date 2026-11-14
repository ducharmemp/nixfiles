{ flake, mutation ? "" }:
let
  homes = flake.homeConfigurations;
  target = "matt@rincewind";
  hasSecret = host: homes.${host}.config.age.secrets or { } ? llamacpp-url;
  hasSetting = host: builtins.match ".*llamacpp_base_url.*" homes.${host}.config.programs.nixvim.extraConfigLua != null;
  others = builtins.filter (host: host != target) (builtins.attrNames homes);
  observed = {
    targetSecret = hasSecret target;
    targetSetting = hasSetting target;
    otherSecrets = builtins.all (host: !(hasSecret host)) others;
    otherSettings = builtins.all (host: !(hasSetting host)) others;
    secretFile = toString homes.${target}.config.age.secrets.llamacpp-url.file == "${flake.outPath}/secrets/llamacpp-url.age";
  };
  actual = observed // (if mutation == "" then { } else { ${mutation} = false; });
in
assert builtins.all (field:
  if actual.${field} then true else throw "llamacpp URL: ${field} mismatch"
) (builtins.attrNames observed);
true
