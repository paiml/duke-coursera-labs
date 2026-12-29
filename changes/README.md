# One changelog line per demo

`changes/NAME.md` holds the line of `demos/NAME` for `CHANGELOG.md`, so that two pull requests never edit the
same place. At a release the lines move into `CHANGELOG.md` and the files are removed. `scripts/changes.sh` is
red for a demo that has its line in neither place.
