{
  den,
  inputs,
  ...
}: {
  den.aspects.dan = {
    includes = [
      den.provides.define-user
      den.provides.primary-user
      # Shared HM features (cross-platform)
      den.aspects.shared-hm
      den.aspects.yubikey
      den.aspects.gpg
      # Editors
      den.aspects.neovim
      den.aspects.zed
      den.aspects.helix
      den.aspects.cursor
      den.aspects.claude-code
      den.aspects.codex
      # Dev tools
      den.aspects.krewfile
      den.aspects.content
    ];
    # NixOS-specific user settings (nixos class naturally scoped)
    nixos.users.users.dan = {
      initialPassword = "pw123";
      extraGroups = [
        "wheel"
        "docker"
        "video"
        "networkmanager"
        "plugdev"
        "input"
      ];
    };
    homeManager = {
      config,
      lib,
      pkgs,
      ...
    }: let
      pkgs-devenv = import inputs.nixpkgs-devenv {
        inherit (pkgs.stdenv.hostPlatform) system;
      };
    in {
      programs = {
        bun.enable = true;
        devenv = {
          enable = true;
          package = pkgs-devenv.devenv;
        };
        aviator-cli.enable = true;
        # _1password-shell-plugins = {
        #   enable = true;
        #   plugins = with pkgs; [gh awscli2 cachix];
        # };
      };

      xdg.configFile = {
        "herdr/config.toml".source = ./dan/herdr.toml;
        "herdr/plugins/config/persiyanov.reviewr/config.toml".source = ./dan/herdr-reviewr.toml;
        "herdr-app/themes/catppuccin-mocha.json".source = ./dan/herdr-app-catppuccin-mocha.json;
      };

      # herdr-app writes settings.json itself (zoom, theme picker), so merge
      # our keys in instead of symlinking a read-only file.
      home.activation.herdrAppSettings = lib.hm.dag.entryAfter ["writeBoundary"] ''
        f="${config.xdg.configHome}/herdr-app/settings.json"
        run mkdir -p "$(dirname "$f")"
        [ -s "$f" ] || run sh -c "echo '{}' > \"$f\""
        tmp="$(mktemp)"
        ${lib.getExe pkgs.jq} --argjson s ${lib.escapeShellArg (builtins.toJSON {
          theme = "catppuccin-mocha";
          font = "Maple Mono NF";
          ui_font = "Cabin";
        })} '. * $s' "$f" > "$tmp" && run mv "$tmp" "$f"
      '';

      home.packages = with pkgs; [
        yubikey-manager
        kubectl
        kubeseal
        sops
        age
        (pkgs.wrapHelm (pkgs.kubernetes-helm.overrideAttrs {doCheck = false;}) {plugins = [];})
        (google-cloud-sdk.withExtraComponents [google-cloud-sdk.components.gke-gcloud-auth-plugin])
        awscli2
        opentofu
        terragrunt
        pulumi-bin
        argocd
        kind
        devspace
        docker
        inputs.dagger.packages.${pkgs.stdenv.hostPlatform.system}.dagger
        graphviz
        ripgrep
        fd
        dust
        dua
        nix-output-monitor
        comma
        statix
        ruplacer
        curl
        wget
        eza
        pfetch
        fastfetch
        pre-commit
        just
        sad
        expect
        vim
        obsidian
        pyright
        ruff
        uv
        # nixpkgs wraps gt in a bwrap FHS env on Linux, where root-owned /nix/store
        # files appear as `nobody` and ssh rejects ~/.ssh/config ("Bad owner").
        # Use the unwrapped binary instead; nix-ld provides the loader.
        ((graphite-cli.override {buildFHSEnv = args: builtins.head (args.targetPkgs pkgs);}).overrideAttrs (old: let
          version = "1.8.7";
          suffix =
            {
              x86_64-linux = "linux-x64";
              aarch64-darwin = "darwin-arm64";
            }.${
              pkgs.stdenv.hostPlatform.system
            };
        in {
          inherit version;
          src = pkgs.fetchurl {
            url = "https://registry.npmjs.org/@withgraphite/graphite-cli-${suffix}/-/graphite-cli-${suffix}-${version}.tgz";
            hash =
              {
                x86_64-linux = "sha256-L8uu2P45xjex6WND/I+MAxbaY+esH9MgXL4QO0Alm3U=";
                aarch64-darwin = "sha256-BSbXg5JvQe28rKkuAuwqUkZ2M69EL+2TS90YFF0kZHg=";
              }.${
                pkgs.stdenv.hostPlatform.system
              };
          };
        }))
        gh-stack
        cargo
        rustc
        yarn
        gcc
        cmake
        rust-analyzer
        nodejs
        go
        telegram-desktop
      ];
    };
  };
}
