{den, ...}: {
  den.aspects.ssh = {
    homeManager = {lib, ...}: {
      programs.ssh = {
        enable = true;
        enableDefaultConfig = false;
        # SkyPilot writes per-cluster stanzas to ~/.sky/generated/ssh/ and expects
        # this exact Include line at the top of ~/.ssh/config; if it finds it, it
        # never tries to write the (read-only, nix-store) config itself. It matches
        # the line by EXACT string, so the include must stand alone — home-manager's
        # `includes` option space-joins all entries onto one `Include a b c` line
        # (which wouldn't match), so we emit it via extraOptionOverrides, which
        # renders one directive per line at the very top (before any Host block).
        extraOptionOverrides.Include = "~/.sky/generated/ssh/*";
        matchBlocks = {};
      };

      # Inside bwrap/FHS envs (e.g. graphite-cli) root is unmapped, so a
      # /nix/store-symlinked ~/.ssh/config appears owned by `nobody` and ssh
      # rejects it ("Bad owner or permissions"). Link the generated config
      # elsewhere and install it as a real user-owned file instead.
      # https://github.com/nix-community/home-manager/issues/322
      home.file.".ssh/config".target = ".ssh/config.hm";
      home.activation.sshConfig = lib.hm.dag.entryAfter ["linkGeneration"] ''
        run rm -f "$HOME/.ssh/config"
        run install -m600 "$HOME/.ssh/config.hm" "$HOME/.ssh/config"
      '';
    };
  };
}
