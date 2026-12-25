{
  description = "Android (Kotlin) development environment";

  inputs = {
    flake-utils.url = "github:numtide/flake-utils";
    nixpkgs.url = "nixpkgs/nixos-unstable";
  };

  outputs =
    {
      self,
      flake-utils,
      nixpkgs,
    }@inputs:

    # Google ships the SDK's Linux tools for x86_64 only
    flake-utils.lib.eachSystem [ "x86_64-linux" ] (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          config.allowUnfree = true;
          config.android_sdk.accept_license = true;
        };

        # Match compileSdk and buildToolsVersion in the project's build.gradle
        platformVersion = "36";
        buildToolsVersion = "35.0.0";

        sdkArgs = {
          platformVersions = [ platformVersion ];
          buildToolsVersions = [ buildToolsVersion ];
        };
        androidSdk = (pkgs.androidenv.composeAndroidPackages sdkArgs).androidsdk;
        androidHome = "${androidSdk}/libexec/android-sdk";

        # # Emulator (several GB): add it to the shell below, then `run-test-emulator`
        # emulator = pkgs.androidenv.emulateApp {
        #   name = "emulator";
        #   inherit platformVersion;
        #   abiVersion = "x86_64";
        #   systemImageType = "default";
        #   sdkExtraArgs = sdkArgs;
        # };

      in
      {

        devShells.default = pkgs.mkShell {
          buildInputs = [

            pkgs.jdk21
            androidSdk

            # LSP & formatter
            pkgs.kotlin-language-server
            pkgs.ktlint

          ];

          JAVA_HOME = "${pkgs.jdk21}/lib/openjdk";
          ANDROID_HOME = androidHome;
          ANDROID_SDK_ROOT = androidHome;
          # The aapt2 Gradle downloads is built for a generic Linux and can't
          # run on NixOS; use the SDK's, which nixpkgs patches.
          GRADLE_OPTS = "-Dorg.gradle.project.android.aapt2FromMavenOverride=${androidHome}/build-tools/${buildToolsVersion}/aapt2";

          shellHook = ''
            java --version | head -n 1
            adb --version | head -n 1
          '';
        };

      }
    );

}
