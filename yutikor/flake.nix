{
  description = "yutikor";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  
  outputs = { self, nixpkgs, ... }@inputs: {
    nixosConfigurations.yutikor = nixpkgs.lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [
        ./configuration.nix        
        ({ inputs, ... }: {
          nix.registry.nixpkgs.flake = inputs.nixpkgs;
          nix.nixPath = [ "nixpkgs=${inputs.nixpkgs}" ];

          programs.git.enable = true;
          programs.git.config.safe.directory = "/home/admin/nixos";
        })
      ];
    };
  };
}
