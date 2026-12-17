{
  outputs =
    _:
    let
      src = fetchTarball "https://github.com/ms-jpq/shell_rc/archive/refs/heads/wang.tar.gz";
      inherit (import src { }) channels toolchains;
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
