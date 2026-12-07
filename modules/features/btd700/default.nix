# ══════════════════════════════════════════════════════════════════════
# Feature: btd700 — Sennheiser BTD 700 dongle for the HDB 630 headphones
# NEW (backlog "btd700 tool to pair"): replaces the old pkgs/btd700 flake and
# `echo '4\nq\n' | nix run $BTD700` with:
#   • `btd700` — a real CLI (btd700.c): connect / disconnect / status / info / mode / codec
#   • auto-connect: plugging in the dongle, or logging in with it plugged in,
#     reconnects the headset (user unit btd700-connect, started by udev)
#   • btd700d — upstream daemon: makes the dongle the default PipeWire output
#     while the headset is connected, and switches back afterwards
#   • udev rule: the logged-in user gets the dongle (uaccess), no world-writable 0666
# The dongle itself is a standard USB audio device; no kernel driver is needed.
# ══════════════════════════════════════════════════════════════════════
{ inputs, moduleWithSystem, ... }: {
  # NEW: input declared here (flake-file). Plain source, pinned by flake.lock.
  flake-file.inputs.btd700ctl = {
    url = "github:sobalap/btd700ctl";
    flake = false;
  };

  # ── Package: upstream library + daemon + our CLI ───────────────────
  perSystem = { pkgs, ... }: {
    packages.btd700 = pkgs.stdenv.mkDerivation {
      pname = "btd700ctl";
      version = "0.1-unstable-${builtins.substring 0 8 inputs.btd700ctl.lastModifiedDate}";
      src = inputs.btd700ctl;   # pinned in flake.lock

      nativeBuildInputs = with pkgs; [ cmake pkg-config ];
      buildInputs = [ pkgs.hidapi ];

      # Upstream builds the static library, btd700d and the demo menu; add our CLI.
      postBuild = ''
        $CC -std=c99 -D_POSIX_C_SOURCE=200809L -O2 -Wall \
          -I$src/include ${./btd700.c} libbtd700ctl.a \
          $(pkg-config --libs hidapi-hidraw) -o btd700
      '';

      # Upstream installs btd700d (+ a user unit pointing at /usr/local, replaced below).
      postInstall = ''
        install -Dm755 btd700 $out/bin/btd700
        install -Dm755 btd700_example $out/bin/btd700-menu   # the old interactive menu
        rm -rf $out/lib/systemd
      '';

      meta = {
        description = "Sennheiser BTD 700 dongle control (CLI, menu, PipeWire sink daemon)";
        homepage = "https://github.com/sobalap/btd700ctl";
        mainProgram = "btd700";
        platforms = pkgs.lib.platforms.linux;
      };
    };
  };

  # ── NixOS side ─────────────────────────────────────────────────────
  flake.nixosModules.btd700 = moduleWithSystem ({ self', ... }: { pkgs, ... }:
    let
      btd700 = self'.packages.btd700;
    in {
      environment.systemPackages = [ btd700 ];

      # ── udev: access for the logged-in user + auto-connect on plug-in ──
      # 70- sorts before 73-seat-late, which applies the uaccess tag.
      # 3542:3001 = BTD 700 (3000 = BTD 600: firmware updates only, not handled).
      services.udev.packages = [
        (pkgs.writeTextDir "lib/udev/rules.d/70-btd700.rules" ''
          SUBSYSTEM=="usb", ATTR{idVendor}=="3542", ATTR{idProduct}=="3001", TAG+="uaccess"
          SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3542", ATTRS{idProduct}=="3001", TAG+="uaccess", TAG+="systemd", ENV{SYSTEMD_USER_WANTS}+="btd700-connect.service"
        '')
      ];

      # ── Auto-connect the headset ──
      # Pulled in by the dongle's device unit (udev above), so it runs on plug-in
      # and at login. Exit 3 = dongle not plugged in: not an error.
      systemd.user.services.btd700-connect = {
        description = "Connect the headset to the Sennheiser BTD 700 dongle";
        after = [ "pipewire.service" ];
        serviceConfig = {
          Type = "oneshot";
          ExecStart = "${btd700}/bin/btd700 connect 30";
          SuccessExitStatus = 3;
        };
      };

      # ── PipeWire sink switcher (upstream daemon, calls wpctl) ──
      systemd.user.services.btd700d = {
        description = "Switch the default PipeWire sink to the BTD 700 while connected";
        after = [ "pipewire.service" "wireplumber.service" ];
        wantedBy = [ "default.target" ];
        path = [ pkgs.wireplumber ];
        serviceConfig = {
          ExecStart = "${btd700}/bin/btd700d";
          Restart = "on-failure";
          RestartSec = 5;
        };
      };
    });
}
