"""Build ../workflow.pdf from main.typ.

Usage (from anywhere):
    mise x uv -- uv run --no-project --with typst python -I build.py
"""

import os

import typst

HERE = os.path.dirname(os.path.abspath(__file__))


def main():
    out = os.path.join(os.path.dirname(HERE), "workflow.pdf")
    typst.compile(os.path.join(HERE, "main.typ"), output=out, root=HERE)
    print("wrote", out)


if __name__ == "__main__":
    main()
