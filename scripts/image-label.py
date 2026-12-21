#!/usr/bin/env python3
"""Print the value of a label from an image published on a registry.

Usage: image-label.py <image> <label>

Prints nothing (and exits 0) when the image or the label does not exist,
so the caller can compare the result against an expected value.
"""
import json
import subprocess
import sys


def main():
    if len(sys.argv) != 3:
        sys.exit(f"usage: {sys.argv[0]} <image> <label>")
    image, label = sys.argv[1], sys.argv[2]

    try:
        result = subprocess.run(
            ["docker", "buildx", "imagetools", "inspect", image, "--format", "{{json .Image}}"],
            capture_output=True,
            text=True,
            check=True,
        )
    except subprocess.CalledProcessError as error:
        # Unknown image/tag: nothing published yet.
        print(error.stderr.strip(), file=sys.stderr)
        return

    data = json.loads(result.stdout)
    # Multi-platform images give a {platform: config} map, single-platform
    # ones give the config directly.
    if "config" in data:
        configs = [data]
    else:
        configs = [data.get("linux/amd64")] + [v for k, v in data.items() if k != "linux/amd64"]
        configs = [c for c in configs if c]

    for config in configs:
        value = config.get("config", {}).get("Labels", {}).get(label)
        if value:
            print(value)
            return


if __name__ == "__main__":
    main()
