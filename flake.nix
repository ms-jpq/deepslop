{
  inputs.shellrc = {
    url = "tarball+https://codeload.github.com/ms-jpq/shell_rc/tar.gz/refs/heads/wang";
    flake = false;
  };

  outputs =
    { shellrc, ... }:
    let
      inherit (import shellrc { }) channels toolchains;
      inherit (channels) stable;

      denv = stable.linkFarm "denv" {
        "bin/denv" = "${shellrc}/zsh/dev/bin/denv.py";
      };

      nix = stable.buildEnv {
        name = "deepslop-tools";
        paths = with toolchains; go ++ python ++ sh ++ toml ++ unix ++ [ denv ];
      };
    in
    {
      packages.${builtins.currentSystem}.default = nix;
      devShells.${builtins.currentSystem}.default = stable.mkShellNoCC {
        packages = [ nix ];
      };
    };
}
