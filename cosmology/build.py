"""Build ../cosmology.pdf: regenerate figures, then compile main.typ.

Usage (from anywhere):
    mise x uv -- uv run --no-project --with typst --with matplotlib \
        --with numpy --with scipy --with camb python -I build.py [--no-figs]
"""

import os
import subprocess
import sys

import typst

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    if "--no-figs" not in sys.argv:
        subprocess.run([sys.executable, "-I", os.path.join(HERE, "figures.py")], check=True)
    out = os.path.join(os.path.dirname(HERE), "cosmology.pdf")
    typst.compile(os.path.join(HERE, "main.typ"), output=out, root=HERE)
    print("wrote", out)


if __name__ == "__main__":
    main()
