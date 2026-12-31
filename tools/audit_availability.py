"""Compare the Retail catalog with two retirement lists and test actual addon reports."""
import argparse
import csv
import html
import re
from collections import Counter
from pathlib import Path

from lupa.lua51 import LuaRuntime

from audit_vendors import read


def key(name):
    return re.sub("[^a-z0-9]", "", html.unescape(name).lower())


def references(directory, mounts):
    # Name matches are review candidates, never sufficient for a runtime rule.
    page = (directory / "retired.html").read_text(encoding="utf-8")
    names = {key(n) for n in re.findall(r"""class=['"]thumbimage['"][^>]*alt=['"]([^'"]+)""", page)}
    ids = set()
    for path in (directory / "wowthing-data-main/mounts").rglob("*unavailable*.yml"):
        for line in path.read_text(encoding="utf-8").splitlines():
            match = re.match(r"\s*- (\d+)", line)
            if match:
                ids.add(int(match[1]))
    if not names or not ids:
        raise ValueError("Check Warcraft Mounts retired.html and WoWthing unavailable lists")
    missing = names - {key(m["Name_lang"]) for m in mounts.values()}
    if missing or ids - mounts.keys():
        print("Review unmatched external records:", sorted(missing), sorted(ids - mounts.keys()))
    return names, ids


def catalog(mounts):
    lua = LuaRuntime()
    setup = lua.eval('assert(loadfile("tests/requirements.lua"))')
    guide, mount = setup(lua.eval("function(g, mount) return g, mount end"))
    lua.execute("""
        C_Item.GetItemCount = function() return 0 end
        C_MountJournal.GetMountFromItem = nil
        GetAchievementInfo = function(id) return id, "成就" .. id, 0, false end
    """)
    for mid, row in mounts.items():
        spell = int(row["SourceSpellID"])
        entry = guide.AcquisitionIndex[spell]
        assert entry and entry.mountID == mid, mid
        mount(mid, int(row["SourceTypeEnum"]) + 1, row["SourceText_lang"],
              lua.table(name=row["Name_lang"], spellID=spell))
    spells = {int(m["SourceSpellID"]) for m in mounts.values()}
    for table in (guide.RetiredSources, guide.LimitedSources, guide.ReplacementSources):
        assert not set(table.keys()) - spells, "Check missing or changed spells"
    return guide, {m.id: m for m in guide.BuildCatalog().values()}


def classify(guide, m, spell, flags):
    if not m:
        return "图鉴未显示", "待核对占位或未实装记录"
    d = guide.Detail(m)
    retired = guide.RetiredSources[spell]
    limited = guide.LimitedSources[spell]
    replacement = guide.ReplacementSources[spell]
    assert sum(bool(x) for x in (retired, limited, replacement)) <= 1, spell
    if replacement:
        assert d.sourceKinds[replacement] and not d.showMerchant, spell
        assert bool(d.report.unavailable) == (replacement == "unreleased"), spell
        return guide.SourceDescription(d.sourceKinds), d.report.rows[1].origin
    if retired or d.sourceKinds.legacy:
        assert d.report.unavailable and not d.showMerchant and not len(d.locations), spell
        if retired and retired.priorRanks:
            return "旧资格限定", retired.history
        return "绝版", retired.reason if retired else d.report.unavailable
    if limited:
        assert d.report.uncertain and not d.report.unavailable, spell
        return "限时或地区待核实", limited
    if d.route and d.route.costItemID == 279396:
        assert d.sourceKinds.vendor and d.showMerchant, spell
        return "迷时鞍座", "第 2 赛季林多尔米兑换，换季复核"
    if d.route and d.route.saddle:
        return "邪气鞍座", "核对兑换物和阵营"
    if guide.EndedPvP[spell] or guide.SeasonalRenown[spell]:
        return "原赛季待核实", d.report.uncertain
    if m.temporary:
        return "临时坐骑", m.temporary
    if flags:
        return "需复核", "出现新的移除线索，核查实际获取方式"
    return "未命中移除线索", ""


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("directory", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    cn = read(args.directory / "MountCN.csv")
    en = read(args.directory / "Mount.csv")
    assert cn.keys() == en.keys()
    names, ids = references(args.directory, en)
    guide, live = catalog(cn)
    counts = Counter()
    with args.output.open("w", encoding="utf-8-sig", newline="") as stream:
        out = csv.writer(stream)
        out.writerow(["图鉴编号", "法术编号", "坐骑", "核对分类", "说明", "移除线索", "Wowhead"])
        for mid, row in sorted(cn.items()):
            spell = int(row["SourceSpellID"])
            assert en[mid]["SourceSpellID"] == str(spell)
            flags = []
            if "绝版" in row["SourceText_lang"] or "Legacy" in en[mid]["SourceText_lang"]:
                flags.append("图鉴")
            if key(en[mid]["Name_lang"]) in names:
                flags.append("Warcraft Mounts")
            if mid in ids:
                flags.append("WoWthing")
            state, reason = classify(guide, live.get(mid), spell, flags)
            counts[state] += 1
            out.writerow([mid, spell, row["Name_lang"], state, reason, " / ".join(flags),
                          f"https://www.wowhead.com/cn/spell={spell}"])
    print(len(cn), "mounts screened without prior unlocks", dict(counts))
    if counts["需复核"]:
        raise SystemExit("Unreviewed removal candidates, see CSV")


if __name__ == "__main__":
    main()
