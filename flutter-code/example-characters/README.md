# Example characters

These are 66 PCGen character files (`.pcg`) for trying PCGenApp. Open one with **File > Open**. It needs its game mode and
sources installed: PCGen's own `data/` and `system/` (see the main README).

**Where they come from.** The PCGenApp project made every file here itself, for testing. The tool was Java PCGen 6.09.08 (the
`798dca368e` build), driven by a script that clicks through character creation the way a user would. Each script names a
game mode, PCGen's own public data sources, and the race, classes, feats, skills and gear. Any choice the script doesn't
answer takes the first item by name, and dice use a fixed seed, so a rebuild gives the same file. Java PCGen then saved
the file. The names are invented and describe the build (for example "C04 Psion"). The player name and every biography,
description, portrait and notes field are blank. None of these characters is a real player's character, and none comes
from anyone's own character files.

**Licence.** Made by the PCGenApp project with Java PCGen 6.09.08. They are free to use under this repository's licence
(LGPL 2.1, like PCGen). The game content they refer to (races, classes, spells and so on) is PCGen's data and keeps that
data's own licences, mostly the Open Game License; they hold only the names of those items.

**Files.** A file ending `-companion` is the companion (familiar, animal companion, mount or drone) of the file with the
same name without that ending. Open the master first; it names its companion's file on its FOLLOWER line. Files `c*`
cover game modes and class features, `d*` magic items, templates and high levels, `e*` real Pathfinder 2 data, and `p*`
were the first five built (a pilot).

`c22-pf2` and `d27-pf2-wizard` hold **Pathfinder 1** data under the Pathfinder 2 game mode. That's a mix a user can make in
PCGen (two sources are called "Core Rulebook"), and they are kept because they test it. `e01` and `e02` use the real
Pathfinder 2 Core Rulebook.

No test in this repository reads these files.

| File | Game mode | Sources | What it shows | SHA-1 (first 10) |
|---|---|---|---|---|
| `c01-wizard-familiar-companion.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | The companion, made as the Companions tab makes it; MASTER line | 2c18c105f0 |
| `c01-wizard-familiar.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e elf wizard 5 with a familiar (companion type Familiar) | 55964e85c0 |
| `c02-druid-wolf-companion.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | The companion, made as the Companions tab makes it; MASTER line | bfa2406e3b |
| `c02-druid-wolf.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human druid 4 with an animal companion | f530c0277b |
| `c03-paladin-mount-companion.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | The companion, made as the Companions tab makes it; MASTER line | 6350e81b16 |
| `c03-paladin-mount.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human paladin 5 with a special mount | 6e2983d85e |
| `c04-psion.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human psion 6 (psionics: discipline, powers, power points) | d9083ef2b5 |
| `c05-epic-fighter.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e dwarf fighter 22 (epic levels; ability increases at 4 to 20, epic feats) | bae1548e92 |
| `c06-theurge.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human cleric 3 / wizard 3 / mystic theurge 2 (multiclass prestige caster) | 9aeb8720ea |
| `c07-rogue-fighter.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e halfling rogue 5 / fighter 4, levels taken in turn (crosses feat levels 3, 6, 9 and ability levels 4, 8) | 0c945eecca |
| `c08-ranger.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e half-elf ranger 6 (favoured enemies, combat style, animal companion slot unused) | 94735c554e |
| `c09-monk.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e half-orc monk 8 (unarmed damage, AC bonus, speed) | 6bd58571a2 |
| `c10-3e-bard.pcg` | 3e | 3.0 SRD - Campaign Set - Core Books I - III | 3e half-elf bard 3 | eb62b149c8 |
| `c11-3e-fighter-cleric.pcg` | 3e | 3.0 SRD - Campaign Set - Core Books I - III | 3e dwarf fighter 2 / cleric 2 | 20063baad0 |
| `c12-modern.pcg` | Modern | Modern - Basics; Modern - FX; Modern - Creatures | Modern human fast 2 / smart 1 | 56f02eb5fe |
| `c13-fantasycraft.pcg` | FantasyCraft | Fantasy Craft Core Rulebook (Demo) | Fantasy Craft human soldier 3 | 7f5d6859ce |
| `c14-deadlands.pcg` | Deadlands | PE - Deadlands Core Rulebook - Deadlands D20 | Deadlands human gunslinger 3 | 22d1eb7f6b |
| `c15-gaslight.pcg` | Gaslight | Gaslight Victorian Fantasy 2nd Edition | Gaslight human explorer 3 | 46ae00ea6a |
| `c16-spycraft.pcg` | Spycraft | Spycraft Espionage Handbook | Spycraft soldier 3 of a department | 0c257d432e |
| `c17-5e.pcg` | 5e | System Reference Document 5.1 | 5e dwarf fighter 3 | 3cc20fef19 |
| `c18-sidewinder.pcg` | Sidewinder | Sidewinder: Recoiled | Sidewinder human fast 3 | cc7ce7c690 |
| `c19-killshot.pcg` | Killshot | Killshot - The Director's Cut | Killshot human assassin 2 (three stats) | 12531dad18 |
| `c20-darwins-world.pcg` | Darwins_World_2 | Darwin's World 2nd Edition - Survivors Guide | Darwin's World 2 human strong 2 / tough 1 | 1be60a870a |
| `c21-sagaborn.pcg` | Sagaborn | Sagaborn Roleplaying System | Sagaborn dwarf fighter 3 | f649f90ce5 |
| `c22-pf2.pcg` | Pathfinder_2 | Core Rulebook | **Pathfinder 1 data under the PF2 game mode** (see the note below the table): dwarf fighter 3 | c9c31ff9d8 |
| `c23-pf-sorcerer.pcg` | Pathfinder_RPG | Core Rulebook; Advanced Player's Guide; Bestiary | Pathfinder elf sorcerer 4 (bloodline choice) | 68272f1925 |
| `c24-pf-druid-wolf-companion.pcg` | Pathfinder_RPG | Core Rulebook; Advanced Player's Guide; Bestiary | The companion, made as the Companions tab makes it; MASTER line | 85cb277806 |
| `c24-pf-druid-wolf.pcg` | Pathfinder_RPG | Core Rulebook; Advanced Player's Guide; Bestiary | Pathfinder human druid 4 with an animal companion | e8b34d04f1 |
| `c25-pf-barbarian-fighter.pcg` | Pathfinder_RPG | Core Rulebook; Advanced Player's Guide; Bestiary | Pathfinder half-orc barbarian 2 / fighter 2 | 351473ac56 |
| `c26-sf-soldier.pcg` | Starfinder | Starfinder RPG Core Supplements | Starfinder human soldier 5 | 1e7c0593cf |
| `c27-sf-technomancer.pcg` | Starfinder | Starfinder RPG Core Supplements | Starfinder android technomancer 3 | b35d52c51c |
| `d01-fighter-magic.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human fighter 8 wearing ready-made magic items: Frost Brand, mithral full plate of speed, ring, amulet, cloak, belt | 6292fc919e |
| `d02-rogue-items.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e elf rogue 7 with a named rapier, mithral shirt, buckler, gloves of dexterity, boots, composite longbow and arrows | f669502257 |
| `d03-wizard-items.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human wizard 9 with bracers of armor, headband of intellect, ring, cloak | d31ddd1927 |
| `d04-monk-items.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human monk 6 with bracers of armor, periapt of wisdom, ring of protection | 1fd21115dc |
| `d05-paladin-avenger.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human paladin 10 with a Holy Avenger, full plate, light wooden shield | c83af0a8cf |
| `d06-half-celestial.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e dwarf fighter 3 with the Half Celestial template | d4fe73010d |
| `d07-fiendish.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e half-orc barbarian 4 with the Fiendish template | 11814aa557 |
| `d08-vampire.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human rogue 6, then the Vampire template | 1a62a158fa |
| `d09-lich.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e elf wizard 11, then the Lich template | 4fef69f8b5 |
| `d10-pf-half-dragon.pcg` | Pathfinder_RPG | Core Rulebook; Advanced Player's Guide; Bestiary | Pathfinder human fighter 4 with the Half-Dragon template | b725cc847c |
| `d11-pf-advanced-gear.pcg` | Pathfinder_RPG | Core Rulebook; Advanced Player's Guide; Bestiary | Pathfinder half-orc barbarian 3 with the Advanced Creature template and gear: Flame Tongue, chainmail, ring, cloak, belt | 1ab467e02f |
| `d12-sorcerer-12.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e gnome sorcerer, 12 levels taken one at a time (ability levels 4, 8, 12; feat levels 3, 6, 9, 12) | 0926460ebf |
| `d13-cleric-16.pcg` | 35e | Dungeons & Dragons Revised (v.3.5) System Reference Document | 35e human cleric 16 in one step (ability levels 4 to 16, feat levels to 15) | 21f7c4ce91 |
| `d14-pf-fighter-11.pcg` | Pathfinder_RPG | Core Rulebook; Advanced Player's Guide; Bestiary | Pathfinder dwarf fighter, 11 levels one at a time, with longsword, breastplate | 348b598764 |
| `d15-sf-operative-10.pcg` | Starfinder | Starfinder RPG Core Supplements | Starfinder human operative, 10 levels one at a time, with an estex suit and a laser pistol | fea32595eb |
| `d16-5e-wizard-8.pcg` | 5e | System Reference Document 5.1 | 5e elf wizard 8 (ability score levels 4 and 8) with a wand of the war mage and a ring of protection | 33f22c4cdc |
| `d17-3e-paladin.pcg` | 3e | 3.0 SRD - Campaign Set - Core Books I - III | 3e human paladin 6 with a Flame Tongue and full plate | da8f146160 |
| `d18-modern-strong.pcg` | Modern | Modern - Basics; Modern - FX; Modern - Creatures | Modern human strong 3 / tough 2 with a pistol, leather jacket and a +1 flaming machete | cb99c868d0 |
| `d19-fc-mage.pcg` | FantasyCraft | Fantasy Craft Core Rulebook (Demo) | Fantasy Craft elf mage 4 with a long sword and leather armor | 54c766429b |
| `d20-deadlands-huckster.pcg` | Deadlands | PE - Deadlands Core Rulebook - Deadlands D20 | Deadlands human huckster 4 with a Colt Army (owned, not equipped: Java cannot equip a weapon in this game mode) | 2d9e6afb57 |
| `d21-gaslight-investigator.pcg` | Gaslight | Gaslight Victorian Fantasy 2nd Edition | Gaslight human investigator 4 with a revolver (owned, not equipped: Java cannot equip a weapon in this game mode) | 21fde28920 |
| `d22-spycraft-faceman.pcg` | Spycraft | Spycraft Espionage Handbook | Spycraft faceman 4 of another department, with a kevlar vest | 9cd30afaa4 |
| `d23-sidewinder-tough.pcg` | Sidewinder | Sidewinder: Recoiled | Sidewinder human tough 2 / dedicated 2 with a Colt Peacemaker (owned, not equipped: Java cannot equip a weapon in this game mode) | 1eb2f54718 |
| `d24-killshot-5.pcg` | Killshot | Killshot - The Director's Cut | Killshot human assassin 5 with a bulletproof vest | 29ada8fac6 |
| `d25-darwins-fast.pcg` | Darwins_World_2 | Darwin's World 2nd Edition - Survivors Guide | Darwin's World 2 human fast 3 / smart 2 with a rifle (owned, not equipped: Java cannot equip a weapon in this game mode) | f53e381a4e |
| `d26-sagaborn-ranger.pcg` | Sagaborn | Sagaborn Roleplaying System | Sagaborn elf ranger 5 with a chain shirt and a bastard sword | b7f9594107 |
| `d27-pf2-wizard.pcg` | Pathfinder_2 | Core Rulebook | **Pathfinder 1 data under the PF2 game mode** (see the note below the table): elf wizard 5 with a longsword | 0138b79bc7 |
| `e01-pf2e-cleric.pcg` | Pathfinder_2 | PF2 - Core Rulebook | Real Pathfinder 2 data: dwarf cleric 3 with a deity (Abadar), lawful neutral, a mace | 90c8127e1b |
| `e02-pf2e-fighter.pcg` | Pathfinder_2 | PF2 - Core Rulebook | Real Pathfinder 2 data: human fighter 2 with a longsword | 724a1edc16 |
| `p1-cleric.pcg` | 35e | SRD 3.5 for Players + AEG Gods (3.5) | Human cleric 5 with a deity: 2 class domains chosen, deity weapon, level-4 ability increase (chosen: Wisdom), 3 feats, skill points, free clothing, age | fce096b2fc |
| `p2-fighter.pcg` | 35e | SRD 3.5 for Players | Human fighter 4 with ready-made data items equipped: a +1 flaming sword (EQMOD with PLUS1W), +1 plate (MWORKA.PLUS1A) and a heavy steel shield; bonus feats | df9ebe4089 |
| `p3-pfkit.pcg` | Pathfinder_RPG | Core Rulebook, APG, Bestiary, Inner Sea World Guide, Rise of the Runelords | Built by one NPC kit only: race, name, alignment, bard 1, stats, skills, feat, favoured class, gear (resized, equipped), known spells | 05cbca4b65 |
| `p4-monster.pcg` | 35e | RSRD Core Books I - III | Ogre (4 racial hit dice, level adjustment) with barbarian 2; skills, feat | 05402a7497 |
| `p5-mechanic-companion.pcg` | Starfinder | Core Supplements | The drone, made as Java's Companions tab makes it (new character of the stub's race, addCompanion); MASTER line | 27dc7df0a4 |
| `p5-mechanic.pcg` | Starfinder | Core Supplements | Ysoki mechanic 3 with the drone AI choice; FOLLOWER line to its drone | d034e4a3d5 |
