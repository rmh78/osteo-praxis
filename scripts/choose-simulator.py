#!/usr/bin/env python3
"""Pick the iPad Air 11-inch simulator. Prefer the M4 name and the iOS 27.2 runtime."""

import json
import re
import subprocess
import sys
from pathlib import Path


PREFERRED_VERSION = (27, 2)


def runtime_version(runtime: str) -> tuple[int, ...]:
    match = re.search(r"iOS-(\d+(?:-\d+)*)", runtime)
    if not match:
        return (0,)
    return tuple(int(part) for part in match.group(1).split("-"))


def choose(devices: dict) -> tuple[int, str, str, str]:
    candidates = []
    for runtime, entries in devices.items():
        if "iOS" not in runtime:
            continue
        version = runtime_version(runtime)
        for device in entries:
            if not device.get("isAvailable", True):
                continue
            name = device["name"]
            if name == "iPad Air 11-inch (M4)":
                rank = 0
            elif name.startswith("iPad Air 11-inch"):
                rank = 1
            else:
                continue
            candidates.append((rank, version, runtime, name, device["udid"]))
    if not candidates:
        raise SystemExit("no iPad Air 11-inch simulator is available")
    on_preferred = [item for item in candidates if item[1][:2] == PREFERRED_VERSION]
    pool = on_preferred or candidates
    rank, version, runtime, name, udid = min(
        pool,
        key=lambda item: (item[0], tuple(-part for part in item[1])),
    )
    return rank, runtime, name, udid


def self_test() -> None:
    def device(name: str, udid: str) -> dict:
        return {"name": name, "udid": udid, "isAvailable": True}

    runtime = "com.apple.CoreSimulator.SimRuntime.iOS-{}"

    _, chosen_runtime, chosen_name, chosen_udid = choose({
        runtime.format("27-1"): [device("iPad Air 11-inch (M4)", "m4-old")],
        runtime.format("27-2"): [
            device("iPad Air 11-inch (M3)", "m3"),
            device("iPad Air 11-inch (M4)", "m4"),
        ],
    })
    assert (chosen_runtime, chosen_name, chosen_udid) == (
        runtime.format("27-2"),
        "iPad Air 11-inch (M4)",
        "m4",
    )

    _, _, _, newest_udid = choose({
        runtime.format("27-9"): [device("iPad Air 11-inch (M4)", "nine")],
        runtime.format("27-10"): [device("iPad Air 11-inch (M4)", "ten")],
    })
    assert newest_udid == "ten"

    _, _, _, prefix_udid = choose({
        runtime.format("27-2"): [
            device("iPad Pro 11-inch (M5)", "pro"),
            device("iPad Air 11-inch (M5)", "air"),
        ]
    })
    assert prefix_udid == "air"

    try:
        choose({runtime.format("27-2"): [device("iPhone 18", "phone")]})
    except SystemExit:
        pass
    else:
        raise SystemExit("expected a missing iPad to fail")
    print("simulator picker self-test passed")


def main() -> None:
    if "--self-test" in sys.argv:
        self_test()
        return
    raw = subprocess.check_output(
        ["xcrun", "simctl", "list", "devices", "available", "-j"],
        text=True,
    )
    rank, runtime, name, udid = choose(json.loads(raw)["devices"])
    build = Path("build")
    build.mkdir(exist_ok=True)
    (build / "simulator.txt").write_text(
        f"name={name}\nruntime={runtime}\nudid={udid}\nrank={rank}\n",
        encoding="utf-8",
    )
    (build / "destination.txt").write_text(
        f"platform=iOS Simulator,id={udid}\n",
        encoding="utf-8",
    )
    print(f"chosen simulator: {name} ({runtime})")


if __name__ == "__main__":
    main()
