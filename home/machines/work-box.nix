
{ lib, ... }:
{
  home.username = "lasilva";
  home.homeDirectory = "/home/lasilva";
  targets.genericLinux.enable = true;

  # GNOME on Ubuntu never gets ~/.nix-profile/share in XDG_DATA_DIRS (60-flatpak clobbers it),
  # so link nix .desktop files and icons into ~/.local/share.
  # ponytail: only touches symlinks into /nix/store; refreshed on each switch.
  home.activation.linkDesktopFiles = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    dst="$HOME/.local/share/applications"
    mkdir -p "$dst"
    find "$dst" -maxdepth 1 -type l -lname '/nix/store/*' -delete
    for f in "$HOME"/.nix-profile/share/applications/*.desktop; do
      [ -e "$dst/$(basename "$f")" ] || ln -s "$(readlink -f "$f")" "$dst/"
    done

    icons="$HOME/.local/share/icons"
    find "$icons" -type l -lname '/nix/store/*' -delete 2>/dev/null || true
    (cd "$HOME/.nix-profile/share/icons" && find -L . -type f) | while read -r f; do
      mkdir -p "$icons/$(dirname "$f")"
      [ -e "$icons/$f" ] || ln -s "$(readlink -f "$HOME/.nix-profile/share/icons/$f")" "$icons/$f"
    done
  '';

  imports = [
    ../default.nix
    ../modules/dev.nix
    ../modules/music.nix
  ];
}
