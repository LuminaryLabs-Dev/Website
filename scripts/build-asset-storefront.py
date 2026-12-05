#!/usr/bin/env python3
"""Regenerate the catalog and preview pages using the website's Node runtime."""
import argparse, subprocess
from pathlib import Path
if __name__ == '__main__':
    parser=argparse.ArgumentParser();parser.add_argument('--repo',default=str(Path(__file__).resolve().parents[1]));args=parser.parse_args()
    repo=Path(args.repo).resolve();subprocess.run(['node',str(repo/'scripts/build-asset-previews.mjs'),str(repo)],check=True)
