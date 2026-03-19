{
	description = "TODO";

	inputs = {
		nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";
		systems.url = "github:nix-systems/default";
	};

	outputs = { self
		, nixpkgs
		, systems
		, ...
	}@flakes: let
		forEachSystem' = env: body:
			nixpkgs.lib.genAttrs (import systems) (system: body (env system));

		env = system: rec {
			inherit system;
			pkgs = nixpkgs.legacyPackages.${system};

			pkg = pkgs.callPackage ./default.nix { inherit flakes; };

			shell = import ./shell.nix { inherit flakes pkgs pkg; };
		};

		forEachSystem = forEachSystem' env;

	in {
		packages = forEachSystem (env: {
			default = env.pkg;
		});

		devShells = forEachSystem (env: {
			default = env.shell;
		});
	};
}
