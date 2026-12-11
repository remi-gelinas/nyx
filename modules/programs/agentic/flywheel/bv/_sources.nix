# Pinned source for beads_viewer (bv). Underscore prefix keeps this out of
# import-tree; imported directly by bv.nix.
{ fetchFromGitHub }:
{
  bv =
    let
      version = "0.29.1";
    in
    {
      inherit version;
      src = fetchFromGitHub {
        owner = "Dicklesworthstone";
        repo = "beads_viewer";
        tag = "v${version}";
        hash = "sha256-+SYSbNfppgNwUWNXdU+raHwiNLuf4+N9M8Al62/H3WA=";
      };
      # vendor/ is committed upstream; buildGoModule uses it directly.
      vendorHash = null;
    };
}
