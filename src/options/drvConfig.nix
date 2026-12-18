{lib, ...}: let
  l = lib // builtins;
  t = l.types;
  mkDrvConfig = optName: desc:
    l.mkOption {
      type = t.attrsOf t.anything;
      default = {};
      description = ''
        ${desc}
        `mkDerivation` options must be defined under the `mkDerivation` attribute.
        Environment variables and non-mkDerivation options must be defined under the `env` attribute.
        This is passed to `dream2nix` as is, so you could also define any other dream2nix module options here (eg. `rust-crane`).
        The definitions of this option combine with the `${optName}` definitions of the project and the crate, of the profile and target being built, and with the modules built into nci and dream2nix.
      '';
      example = l.literalExpression ''
        {
          mkDerivation = {
            # inputs and most other stuff will automatically merge
            buildInputs = [pkgs.hello];
          };
          # define env variables and options not defined in standard mkDerivation interface like this
          env = {
            CARGO_TERM_VERBOSE = "true";
            someOtherEnvVar = 1;
          };
        }
      '';
    };
in {
  options = {
    drvConfig = mkDrvConfig "drvConfig" "Change the configuration of the crate's derivation.";
    depsDrvConfig = mkDrvConfig "depsDrvConfig" ''
      Change the configuration of the derivation that builds the crate's dependencies.
      Defining this option is the same as defining `rust-crane.depsDrv` in `drvConfig`.
      The dependencies derivation takes its name, version, toolchain and cargo settings, such as profiles and flags, from the crate's derivation; other settings such as `mkDerivation.buildInputs` or `env` may need to be set in both options.'';
  };
}
