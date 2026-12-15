{config,  pkgs, inputs, lib,... }:
let
  mkSink = name: {
    factory = "adapter";
    args = {
      "factory.name" = "support.null-audio-sink";
      "node.name" = name;
      "node.description" = name;
      "media.class" = "Audio/Sink";
      "audio.position" = [ "FL" "FR" ];
      "object.linger" = true;
    };
  };
in
{

 # services
    services.dbus.implementation = "broker";
    services.actkbd.enable = true;
    services.lact.enable = true;
    services.displayManager.sddm.enable = true;
    security.polkit.enable = true;
#    services.dnsmasq.enable = true;
    services.printing.enable = true;
    services.playerctld.enable = true;   
    services.udisks2.enable = true;
    services.gvfs.enable = true;
    security.rtkit.enable = true;
    services.fstrim.enable = true;
    services.dbus.enable = true;
    services.udev.packages = [ pkgs.game-devices-udev-rules ];

  nixpkgs.config.allowUnfree = true; 
  security.pam.services.hyprlock = {};
  virtualisation.spiceUSBRedirection.enable = true;

 # programs
  programs.firefox = {
    enable = true;
    preferences = {
      "media.ffmpeg.vaapi.enabled" = true;
      "media.hardware-video-decoding.force-enabled" = true;
    };
  };
  programs.dconf.enable = true;
  programs.virt-manager.enable = true;
  programs.nix-ld.enable = true;  


 # hardware
  hardware.amdgpu = {
  opencl.enable = true;
  overdrive.enable = true;
  };

  hardware.steam-hardware.enable = true;
  hardware.uinput.enable = true;
  hardware.bluetooth.enable = true;
  hardware.xpadneo.enable = true;
  
#  networking/KDE Connect

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  programs.kdeconnect.enable = true;
  networking.firewall = rec {
    allowedTCPPortRanges = [ { from = 1714; to = 1764; } ];
    allowedUDPPortRanges = [ { from = 1714; to = 1764; } ];
    trustedInterfaces = [ "virbr0" ];
  };   

 # Set your time zone.
  time.timeZone = "Europe/Stockholm";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "sv_SE.UTF-8";
    LC_IDENTIFICATION = "sv_SE.UTF-8";
    LC_MEASUREMENT = "sv_SE.UTF-8";
    LC_MONETARY = "sv_SE.UTF-8";
    LC_NAME = "sv_SE.UTF-8";
    LC_NUMERIC = "sv_SE.UTF-8";
    LC_PAPER = "sv_SE.UTF-8";
    LC_TELEPHONE = "sv_SE.UTF-8";
    LC_TIME = "sv_SE.UTF-8";
  };
    console.keyMap = "sv-latin1";
    
    services.pipewire = {
    enable = true;
    audio.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;

    extraConfig.pipewire."99-null-sinks" = {
      "context.objects" = map mkSink [
        "Discord"
        "Game_Audio"
        "browser"
        "All_inputs"
        "music"
        "Steam"
      ];
    };
  };
 
  hardware.opengl.extraPackages = [ pkgs.mesa ];
   services.xserver = {
    enable = true;
     videoDrivers = ["amdgpu"]; 
  };

 
  services.udev.extraRules = ''
  # Disable USB autosuspend for Keychron devices (Ultra Link + keyboards/mice)
  ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="3434", TEST=="power/control", ATTR{power/control}="on"

  SUBSYSTEM=="pci", DRIVER=="pcieport", ATTR{vendor}=="0x1022", ATTR{device}=="0x14db", ATTR{power/wakeup}="disabled"

  # GameSir controller (vendor 3537)
  ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="3537", ATTR{power/control}="on", ATTR{power/wakeup}="enabled"
  ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="3537", ATTR{idProduct}=="10c8", MODE="0660", TAG+="uaccess", GROUP="users"
  ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="3537", ATTR{idProduct}=="0575", MODE="0660", TAG+="uaccess", GROUP="users"
  KERNEL=="hidraw*", ATTRS{idVendor}=="3537", MODE="0660", TAG+="uaccess", GROUP="users"

  # Generic / cheap dongles (many no-name mice)
  ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="1ea7", ATTR{power/control}="on", ATTR{power/wakeup}="enabled"
  ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="258a", ATTR{power/control}="on", ATTR{power/wakeup}="enabled"

  # Enable wakeup + disable autosuspend for all USB HID devices (mice, keyboards, dongles)
  ACTION=="add", SUBSYSTEM=="usb", ATTR{bInterfaceClass}=="03", ATTR{power/control}="on"
  ACTION=="add", SUBSYSTEM=="usb", ATTR{bInterfaceClass}=="03", ATTR{power/wakeup}="enabled"

  # Enable wakeup on USB root hubs
  ACTION=="add", SUBSYSTEM=="usb", KERNEL=="usb[0-9]*", ATTR{power/wakeup}="enabled"

  # Allow browser access to HID devices (WebHID)
  KERNEL=="hidraw*", SUBSYSTEM=="hidraw", MODE="0660", GROUP="users"
'';

  systemd.tmpfiles.rules =
    let
      rocmEnv = pkgs.symlinkJoin {
        name = "rocm-combined";
        paths = with pkgs.rocmPackages; [
          rocblas
          hipblas
          clr
        ];
      };
    in [
      "L+ /opt/rocm - - - - ${rocmEnv}"
    ];

  virtualisation.libvirtd = {
    enable = true;
    qemu = {
      package = pkgs.qemu_kvm;
      swtpm.enable = true;
    };
  }; 

 # XDG Desktop Portal
  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
  ];
  config = {
    common = {
      default = [ "hyprland" "gtk" ];
  };
    hyprland = {
      default = [ "hyprland" "gtk" ];
    };
  };
};

}
