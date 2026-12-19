"""Rapports JUnit et résumé Markdown à partir des sorties des trois suites."""
import json
import os
from pathlib import Path
import xml.etree.ElementTree as ET

root = Path("reports")
root.mkdir(exist_ok=True)
target = Path("backend/target")
summary = ["## Vérification de Dar Zaafrane", "", "| Suite | Tests | Échecs | Ignorés |",
           "| --- | ---: | ---: | ---: |"]
errors = []


def flutter(name):
    stream = root / f"{name}.jsonl"
    if not stream.exists():
        errors.append(f"Résultats absents pour {name}")
        return
    suite = ET.Element("testsuite", name=name)
    tests, failed, suites = {}, {}, {}
    success = False
    for line in stream.read_text().splitlines():
        if not line.strip():
            continue
        try:
            event = json.loads(line)
        except json.JSONDecodeError:
            continue
        if not isinstance(event, dict):
            continue
        kind = event.get("type")
        if kind == "suite":
            entry = event["suite"]
            suites[entry["id"]] = Path(entry["path"]).name
        elif kind == "testStart":
            tests[event["test"]["id"]] = (event["test"], event["time"])
        elif kind == "error":
            failed[event["testID"]] = event.get("error", "") + "\n" + event.get("stackTrace", "")
        elif kind == "testDone":
            test_id = event["testID"]
            if event.get("hidden") and test_id not in failed:
                continue
            item, start = tests[test_id]
            case = ET.SubElement(suite, "testcase", name=item["name"],
                                 classname=suites.get(item["suiteID"], name),
                                 time=str((event["time"] - start) / 1000))
            if event.get("skipped"):
                ET.SubElement(case, "skipped")
            elif event.get("result") != "success":
                ET.SubElement(case, "failure").text = failed.get(test_id, "Échec")
        elif kind == "done":
            success = event["success"]
    failures = len(suite.findall("testcase/failure"))
    skipped = len(suite.findall("testcase/skipped"))
    suite.attrib.update(tests=str(len(suite)), failures=str(failures), skipped=str(skipped))
    ET.ElementTree(suite).write(root / f"{name}.xml", encoding="utf-8", xml_declaration=True)
    summary.append(f"| {name} | {len(suite)} | {failures} | {skipped} |")
    if not success or failures or len(suite) == skipped:
        errors.append(f"Échec ou exécution incomplète pour {name}")


def coverage(label, hit, total):
    if not total:
        errors.append("Couverture absente pour " + label)
        return
    summary.append(f"- **{label}** — {hit}/{total} lignes couvertes ({hit / total:.1%})")


flutter("flutter")
flutter("integration")
java = [ET.parse(p).getroot() for p in (target / "surefire-reports").glob("TEST-*.xml")]
counts = {key: sum(int(doc.get(key, 0)) for doc in java)
          for key in ("tests", "errors", "failures", "skipped")}
bad = counts["failures"] + counts["errors"]
summary.append(f'| Spring | {counts["tests"]} | {bad} | {counts["skipped"]} |')
if bad or counts["tests"] == counts["skipped"]:
    errors.append("Échec ou absence des tests Spring")
summary.extend(["", "### Couverture des lignes instrumentées", ""])
lcov = Path("coverage/lcov.info")
lines = ([int(row.split(",")[1]) for row in lcov.read_text().splitlines()
          if row.startswith("DA:")] if lcov.exists() else [])
coverage("Flutter", sum(n > 0 for n in lines), len(lines))
report = target / "site/jacoco/jacoco.xml"
counter = ET.parse(report).find("./counter[@type='LINE']") if report.exists() else None
covered = int(counter.get("covered")) if counter is not None else 0
coverage("Java", covered, covered + int(counter.get("missed")) if counter is not None else 0)
summary += ["", "LCOV couvre la suite Flutter locale. JaCoCo couvre les tests Spring.",
            "Le scénario réseau est compté séparément.", ""] + errors
markdown = "\n".join(summary) + "\n"
(root / "rapport.md").write_text(markdown)
print(markdown)
if os.getenv("GITHUB_STEP_SUMMARY"):
    with open(os.environ["GITHUB_STEP_SUMMARY"], "a") as output:
        output.write(markdown)
if errors:
    raise SystemExit(1)
