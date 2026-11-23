{ flake, mutation ? "" }:
let
  configs = builtins.map (home: home.config.programs.nixvim) (builtins.attrValues flake.homeConfigurations);
  observed = {
    installed = builtins.all (config: builtins.elem config.plugins.straps-suite.package config.extraPlugins
      && builtins.elem "straps-classifier" (map (plugin: plugin.pname or plugin.name) config.plugins.straps-suite.package.dependencies)) configs;
    enabled = builtins.all (config: config.plugins.straps-suite.enable && (config.plugins.straps-suite.settings.extensions.classifier or { }) != false) configs;
    setup = builtins.all (config: builtins.match ".*require\\(\"straps_suite\"\\)\\.setup\\(.*" config.extraConfigLua != null) configs;
  };
  actual = observed // (if mutation == "" then { } else { ${mutation} = false; });
in
assert builtins.all (field:
  if actual.${field} then true else throw "classifier enabled: ${field} mismatch"
) (builtins.attrNames observed);
true
