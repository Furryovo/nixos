{ config, pkgs, lib, ... }:

let
  addons = pkgs.nur.repos.rycee.firefox-addons;

  lepton = pkgs.fetchFromGitHub {
    owner  = "black7375";
    repo   = "Firefox-UI-Fix";
    rev    = "d800e21dff7fe48c326f3051acb9c932426f99c1";
    sha256 = "sha256-e23M0dS3UPou1QSko4psl5DFfLgMpAydpDLQ5Bcm1Rc=";
  };

  lua = lib.generators.mkLuaInline;

  # hl.bind(key, dispatcher [, opts])
  bind = key: dsp: { _args = [ key dsp ]; };
  bindOpts = key: dsp: opts: { _args = [ key dsp opts ]; };

  exec = cmd: lua ''hl.dsp.exec_cmd("${cmd}")'';

  # Volume change + push the new value to wob
  volume = step: lua ''
    hl.dsp.exec_cmd([[
      wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ ${step} &&
      wpctl get-volume @DEFAULT_AUDIO_SINK@ | awk '{print int($2*100)}' > /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob
    ]])
  '';
  volumeOpts = { repeat_key = true; locked = true; };
  noRepeat = { repeat_key = false; };

  directions = [ "left" "right" "up" "down" ];
  workspaces = lib.range 1 10;

  # On NixOS there is no /usr/share, so point at the icons shipped in the package
  icon = name: ''image(url("${pkgs.wlogout}/share/wlogout/icons/${name}.png"))'';
in
{
  home.stateVersion = "26.11";
  home.enableNixpkgsReleaseCheck = false;

  # firefox
programs.firefox = {
  enable = true;

  policies = {
    Preferences = {
      "browser.profiles.enabled" = { Value = false; Status = "locked"; };
    };

    ExtensionSettings = {
      "{f4961478-ac79-4a18-87e9-d2fb8c0442c4}" = {
        installation_mode = "force_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/global-speed/latest.xpi";
      };
    };
  };

  profiles.default = {
    isDefault = true;
    path = "adv6w9ss.default";

    extensions = {
      force = true;
      packages = with addons; [
        augmented-steam
        enhancer-for-youtube
        linkding-extension
        proton-pass
        protondb-for-steam
        sponsorblock
        ublock-origin
      ];
    };

      search = {
        force = true;
        default = "ddg";
      };

      settings = {
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        "browser.nova.enabled" = false;

        # Lepton
        "userChrome.tab.connect_to_window"   = true;
        "userChrome.tab.color_like_toolbar"  = true;
        "userChrome.tab.lepton_like_padding" = true;
        "userChrome.tab.photon_like_padding" = false;
        "userChrome.tab.dynamic_separator"   = true;
        "userChrome.decoration.field_border" = true;
        "userChrome.fullScreen.autohide"     = true;

        # Your layout
        "sidebar.revamp" = true;
        "sidebar.verticalTabs" = false;
        "layout.css.devPixelsPerPx" = "0.9";
        "layout.css.prefers-color-scheme.content-override" = 0;
        "layout.spellcheck.default" = 0;

        "identity.fxaccounts.enabled" = true;
        "signon.rememberSignons" = false;
        "signon.autofillForms" = false;
        "signon.generation.enabled" = false;
        "signon.management.page.breach-alerts.enabled" = false;
        "extensions.formautofill.creditCards.enabled" = false;
        "extensions.formautofill.addresses.enabled" = false;
        "extensions.activeThemeID" = "firefox-compact-dark@mozilla.org";

        # Translations
        "browser.translations.automaticallyPopup" = false;
        "browser.translations.enable" = false;
        "browser.toolbars.bookmarks.visibility" = "always";
        "browser.tabs.groups.enabled" = true;
        "browser.profiles.enabled" = false;
        # Dark mode
        "browser.theme.toolbar-theme" = 0;
        "browser.theme.content-theme" = 0;
    };

    userChrome = ''
      @import "${lepton}/userChrome.css";

      #sidebar-button {
        display: none !important;
      }
    '';
    userContent = ''@import "${lepton}/userContent.css";'';
  };
};

  #mako
    services.mako = {
    enable = true;

    settings = {
      max-visible = 10;
      layer = "top";
      font = "Sarasa UI SC 10";
      background-color = "#4c566add";
      text-color = "#d8dee9";
      border-color = "#434c5e";
      border-radius = 7;
      max-icon-size = 48;
      default-timeout = 10000;
      anchor = "top-right";
      margin = 20;
    };
  };

  #waybar
    programs.waybar = {
    enable = true;

    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        modules-left = [
          "hyprland/workspaces"
          "tray"
        ];
        modules-center = [
          "clock#3"
          "clock#2"
          "wireplumber"
        ];
        modules-right = [
          "custom/storage"
          "memory"
          "cpu"
          "custom/power"
        ];
        "custom/sp1" = {
          format = " | ";
          tooltip = true;
        };
        "custom/sp2" = {
          format = " |";
          tooltip = true;
        };
        "clock#1" = {
          format = " {:%a}";
          tooltip = false;
          on-click = "gsimplecal";
        };
        "clock#2" = {
          format = " {:%d-%h-%Y}";
          tooltip = false;
          on-click = "gsimplecal";
        };
        "clock#3" = {
          format = " {:%H:%M}";
          tooltip = false;
          on-click = "gsimplecal";
        };
        memory = {
          interval = 30;
          format = "  {used:0.2f} / {total:0.0f} GB";
          on-click = "kitty -e btop";
        };
        network = {
          interface = "wlan0";
          format-wifi = "{essid} ({signalStrength}%) ";
          format-ethernet = "{ifname} ";
          format-linked = "{ifname} (No IP) ";
          format-disconnected = "Disconnected ⚠";
          tooltip = true;
          tooltip-format = "{essid} | {ipaddr}/{cidr}";
          on-click = "kitty -e nmtui";
          on-click-right = "nm-connection-editor";
        };
        "custom/storage" = {
          format = "  {}";
          format-alt = "{percentage}% ";
          format-alt-click = "click-right";
          return-type = "json";
          interval = 60;
          exec = "~/.config/waybar/modules/storage.sh";
        };
        "custom/media" = {
          format = "{0} {1}";
          return-type = "json";
          max-length = 40;
          format-icons = {
            spotify = "";
            default = "🎜";
          };
          escape = true;
        };
        "custom/power" = {
          format = " 󰐥 ";
          tooltip = false;
          on-click = "wlogout";
        };
        clock = {
          format = "  {:%H:%M   %e %b}";
          tooltip-format = "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>";
          today-format = "<b>{}</b>";
        };
        "clock#date" = {
          format = "󰥔  {:%H:%M \n %e %b}";
          tooltip-format = "<big>{:%Y %B}</big>\n<tt><small>{calendar}</small></tt>";
          today-format = "<b>{}</b>";
        };
        "custom/gammastep" = {
          interval = 5;
          return-type = "json";
          exec = {
            pre = "if unit_status=\"$(systemctl --user is-active gammastep)\"; then\nstatus=\"$unit_status ($(journalctl --user -u gammastep.service -g 'Period: ' | tail -1 | cut -d ':' -f6 | xargs))\"\nelse\nstatus=\"$unit_status\"\nfi";
            alt = "\${status:-inactive}";
            tooltip = "Gammastep is $status";
          };
          on-click = "systemctl --user is-active gammastep && systemctl --user stop gammastep || systemctl --user start gammastep";
        };
        cpu = {
          interval = 1;
          format = "{max_frequency}GHz <span color=\"darkgray\">| {usage}%</span>";
          max-length = 13;
          min-length = 13;
        };
        "custom/title" = {
          format = "{}";
          interval = 0;
          return-type = "json";
          tooltip = false;
        };
        "custom/title#name" = {
          format = "{}";
          interval = 0;
          return-type = "json";
          max-length = 35;
          exec = "$HOME/.scripts/title";
        };
        "hyprland/workspaces" = {
          all-outputs = true;
          format = "{name}";
          format-icons = {
            "1" = "一";
            "2" = "二";
            "3" = "三";
            "4" = "四";
            "5" = "五";
            "6" = "六";
            "7" = "七";
            "8" = "八";
            "9" = "九";
            "10" = "十";
          };
          on-scroll-up = "hyprctl dispatch workspace e+1 1>/dev/null";
          on-scroll-down = "hyprctl dispatch workspace e-1 1>/dev/null";
          sort-by-number = true;
          active-only = false;
        };
        pulseaudio = {
          scroll-step = 3;
          format = "{icon} {volume}% {format_source}";
          format-bluetooth = "{volume}% {icon} {format_source}";
          format-bluetooth-muted = " {icon} {format_source}";
          format-muted = " {format_source}";
          format-source = "";
          format-source-muted = "";
          format-icons = {
            headphone = "";
            phone = "";
            portable = "";
            car = "";
            default = [
              ""
              ""
              ""
            ];
          };
          on-click = "pavucontrol";
          on-click-right = "amixer sset Master toggle";
        };
        wireplumber = {
          on-click = "pavucontrol";
          on-click-right = "amixer sset Master toggle 1>/dev/null";
          format = "<span foreground='#fab387'>{icon}</span>  {volume}%";
          format-muted = " ";
          format-source = "";
          format-source-muted = "";
          format-icons = {
            headphone = " ";
            phone = " ";
            portable = " ";
            car = " ";
            default = [
              " "
              " "
              " "
            ];
          };
        };
        tray = {
          icon-size = 15;
          spacing = 0;
        };
      };
    };

    style = ''
      * {
          font-family: "Fira Sans Semibold", "Font Awesome 6 Free", FontAwesome, Roboto, Helvetica, Arial, sans-serif;
          font-size: 13px;  /* Slightly smaller font size */
          font-weight: 900;
          margin: 13;
          padding: 0;
          transition-property: background-color;
          transition-duration: 0.5s;
      }


      * {
          border: none;
          border-radius:  0px;
          min-height: 0;
         margin: 0.2em 0.3em 0.2em 0.3em;
      }

      /* The whole bar */
      window#waybar {
          background: #111827;
          color: #ffffff;
      }

      window#waybar.hidden {
        opacity: 1;
      }

      #workspaces button {
          padding: 0px 0px;
          margin: 0px 0px;
          border-radius: 0px;
          color: @foreground;
          background-color: #111827;
          transition: all 0.3s ease-in-out;
          font-size: 0px;
      }

      #workspaces button.active {
          color: @foreground;
          background: #0051ff;
      }

      #workspaces button:hover {
          background: #c90076;
      }

      #workspaces button.urgent {
          background-color: #c90076;
      }

      #workspaces {
          background-color: #292b2e;
          border-radius: 0px;
          padding: 1px 1px;
      }

      #window {
          background-color: #111827;
          font-size: 0px;
          font-weight: 800;
          color: @foreground;
          border-radius: 10px;
          padding: 3px 6px;  /* Reduced padding */
          margin: 3px 3px;
          opacity: 1;
      }

      #clock,
      #battery,
      #cpu,
      #memory,
      #disk,
      #temperature,
      #backlight,
      #network,
      #pulseaudio,
      #wireplumber,
      #custom-media,
      #idle_inhibitor,
      #mpd,
      #bluetooth,
      #custom-hyprPicker,
      #custom-power-menu,
      #custom-spotify,
      #custom-weather,
      #custom-weather.severe,
      #custom-weather.sunnyDay,
      #custom-weather.clearNight,
      #custom-weather.cloudyFoggyDay,
      #custom-weather.cloudyFoggyNight,
      #custom-weather.rainyDay,
      #custom-weather.rainyNight,
      #custom-weather.showyIcyDay,
      #custom-weather.snowyIcyNight,
      #custom-weather.default {

          background-color: #292b2e;
          padding: 0px 0px;
          margin: 3px 3px;
          border-radius: 10px;
      }

      #custom-screenshot_t {
          background-color: #292b2e;
          border-radius: 10px;
          padding: 6px;
      }

      #custom-spotify {
          background-color: #111827;
          border-radius: 10px;
          padding: 3px 12px;
          min-width: 50px;
          margin: 3px 3px;
      }

      #tray {
          background-color: #292b2e;
          padding: 0px 0px;
          margin: 3px 3px;
          border-radius: 10px;
      }

      #cpu {
          color: #fb958b;
          background-color: #292b2e;
          padding: 0px 0px;
          border-radius: 0px;
          margin: 3px 0px;
      }

      #memory {
          color: #ebcb8b;
          background-color: #292b2e;
          border-radius: 0px;
          padding: 0px;
          margin: 3px 0px;
      }

      #custom-power {
          background-color: #292b2e;
          border-radius: 10px;
          padding: 6px;
          margin: 3px 0px;
      }

      #custom-storage {
          background-color: #292b2e;
          border-radius: 0px;
          padding: 6px;
          margin: 3px 0px;
      }

      #custom-launcher {
          background-color: #1b242b;
          color: #6a92d7;
          border-radius: 0px;
          padding: 15px 6px;  /* Adjusted padding */
      }

      #custom-weather.severe {
          color: #eb937d;
      }

      #custom-weather.sunnyDay {
          color: #c2ca76;
      }

      #custom-weather.clearNight {
          color: #cad3f5;
      }

      #custom-weather.cloudyFoggyDay,
      #custom-weather.cloudyFoggyNight {
          color: #c2ddda;
      }

      #custom-weather.rainyDay,
      #custom-weather.rainyNight {
          color: #5aaca5;
      }

      #custom-weather.showyIcyDay,
      #custom-weather.snowyIcyNight {
          color: #d6e7e5;
      }

      #custom-weather.default {
          color: #dbd9d8;
      }

      /* If workspaces is the leftmost module, omit left margin */
      .modules-left > widget:first-child > #workspaces {
          margin-left: 0;
      }

      /* If workspaces is the rightmost module, omit right margin */
      .modules-right > widget:last-child > #workspaces {
          margin-right: 0;
      }

      #pulseaudio {
          color: #7d9bba;
      }

      #backlight {
          color: #8fbcbb;
      }

      #clock {
          color: #c8d2e0;
      }

      #battery {
          color: #c0caf5;
      }

      #battery.charging,
      #battery.full,
      #battery.plugged {
          color: #26a65b;
      }

      @keyframes blink {
          to {
              background-color: rgba(30, 34, 42, 0.5);
              color: #abb2bf;
          }
      }

      #battery.critical:not(.charging) {
          color: #f53c3c;
          animation-name: blink;
          animation-duration: 0.5s;
          animation-timing-function: linear;
          animation-iteration-count: infinite;
          animation-direction: alternate;
      }

      label:focus {
          background-color: #000000;
      }

      #disk {
          background-color: #964b00;
      }

      #bluetooth {
          color: #707d9d;
      }

      #bluetooth.disconnected {
          color: #f53c3c;
      }

      #network {
          color: #b48ead;
      }

      #network.disconnected {
          color: #f53c3c;
      }

      #custom-media {
          background-color: #66cc99;
          border-radius: 10px;
          color: #2a5c45;
          min-width: 100px;
      }

      #custom-media.custom-spotify {
          background-color: #66cc99;
      }

      #custom-media.custom-vlc {
          background-color: #ffa000;
      }

      #temperature {
          background-color: #f0932b;
      }

      #temperature.critical {
          background-color: #eb4d4b;
      }

      #tray > .passive {
          -gtk-icon-effect: dim;
      }

      #tray > .needs-attention {
          -gtk-icon-effect: highlight;
          background-color: #eb4d4b;
      }

      #idle_inhibitor {
          background-color: #2d3436;
      }

      #idle_inhibitor.activated {
          background-color: #ecf0f1;
          color: #2d3436;
      }

      #language {
          background: #00b093;
          color: #740864;
          padding: 0 0px;
          margin: 0 5px;
          min-width: 1px;
      }

      #keyboard-state {
          background: #97e1ad;
          color: #000000;
          padding: 0 0px;
          margin: 0 5px;
          min-width: 16px;
      }

      #keyboard-state > label {
          padding: 0 0px;
      }

      #keyboard-state > label.locked {
          background: rgba(0, 0, 0, 0.2);
      }
    '';
  };

  # Used by the media module
  home.packages = [ pkgs.playerctl ];

  xdg.configFile = {
    "waybar/modules/storage.sh" = {
      executable = true;
      text = ''
        #!/bin/sh

        mount="/"
        warning=20
        critical=10

        df -h -P -l "$mount" | awk -v warning=$warning -v critical=$critical '
        /^\// {
            avail = $4
            use_percent = $5
            gsub(/%$/,"",use_percent)

            tooltip = "Filesystem: " $1 "\\nSize: " $2 "\\nUsed: " $3 "\\nAvail: " $4 "\\nUse%: " $5 "\\nMounted on: " $6

            class = ""
            if ((100 - use_percent) < critical) {
                class = "critical"
            } else if ((100 - use_percent) < warning) {
                class = "warning"
            }

            # Proper JSON escaping
            gsub(/"/, "\\\"", tooltip)

            printf "{\"text\":\"%s\",\"percentage\":%d,\"tooltip\":\"%s\",\"class\":\"%s\"}\n", avail, use_percent, tooltip, class
            exit 0
        }'
      '';
    };

    # Despite the .py name this is the Feishin shell script from your config dir
    "waybar/mediaplayer.py" = {
      executable = true;
      text = ''
        #!/bin/sh

        class=$(playerctl metadata --player=Feishin --format '{{lc(status)}}' 2>/dev/null)
        icon=""

        if [[ $class == "playing" ]]; then
          info=$(playerctl metadata --player=Feishin --format '{{artist}} - {{title}}' 2>/dev/null)

          # Escape & for Pango markup
          info=$(echo "$info" | sed 's/&/\&amp;/g')

          if [[ ''${#info} -gt 40 ]]; then
            info=$(echo "$info" | cut -c1-40)"..."
          fi
          text="$info $icon"
        elif [[ $class == "paused" ]]; then
          text="$icon"
        elif [[ $class == "stopped" ]]; then
          text=""
        fi

        echo "{\"text\":\"$text\", \"class\":\"$class\"}"
      '';
    };
  };

  # kitty
  programs.kitty = {
    enable = true;

    settings = {
      # Window and background
      background = "#000000";

      # Font
      font_family = "nerdfonts";
      font_size = "10.0";
      bold_font = "auto";
      italic_font = "auto";
      bold_italic_font = "auto";

      # Colors (basic 16-color palette with bright accents for syntax/Fastfetch)
      color0 = "#000000";
      color1 = "#ff0000";
      color2 = "#00ff00";
      color3 = "#ffff00";
      color4 = "#0000ff";
      color5 = "#ff00ff";
      color6 = "#00ffff";
      color7 = "#ffffff";
      color8 = "#7f7f7f";
      color9 = "#ff7f7f";
      color10 = "#7fff7f";
      color11 = "#ffff7f";
      color12 = "#7f7fff";
      color13 = "#ff7fff";
      color14 = "#7fffff";
      color15 = "#ffffff";

      cursor = "#ffffff";
      cursor_text_color = "#000000";

      remember_window_size = "yes";
      initial_window_width = "100c";
      initial_window_height = "30c";
      window_padding_width = 10;

      enable_audio_bell = "no";
      copy_on_select = "yes";
    };

    # Written by DankMaterialShell; kept last so it overrides the colours above
    extraConfig = ''
      include dank-theme.conf
      include dank-tabs.conf
    '';
  };

  xdg.configFile = {
    # Picked up automatically by kitty when the OS is in dark mode
    "kitty/dark-theme.auto.conf".text = ''
      background            #001e26
      foreground            #9bc1c2
      cursor                #f34a00
      selection_background  #003747
      color0                #002731
      color8                #006388
      color1                #d01b24
      color9                #f4153b
      color2                #6bbe6c
      color10               #50ee84
      color3                #a57705
      color11               #b17e28
      color4                #2075c7
      color12               #178dc7
      color5                #c61b6e
      color13               #e14d8e
      color6                #259185
      color14               #00b29e
      color7                #e9e2cb
      color15               #fcf4dc
      selection_foreground #001e26
    '';

    # Output of `kitten themes`; not included by anything
    "kitty/current-theme.conf".text = ''
      background            #001e26
      foreground            #708183
      cursor                #708183
      selection_background  #002731
      color0                #002731
      color8                #465a61
      color1                #d01b24
      color9                #bd3612
      color2                #728905
      color10               #465a61
      color3                #a57705
      color11               #52676f
      color4                #2075c7
      color12               #708183
      color5                #c61b6e
      color13               #5856b9
      color6                #259185
      color14               #81908f
      color7                #e9e2cb
      color15               #fcf4dc
      selection_foreground #001e26
    '';

    # Normally regenerated by DankMaterialShell; drop these two entries
    # if you want it to keep writing them itself (store files are read-only)
    "kitty/dank-theme.conf".text = ''
      cursor #e0e2e8
      cursor_text_color #c2c7cf

      foreground            #e0e2e8
      background            #101418
      selection_foreground  #243240
      selection_background  #b9c8da
      url_color             #9dcbfb
      color0   #101418
      color1   #e64c48
      color2   #71d66e
      color3   #dbd07b
      color4   #5186bf
      color5   #839fbc
      color6   #9dcbfb
      color7   #abb2bf
      color8   #5c6370
      color9   #e05f60
      color10   #88e086
      color11   #e8df97
      color12   #a7d9ff
      color13   #45809f
      color14   #617aa8
      color15   #ffffff
    '';

    "kitty/dank-tabs.conf".text = ''
      tab_bar_edge            top
      tab_bar_style           powerline
      tab_powerline_style     slanted
      tab_bar_align           left
      tab_bar_min_tabs        2
      tab_bar_margin_width    0.0
      tab_bar_margin_height   2.5 1.5
      tab_bar_margin_color    #101418

      tab_bar_background              #101418

      active_tab_foreground           #cfe5ff
      active_tab_background           #124a73
      active_tab_font_style           bold

      inactive_tab_foreground         #c2c7cf
      inactive_tab_background         #101418
      inactive_tab_font_style         normal

      tab_activity_symbol             " ● "
      tab_numbers_style               1

      tab_title_template              "{fmt.fg.red}{bell_symbol}{activity_symbol}{fmt.fg.tab}{title[:30]}{title[30:] and '…'} [{index}]"
      active_tab_title_template       "{fmt.fg.red}{bell_symbol}{activity_symbol}{fmt.fg.tab}{title[:30]}{title[30:] and '…'} [{index}]"
    '';
  };

  # btop
  programs.btop = {
    enable = true;
    settings = {
      color_theme = "Default";
      theme_background = false;
      truecolor = true;
      force_tty = false;
      disable_presets = "Off";
      presets = "cpu:1:default,proc:0:default cpu:0:default,mem:0:default,net:0:default cpu:0:block,net:0:tty";
      vim_keys = false;
      disable_mouse = false;
      rounded_corners = true;
      terminal_sync = true;
      graph_symbol = "braille";
      graph_symbol_cpu = "default";
      graph_symbol_gpu = "default";
      graph_symbol_mem = "default";
      graph_symbol_net = "default";
      graph_symbol_proc = "default";
      shown_boxes = "cpu mem net proc";
      update_ms = 100;
      proc_sorting = "cpu direct";
      proc_reversed = false;
      proc_tree = false;
      proc_colors = true;
      proc_gradient = true;
      proc_per_core = false;
      proc_mem_bytes = true;
      proc_cpu_graphs = true;
      proc_info_smaps = false;
      proc_left = false;
      proc_filter_kernel = false;
      proc_follow_detailed = true;
      proc_aggregate = false;
      proc_tree_auto_collapse = 0;
      keep_dead_proc_usage = false;
      cpu_graph_upper = "Auto";
      cpu_graph_lower = "Auto";
      show_gpu_info = "Auto";
      cpu_invert_lower = true;
      cpu_single_graph = false;
      cpu_bottom = false;
      show_uptime = true;
      show_cpu_watts = true;
      check_temp = true;
      cpu_sensor = "Auto";
      show_coretemp = true;
      cpu_core_map = "";
      temp_scale = "celsius";
      base_10_sizes = false;
      show_cpu_freq = true;
      freq_mode = "first";
      clock_format = "%X";
      background_update = true;
      custom_cpu_name = "";
      disks_filter = "";
      mem_graphs = true;
      mem_below_net = false;
      zfs_arc_cached = true;
      show_swap = true;
      swap_disk = true;
      show_disks = false;
      only_physical = true;
      use_fstab = true;
      zfs_hide_datasets = false;
      disk_free_priv = false;
      show_io_stat = true;
      io_mode = false;
      io_graph_combined = false;
      io_graph_speeds = "";
      swap_upload_download = false;
      net_download = 100;
      net_upload = 100;
      net_auto = true;
      net_sync = false;
      net_iface = "";
      base_10_bitrate = "Auto";
      show_battery = true;
      selected_battery = "Auto";
      show_battery_watts = true;
      log_level = "WARNING";
      save_config_on_exit = false;
      nvml_measure_pcie_speeds = false;
      rsmi_measure_pcie_speeds = true;
      gpu_mirror_graph = true;
      shown_gpus = "amd";
      custom_gpu_name0 = "";
      custom_gpu_name1 = "";
      custom_gpu_name2 = "";
      custom_gpu_name3 = "";
      custom_gpu_name4 = "";
      custom_gpu_name5 = "";
    };
  };

  # Mangohub
    programs.mangohud = {
    enable = true;

    settings = {
      # legacy_layout = true;
      offset_x = 4;

      time = true;
      cpu_stats = true;
      cpu_load_change = true;
      cpu_temp = true;
      gpu_stats = true;
      gpu_load_change = true;
      gpu_power = true;
      gpu_list = 0;
      fps = true;
      vram = true;
      hdr = true;

      fps_limit = 180;
      fps_color_change = true;
      # show_fps_limit = true;
      fps_limit_method = "early";
      vsync = 1;
      gl_vsync = 0;

      horizontal = true;
      horizontal_stretch = 0;
      round_corners = 12;
      background_alpha = 1.0;
      position = "top-center";
      font_size = 19;

      fps_value = [ 30 60 ];
      fps_color = [ "cc0000" "ffaa7f" "92e79a" ];
      gpu_load_value = [ 60 90 ];
      # gpu_load_color = [ "92e79a" "ffaa7f" "cc0000" ];
      cpu_load_value = [ 60 90 ];
      cpu_load_color = [ "92e79a" "ffaa7f" "cc0000" ];

      cpu_color = "2e97cb";
      background_color = "000000";
      frametime_color = "00ff00";
      vram_color = "ad64c1";
      ram_color = "c26693";
      wine_color = "eb5b5b";
      engine_color = "eb5b5b";
      text_color = "ffffff";
      media_player_color = "ffffff";
      network_color = "e07b85";

      # display_server = true;  # current display session X11 or wayland
      # arch = true;            # show 64 bit or 32 bit
      # winesync = true;        # show Fsync / NTsync
      # gamemode = true;
    };
  };

  # ==================== wlogout ====================
  programs.wlogout = {
    enable = true;

    layout = [
      {
        label = "lock";
        action = "swaylock";
        text = "Lock";
        keybind = "l";
      }
      {
        label = "hibernate";
        action = "systemctl hibernate";
        text = "Hibernate";
        keybind = "h";
      }
      {
        label = "logout";
        action = "hyprshutdown -t 'Logging out...'";
        text = "Logout";
        keybind = "e";
      }
      {
        label = "shutdown";
        action = "hyprshutdown --no-exit --no-fork -t 'Shutting down...' && systemctl poweroff";
        text = "Shutdown";
        keybind = "s";
      }
      {
        label = "suspend";
        action = "systemctl suspend";
        text = "Suspend";
        keybind = "u";
      }
      {
        label = "reboot";
        action = "hyprshutdown --no-exit --no-fork -t 'Restarting...' && systemctl reboot";
        text = "Reboot";
        keybind = "r";
      }
    ];

    style = ''
      * {
        background-image: none;
        box-shadow: none;
      }

      window {
        background-color: rgba(17, 24, 38, 0.9); /* cachydblue with alpha */
      }

      button {
        border-radius: 0;
        border-color: #007d6f; /* cachydgreen */
        text-decoration-color: #ffffff; /* cachywhite */
        color: #ffffff; /* cachywhite */
        background-color: #111826; /* cachydblue */
        border-style: solid;
        border-width: 1px;
        background-repeat: no-repeat;
        background-position: center;
        background-size: 25%;
      }

      button:focus, button:active, button:hover {
        background-color: #00aa84; /* cachymgreen */
        outline-style: none;
      }

      #lock      { background-image: ${icon "lock"}; }
      #logout    { background-image: ${icon "logout"}; }
      #suspend   { background-image: ${icon "suspend"}; }
      #hibernate { background-image: ${icon "hibernate"}; }
      #shutdown  { background-image: ${icon "shutdown"}; }
      #reboot    { background-image: ${icon "reboot"}; }
    '';
  };

  # hypr
  home.pointerCursor = {
    enable = true;
    gtk.enable = true;
    x11.enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 16;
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

  services.hyprpolkitagent.enable = true;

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
          fit_mode = "cover"; # optional: cover | contain | fill | tile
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
        ignore_dbus_inhibit = false; # keep this false for now
      };

      listener = [
        {
          timeout = 300; # 5 minutes → lock
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 330; # 5.5 minutes → turn monitors off
          on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"disable\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"enable\" })'";
        }
        {
          timeout = 600; # 10 minutes → suspend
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
      roundness = 1;
      border_width = 1;
      reduce_motion = false;
    };
  };

  wayland.windowManager.hyprland = {
    enable = true;
    systemd.enable = false;

    package = null;
    portalPackage = null;

    settings = {

      config = {
        input = {
          kb_layout = "se";
          kb_variant = "";
          scroll_factor = 0.5;
          follow_mouse = 1;
          float_switch_override_focus = 2;
          numlock_by_default = true;
          kb_options = "";
          kb_model = "";
          kb_rules = "";
        };

        general = {
          gaps_out = 10;
          gaps_workspaces = 10;
          layout = "dwindle";
        };

        decoration.rounding = 8;

        animations.enabled = true;
      };

      curve = {
        _args = [
          "overshot"
          {
            type = "bezier";
            points = [ [ 0.13 0.99 ] [ 0.29 1.1 ] ];
          }
        ];
      };

      animation = [
        { leaf = "windowsIn";     enabled = true; speed = 4; bezier = "overshot"; style = "slide"; }
        { leaf = "windowsOut";    enabled = true; speed = 5; bezier = "default";  style = "popin 80%"; }
        { leaf = "border";        enabled = true; speed = 5; bezier = "default"; }
        { leaf = "workspacesIn";  enabled = true; speed = 6; bezier = "overshot"; style = "slide"; }
        { leaf = "workspacesOut"; enabled = true; speed = 6; bezier = "overshot"; style = "slidefade 80%"; }
      ];

      monitor = [
        {
          output = "DP-1";
          mode = "2560x1440@180";
          position = "1920x209";
          cm = "hdr";
          bitdepth = 10;
          vrr = 1;
          sdrbrightness = 2.2;
          sdrsaturation = 1.1;
        }
        {
          output = "DP-2";
          mode = "1920x1080@60";
          position = "840x0";
          transform = 1;
        }
        {
          output = "DP-3";
          mode = "1920x1080@60";
          position = "4480x0";
          transform = 3;
        }
      ];

      workspace_rule = [
        { workspace = "1"; monitor = "DP-1"; default = true; }
        { workspace = "2"; monitor = "DP-2"; default = true; }
        { workspace = "3"; monitor = "DP-3"; default = true; }
      ];

      on = {
        _args = [
          "hyprland.start"
          (lua ''
            function()
              hl.exec_cmd("waybar")
              hl.exec_cmd("fcitx5 -d")
              hl.exec_cmd("mako")
              hl.exec_cmd([[bash -c 'mkfifo /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob && tail -f /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob | wob & disown']])
              hl.exec_cmd("uwsm app -- steam")
              hl.exec_cmd("DRI_PRIME=1 vesktop", { workspace = "2" })
              hl.exec_cmd("copyq --start-server")
              hl.exec_cmd("qpwgraph")
              hl.exec_cmd("~/.config/hypr/config/discord.sh --start-server")
              hl.exec_cmd("DRI_PRIME=1 firefox", { workspace = "2" })
            end
          '')
        ];
      };

      define_submap = {
        _args = [
          "resize"
          (lua ''
            function()
              hl.bind("escape", hl.dsp.submap("reset"))
            end
          '')
        ];
      };

      bind =
        [
          # General
          (bind "SUPER + RETURN" (exec "kitty"))
          (bind "SUPER + E"      (exec "dolphin"))
          (bind "SUPER + SPACE"  (exec "hyprlauncher"))
          (bind "SUPER + B"      (exec "DRI_PRIME=1 firefox"))
          (bind "SUPER + Q"      (lua "hl.dsp.window.close()"))
          (bind "SUPER + V"      (lua "hl.dsp.window.float()"))
          (bind "SUPER + F"      (lua "hl.dsp.window.fullscreen()"))
          (bind "XF86PowerOff"   (exec "pkill wlogout || wlogout -p layer-shell"))

          # Screenshot
          (bind "Print"         (exec "hyprscreenshot --notify"))
          (bind "SUPER + Print" (exec "hyprscreenshot --notify --all"))

          # Volume
          (bindOpts "F12"                  (volume "5%+") volumeOpts)
          (bindOpts "F11"                  (volume "5%-") volumeOpts)
          (bindOpts "XF86AudioRaiseVolume" (volume "5%+") volumeOpts)
          (bindOpts "XF86AudioLowerVolume" (volume "5%-") volumeOpts)

          # Playback
          (bindOpts "XF86AudioPlay" (exec "playerctl play-pause") noRepeat)
          (bindOpts "XF86AudioPrev" (exec "playerctl previous")   noRepeat)
          (bindOpts "XF86AudioNext" (exec "playerctl next")       noRepeat)
          (bindOpts "F8"            (exec "playerctl play-pause") noRepeat)
          (bindOpts "F7"            (exec "playerctl previous")   noRepeat)
          (bindOpts "F9"            (exec "playerctl next")       noRepeat)

          # Mouse drag
          (bindOpts "SUPER + mouse:272" (lua "hl.dsp.window.drag()")   { mouse = true; desc = "Drag to move window"; })
          (bindOpts "SUPER + mouse:273" (lua "hl.dsp.window.resize()") { mouse = true; desc = "Drag to resize window"; })

          # Resize submap
          (bindOpts "SUPER + R" (lua ''hl.dsp.submap("resize")'') { desc = "Activate resize mode"; })
        ]
        # Move window / focus
        ++ map (d: bind "SUPER + SHIFT + ${d}" (lua ''hl.dsp.window.move({ direction = "${d}" })'')) directions
        ++ map (d: bind "SUPER + ${d}"         (lua ''hl.dsp.focus({ direction = "${d}" })''))       directions
        # Workspaces 1-10 (key 0 = workspace 10)
        ++ lib.concatMap (i:
          let key = toString (lib.mod i 10);
          in [
            (bind "SUPER + ${key}"         (lua "hl.dsp.focus({ workspace = ${toString i} })"))
            (bind "SUPER + SHIFT + ${key}" (lua "hl.dsp.window.move({ workspace = ${toString i} })"))
          ]) workspaces;
    };
  };
}
