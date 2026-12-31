"""Stage Retail indices and a per-mount verification checklist outside the live addon."""
import argparse
import csv
import hashlib
import json
import re
import subprocess
import sys
from pathlib import Path

from build_acquisition_index import generate, records


BASELINE = Path(__file__).with_name("mount-baseline.tsv")
MOUNT_FIELDS = ("Name_lang", "SourceText_lang", "SourceTypeEnum", "PlayerConditionID", "Flags")
ITEM_FIELDS = ("MinFactionID", "MinReputation", "RequiredAbility", "RequiredLevel",
               "AllowableClass", "AllowableRace_0", "AllowableRace_1", "BuyPrice", "RequiredHoliday")


def digest(values):
    return hashlib.sha256(json.dumps(values, sort_keys=True).encode()).hexdigest()[:24]


def snapshot(directory, audit):
    en = {r["ID"]: r for r in records(directory, "Mount")}
    cn = {r["ID"]: r for r in records(directory, "MountCN")}
    if en.keys() != cn.keys():
        raise ValueError("MountCN and Mount IDs differ")
    links = {r["mount"]: r for r in records(audit, "acquisition")}
    if links.keys() != en.keys():
        raise ValueError("Acquisition links do not match Mount")
    needed = {item for link in links.values() for item in link["learn_items"].split()}
    items = {r["ID"]: {key: r[key] for key in ITEM_FIELDS}
             for r in records(directory, "ItemSparse") if r["ID"] in needed}
    if not items:
        raise ValueError("No matching ItemSparse rows")
    weights = dict(re.findall(r"^    \[(\d+)\] = (.+)$", (audit / "WeightIndex.lua").read_text(encoding="utf-8"), re.M))
    for mid, row in en.items():
        link = links[mid]
        spell = row["SourceSpellID"]
        if cn[mid]["SourceSpellID"] != spell or link["spell"] != spell:
            raise ValueError(f"Spell mismatch for mount {mid}")
        fields = [[r[k] for k in MOUNT_FIELDS] for r in (row, cn[mid])]
        data = {i: items.get(i) for i in link["learn_items"].split()}
        stamp = digest([fields, link, data, weights[spell]])
        yield int(mid), int(spell), stamp, cn[mid], link, data


def changes(previous, current):
    for mid, (spell, stamp) in sorted(current.items()):
        if mid not in previous:
            yield mid, "新增"
        elif previous[mid][0] != spell:
            yield mid, "法术变更"
        elif previous[mid][1] != stamp:
            yield mid, "资料变更"
    for mid in sorted(previous.keys() - current.keys()):
        yield mid, "本版未列出"


def review(folder, output, build, baseline):
    if not re.fullmatch(r"\d+\.\d+\.\d+\.\d+", build):
        raise ValueError("Expected a Retail build number")
    previous = {}
    with baseline.open(encoding="utf-8") as stream:
        for row in csv.DictReader(stream, delimiter="\t"):
            previous[int(row["mount"])] = (int(row["spell"]), row["stamp"])
    output.mkdir(parents=True, exist_ok=False)
    generate(folder, build, output / "AcquisitionIndex.lua", output / "acquisition.csv")
    subprocess.run([sys.executable, "-B", str(Path(__file__).with_name("build_weight_index.py")),
                    str(folder / "Mount.csv"), "--build", build, "--output", str(output / "WeightIndex.lua")], check=True)
    rows = {mid: rest for mid, *rest in snapshot(folder, output)}
    current = {mid: (row[0], row[1]) for mid, row in rows.items()}
    with (output / BASELINE.name).open("w", encoding="utf-8", newline="") as stream:
        writer = csv.writer(stream, delimiter="\t", lineterminator="\n")
        writer.writerow(("mount", "spell", "stamp"))
        for mid in sorted(current):
            writer.writerow((mid, *current[mid]))
    todo = list(changes(previous, current))
    with (output / "review.csv").open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(("版本", "变更", "图鉴", "旧法术", "法术", "名称", "图鉴来源", "条件编号",
                         "物品声望原值", "奖励核对", "检索链接", "核实状态", "已证实条件", "待查事项", "依据"))
        for mid, reason in todo:
            old = previous.get(mid, ("", ""))[0]
            spell, _, row, link, items = rows.get(mid, ("", "", {}, {}, {}))
            sources = [f"https://www.wowhead.com/cn/spell={spell or old}"]
            sources.extend(f"https://www.wowhead.com/cn/item={i}" for i in items)
            if link.get("achievement"):
                sources.append("https://www.wowhead.com/cn/achievement=" + link["achievement"])
            raw = [f"{i} " + (f"{v['MinFactionID']}/{v['MinReputation']}" if v else "缺少物品表记录")
                   for i, v in items.items()]
            text = re.sub(r"\|c[0-9a-fA-F]{8}|\|r", "", row.get("SourceText_lang", "")).replace("|n", " ")
            writer.writerow((build, reason, mid, old, spell, row.get("Name_lang"), text,
                             row.get("PlayerConditionID"), " · ".join(raw), link.get("check"),
                             "\n".join(sources), "待核实", "", "", ""))
    print(f"{len(todo)} mounts to review in {output / 'review.csv'}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("tables", type=Path)
    parser.add_argument("output", type=Path, help="New directory for the review and candidate files")
    parser.add_argument("--build", required=True)
    parser.add_argument("--baseline", type=Path, default=BASELINE)
    args = parser.parse_args()
    review(args.tables, args.output, args.build, args.baseline)
