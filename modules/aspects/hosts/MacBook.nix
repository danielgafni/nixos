{
  den,
  inputs,
  ...
}: {
  den.aspects.MacBook = {
    includes = [
      den.provides.hostname
      den.aspects.mac-app-util
      den.aspects.docker-mac
    ];
    darwin = {pkgs, ...}: {
      nixpkgs.hostPlatform = "aarch64-darwin";
      nixpkgs.config.allowUnfree = true;
      system = {
        stateVersion = 6;
        primaryUser = "dan";
      };

      programs.zsh.enable = true;

      nix.settings = {
        experimental-features = ["nix-command" "flakes"];
        trusted-users = ["root" "dan" "@admin"];
        # Abort stalled/half-open substituter fetches instead of hanging forever
        connect-timeout = 5;
        stalled-download-timeout = 30;
        substituters = [
          "https://devenv.cachix.org"
          "https://zed.cachix.org"
        ];
        trusted-public-keys = [
          "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
          "zed.cachix.org-1:/pHQ6dpMsAZk2DiP4WCL0p9YDNKWj2Q5FL20bNmw1cU="
        ];
      };

      # Touch ID for sudo
      security.pam.services.sudo_local.touchIdAuth = true;

      # Cache sudo authentication for 30 minutes per tty (default is short).
      security.sudo.extraConfig = ''
        Defaults timestamp_timeout=30
      '';

      system.defaults = {
        dock = {
          autohide = true;
          autohide-delay = 3.0;
        };
        # "Click wallpaper to reveal desktop" shoves all windows off-screen and
        # fights AeroSpace's layout; restrict it to Stage Manager.
        WindowManager.EnableStandardClickToShowDesktop = false;
        # NSGlobalDomain._HIHideMenuBar = true;
      };
    };
  };
}
