{
  inputs.shellrc = {
    url = "github:ms-jpq/shell_rc/wang";
    flake = false;
  };

  outputs =
    { shellrc, ... }:
    let
      inherit (import shellrc { }) channels toolchains;
      inherit (channels) stable;

      nix = stable.buildEnv {
        name = "deepslop-tools";
        paths = with toolchains; go ++ python ++ sh ++ toml ++ unix;
      };
    in
    {
      packages.${builtins.currentSystem}.default = nix;
      devShells.${builtins.currentSystem}.default = stable.mkShellNoCC {
        packages = [ nix ];
      };
    };
}
