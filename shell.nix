let
  src = fetchTarball "https://github.com/ms-jpq/shell_rc/archive/refs/heads/wang.tar.gz";
  inherit (import src { }) channels toolchains;
  inherit (channels) stable;

  nix = stable.buildEnv {
    name = "deepslop-tools";
    pathsToLink = [ "/bin" ];
    paths = with toolchains; go ++ python ++ sh ++ toml ++ unix;
  };
in
stable.mkShellNoCC {
  packages = [ nix ];
  passthru = { inherit nix; };
}
