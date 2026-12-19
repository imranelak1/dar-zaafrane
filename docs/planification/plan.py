"""Vérifier le backlog et actualiser les vues HTML et Markdown sans dépendance."""

import argparse
import csv
import json
import re
import sys
from collections import defaultdict
from pathlib import Path
from urllib.parse import urlsplit

HERE = Path(__file__).resolve().parent
REPO = HERE.parent.parent
COLS = (
    "id sprint priorite points statut responsable titre role besoin objectif "
    "taches acceptation reference"
).split()
STATES = ["À faire", "En cours", "À valider", "Livré", "Bloqué"]
SIZES = ["1", "2", "3", "5", "8", "13"]
PRIORITIES = ["P1", "P2", "P3"]


def validate(rows, check_paths=True):
    if not rows:
        raise ValueError("Le backlog est vide.")
    seen = set()
    for i, row in enumerate(rows, 2):
        def require(condition, message):
            if not condition:
                raise ValueError(f"backlog.csv, fiche à la ligne {i} · {message}")

        require(None not in row and None not in row.values(), "nombre de colonnes incorrect")
        for field, value in row.items():
            require(field in ("responsable", "reference") or value.strip(), f"{field} vide")
            require(value == value.strip() and "\n" not in value, f"espaces ou retours dans {field}")
            require(not re.match(r"[=+@-]", value), f"formule interdite dans {field}")
        require(re.fullmatch(r"[A-Z]{2,8}-[0-9]{2,4}", row["id"]), "identifiant invalide")
        require(row["id"] not in seen, f"identifiant dupliqué {row['id']}")
        seen.add(row["id"])
        require(re.fullmatch(r"S[1-9][0-9]*", row["sprint"]), "numéro de sprint invalide")
        require(row["points"] in SIZES, "estimation hors échelle")
        require(row["priorite"] in PRIORITIES, "priorité inconnue")
        require(row["statut"] in STATES, "statut inconnu")
        ref = row["reference"]
        require(ref or row["statut"] != "Livré", "une fiche livrée doit avoir une référence")
        if ref.startswith("https://"):
            require(urlsplit(ref).hostname, "lien HTTPS invalide")
        elif ref:
            require(re.fullmatch(r"[\w./-]+", ref) and not ref.startswith("/"), "chemin invalide")
            require(".." not in Path(ref).parts, "chemin hors du dépôt")
            if check_paths:
                require((REPO / ref).is_file(), f"référence introuvable {ref}")


def snapshot(rows):
    # Un objet par ligne pour limiter les conflits Git entre fiches.
    records = ",\n".join(json.dumps(row, ensure_ascii=False) for row in rows)
    config = {"states": STATES, "sizes": SIZES, "priorities": PRIORITIES, "columns": COLS}
    data = json.dumps(config, ensure_ascii=False)[:-1] + ', "rows": [\n' + records + "\n]}"
    # Empêcher la fermeture du bloc de données par du texte importé du CSV.
    return data.replace("<", r"\u003c")


def summary(rows):
    grouped = defaultdict(list)
    for row in rows:
        grouped[row["sprint"]].append(row)

    def line(label, items):
        total = sum(int(r["points"]) for r in items)
        delivered = sum(int(r["points"]) for r in items if r["statut"] == "Livré")
        counts = [str(sum(r["statut"] == state for r in items)) for state in STATES]
        return f"| **{label}** | {len(items)} | {delivered} / {total} | " + " | ".join(counts) + " |"

    return "\n".join([
        "| Sprint | Fiches | Points livrés / prévus | " + " | ".join(STATES) + " |",
        "| --- |" + " ---: |" * (len(STATES) + 2),
        *(line(key, grouped[key]) for key in sorted(grouped, key=lambda k: int(k[1:]))),
        line("Ensemble", rows),
    ])


def update(name, start, end, data, sync):
    path = HERE / name
    text = path.read_text(encoding="utf-8")
    if text.count(start) != 1 or text.count(end) != 1 or text.index(end) < text.index(start):
        raise ValueError(f"Bornes de génération incorrectes dans {name}")
    revised = text.split(start)[0] + start + "\n" + data + "\n" + end + text.split(end)[1]
    if text == revised:
        return
    if not sync:
        raise ValueError(f"{name} a divergé du CSV. Relancer plan.py --sync.")
    path.write_text(revised, encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    actions = parser.add_mutually_exclusive_group(required=True)
    actions.add_argument("--sync", action="store_true", help="Actualiser les vues depuis le CSV.")
    actions.add_argument("--check", action="store_true", help="Vérifier les références et les vues.")
    args = parser.parse_args()
    with (HERE / "backlog.csv").open(encoding="utf-8-sig", newline="") as fp:
        reader = csv.DictReader(fp, strict=True)
        if reader.fieldnames != COLS:
            raise ValueError("Colonnes de backlog.csv manquantes ou dans un ordre différent.")
        rows = list(reader)
    validate(rows, check_paths=args.check)
    update("tableau.html", '<script type="application/json" id="catalogue">',
           "</script><!-- fin catalogue -->", snapshot(rows), args.sync)
    update("sprints.md", "<!-- suivi -->", "<!-- fin suivi -->", summary(rows), args.sync)
    print(f"{len(rows)} fiches · {sum(int(row['points']) for row in rows)} points · vues à jour")


if __name__ == "__main__":
    try:
        main()
    except (OSError, ValueError, csv.Error) as error:
        sys.exit(str(error))
