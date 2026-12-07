{config,  pkgs, inputs, lib,... }:
{

  users.users.dragonfurryowo = {
    isNormalUser = true;  
    description = "DragonFurryOwO";
    extraGroups = [ "networkmanager" "root" "wheel" "docker" "gamemode" "libvirtd" "kvm"];
    shell = pkgs.fish;
    };

  imports = [
      ./hardware-configuration.nix
      ./services.nix
    ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel and mods
  boot.kernelPackages = pkgs.linuxPackages_testing;
  boot.kernelModules = [ "i2c-dev" "ntsync" "cpufreq_performance" "cpufreq_ondemand" ];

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

       hardware.graphics = {
       enable = true;
      };

    #  services.desktopManager.plasma6.enable = true;

     	programs.hyprland = {
        enable = true;
        xwayland.enable = true;
        withUWSM = true;
      };

   	environment.pathsToLink = [
    	"/share/applications"
   	"/share/xdg-desktop-portal"	 
      ];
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
    	clean.enable = true;
    	clean.extraArgs = "--keep-since 2d --keep 3";
    	flake = "/etc/nixos/";
      };

	environment.sessionVariables = {
         MESA_VK_IGNORE_CONFORMANCE_WARNING = "1";
      };

   # nixpkgs.config.permittedInsecurePackages = [
   # "electron-40.10.5"];

  programs.fish.enable = true;

       fonts.packages = with pkgs; [pkgs.nerd-fonts.space-mono];

  environment.systemPackages = with pkgs; [
	pkgs.kdePackages.gwenview
	pkgs.kdePackages.ark
    	pkgs.kdePackages.kate
    	pkgs.kdePackages.kio-admin
    	pkgs.kdePackages.dolphin
	kdePackages.kolourpaint

    	pkgs.qpwgraph
    	pkgs.overskride
    	pkgs.gnome-disk-utility
    	pkgs.floorp-bin
    	pkgs.wireguard-tools
    	pkgs.hyfetch
	pkgs.fastfetch
    	pkgs.vesktop
    	pkgs.waybar
    	pkgs.wlogout
    	pkgs.copyq
    	pkgs.wpa_supplicant
    	pkgs.mako
    	pkgs.awww
    	pkgs.heroic
    	pkgs.kitty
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
    	pkgs.mangohud
    	pkgs.jdk
    	pkgs.btop-rocm
#    	nur.repos.gepbird.mint-mod-manager
#    nur.repos.gepbird.hytale-launcher
    	pkgs.baobab
    	pkgs.rocmPackages.rocm-smi
    	pkgs.satisfactorymodmanager
    	pkgs.nh
    	pkgs.loupe
    	pkgs.pavucontrol
    	pkgs.playerctl
    	pkgs.pulseaudio
	pkgs.winboat
	pkgs.lxterminal
    	pkgs.feishin
    	pkgs.android-tools
	pkgs.radeontop
	pkgs.osmium
	inputs.hyprscreenshot.packages.${pkgs.system}.default
	pkgs.hyprpicker
	google-chrome
	lmstudio
	mission-center
	usbutils
	evtest
    ];
}
 
