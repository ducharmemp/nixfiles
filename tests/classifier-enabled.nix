{ flake, mutation ? "" }:
let
  configs = builtins.map (home: home.config.programs.nixvim) (builtins.attrValues flake.homeConfigurations);
  observed = {
    installed = builtins.all (config: builtins.elem config.plugins.straps-classifier.package config.extraPlugins) configs;
    enabled = builtins.all (config: config.plugins.straps-classifier.enable) configs;
    setup = builtins.all (config: builtins.match ".*straps_classifier.*" config.extraConfigLua != null) configs;
  };
  actual = observed // (if mutation == "" then { } else { ${mutation} = false; });
in
assert builtins.all (field:
  if actual.${field} then true else throw "classifier enabled: ${field} mismatch"
) (builtins.attrNames observed);
true
