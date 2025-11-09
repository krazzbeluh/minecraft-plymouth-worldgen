{
  description = "Minecraft plymouth theme";

  outputs = { self, nixpkgs }:
  let
    systems = [ "x86_64-linux" "aarch64-linux" ];

    forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f system);

    nixpkgsFor = forAllSystems (system:
      import nixpkgs {
        inherit system;
        overlays = [ self.overlay ];
      });
  in rec {
    overlay = final: prev: {
      minecraft-worldgen-plymouth-theme = final.stdenvNoCC.mkDerivation {
        pname = "minecraft-worldgen-plymouth-theme";
        version = "1.0.0-unstable";

        src = self;

        nativeBuildInputs = with final; [ 
          imagemagick
          bash
        ];

        installPhase = ''
            # Change outpaths from /usr to the path in the nix store
            sed -i "s@\/usr\/@$out\/@" ./plymouth/mc.plymouth
            PLYMOUTH_THEME_BASEDIR=$out/share/plymouth/themes/mc
            FONTCONFIG_PATH=$out/fonts/conf.d/

            mkdir -p $PLYMOUTH_THEME_BASEDIR
            ls $PLYMOUTH_THEME_BASEDIR/..

            for i in $(seq 1 12); do
              magick ./plymouth/dirt.png -channel R -evaluate multiply .2509803922 -channel G -evaluate multiply .2509803922 -channel B -evaluate multiply .2509803922 -interpolate Nearest -filter point -resize "$i"00% $PLYMOUTH_THEME_BASEDIR/dirt-"$i".png
            done
        '';
      };
    };

    packages =
      forAllSystems (system: { inherit (nixpkgsFor.${system}) minecraft-worldgen-plymouth-theme; });

    defaultPackage = forAllSystems (system: self.packages.${system}.minecraft-worldgen-plymouth-theme);

    devShell = forAllSystems (system:
      nixpkgs.legacyPackages.${system}.mkShell {
        inputsFrom = builtins.attrValues (packages.${system});
      });
  };
}