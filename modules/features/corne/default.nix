{ ... }: {
  flake.nixosModules.corne = { ... }: {

    services.hardware.openrgb.enable = true;
    
    environment.etc."keyboard/corne.xkb".source = ./corne.xkb; 

    services.kanata = {
      enable = true;
      keyboards = {
        corne = {
          devices = ["/dev/input/by-id/usb-foostan_Corne_v4_vial:f64c2b3c-event-kbd"];
          extraDefCfg = "process-unmapped-keys yes";
          config = ''
          (defsrc
            grv  q    w    f    p    b    \        del    j    l    u    y    '    bspc
            esc  a    r    s    t    g    lctl     prnt   m    n    e    i    o    ;
            tab  z    x    c    d    v                    k    h    ,    .    /    ret
                                lalt spc  ralt     lmet   rsft rctl
          )

          (defalias
            ;; tap: backtick (grave), hold: toggle layer-switching layer while held
            grl (tap-hold 200 200 grv (layer-toggle modeswitch))
            cmk (layer-switch colemakdh)
            ;;qwr (layer-switch qwerty)
            gam (layer-switch games)

            nav (layer-toggle nav)

            ;; modkey stickiness
            sft (fork (one-shot 500 lsft) 0 (ralt))
            ctl (one-shot 500 lctl)
            met (one-shot 500 lmet)
            alt (one-shot 500 lalt)
            sym (one-shot 500 ralt)

            ;; experimental
            tab (tap-hold 200 200 tab alt)    
          )

          (deflayer colemakdh
            @grl q    w    f    p    b    \         del  j    l    u    y    '    bspc
            esc  a    r    s    t    g    @alt      prnt m    n    e    i    o    -   
            @tab z    x    c    d    v                   k    h    ,    .    /    ret
                                @nav spc  @sym      @met @sft @ctl
          )

          (deflayer games
            @grl q    w    f    p    b    XX        del  j    l    u    y    '    bspc
            esc  a    r    s    t    g    XX        prnt m    n    e    i    o    -   
            @tab z    x    c    d    v                   k    h    ,    .    /    ret
                                ctl  spc  lalt      @met @sft @sym
          )

          (deflayer nav 
            @grl f1   f2   f3   f4   f5   f6        ins  XX   XX   XX   XX   XX   bspc
            esc  f7   f8   f9   f10  f11  f12       XX   left down up   rght XX   XX
            tab  f13  f14  XX   XX   XX                  XX   XX   XX   XX   XX   ret
                                @alt @sft lalt      @met spc  @ctl
          )

          (deflayer modeswitch
            XX   @cmk @gam XX   XX   XX   XX        XX   XX   XX   XX   XX   XX   XX
            XX   XX   XX   XX   XX   XX   XX        XX   XX   XX   XX   XX   XX   XX
            XX   XX   XX   XX   XX   XX                  XX   XX   XX   XX   XX   XX
                                XX   XX   XX        XX   XX   XX
          )
          '';
        };
      };
    };
  };
}

