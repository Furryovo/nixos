{config,  pkgs, inputs, lib,... }:
{

  users.users.dragonfurryowo = {
    isNormalUser = true;
    description = "DragonFurryOwO";
    extraGroups = [ "networkmanager" "wheel" "docker" "gamemode" "libvirtd" "kvm"];
    shell = pkgs.fish;
    };

  imports = [
      ./hardware-configuration.nix
      ./services.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.kernelPackages = pkgs.linuxPackages_testing;
  boot.kernelModules = [ "i2c-dev" "ntsync" "cpufreq_performance" "cpufreq_ondemand" ];
  boot.kernelParams = [
    "usbcore.quirks=2109:0813:bk,2109:2813:bk,3537:10c7:r,3537:10c8:r"
    "usbcore.usbfs_memory_mb=100"
  ];



      fileSystems."/mnt/m.2_2TB_1" = {
         device = "/dev/disk/by-uuid/6dfe6b04-9d89-47df-a879-57529192957b";
         fsType = "btrfs";
         options = [ "noatime" "nofail" "x-systemd.automount" "x-systemd.idle-timeout=600" ];
      };

      fileSystems."/mnt/m.2_2TB" = {
         device = "/dev/disk/by-uuid/4898eb4e-0a06-482b-9224-4736f35d8138";
         fsType = "btrfs";
         options = [ "noatime" "nofail" "x-systemd.automount" "x-systemd.idle-timeout=600" ];
      };

      fileSystems."/mnt/m.2_1TB" = {
          device = "/dev/disk/by-uuid/37a32573-ff88-40c6-8940-debee2da7692";
          fsType = "btrfs";
          options = [ "nofail" "x-systemd.automount" "x-systemd.idle-timeout=600" ];
      };

       hardware.graphics.enable = true;

	# Automatic updating
      system.autoUpgrade = {
      enable = true;
	  upgrade = true;
      dates = "16:00";
      flake = "/etc/nixos";
	};

    # Automatic cleanup
      nix.gc.automatic = true;
      nix.gc.dates = "daily";
      nix.gc.options = "--delete-older-than 2d";
      nix.settings.auto-optimise-store = true;

     	programs.hyprland = {
        enable = true;
        xwayland.enable = true;
        withUWSM = true;
      };

   	environment.pathsToLink = [
    	"/share/applications"
   	"/share/xdg-desktop-portal"
      ];

      xdg.mime.defaultApplications = {
        "text/html"                = "firefox.desktop";
        "x-scheme-handler/http"    = "firefox.desktop";
        "x-scheme-handler/https"   = "firefox.desktop";
        "x-scheme-handler/about"   = "firefox.desktop";
        "x-scheme-handler/unknown" = "firefox.desktop";
      };

	programs.gamemode.enable = true;

        programs.steam = {
        enable = true;
        gamescopeSession.enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
	extraCompatPackages = [pkgs.proton-ge-bin];
      };

	programs.nh = {
        enable = true;
    	flake = "/etc/nixos/";
      };

	environment.sessionVariables = {
	  MESA_VK_IGNORE_CONFORMANCE_WARNING = "1";
	  BROWSER = "firefox";
  	  DEFAULT_BROWSER = "firefox";
	  NIXOS_OZONE_WL = "1";
	  LIBVA_DRIVER_NAME = "radeonsi";
      };

   # nixpkgs.config.permittedInsecurePackages = [
   # "electron-40.10.5"];

  programs.fish.enable = true;
  systemd.services.polkit.restartIfChanged = false;
       fonts.packages = with pkgs; [pkgs.nerd-fonts.space-mono];

  services.dbus.packages = [ pkgs.kdePackages.ktexteditor ];

  environment.systemPackages = with pkgs; [
	pkgs.kdePackages.gwenview
	pkgs.kdePackages.ark
    	pkgs.kdePackages.kate
	kdePackages.ktexteditor
    	pkgs.kdePackages.kio-admin
    	pkgs.kdePackages.dolphin

		vesktop
    	pkgs.qpwgraph
    	pkgs.overskride
    	pkgs.gnome-disk-utility
    	pkgs.wireguard-tools
    	pkgs.hyfetch
	pkgs.fastfetch
    	pkgs.copyq
    	pkgs.wpa_supplicant
    	pkgs.awww
    	pkgs.heroic
    	pkgs.libnotify
    	pkgs.meson
    	pkgs.cairo
    	pkgs.prismlauncher
    	pkgs.wl-clipboard
    	pkgs.wob
    	pkgs.eza
    	pkgs.bat
    	pkgs.fishPlugins.done
    	pkgs.obs-studio
    	pkgs.jdk
    	pkgs.btop-rocm
#    	nur.repos.gepbird.mint-mod-manager
#    nur.repos.gepbird.hytale-launcher
    	pkgs.baobab
    	pkgs.rocmPackages.rocm-smi
    	pkgs.satisfactorymodmanager
    	pkgs.loupe
    	pkgs.pavucontrol
    	pkgs.playerctl
    	pkgs.pulseaudio
	pkgs.lxterminal
    	pkgs.feishin
    	pkgs.android-tools
	amdgpu_top
	pkgs.osmium
	inputs.hyprscreenshot.packages.${pkgs.stdenv.hostPlatform.system}.default
	google-chrome
	lmstudio
	mission-center
	usbutils
	evtest
	libva-utils
	git
	hyprshutdown
	hyprpicker
	smartmontools
	clinfo
	hyprsysteminfo
    ];
}
