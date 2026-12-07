{config,  pkgs, inputs, lib,... }: 
{
  home.stateVersion = "26.11";
  home.enableNixpkgsReleaseCheck = false;  

  services.hyprpolkitagent.enable = true;

     
    home.pointerCursor = {
    enable = true;
    gtk.enable = true;
     x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 16;
  };

  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
    config.common.default = [ "hyprland" "gtk" ];
  };

  gtk = {
    enable = true;

    theme = {
      package = pkgs.papirus-icon-theme;
      name = "Papirus-Dark";
    };

    iconTheme = {
      package = pkgs.adwaita-icon-theme;
      name = "Adwaita";
    };

    font = {
      name = "Sans";
      size = 11;
    };
  };
  services.hyprlauncher = {
   enable = true;
   settings = { 
    
   cache = {
     enabled = true;
   };
   finders = {
     desktop_icons = true;
     math_prefix = "=";
   };
   general = { 
     grab_focus = true;  
     show_apps_on_open = true;
   };
     
   ui = { window_size = "800 400"; };
   };
 };
 
  services.hyprpaper = {
    enable = true;
    settings = {
          
     wallpaper = [
     {
      monitor = "";     
      path = "${config.home.homeDirectory}/.config/hypr/wallpapers/cachyos-wallpapers/Skyscraper.png";
      fit_mode = "cover";    # optional: cover | contain | fill | tile
        }
       ];
      };
    };
    
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
        ignore_dbus_inhibit = false;   # keep this false for now
    };

    listener = [
      {
        timeout = 300;  # 5 minutes → lock
        on-timeout = "loginctl lock-session";
      }
      {
        timeout = 330;  # 5.5 minutes → turn monitors off
        on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"disable\" })'";
        on-resume  = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
      }
      {
        timeout = 1800; # 30 minutes → suspend
        on-timeout = "systemctl suspend";
      }
    ];
  };
};

  programs.hyprlock = {
    enable = true;
    settings = {
      general = {
        hide_cursor = true;
        ignore_empty_input = true;
      };

      background = [
        {
          path = "screenshot";
          blur_passes = 3;
          blur_size = 8;
        }
      ];

      input-field = [
        {
          size = "250, 50";
          position = "0, -80";
          monitor = "";
          dots_center = true;
          fade_on_empty = false;
          font_color = "rgb(202, 211, 245)";
          inner_color = "rgb(36, 39, 58)";
          outer_color = "rgb(24, 25, 38)";
          outline_thickness = 3;
          placeholder_text = ''<span foreground="##cad3f5">Password...</span>'';
          shadow_passes = 2;
        }
      ];

      label = [
        {
          monitor = "";
          text = "$TIME";
          font_size = 90;
          position = "0, 80";
          halign = "center";
          valign = "center";
        }
      ];
    };
  }; 

programs.hyprland-qt-support = {
  enable = true;
  settings = {
    roundness = 1;        # 0–3 (how rounded the corners are)
    border_width = 1;     # 0–3
    reduce_motion = false;
  };
}; 
}
