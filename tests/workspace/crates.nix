{...}: {
  perSystem = {
    config,
    lib,
    pkgs,
    ...
  }: let
    outputs = config.nci.outputs;

    # A check that builds if the two values are equal (`==`), and otherwise
    # fails, showing a diff of their JSON.
    assertEqual = name: {
      actual,
      expected,
    }:
      if actual == expected
      then pkgs.emptyFile
      else
        pkgs.runCommand name {
          nativeBuildInputs = [pkgs.jq];
          actual = builtins.toJSON actual;
          expected = builtins.toJSON expected;
          passAsFile = ["actual" "expected"];
        } ''
          jq -S . "$expectedPath" > expected.json
          jq -S . "$actualPath" > actual.json
          diff -u expected.json actual.json || true
          echo "${name}: the values are not equal" >&2
          exit 1
        '';
  in {
    imports = [
      # When drvConfig was `attrsOf anything`, these two definitions of
      # `imports` conflicted.
      {
        nci.projects."test-workspace".drvConfig.imports = [
          ({config, ...}: {env.NCI_TEST_CRATE_NAME = config.name;})
        ];
      }
      {
        nci.projects."test-workspace".drvConfig.imports = [
          {env.NCI_TEST_SECOND_DEFINITION = "1";}
        ];
      }
    ];

    nci.projects."test-workspace" = {
      path = ./.;
      export = false;
      # The crate's list has normal priority, so this `mkDefault` list is
      # dropped rather than concatenated with it.
      drvConfig.mkDerivation.buildInputs = lib.mkDefault [pkgs.hello];
      depsDrvConfig = {config, ...}: {env.NCI_TEST_DEPS_NAME = config.name;};
    };

    nci.crates.app = {
      drvConfig = {config, ...}: {
        env.NCI_TEST_FUNCTION = config.name;
        mkDerivation.buildInputs = [pkgs.jq];
      };
      profiles.release.drvConfig.env.NCI_TEST_PROFILE = "release";
    };

    checks."test-workspace-drv-config-modules" = assertEqual "test-workspace-drv-config-modules" {
      actual = let
        inherit (outputs.app.packages.release) config;
      in {
        inherit (config.env) NCI_TEST_CRATE_NAME NCI_TEST_SECOND_DEFINITION NCI_TEST_FUNCTION NCI_TEST_PROFILE;
        inherit (config.rust-crane.depsDrv.env) NCI_TEST_DEPS_NAME;
        inherit (config.mkDerivation) buildInputs;
      };
      expected = {
        NCI_TEST_CRATE_NAME = "app";
        NCI_TEST_SECOND_DEFINITION = "1";
        NCI_TEST_FUNCTION = "app";
        NCI_TEST_PROFILE = "release";
        NCI_TEST_DEPS_NAME = "app-deps";
        buildInputs = [pkgs.jq];
      };
    };
  };
}
