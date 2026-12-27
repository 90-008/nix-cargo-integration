{lib, ...}: let
  l = lib // builtins;
  t = l.types;
  mkDrvConfig = optName: desc:
    l.mkOption {
      type = t.deferredModule;
      default = {};
      description = ''
        ${desc}
        `mkDerivation` options must be defined under the `mkDerivation` attribute.
        Environment variables and non-mkDerivation options must be defined under the `env` attribute.
        This is a `dream2nix` module, so you can also define any other dream2nix module options here (e.g. `rust-crane`), write it as a function, or give it `imports`.
        Its definitions merge like modules do. They will combine with the `${optName}` modules from the project, crate, profiles and targets, and with those built into nci and dream2nix.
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
