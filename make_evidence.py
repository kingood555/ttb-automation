"""Run the tests and write one PDF per test case into results/pdf/.

Usage: python make_evidence.py            (python web api mobile)
       python make_evidence.py python web (only the parts you name)
"""
import datetime
import re
import shutil
import textwrap
import subprocess
import sys
from pathlib import Path

from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet
from reportlab.lib.units import inch
from reportlab.lib.utils import ImageReader
from reportlab.platypus import Image, Paragraph, Preformatted, SimpleDocTemplate
from robot.api import ExecutionResult

ROOT = Path(__file__).parent
SUITES = {"web": "q2_web", "api": "q3_api", "mobile": "q4_mobile"}


def all_tests(suite):
    yield from suite.tests
    for child in suite.suites:
        yield from all_tests(child)


def write_pdf(part, name, status, text, images=()):
    """Write results/pdf/<part>/<name> - <status>.pdf"""
    folder = ROOT / "results" / "pdf" / part
    folder.mkdir(parents=True, exist_ok=True)
    safe = re.sub(r'[\\/:*?"<>|]', "_", name)
    styles = getSampleStyleSheet()
    wrapped = "\n".join(textwrap.fill(line, 85) for line in text.splitlines())
    story = [
        Paragraph(name, styles["Title"]),
        Paragraph("Tester: Natchanon Thongwichit", styles["Normal"]),
        Paragraph(f"Run date: {datetime.datetime.now():%Y-%m-%d %H:%M}", styles["Normal"]),
        Paragraph(f"Status: <b>{status}</b>", styles["Heading2"]),
        Preformatted(wrapped, styles["Code"]),
    ]
    for image in images:
        width, height = ImageReader(str(image)).getSize()
        scale = min(6 * inch / width, 7 * inch / height)
        story.append(Paragraph(image.stem, styles["Heading3"]))
        story.append(Image(str(image), width * scale, height * scale))
    SimpleDocTemplate(str(folder / f"{safe} - {status}.pdf"), pagesize=A4).build(story)


def run_python(name, script):
    run = subprocess.run([sys.executable, str(ROOT / script)],
                         capture_output=True, text=True)
    write_pdf("python", name, "RAN" if run.returncode == 0 else "ERROR",
              f"Command: python {script}\nOutput:\n{run.stdout}{run.stderr}")


def run_robot(part):
    out = ROOT / "results" / part
    shutil.rmtree(out, ignore_errors=True)  # never reuse old evidence
    subprocess.run([sys.executable, "-m", "robot", "--outputdir", str(out),
                    str(ROOT / SUITES[part])])
    if not (out / "output.xml").exists():
        print(f"{SUITES[part]} did not run, no PDF created.")
        return
    for test in all_tests(ExecutionResult(str(out / "output.xml")).suite):
        text = f"Message: {test.message}\n" if test.message else ""
        evidence = out / "evidence" / f"{test.name}.txt"
        if evidence.exists():
            text += evidence.read_text(encoding="utf-8")
        images = sorted((out / "screenshots").glob(f"{test.name} - *.png"))
        write_pdf(part, test.name, test.status, text, images)


def main():
    parts = sys.argv[1:] or ["python", *SUITES]
    unknown = set(parts) - {"python", *SUITES}
    if unknown:
        sys.exit(f"Unknown part: {', '.join(unknown)}")
    for part in parts:
        shutil.rmtree(ROOT / "results" / "pdf" / part, ignore_errors=True)
        if part == "python":
            run_python("Q1 Duplicate items", "q1_duplicates.py")
            run_python("Q6 Simple cipher", "q6_simple_cipher.py")
        else:
            run_robot(part)
    print(f"PDF files are in {ROOT / 'results' / 'pdf'}")


if __name__ == "__main__":
    main()
