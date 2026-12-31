"""Check both factions' vendor actions against a matching Retail DB2 export."""
import argparse
import csv
import re
from collections import Counter, defaultdict
from pathlib import Path

from lupa.lua51 import LuaRuntime


def read(path):
    with path.open(encoding="utf-8-sig", newline="") as stream:
        return {int(row["ID"]): row for row in csv.DictReader(stream)}


# Reviewed reward -> mount IDs. Older rewards often have MountID=0 and
# describe several mounts or an intermediate unlock in localized prose.
TEXT_REWARDS = {
    670: (1615, 1616), 725: (1657, 1659), 796: (1639,), 849: (1653, 1655),
    970: (1736,), 989: (1738,), 1041: (1809, 1811),
    1072: (1808, 1810, 1816, 1817, 1833, 1835),
    1110: (2209,), 1145: (2193,), 1181: (2184,), 1226: (2213,),
    1355: (2148,), 1370: (2162,), 1380: (2191,), 1387: (2177,),
    1430: (2184,), 1433: (2177,), 1476: (2277,), 1481: (2280,),
    1506: (2276,), 1512: (2278,), 1552: (2519,), 1553: (2279,),
    1573: (2556,), 1598: (1483,), 1613: (2555,),
    1696: (2913,), 1703: (2161,), 1949: (2980,),
}


def check_renown(directory, mounts, observed, seasonal):
    rewards = read(directory / "RenownRewardsCN.csv")
    covenants = read(directory / "Covenant.csv")
    names = {r["Name_lang"] for r in mounts.values() if len(r["Name_lang"]) >= 3}
    spells = {int(r["SourceSpellID"]) for r in mounts.values()}
    errors = [f"missing reward #{i}" for i in TEXT_REWARDS.keys() - rewards.keys()]
    checked = set()
    for rid, row in rewards.items():
        mid = int(row["MountID"])
        if rid in (1235, 1245, 1264, 1275):  # original Plunderstorm / Classic
            continue
        targets = TEXT_REWARDS.get(rid, (mid,) if mid else ())
        if not targets:
            text = row["Name_lang"] + row["Description_lang"] + row["ToastDescription_lang"]
            if int(row["SpellID"]) in spells or "坐骑" in text or any(name in text for name in names):
                if rid not in (993, 1381) and not re.search("手稿|结构图|工艺图", text):
                    errors.append(f"review reward #{rid}: {row['Name_lang']}")
            continue
        if mid and mid not in targets:
            errors.append(f"reward #{rid} now links to mount #{mid}")
        expected = (int(covenants[int(row["CovenantID"])]["FactionID"]), int(row["Level"]))
        for target in targets:
            if rid in (1624, 1850):  # Delver track, current resale uncertain
                if seasonal.get(target) != (rid, expected[1]):
                    errors.append(f"check seasonal reward #{rid} for mount #{target}")
                continue
            for side in ("Alliance", "Horde"):
                actual = observed[target, side]
                if actual != [expected]:
                    errors.append(f"reward #{rid} mount #{target} {side}: expected {expected}, got {actual}")
            checked.add(target)
    # Verdant Skitterfly (#1617) is a treasure gated by journal text, not a
    # RenownRewards mount. Other disappearing links need explicit review.
    for target in {mid for mid, _ in observed} - checked - {1617}:
        errors.append(f"review unlinked renown gate for mount #{target}")
    if not checked or not names:
        errors.append("empty renown audit")
    print(len(rewards), "renown rewards scanned,", len(checked), "mounts checked on both factions")
    if errors:
        raise SystemExit("\n".join(errors))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path, help="Mount.csv (enUS), MountCN.csv (zhCN), UiMap.csv")
    parser.add_argument("output", type=Path)
    parser.add_argument("--check-reputation", action="store_true", help="Check item faction IDs from ItemSparse.csv")
    parser.add_argument("--check-renown", action="store_true", help="Check RenownRewardsCN.csv and Covenant.csv")
    args = parser.parse_args()
    en = read(args.directory / "Mount.csv")
    cn = read(args.directory / "MountCN.csv")
    maps = read(args.directory / "UiMap.csv")
    assert en.keys() == cn.keys()
    lua = LuaRuntime()
    setup = lua.eval('assert(loadfile("tests/requirements.lua"))')
    guide, mount = setup(lua.eval("function(g, mount) return g, mount end"))
    lua.execute("""
        C_Item.GetItemCount = function() return 0 end
        C_MountJournal.GetMountFromItem = nil
        UnitFactionGroup = function() return side end
        UnitRace = function() return "测试角色", "TestRace" end
        C_Covenants.GetActiveCovenantID = function() return covenant end
    """)
    candidates = {}
    for mid, row in cn.items():
        spell = int(row["SourceSpellID"])
        entry = guide.AcquisitionIndex[spell]
        assert entry and entry.mountID == mid and int(en[mid]["SourceSpellID"]) == spell, mid
        raw = row["SourceText_lang"]
        text = re.sub(r"\|c[0-9A-Fa-f]{8}|\|r", "", en[mid]["SourceText_lang"] + "\n" + raw)
        if re.search(r"(?:Vendors?|商人出售|商人)\s*[:：]", text):
            candidates[mid] = "图鉴商人"
        elif int(row["SourceTypeEnum"]) == 2:
            candidates[mid] = "图鉴分类"
        faction = {"Alliance": 1, "Horde": 0}.get(entry.saddle)
        mount(mid, int(row["SourceTypeEnum"]) + 1, raw,
              lua.table(name=row["Name_lang"], spellID=spell, side=faction))

    results = defaultdict(dict)
    standings = defaultdict(set)
    renown = defaultdict(list)
    seasonal = {}
    for faction in ("Alliance", "Horde"):
        lua.globals().side = faction
        lua.globals().covenant = 1
        for m in guide.BuildCatalog().values():
            destinations = []
            for covenant in ([1, 2, 3, 4] if guide.Stitchmasters[m.spellID] else [1]):
                lua.globals().covenant = covenant
                detail = guide.Detail(m)
                for step in detail.report.rows.values():
                    if step.kind == "renown" and not step.reference and covenant == 1:
                        renown[m.id, faction].append((step.factionID, step.required))
                    if step.kind == "renown" and step.reference and guide.SeasonalRenown[m.spellID]:
                        note = guide.SeasonalRenown[m.spellID]
                        seasonal[m.id] = (note.rewardID, note.level)
                    if step.kind in ("reputation", "rank") and step.factionID and step.required:
                        standings[m.spellID].add(step.factionID)
                if not detail.showMerchant:
                    continue
                candidates.setdefault(m.id, "补充路线")
                links = {(r.point.mapID, r.point.x, r.point.y)
                         for section in guide.SourceSections(m, detail)[0].values()
                         for r in section.rows.values() if r.point and r.point.x}
                for step in detail.report.rows.values():
                    if step.kind != "vendor":
                        continue
                    for point in (step.choices.values() if step.choices else [step.point]):
                        if not point:
                            continue
                        assert point.mapID in maps and 0 < point.x < 100 and 0 < point.y < 100, m.spellID
                        assert (point.mapID, point.x, point.y) in links, m.spellID
                        label = "入口" if point.entrance else "商人"
                        prefix = {1: "格里恩", 4: "通灵领主"}.get(covenant) if guide.Stitchmasters[m.spellID] else None
                        location = guide.LocationText(point, True)
                        destinations.append(f"{label} {prefix + ' · ' if prefix else ''}{location} (地图 {point.mapID})")
                if detail.vendor and not detail.vendor.mapID and detail.vendor.hint:
                    destinations.append("商店 " + detail.vendor.hint)
            if m.id in candidates:
                retired = guide.RetiredSources[m.spellID]
                if guide.ReplacementSources[m.spellID]:
                    assert not detail.showMerchant and not destinations, m.id
                    destinations.append("替代来源 " + guide.SourceDescription(detail.sourceKinds))
                elif guide.LimitedSources[m.spellID] and detail.showMerchant:
                    assert detail.report.uncertain and destinations, m.id
                    destinations = ["历史位置 " + point for point in destinations]
                elif retired and detail.sourceKinds.legacy:
                    assert detail.report.unavailable and not detail.showMerchant and not destinations, m.id
                    destinations.append("绝版 " + retired.reason)
                elif retired and detail.sourceKinds.recheck:
                    assert detail.report.uncertain and destinations, m.id
                    destinations = ["旧资格待核实 " + point for point in destinations]
                elif guide.NonVendorSources[m.spellID]:
                    destinations.append(guide.NonVendorSources[m.spellID].hint)
                elif (candidates[m.id] == "图鉴分类" and not destinations
                      and not detail.showMerchant and not detail.sourceKinds.vendor):
                    destinations.append(guide.SourceDescription(detail.sourceKinds))
                results[m.id][faction] = " / ".join(destinations) or "待核实"

    counts = Counter()
    with args.output.open("w", encoding="utf-8-sig", newline="") as stream:
        writer = csv.writer(stream)
        writer.writerow(["坐骑编号", "法术编号", "名称", "来源", "类型", "联盟角色", "部落角色"])
        for mid, source in sorted(candidates.items()):
            row = cn[mid]
            paths = [results[mid].get(side, "") for side in ("Alliance", "Horde")]
            if not any(paths) and en[mid]["Name_lang"].startswith("[DND]"):
                status = "测试占位"
            elif all(p.startswith("绝版 ") for p in paths):
                status = "绝版"
            elif all(p.startswith("旧资格待核实 ") for p in paths):
                status = "旧资格待核实"
            elif all(p.startswith("历史位置 ") for p in paths):
                status = "历史位置"
            elif all(p.startswith("替代来源 ") for p in paths):
                status = "替代来源"
            elif not all(paths) or "待核实" in paths or (source == "图鉴商人" and
                    not all(p.startswith(("商人 ", "入口 ")) for p in paths)):
                status = "待核实"
            elif any(p.startswith("入口 ") for p in paths):
                status = "入口"
            elif any(p.startswith("商人 ") for p in paths):
                status = "商人"
            elif any(p.startswith("商店 ") for p in paths):
                status = "活动商店"
            else:
                status = "非商人"
            counts[source, status] += 1
            writer.writerow([mid, row["SourceSpellID"], row["Name_lang"], source, status, *paths])
    print(len(en), "mounts checked", dict(counts))
    if any(status == "待核实" for _, status in counts):
        raise SystemExit("Unresolved vendor destinations, see CSV")
    if args.check_renown:
        check_renown(args.directory, cn, renown, seasonal)
    if args.check_reputation:
        with (args.directory / "ItemSparse.csv").open(encoding="utf-8-sig", newline="") as stream:
            factions = {int(r["ID"]): int(r["MinFactionID"]) for r in csv.DictReader(stream)
                        if int(r["MinFactionID"]) > 0}
        checked, missing = 0, []
        for spell, entry in guide.AcquisitionIndex.items():
            if not entry["items"]:
                continue
            expected = {factions[i] for i in entry["items"].values() if i in factions}
            if expected:
                checked += 1
                # Different items can teach the same spell. Flag missing matches
                # for research, never infer a rank or combine alternative paths.
                if not expected.intersection(standings[spell]):
                    missing.append((spell, sorted(expected)))
        print(checked, "mounts with item reputation fields, unmatched spell/factions:", sorted(missing))
        if not checked or missing:
            raise SystemExit("Review ItemSparse reputation requirements")


if __name__ == "__main__":
    main()
