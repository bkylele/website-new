{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    tau-prolog = {
      url = "https://registry.npmjs.org/tau-prolog/-/tau-prolog-0.3.4.tgz";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      tau-prolog,
    }:
    let
      eachSystem =
        f:
        nixpkgs.lib.genAttrs nixpkgs.lib.systems.flakeExposed (
          system: f system (import nixpkgs { inherit system; })
        );
    in
    {
      packages = eachSystem (
        system: pkgs: {
          default = pkgs.runCommand "website" { } ''
            mkdir -p $out/vendor
            cp ${./site.pl} $out/site.pl
            cp ${./app.js} $out/app.js
            cp ${./index.html} $out/index.html
            cp ${./style.css} $out/style.css
            cp ${tau-prolog}/modules/{core,lists,dom}.js $out/vendor/
          '';

          serve = pkgs.writeShellApplication {
            name = "serve";
            runtimeInputs = [ pkgs.http-server ];
            text = "http-server -c-1 ${self.packages.${system}.default}";
          };
        }
      );

      devShells = eachSystem (
        system: pkgs: {
          default = pkgs.mkShell { packages = [ pkgs.nodejs ]; };
        }
      );
    };
}
