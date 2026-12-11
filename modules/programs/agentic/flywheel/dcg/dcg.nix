{
  flake.modules.homeManager.flywheel =
    { pkgs, lib, ... }:
    let
      sources = import ./_sources.nix { inherit (pkgs) fetchFromGitHub; };
      riderLicense = import ../_rider-license.nix;

      # Upstream pins release builds to a nightly toolchain purely to dodge a
      # rustix build regression on bare `nightly` (see their rust-toolchain.toml);
      # the crate itself (edition 2024, rust-version 1.95, no `#![feature(...)]`
      # usage) builds clean on nixpkgs stable rustc.
      dcg = pkgs.rustPlatform.buildRustPackage {
        pname = "dcg";
        inherit (sources.dcg) version src;

        cargoHash = "sha256-S++mnJFaNhnRuMxXi7k8ILQ2i2p+nUHWl1e2B8VsDq0=";

        # All pattern packs are compiled into the binary; no build-time
        # downloads. rustPlatform requires system SQLite for rusqlite.
        # The tree-sitter grammars need a C compiler, already in stdenv; the
        # unified Apple SDK sysroot (Security/CoreFoundation) is already on
        # darwin stdenv's default search path.
        nativeBuildInputs = [ pkgs.pkg-config ];
        buildInputs = [ pkgs.sqlite ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
          pkgs.libiconv
        ];

        doCheck = false;

        meta = {
          description = "Blocks destructive shell commands before an AI coding agent executes them";
          homepage = "https://github.com/Dicklesworthstone/destructive_command_guard";
          # Rider-carrying license (see the ADR closed as nyx-o2a): never
          # lib.licenses.mit, always this unfree custom shape.
          license = riderLicense // {
            url = "https://github.com/Dicklesworthstone/destructive_command_guard/blob/v${sources.dcg.version}/LICENSE";
          };
          mainProgram = "dcg";
        };
      };
    in
    {
      home.packages = [ dcg ];

      # dcg's end-to-end evaluation budget defaults to 200ms; idle
      # measurements on this machine are 80-110ms warm and ~290ms cold, but
      # under swarm load (many agents evaluating concurrently) even 1500ms
      # was exhausted in practice, and exhaustion punts to a manual
      # confirmation prompt that stalls an autonomous pane indefinitely.
      # 3000ms matches upstream's careful-company preset. The budget is a
      # ceiling, not a delay — fast evaluations return immediately — and
      # exhaustion still resolves INDETERMINATE (ask), never a silent allow.
      # Config file over DCG_HOOK_TIMEOUT_MS because hooks run as bare
      # subprocesses that inherit no shell env; dcg never writes its own
      # config, so a store symlink is safe.
      xdg.configFile."dcg/config.toml".text = ''
        [general]
        hook_timeout_ms = 3000
      '';

      # dcg reads the pending command from a PreToolUse JSON on stdin and
      # emits its own permissionDecision JSON; a destructive command comes
      # back as a deny (e.g. ruleId core.git:reset-hard). opencode has no
      # shell-hook surface, so the flywheel opencode plugin feeds dcg this
      # same stdin protocol from its tool execute.before hook — nothing to
      # wire here beyond delivering the binary and its config.
    };
}
