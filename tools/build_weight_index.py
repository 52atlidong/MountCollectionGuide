"""Build the addon's numeric mount index from the enUS Retail Mount DB2 CSV."""
import argparse
import collections
import csv
from pathlib import Path
import re


# Derived effort groups, never assertions that the route is still available.
NATIVE = {0: "drop", 1: "quest", 2: "vendor", 3: "profession", 5: "achievement",
          6: "event", 7: "promotion", 8: "card", 9: "shop", 10: "discovery", 11: "trading"}


def classify(row):
    source = re.sub(r"\|c[\da-f]{8}|\|r", "", row["SourceText_lang"], flags=re.I)
    source = " ".join(source.replace("|n", " ").lower().split())
    native = NATIVE.get(int(row["SourceTypeEnum"]), "unknown")
    if not source or source == "legacy":
        return "unknown"
    if "trading post" in source and "garrison trading post" not in source:
        return "trading"
    if native == "card":
        return "card"
    if "pvp:" in source:
        return "pvp"
    if "achievement:" in source:
        if any(x in source for x in ("gladiator", "keystone master", "keystone legend",
                                     "ahead of the curve", "let me solo", "cutting edge")):
            return "challenge"
        if "glory of " in source or "category: dungeons" in source:
            return "raidAchievement"
        if "category: player vs. player" in source or "category: honor" in source:
            return "pvpAchievement"
        if "category: mounts" in source:
            return "collection"
        if "category: exploration" in source:
            return "exploration"
        return "achievement"
    if "drop:" in source:
        if "mythic" in source:
            return "mythic"
        if "world event:" in source:
            return "holidayDrop"
        return "drop"
    if "treasure:" in source:
        return "treasure"
    if "vendor:" in source or "vendors:" in source:
        if "world event:" in source:
            return "holidayVendor"
        return "vendor"
    if "world quest:" in source:
        return "worldQuest"
    if "quest:" in source:
        return "quest"
    if "profession:" in source:
        return "profession"
    if "in-game shop" in source:
        return "shop"
    if "world event:" in source:
        return "event"
    return native


def prices(row):
    # Repeated faction-specific listings count once. Do not join alternative prices.
    text = row["SourceText_lang"]
    groups = set()
    for part in re.split(r"Cost:\s*", text, flags=re.I)[1:]:
        costs = []
        for amount, kind, resource, gold in re.findall(
            r"([0-9][0-9,]*)\s*(?:\|H(item|currency):(\d+)|\|T([^|]*goldicon[^|]*)\|t)", part, re.I
        ):
            value = int(amount.replace(",", ""))
            if not value:
                return ()
            field = {"currency": "currencyID", "item": "costItemID"}.get(kind.lower())
            if gold:
                costs.append(f"{{ gold = {value} }}")
            else:
                costs.append(f"{{ {field} = {int(resource)}, amount = {value} }}")
        groups.add(tuple(sorted(set(costs))))
    return groups.pop() if len(groups) == 1 else ()


def unique_index(path, column):
    result = {}
    with path.open(encoding="utf-8-sig", newline="") as source:
        for row in csv.DictReader(source):
            key = row[column].strip().casefold()
            result[key] = row if key not in result else None
    return result


ALIASES = {
    "the kurenai": "kurenai",
    'steamwheedle "preservation" society': "steamwheedle preservation society",
    "laughing skull": "laughing skull orcs",
}


def faction_id(factions, key, friendship=False):
    faction = factions.get(ALIASES.get(key, key))
    if not faction or int(faction["ReputationIndex"]) < 0:
        return None
    if bool(int(faction["FriendshipRepID"])) != friendship:
        return None
    return int(faction["ID"])


def side_gate(factions, horde, alliance, rank, friendship=False):
    h = faction_id(factions, horde, friendship)
    a = faction_id(factions, alliance, friendship)
    if h and a:
        return f"factionBySide = {{ Horde = {h}, Alliance = {a} }}, {rank}"


def requirement(row, achievements, factions):
    text = re.sub(r"\|c[\da-f]{8}|\|r", "", row["SourceText_lang"], flags=re.I)
    text = text.replace("|n", "\n")
    titles = re.findall(r"Achievement:\s*([^\n|]+)", text)
    if len(titles) == 1 and "Vendor:" not in text:
        achievement = achievements.get(titles[0].strip().casefold())
        if achievement:
            reward = achievement["Reward_lang"].partition(":")[2].strip().casefold()
            if reward and reward == row["Name_lang"].strip().casefold():
                return f'achievementID = {int(achievement["ID"])}, achievementReward = true'
    standings = {"Friendly": 5, "Honored": 6, "Revered": 7, "Exalted": 8}
    brawl = re.search(r"Faction: Brawler's Guild \(Rank (\d+)\)", text)
    if brawl:
        return side_gate(factions, "brawl'gar arena", "bizmo's brawlpub",
                         f"friendshipRank = {int(brawl[1])}", friendship=True)
    tier = re.search(r"Faction: ([^\n|]+?) - Tier (\d+)", text)
    if tier:
        fid = faction_id(factions, tier[1].casefold(), friendship=True)
        if fid:
            return f"factionID = {fid}, friendshipRank = {int(tier[2])}"
    matches = set(re.findall(r"Faction:\s*([^\n|]+?)\s*(?:- |\nRenown: )(Exalted|Revered|Honored|Friendly|\d+)", text))
    matches.update(re.findall(r"Renown: ([^\n|]+?) Rank (\d+)", text))
    for horde, alliance in [("The Mag'har", "The Kurenai"), ("Vol'jin's Headhunters", "Hand of the Prophet")]:
        if matches == {(horde, "Exalted"), (alliance, "Exalted")}:
            return side_gate(factions, horde.casefold(), alliance.casefold(), "standing = 8")
    if len(matches) != 1:
        return None
    name, level = matches.pop()
    fid = faction_id(factions, name.strip().casefold())
    if not fid:
        return None
    rank = f"standing = {standings[level]}" if level in standings else f"renownLevel = {int(level)}"
    return f"factionID = {fid}, {rank}"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("csv", type=Path)
    parser.add_argument("--build", default="12.1.7.71586")
    parser.add_argument("--output", type=Path, default=Path("MountCollectionGuide/WeightIndex.lua"))
    args = parser.parse_args()
    achievements = unique_index(args.csv.with_name("Achievement.csv"), "Title_lang")
    factions = unique_index(args.csv.with_name("Faction.csv"), "Name_lang")
    if not re.fullmatch(r"\d+\.\d+\.\d+\.\d+", args.build):
        parser.error("Expected a Retail build number")
    with args.csv.open(encoding="utf-8-sig", newline="") as source:
        rows = list(csv.DictReader(source))
    if len(rows) < 1500 or sum("Vendor:" in row["SourceText_lang"] for row in rows) < 300:
        parser.error("Expected a complete enUS Mount table")
    output = [f"-- Generated by tools/build_weight_index.py from Retail Mount DB2 {args.build}.",
              "-- Spell ID -> journal ID, effort group, optional prices and prerequisite.",
              "-- Override individual steps in DifficultyData.lua. Do not edit this file by hand.",
              "local _, guide = ...", "", "guide.WeightIndex = {"]
    spells, ids = set(), set()
    groups = collections.Counter()
    priced = 0
    for row in sorted(rows, key=lambda r: int(r["SourceSpellID"])):
        spell, mount = int(row["SourceSpellID"]), int(row["ID"])
        if min(spell, mount) < 1 or spell in spells or mount in ids:
            parser.error(f"Invalid or duplicated spell/mount pair {spell}/{mount}")
        spells.add(spell)
        ids.add(mount)
        group = classify(row)
        groups[group] += 1
        components = prices(row)
        priced += bool(components)
        extra = ", { " + ", ".join(components) + " }" if components else ""
        gate = requirement(row, achievements, factions)
        if gate:
            extra += ", gate = { " + gate + " }"
        output.append(f'    [{spell}] = {{ {mount}, "{group}"{extra} }},')
    args.output.write_text("\n".join(output + ["}", ""]), encoding="utf-8")
    print(f"{len(ids)} journal IDs, {len(spells)} spells, {priced} prices")
    print(dict(sorted(groups.items())))


if __name__ == "__main__":
    main()
