import argparse
from pathlib import Path

import matplotlib.pyplot as plt
import numpy as np
from matplotlib.animation import FuncAnimation, PillowWriter


def read_output(filename):
    with open(filename) as f:
        header = f.readline().split()
    if header[:2] != ["#", "time"]:
        raise SystemExit(f"{filename}: first line should start with '# time'")
    names = header[2:]
    data = np.loadtxt(filename, comments="#", ndmin=2)
    if data.shape[1] != 1 + 3 * len(names):
        raise SystemExit(f"{filename}: expected {1 + 3 * len(names)} columns, got {data.shape[1]}")
    time = data[:, 0]
    pos = data[:, 1:].reshape(len(time), len(names), 3)  # [frame, object, xyz]
    return names, time, pos


def setup_axes(ax, pos):
    ax.set_xlabel("x [AU]")
    ax.set_ylabel("y [AU]")
    ax.set_aspect("equal")
    ax.grid(alpha=0.3)
    # Same scale for x and y, with a margin, so orbits look round
    lo, hi = pos[:, :, :2].min(axis=(0, 1)), pos[:, :, :2].max(axis=(0, 1))
    center, half = (lo + hi) / 2, 0.55 * max((hi - lo).max(), 1e-12)
    ax.set_xlim(center[0] - half, center[0] + half)
    ax.set_ylim(center[1] - half, center[1] + half)


def plot_orbits(names, time, pos, filename):
    fig, ax = plt.subplots(figsize=(7, 7))
    for i, name in enumerate(names):
        (line,) = ax.plot(pos[:, i, 0], pos[:, i, 1], lw=1, label=name)
        ax.plot(*pos[0, i, :2], "o", color=line.get_color(), ms=5)
        ax.plot(*pos[-1, i, :2], "x", color=line.get_color(), ms=8)
    setup_axes(ax, pos)
    ax.set_title(f"Orbits in the xy-plane, t = {time[0]:g} to {time[-1]:g} days\n(o = start, x = end)")
    ax.legend(loc="upper right")
    fig.tight_layout()
    fig.savefig(filename, dpi=150)
    print(f"saved {filename}")


def animate_orbits(names, time, pos, filename, max_frames=300):
    step = max(1, len(time) // max_frames)  # keep the GIF a reasonable size
    frames = range(0, len(time), step)
    fig, ax = plt.subplots(figsize=(7, 7))
    setup_axes(ax, pos)
    trails = [ax.plot([], [], lw=1, label=name)[0] for name in names]
    dots = [ax.plot([], [], "o", color=t.get_color(), ms=6)[0] for t in trails]
    title = ax.set_title("")
    ax.legend(loc="upper right")

    def update(f):
        for i in range(len(names)):
            trails[i].set_data(pos[: f + 1, i, 0], pos[: f + 1, i, 1])
            dots[i].set_data([pos[f, i, 0]], [pos[f, i, 1]])
        title.set_text(f"t = {time[f]:.1f} days")
        return trails + dots + [title]

    anim = FuncAnimation(fig, update, frames=frames, blit=False)
    anim.save(filename, writer=PillowWriter(fps=30))
    print(f"saved {filename}")


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("output_file", help="output file written by the planets program")
    parser.add_argument("--plot", help="image file for the orbit plot (default: <output_file>.png)")
    parser.add_argument("--animate", metavar="GIF", help="also save an animation to this .gif file")
    parser.add_argument("--only", nargs="+", metavar="NAME", help="plot only these objects, e.g. --only Sun")
    args = parser.parse_args()

    names, time, pos = read_output(args.output_file)
    if args.only:
        missing = set(args.only) - set(names)
        if missing:
            raise SystemExit(f"not in {args.output_file}: {', '.join(sorted(missing))} (objects: {', '.join(names)})")
        keep = [names.index(n) for n in args.only]
        names, pos = args.only, pos[:, keep]
    plot_orbits(names, time, pos, args.plot or Path(args.output_file).with_suffix(".png"))
    if args.animate:
        animate_orbits(names, time, pos, args.animate)


if __name__ == "__main__":
    main()
