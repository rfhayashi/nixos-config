{ config, pkgs, ... }:
{
  home.packages = [ pkgs.sops ];

  sops = {
    age.keyFile = "${config.metadata.homeDir}/.config/sops/age/keys.txt";
    defaultSopsFile = ../../../secrets.yaml;

    secrets."github/token" = { };
    templates."nix-auth.conf".content = ''
      access-tokens = github.com=${config.sops.placeholder."github/token"}
    '';
  };
}
