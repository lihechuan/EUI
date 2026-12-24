"""Run component regressions in the background and reject QML runtime errors."""

import argparse
import csv
import json
import os
import re
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = Path(__file__).resolve().parent
RUNTIME_ERRORS = re.compile(
    r"TypeError:|ReferenceError:|SyntaxError:|RangeError:|Binding loop detected|Unable to assign|Cannot assign"
    r"|exception occurred during delayed|Uncaught exception|Injection of parameters into signal handlers"
    r"|attempted to evaluate a function in an invalid context|Object or context destroyed during incubation"
    r"|in the process of being created at engine destruction"
    r"|overrides a member of the base object|cannot find any window to open popup in"
    r"|QFSFileEngine::open: No file name specified|FAIL!"
)


def inventory():
    module = ROOT / "source/qt5/imports/eui"
    types = []
    for name, source in re.findall(
        r"^(E\w+) 1\.0 (.+)$", (module / "qmldir").read_text(encoding="utf-8"), re.M
    ):
        content = (module / source).read_text(encoding="utf-8")
        models = re.findall(
            r"^    property var (model|data|items|steps|values|avatars|options|events|tasks|columns):",
            content,
            re.M,
        )
        types.append({"name": name, "source": source, "models": models})
    types.extend(
        {"name": name, "source": "native", "models": []}
        for name in ("EAdvancedRectangle", "EComponentStateObject")
    )
    return types


def prepare_workbooks(output):
    data = output / "data"
    data.mkdir(exist_ok=True)
    original = data / "chart-first.xlsx"
    shutil.copyfile(HERE / "data" / original.name, original)
    sheet = "xl/worksheets/sheet1.xml"
    with zipfile.ZipFile(original) as archive:
        parts = {name: archive.read(name) for name in archive.namelist()}
    cell = b'<c r="B2" t="n"><v>42</v></c>'
    for name, replacement in {
        "blank": b"",
        "duplicate": cell + cell,
        "wrong-row": cell.replace(b"B2", b"B3"),
        "boolean": b'<c t="b"><v>true</v></c>',
        "not-a-number": b'<c t="n"><v>NaN</v></c>',
    }.items():
        modified = parts[sheet].replace(cell, replacement)
        if modified == parts[sheet]:
            raise ValueError("Workbook fixture is missing the expected score cell")
        with zipfile.ZipFile(data / (name + ".xlsx"), "w", zipfile.ZIP_DEFLATED) as archive:
            for path, content in parts.items():
                archive.writestr(path, modified if path == sheet else content)


def run(args):
    output = args.output.resolve()
    output.mkdir(parents=True, exist_ok=True)
    types = inventory()
    (output / "PublicTypes.js").write_text(
        ".pragma library\nvar types = "
        + json.dumps([item["name"] for item in types])
        + "\nvar models = "
        + json.dumps({item["name"]: item["models"] for item in types if item["models"]})
        + "\n",
        encoding="utf-8",
    )
    environment = dict(
        os.environ,
        PATH=os.pathsep.join((str(args.qt_bin.resolve()), str(args.imports.resolve()), os.environ["PATH"])),
        QT_QPA_PLATFORM="offscreen",
        QT_QUICK_BACKEND="software",
        QT_QUICK_CONTROLS_STYLE="Basic",
        QT_FORCE_STDERR_LOGGING="1",
    )
    if os.name == "nt":
        environment["QT_QPA_FONTDIR"] = str(Path(os.environ["WINDIR"]) / "Fonts")
    if args.qt5_interpreter:
        environment["QV4_FORCE_INTERPRETER"] = "1"
    suites = [
        HERE / "tst_public_components.qml",
        HERE / "tst_slot_regressions.qml",
        HERE / "tst_control_regressions.qml",
        HERE / "tst_lazy_rows.qml",
        HERE / "tst_calendar_regressions.qml",
        HERE / "tst_backdrop_regressions.qml",
        HERE / "tst_ripple_regressions.qml",
        HERE / "tst_border_beam_regressions.qml",
        HERE / "tst_deferred_regressions.qml",
        HERE / "tst_form_regressions.qml",
        HERE / "tst_input_regressions.qml",
        HERE / "tst_interaction_regressions.qml",
        HERE / "tst_selection_regressions.qml",
        HERE / "tst_pagination_regressions.qml",
        HERE / "tst_extensions.qml",
        HERE / "tst_layout_extras.qml",
        HERE / "tst_document_tools.qml",
        HERE / "tst_workspace.qml",
        HERE / "tst_text_tools.qml",
        HERE / "tst_visual_planning.qml",
        HERE / "tst_business.qml",
        HERE / "tst_graphics_extras.qml",
        HERE / "tst_style_extensions.qml",
        HERE / "tst_typography.qml",
        HERE / "tst_field_extensions.qml",
        HERE / "tst_conversation.qml",
        HERE / "tst_window_regressions.qml",
        HERE / "tst_workbook_import.qml",
        HERE / "tst_switch_guard.qml",
        HERE / "tst_time_select.qml",
        HERE / "tst_transfer_model.qml",
        HERE / "tst_file_operations.qml",
        HERE / "tst_message_queue.qml",
        HERE.parent / "primevue/tst_gallery_interactions.qml",
    ]
    if args.gallery_runner:
        suites.extend(
            [
                HERE.parent / "primevue/tst_primevue_components.qml",
                HERE / "tst_desktop_gallery.qml",
                HERE / "tst_gallery_navigation.qml",
                HERE / "tst_gallery_matrix.qml",
                HERE / "tst_gallery_scenarios.qml",
            ]
        )
        (ROOT / "build/primevue-completion").mkdir(parents=True, exist_ok=True)
        (ROOT / "build/library-validation/gallery-images").mkdir(parents=True, exist_ok=True)
    else:
        print(
            "Gallery resource and page suites require --gallery-runner; running the standalone suites",
            flush=True,
        )
    results = []
    for suite in suites:
        source = suite
        if suite.name == "tst_workbook_import.qml":
            prepare_workbooks(output)
        if suite.name in ("tst_public_components.qml", "tst_workbook_import.qml", "tst_file_operations.qml"):
            source = output / suite.name
            source.write_text(suite.read_text(encoding="utf-8"), encoding="utf-8")
        log = output / (suite.stem + ".txt")
        log.unlink(missing_ok=True)
        runner = (
            args.gallery_runner
            if suite.name
            in (
                "tst_primevue_components.qml",
                "tst_desktop_gallery.qml",
                "tst_gallery_navigation.qml",
                "tst_gallery_matrix.qml",
                "tst_gallery_scenarios.qml",
            )
            else args.runner
        )
        isolated = os.name == "nt" and suite.name in (
            "tst_backdrop_regressions.qml",
            "tst_gallery_interactions.qml",
            "tst_primevue_components.qml",
            "tst_gallery_navigation.qml",
            "tst_gallery_matrix.qml",
            "tst_gallery_scenarios.qml",
        )
        if isolated:
            command = [
                sys.executable,
                str(HERE / "run_isolated_qml.py"),
                str(runner.resolve()),
                str(source),
                str(args.imports.resolve()),
            ]
        else:
            command = [
                str(runner.resolve()),
                "-input",
                str(source),
                "-import",
                str(args.imports.resolve()),
                "-platform",
                "offscreen",
                "-o",
                str(log) + ",txt",
            ]
        environment["EUI_QML_TIMEOUT"] = "890"
        suite_environment = environment.copy()
        if suite.name == "tst_backdrop_regressions.qml":
            suite_environment["QT_SCALE_FACTOR"] = "2"
        try:
            completed = subprocess.run(
                command,
                cwd=ROOT,
                env=suite_environment,
                capture_output=True,
                timeout=900,
                creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
            )
            console = (completed.stdout + completed.stderr).decode("utf-8", errors="replace")
            if isolated:
                log.write_text(console, encoding="utf-8")
            text = log.read_text(encoding="utf-8", errors="replace") if log.exists() else ""
            (output / (suite.stem + "-console.txt")).write_text(console, encoding="utf-8")
            totals = re.search(r"Totals: (\d+) passed, (\d+) failed, (\d+) skipped", text)
            errors = [
                line
                for line in (text if isolated else text + console).splitlines()
                if RUNTIME_ERRORS.search(line)
            ]
            result = {
                "suite": suite.name,
                "exit_code": completed.returncode,
                "totals": list(map(int, totals.groups())) if totals else None,
                "errors": errors,
                "passed": completed.returncode == 0 and totals is not None and not errors,
            }
        except subprocess.TimeoutExpired:
            result = {"suite": suite.name, "passed": False, "errors": ["Timeout after 900 seconds"]}
        results.append(result)
        print(json.dumps(result, ensure_ascii=False), flush=True)
    (output / "results.json").write_text(json.dumps(results, ensure_ascii=False, indent=2), encoding="utf-8")
    public_log = (output / "tst_public_components.txt").read_text(encoding="utf-8", errors="replace")
    with (output / "component-coverage.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(["component", "source", "passed_states", "expected_states", "failed_states"])
        for item in types:
            prefix = "::test_components(" + item["name"] + "-"
            lines = [line for line in public_log.splitlines() if prefix in line]
            writer.writerow(
                [
                    item["name"],
                    item["source"],
                    sum(line.startswith("PASS") for line in lines),
                    4,
                    sum(line.startswith("FAIL") for line in lines),
                ]
            )
        animation = [line for line in public_log.splitlines() if "::test_animation(" in line]
        writer.writerow(
            [
                "EAnimation",
                "native singleton",
                sum(line.startswith("PASS") for line in animation),
                83,
                sum(line.startswith("FAIL") for line in animation),
            ]
        )
    return 0 if all(result["passed"] for result in results) else 1


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runner", type=Path, required=True)
    parser.add_argument("--imports", type=Path, required=True, help="Parent of the built EUI module")
    parser.add_argument(
        "--gallery-runner",
        type=Path,
        help="eui_gallery_tests executable required for Gallery resources and pages",
    )
    parser.add_argument("--qt-bin", type=Path, required=True)
    parser.add_argument("--output", type=Path, default=ROOT / "build/library-validation/public")
    parser.add_argument(
        "--qt5-interpreter", action="store_true", help="Qt 5.15.2 Win64 QTBUG-89513 workaround"
    )
    sys.exit(run(parser.parse_args()))
