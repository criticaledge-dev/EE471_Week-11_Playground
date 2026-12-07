"""Write a validated Semantic Version to the project's VERSION file."""

import argparse
import re
from pathlib import Path

NUMBER = r"(?:0|[1-9][0-9]*)"
PRERELEASE = rf"(?:{NUMBER}|[0-9]*[A-Za-z-][0-9A-Za-z-]*)"
BUILD = r"[0-9A-Za-z-]+"
SEMVER = re.compile(
    rf"{NUMBER}\.{NUMBER}\.{NUMBER}"
    rf"(?:-{PRERELEASE}(?:\.{PRERELEASE})*)?"
    rf"(?:\+{BUILD}(?:\.{BUILD})*)?"
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("version")
    version = parser.parse_args().version
    if not SEMVER.fullmatch(version):
        parser.error("expected a Semantic Version, for example 1.2.3")

    target = Path(__file__).resolve().parents[1] / "VERSION"
    target.write_text(version + "\n", encoding="utf-8", newline="\n")


if __name__ == "__main__":
    main()
