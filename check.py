import os
import sys
from pathlib import Path


def check_pdf_status():
    # Locate the script directory and change to it
    script_dir = Path(__file__).parent.resolve()
    os.chdir(script_dir)

    print_pdf = script_dir / "target" / "print.pdf"
    online_pdf = script_dir / "target" / "online.pdf"

    # Check if both target PDFs exist
    if not print_pdf.exists() or not online_pdf.exists():
        print("Target PDFs not found. Please run ./build.sh first.", file=sys.stderr)
        sys.exit(1)

    oldest_target_mtime = min(print_pdf.stat().st_mtime, online_pdf.stat().st_mtime)

    # Define the set of source file extensions to check
    source_extensions = {
        ".tex",
        ".bib",
        ".cls",
        ".sty",
        ".svg",
        ".png",
        ".jpg",
        ".jpeg",
        ".pdf",
    }

    latest_mtime = 0
    latest_file = ""

    main_pdf = script_dir / "main.pdf"

    # Find all source files recursively and check their modification times
    for path in script_dir.rglob("*"):
        if ".aux" in path.parts or ".git" in path.parts or "target" in path.parts:
            continue
        if path.suffix.lower() in source_extensions and path != main_pdf:
            mtime = path.stat().st_mtime
            if mtime > latest_mtime:
                latest_mtime = mtime
                latest_file = path.name

    # Compare the latest modification time of source files with the oldest target PDF
    if latest_mtime > oldest_target_mtime:
        print(f"Target PDFs are outdated. Latest source file: {latest_file}", file=sys.stderr)
        sys.exit(1)
    else:
        print("Target PDFs are up to date.")
        sys.exit(0)


if __name__ == "__main__":
    check_pdf_status()
