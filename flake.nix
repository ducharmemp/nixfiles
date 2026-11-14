{
  description = "Matt DuCharme's Nix Configs";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-master.url = "github:nixos/nixpkgs/69cbb6b7b66d93fd1b239ecb95bdd3ac827daf24";

    flake-parts.url = "github:hercules-ci/flake-parts";
    flake-parts.inputs.nixpkgs-lib.follows = "nixpkgs";

    import-tree.url = "github:vic/import-tree";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    # Home manager
    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    unstable-home-manager.url = "github:nix-community/home-manager/master";
    unstable-home-manager.inputs.nixpkgs.follows = "unstable";

    # Darwin
    nix-darwin.url = "github:LnL7/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    nixos-hardware.url = "github:NixOS/nixos-hardware";

    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "unstable";

    wezterm.url = "github:wez/wezterm?dir=nix";
    wezterm.inputs.nixpkgs.follows = "nixpkgs";
    ghostty.url = "github:ghostty-org/ghostty";
    ghostty.inputs.nixpkgs.follows = "nixpkgs";

    dms.url = "github:duxlabs-dev/dux-shell/stable";
    dms.inputs.nixpkgs.follows = "unstable";

    expert.url = "github:elixir-lang/expert";
    ponies-nix.url = "github:ducharmemp/ponies-nix";

    hister.url = "github:asciimoo/hister/v0.18.0";
    hister.inputs.nixpkgs.follows = "nixpkgs";

    catppuccin.url = "github:catppuccin/nix/release-26.05";

    # Private repo, so ssh instead of the github: fetcher.
    straps.url = "git+ssh://git@github.com/ducharmemp/straps";
    straps.inputs.nixpkgs.follows = "unstable";
    straps-classifier.url = "git+ssh://git@github.com/ducharmemp/straps-classifier";
    straps-classifier.inputs.nixpkgs.follows = "unstable";
    straps-divergent.url = "git+ssh://git@github.com/ducharmemp/straps-divergent";
    straps-divergent.inputs.nixpkgs.follows = "unstable";
    straps-renamer.url = "git+ssh://git@github.com/ducharmemp/straps-renamer";
    straps-renamer.inputs.nixpkgs.follows = "unstable";
    straps-exoskeleton.url = "git+ssh://git@github.com/ducharmemp/straps-exoskeleton";
    straps-exoskeleton.inputs.nixpkgs.follows = "unstable";
    straps-chartifier.url = "git+ssh://git@github.com/ducharmemp/straps-chartifier";
    straps-chartifier.inputs.nixpkgs.follows = "unstable";
    straps-buff.url = "git+ssh://git@github.com/ducharmemp/straps-buff";
    straps-buff.inputs.nixpkgs.follows = "unstable";
    straps-kagi.url = "git+ssh://git@github.com/ducharmemp/straps-kagi";
    straps-kagi.inputs.nixpkgs.follows = "unstable";
    buff.url = "git+ssh://git@github.com/ducharmemp/buff.nvim";
    buff.inputs.nixpkgs.follows = "unstable";

    open-floorplan.url = "git+ssh://git@github.com/ducharmemp/open-floorplan.nvim";
    open-floorplan.inputs.nixpkgs.follows = "unstable";

    telescope-orgmode.url = "github:nvim-orgmode/telescope-orgmode.nvim/214fe56e105bb3d0638f33320ed959911a1bfcb1";
    telescope-orgmode.flake = false;

    foyer.url = "github:ducharmemp/foyer";
    foyer.inputs.nixpkgs.follows = "unstable";

    profile.url = "git+ssh://git@github.com/ducharmemp/profile";
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake { inherit inputs; } (inputs.import-tree ./modules);
}
