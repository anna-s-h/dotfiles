{
  description = "Main Nixos Configuration Flake";

  inputs = {

    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";
    wrappers.url = "github:BirdeeHub/nix-wrapper-modules";
    preservation.url = "github:nix-community/preservation";
    disko.url = "github:nix-community/disko";
    nix-strix-halo.url = "github:hellas-ai/nix-strix-halo";
    amethyst.url = "github:ChrisDKN/Amethyst-Mod-Manager";   
    sops-nix.url = "github:Mic92/sops-nix";

    btd700ctl = {
      url = "github:sobalap/btd700ctl";
      flake = false;
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # TODO: is it worth using a flake input? What is the advantage over using the package?
    #hyprland.url = "git+https://github.com/hyprwm/Hyprland?submodules=1";
    #hyprland-plugins = {
    #  url = "github:hyprwm/hyprland-plugins";
    #  inputs.hyprland.follows = "hyprland";
    #};
    
    # TODO: use the one I am developing
    #rose-pine-hyprcursor = { 
    #  url = "github:ndom91/rose-pine-hyprcursor";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #  inputs.hyprlang.follows = "hyprland/hyprlang";
    #};

    # TODO: make this more dendritic 
    nixvim.url = "github:nix-community/nixvim";

    #firefox-addons = {
    #  url = "gitlab:rycee/nur-expressions?dir=pkgs/firefox-addons";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #};
    
    #jovian = {
    #  url =  "github:Jovian-Experiments/Jovian-NixOS";
    #  inputs.nixpkgs.follows = "nixpkgs";
    #};
  };

  outputs = inputs: inputs.flake-parts.lib.mkFlake
    {inherit inputs;}
    (inputs.import-tree ./modules);
}
