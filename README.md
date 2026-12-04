# Barks

*Every hero has something to say.*

Barks is a World of Warcraft addon that makes your character speak up on their own, the way characters do in games: a battle cry as a fight begins, a word of thanks when a stranger buffs you, a blessing as you buff someone, a few words of comfort as you heal them.

In game development, these short, spontaneous lines are called *barks*.

Barks is made for **World of Warcraft: Forever** (interface 1.60.1).

## What it does

Barks speaks in four situations, each with its own category of lines:

| Category | When | Where |
|---|---|---|
| Battle cries | At the first attack of a fight (10% of fights by default) | /say or /yell |
| Thanks | When another player buffs you | whisper or /say |
| Blessings | When you buff another player | /say or whisper |
| Healing | When you heal another player | /say or whisper |

Each category has its own chance, channel, cooldown and an optional emote performed with the line.

### Lines that fit your character

A night elf priest prays to Elune, a Forsaken one does not pray to the Light anymore, and a paladin swears by the Light. Lines can be tied to a class, a race, a faction, or any mix of them, and Barks only picks the ones that fit your character:

- **common lines** suit anyone, whatever the class or race;
- **lore lines** belong to a class, a race or a faction, and are preferred over common lines as often as you choose;
- **references** ("You shall not pass!", "Leeeeroy Jenkins!") are common lines with a switch of their own, for those who keep their roleplay strict.

Barks avoids repeating a line it said recently.

### No spell lists

Barks does not need to know your spells. Any harmful spell or auto-attack opens a fight. Whether a friendly spell is a blessing or a heal, Barks learns from the combat log the first time you cast it: a spell that heals is a heal, a spell that only applies a buff is a blessing. You can correct it with `/barks learn`.

### Why some lines wait for a key press

Outside instances, the game only lets an addon `/say` or `/yell` from inside a key press or a click made by the player. Battle cries, blessings and heals come from your own action buttons, so they are said at once. Thanks are a reaction to someone else's spell: whispers are sent at once, while a thank-you in `/say` waits for your next key press or click (moving counts) and is dropped if none comes within a few seconds.

## Installation

Copy the `Barks` folder into `Interface/AddOns` in your game folder, then restart the game or type `/reload`.

## Options

Open them with `/barks`, or from the game menu: *Options > AddOns > Barks*.

## Commands

| Command | Effect |
|---|---|
| `/barks` | Open the options |
| `/barks on`, `/barks off` | Turn Barks on or off |
| `/barks test <category>` | Preview a few lines in your chat window, for you only |
| `/barks say <category>` | Say a line now; works in macros |
| `/barks add <category> [class=X] [race=Y] [faction=Z] <text>` | Add your own line |
| `/barks list <category>` | List your own lines |
| `/barks remove <category> <number>` | Remove one of your lines |
| `/barks spells` | List the spells Barks knows |
| `/barks learn <blessing\|heal\|ignore> <spell name>` | Tell Barks what a spell is |
| `/barks forget <spell name>` | Forget what Barks knows about a spell |

Categories are `battlecry`, `thanks`, `blessing` and `heal`. In a line, `%t` stands for the target's name and `%n` for yours. If you choose in the options not to name your target, the part of a line between braces is left out: `Thank you{, %t}.` is then said `Thank you.`, and a line with `%t` outside braces is not said at all.

Examples:

```
/barks add battlecry class=PALADIN For Northshire!
/barks add thanks race=Dwarf,Gnome Ye're a true friend of Ironforge{, %t}!
/barks learn ignore Battle Shout
```

Class tokens: `WARRIOR`, `PALADIN`, `HUNTER`, `ROGUE`, `PRIEST`, `SHAMAN`, `MAGE`, `WARLOCK`, `DRUID`.
Race tokens: `Human`, `Dwarf`, `NightElf`, `Gnome`, `Orc`, `Scourge` (Forsaken), `Tauren`, `Troll`.

## Contributing

To deploy a working copy to the game or to translate Barks into your language, see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Barks is free software, released under the [GNU General Public License v3.0 or later](LICENSE). You may modify and share it, but any modified version you distribute must be released under the same license, with its source code.
