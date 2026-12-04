{
  perSystem = { pkgs, self', ... }: {
    devShells.default = pkgs.mkShell {
      nativeBuildInputs = with pkgs; [
        flake-edit
        self'.packages.neovim
        self'.packages.claude-code
        self'.packages.yazi
      ];
    };
  };
}
