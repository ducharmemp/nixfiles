{
  inputs,
  self,
  ...
}:
{
  flake.homeConfigurations."matt@rincewind" =
    inputs.unstable-home-manager.lib.homeManagerConfiguration
      {
        pkgs = import inputs.unstable {
          system = "x86_64-linux";
          inherit (self.lib.nixpkgsSettings) config overlays;
        };
        extraSpecialArgs = { inherit inputs self; };
        modules = [
          self.homeModules.theme
          self.homeModules.matt
          self.homeModules.niri
          {
            age.secrets.llamacpp-url.file = ../../../../secrets/llamacpp-url.age;
          }
        ];
      };

  flake.nixosConfigurations.rincewind = inputs.unstable.lib.nixosSystem {
    system = "x86_64-linux";
    modules = [
      {
        nixpkgs.overlays = [
          (_final: _prev: {
            inherit
              (
                (import inputs.nixpkgs-master {
                  system = "x86_64-linux";
                  config.allowUnfree = true;
                })
              )
              makemkv
              ;
          })
        ];
      }
      inputs.nixos-hardware.nixosModules.lenovo-thinkpad
      inputs.nixos-hardware.nixosModules.common-pc-ssd
      inputs.home-manager.nixosModules.home-manager
      self.nixosModules.nix-settings
      self.nixosModules.theme
      self.nixosModules.audio
      self.nixosModules.kernel
      self.nixosModules.printing
      self.nixosModules.vpn
      self.nixosModules.rincewind-hardware
      self.nixosModules.rincewind
    ];
  };

  flake.nixosModules.rincewind =
    { pkgs, ... }:
    {
      nix.settings.trusted-users = [ "matt" ];

      boot.loader.systemd-boot.enable = true;
      boot.loader.efi.canTouchEfiVariables = true;
      boot.binfmt.emulatedSystems = [ "aarch64-linux" ];

      hardware.graphics.enable = true;
      hardware.graphics.extraPackages = with pkgs; [
        intel-media-driver
      ];

      networking.hostName = "rincewind";

      boot.kernelParams = [
        "zswap.enabled=1"
        "zswap.compressor=zstd"
        "zswap.max_pool_percent=20"
      ];

      networking.networkmanager.enable = true;

      time.timeZone = "America/New_York";

      i18n.defaultLocale = "en_US.UTF-8";

      i18n.extraLocaleSettings = {
        LC_ADDRESS = "en_US.UTF-8";
        LC_IDENTIFICATION = "en_US.UTF-8";
        LC_MEASUREMENT = "en_US.UTF-8";
        LC_MONETARY = "en_US.UTF-8";
        LC_NAME = "en_US.UTF-8";
        LC_NUMERIC = "en_US.UTF-8";
        LC_PAPER = "en_US.UTF-8";
        LC_TELEPHONE = "en_US.UTF-8";
        LC_TIME = "en_US.UTF-8";
      };

      services.fwupd.enable = true;
      services.thermald.enable = true;
      services.system76-scheduler.enable = true;

      programs.niri.enable = true;
      services.displayManager.defaultSession = "cosmic";
      services.displayManager.cosmic-greeter.enable = true;
      services.desktopManager.cosmic.xwayland.enable = true;
      services.desktopManager.cosmic.enable = true;

      services.xserver.xkb = {
        layout = "us";
        variant = "";
      };

      services.libinput.enable = true;

      services.fprintd.enable = true;

      users.groups.homelab-admin = { };
      users.users.homelab-admin = {
        isNormalUser = true;
        linger = true;
        home = "/home/homelab-admin";
        homeMode = "0700";
        shell = pkgs.bashInteractive;
        group = "homelab-admin";
        extraGroups = [ ];
        packages = [ pkgs.direnv ];
      };

      users.users.matt = {
        isNormalUser = true;
        shell = pkgs.fish;
        description = "Matt";
        extraGroups = [
          "networkmanager"
          "wheel"
          "libvirtd"
          "podman"
        ];
        packages = with pkgs; [
          vim
          git
        ];
      };

      programs.fish.enable = true;
      programs.zoom-us.enable = true;
      programs.obs-studio.enable = true;
      programs.steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        localNetworkGameTransfers.openFirewall = true;
      };
      programs._1password.enable = true;
      programs._1password-gui = {
        enable = true;
        polkitPolicyOwners = [ "matt" ];
      };

      environment.systemPackages = with pkgs; [
        vim
        wget
        virtiofsd
        makemkv
      ];

      virtualisation.podman = {
        enable = true;
        dockerCompat = true;
        defaultNetwork.settings.dns_enabled = true;
      };
      virtualisation.libvirtd.enable = true;

      programs.virt-manager.enable = true;
      programs.nix-ld.enable = true;

      system.stateVersion = "25.05";
    };
}
