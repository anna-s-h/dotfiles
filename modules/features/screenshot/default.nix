{ ... }: {
  perSystem = { pkgs, pkgs-base, ... }: {
    packages.screenshot = pkgs.writeShellApplication {
      name = "screenshot";

      runtimeInputs = with pkgs; [
        grim
        wl-clipboard
        gawk
        coreutils
      ] ++ [
        pkgs-base.hyprland
      ];

      text = ''
        set -euo pipefail

        mode="''${1:-full}"
        pictures="''${XDG_PICTURES_DIR:-$HOME/pictures}"
        filename="$pictures/$(date +'%Y-%m-%d-%H%M%S').png"

        mkdir -p "$pictures"

        case "$mode" in
          full)
            grim "$filename" && wl-copy < "$filename"
            ;;

          monitor)
            mon=$(hyprctl monitors | awk '
              /Monitor / { mon=$2 }
              /focused: yes/ { print mon }
            ')
            grim -o "$mon" "$filename" && wl-copy < "$filename"
            ;;

          window)
            geom=$(hyprctl activewindow | awk '
              /at:/ {
                split($2,a,",")
                x=a[1]
                y=a[2]
              }
              /size:/ {
                split($2,s,",")
                w=s[1]
                h=s[2]
              }
              END {
                if (x == "" || y == "" || w == "" || h == "")
                  exit 1
                print x "," y " " w "x" h
              }
            ')
            grim -g "$geom" "$filename" && wl-copy < "$filename"
            ;;

          *)
            echo "Usage: screenshot [full|monitor|window]" >&2
            exit 1
            ;;
        esac
      '';
    };
  };
}
