{ config, pkgs, lib, ... }:

{
  imports = [ ./hardware.nix ./modules ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.plymouth.enable = true;
  boot.extraModprobeConfig = "options kvm_intel nested=1";

  networking.hostName = "nixos";

  networking.networkmanager.enable = true;

  time.timeZone = "America/Sao_Paulo";

  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "pt_BR.UTF-8";
    LC_IDENTIFICATION = "pt_BR.UTF-8";
    LC_MEASUREMENT = "pt_BR.UTF-8";
    LC_MONETARY = "pt_BR.UTF-8";
    LC_NAME = "pt_BR.UTF-8";
    LC_NUMERIC = "pt_BR.UTF-8";
    LC_PAPER = "pt_BR.UTF-8";
    LC_TELEPHONE = "pt_BR.UTF-8";
    LC_TIME = "pt_BR.UTF-8";
  };

  services.xserver.enable = true;
  services.libinput.touchpad.naturalScrolling = true;

  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  services.gnome.gcr-ssh-agent.enable = false;
  # Ignore accidental power-button presses outside desktop sessions, too.
  services.logind.settings.Login.HandlePowerKey = "ignore";
  rfhayashi.i3.enable = true;
  programs.hyprland.enable = true;

  services.picom = {
    enable = true;
    vSync = true;
    backend = "glx";
  };

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.printing.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  users.users.${config.metadata.username} = {
    isNormalUser = true;
    description = "${config.metadata.fullname}";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    initialPassword =
      lib.mkIf (config.metadata.password != "") config.metadata.password;
  };

  programs.firefox.enable = true;

  nixpkgs.config.allowUnfree = true;

  nix.settings.experimental-features =
    [ "nix-command" "flakes" ];
  nix.settings.trusted-users = [ "root" "${config.metadata.username}" ];

  # Substitution runs in the nix daemon, and the daemon only receives settings
  # (never environment variables) from clients, so the S3 credentials for the
  # monorepo cache's R2 bucket have to be in the daemon's own environment.
  # They are kept as a rendered env file so nothing lands in the world-readable
  # store; the `-` prefix keeps the daemon starting even if the file is
  # missing, which costs cache hits instead of breaking nix entirely.
  sops.age.keyFile = "${config.metadata.homeDir}/.config/sops/age/keys.txt";
  sops.defaultSopsFile = ../secrets.yaml;
  sops.secrets."r2/nix-cache/AWS_ACCESS_KEY_ID" = { };
  sops.secrets."r2/nix-cache/AWS_SECRET_ACCESS_KEY" = { };
  sops.templates."r2-nix-cache.env" = {
    content = ''
      AWS_ACCESS_KEY_ID=${config.sops.placeholder."r2/nix-cache/AWS_ACCESS_KEY_ID"}
      AWS_SECRET_ACCESS_KEY=${config.sops.placeholder."r2/nix-cache/AWS_SECRET_ACCESS_KEY"}
    '';
    restartUnits = [ "nix-daemon.service" ];
  };
  systemd.services.nix-daemon.serviceConfig.EnvironmentFile =
    "-${config.sops.templates."r2-nix-cache.env".path}";

  # PAM supplies this to every graphical session; the token stays in the
  # user-owned sops-nix template rather than in the process environment.
  environment.sessionVariables.NIX_CONFIG =
    "!include ${config.metadata.homeDir}/.config/sops-nix/secrets/rendered/nix-auth.conf";

  virtualisation.docker.enable = true;

  system.stateVersion = "24.05";

  fonts.packages = with pkgs; [ source-code-pro ];

  services.autorandr = {
    enable = true;
    hooks = {
      postswitch = {
        "status-bar" = "${pkgs.eww}/bin/eww open --screen 0 bar";
      };
    };
    profiles = {
      "laptop" = {
        fingerprint = {
          "eDP-1" =
            "00ffffffffffff0030e48d0600000000001e0104951f1178e2adf5985e598b261c5054000000010101010101010101010101010101012e3680a070381f403020350035ae1000001a582b80a070381f403020350035ae1000001a000000fe00304858434b803134305746480a000000000000413199001000000a010a20200082";
        };
        config = {
          "eDP-1" = {
            enable = true;
            primary = true;
            position = "0x0";
            mode = "1920x1080";
          };
        };
      };
      "dual-office" = {
        fingerprint = {
          "eDP-1" =
            "00ffffffffffff0030e48d0600000000001e0104951f1178e2adf5985e598b261c5054000000010101010101010101010101010101012e3680a070381f403020350035ae1000001a582b80a070381f403020350035ae1000001a000000fe00304858434b803134305746480a000000000000413199001000000a010a20200082";
          "DP-2" =
            "00ffffffffffff0006b36d270101010111240104b53c22783be4a5a6544c9e260d5054374f00714f818081409500a940b300d100e1c0565e00a0a0a029503020350055502100001a000000fd00304b70701e010a202020202020000000fc00504132373843560a2020202020000000ff0057344c4d51533036343030380a019e02032ef14a900403021211131f05142309070783010000e2006a681a00000101304b00e60605015a5500e305c0007c2e00a0a0a015503020350055502100001a9774006ea0a034501720680855502100001a9e20009051201f304880360055502100001ccd4600a0a0381f4030203a0055502100001a000000000000000000df";
        };
        config = {
          "eDP-1" = {
            enable = true;
            primary = true;
            position = "320x1440";
            mode = "1920x1080";
          };
          "DP-2" = {
            enable = true;
            primary = false;
            position = "0x0";
            mode = "2560x1440";
          };
        };
      };
      "dual-living-room" = {
        fingerprint = {
          "eDP-1" =
            "00ffffffffffff0030e48d0600000000001e0104951f1178e2adf5985e598b261c5054000000010101010101010101010101010101012e3680a070381f403020350035ae1000001a582b80a070381f403020350035ae1000001a000000fe00304858434b803134305746480a000000000000413199001000000a010a20200082";
          "HDMI-1" =
            "00ffffffffffff0010acf7414c3336301e210103803c2278eab9a5a356509f260e5054a54b00714f8180a9c0d1c00101010101010101023a801871382d40582c450056502100001e000000ff004837394a3650330a2020202020000000fc0044454c4c205332373231484e0a000000fd00304b1e5312000a202020202020011b02032bf14f90050403020716010611121513141f230907078301000065030c001000681a00000101304be62a4480a0703827403020350056502100001a011d8018711c1620582c250056502100009e011d007251d01e206e28550056502100001e8c0ad08a20e02d10103e9600565021000018000000000000000000000000f0";
        };
        config = {
          "eDP-1" = {
            enable = true;
            primary = true;
            position = "0x1080";
            mode = "1920x1080";
          };
          "HDMI-1" = {
            enable = true;
            primary = false;
            position = "0x0";
            mode = "1920x1080";
          };
        };
      };
    };
  };

}
