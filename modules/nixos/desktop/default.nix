{ config, pkgs, inputs, lib, ... }:

{
  home-manager.users.john.imports = [ ../../../home/desktop.nix ];

  services.xserver.xkb.layout = "dk";
  services.xserver.xkb.variant = "nodeadkeys";

  users.groups.lpadmin = { };
  users.users.john.extraGroups = lib.mkAfter [ "lpadmin" "networkmanager" ];

  programs = {
    firefox.enable = true;
    obs-studio.enable = true;
  };

  environment.systemPackages = with pkgs; [
    python314
    jellyfin-desktop
    tutanota-desktop
    helixnotes
    (rstudioWrapper.override {
      packages = with pkgs.rPackages; [
        markovchain
        expm
        mvtnorm
        ggplot2
      ];
    })
  ];

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      libertinus
      nerd-fonts.fira-code
      nerd-fonts.fira-mono
      nerd-fonts.jetbrains-mono
    ];
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = false;
  };

  services.power-profiles-daemon.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
}