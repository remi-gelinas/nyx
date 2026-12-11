{
  flake.modules.homeManager.flywheel =
    { pkgs, lib, ... }:
    let
      sources = import ./_sources.nix { inherit (pkgs) fetchFromGitHub; };
      riderLicense = import ../_rider-license.nix;

      # Built from pinned source; upstream's own flake.nix builds the same
      # way (buildGoModule, vendor/ committed so vendorHash = null).
      bv = pkgs.buildGoModule {
        pname = "bv";
        inherit (sources.bv) version src vendorHash;

        subPackages = [ "cmd/bv" ];
        nativeCheckInputs = [ pkgs.gitMinimal ];

        # Wall-clock fixtures must not inherit Nix's reproducible-build epoch.
        # Tests for pinned clocks set SOURCE_DATE_EPOCH themselves.
        preCheck = ''
          savedSourceDateEpoch="$SOURCE_DATE_EPOCH"
          unset SOURCE_DATE_EPOCH
        '';
        postCheck = ''
          export SOURCE_DATE_EPOCH="$savedSourceDateEpoch"
        '';

        ldflags = [
          "-s"
          "-w"
          "-X github.com/Dicklesworthstone/beads_viewer/pkg/version.version=v${sources.bv.version}"
        ];

        meta = {
          description = "Terminal UI for the Beads issue tracker with graph-aware triage";
          homepage = "https://github.com/Dicklesworthstone/beads_viewer";
          # Rider restricts use by/for OpenAI and Anthropic; never
          # lib.licenses.mit. See ADR nyx-o2a: risk accepted, rider is read
          # as targeting the AI vendors, not the individual licensee.
          license = riderLicense;
          mainProgram = "bv";
          platforms = lib.platforms.unix;
        };
      };
    in
    {
      home.packages = [ bv ];
    };
}
