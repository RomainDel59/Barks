<p align="center"><img src="media/logo-400.png" alt="Barks logo" width="200"></p>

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

### Your own reactions

The reactions window (`/barks reactions`, or the *Reactions...* button in the options) lists every line and emote of each category, built-in ones included. There you can:

- add your own lines and emotes, tied to one or several classes, races or factions, and mark a line as a pop-culture reference;
- change any reaction, or remove the ones you do not like; a changed built-in reaction becomes one of your own;
- remove every built-in reaction of a list to keep only yours, or restore them.

What you change is saved for good. Built-in reactions added by later versions of Barks still reach you, unless you removed every built-in reaction of that list.

Emotes are either written, shown after your name like `/e`, or one of the game's emotes, like `/bow`, which always faces your target.

### Naming your target

An option chooses whether your lines and written emotes say your target's name. When it is off, the part of a reaction between braces is left out: `Thank you{, %t}.` is then said `Thank you.`, and a reaction with `%t` outside braces is not used at all. Game emotes always face their target.

### No spell lists

Barks does not need to know your spells. Any harmful spell or auto-attack opens a fight. Whether a friendly spell is a blessing or a heal, Barks learns from the combat log the first time you cast it: a spell that heals is a heal, a spell that only applies a buff is a blessing. You can correct it with `/barks learn`.

### Why some lines wait for a key press

Outside instances, the game only lets an addon `/say` or `/yell` from inside a key press or a click made by the player. Battle cries, blessings and heals come from your own action buttons, so they are said at once. Thanks are a reaction to someone else's spell: whispers are sent at once, while a thank-you in `/say` waits for your next key press or click (moving counts) and is dropped if none comes within a few seconds.

## Installation

Copy the `Barks` folder into `Interface/AddOns` in your game folder, then restart the game or type `/reload`.

## Options

Open them with `/barks`, or from the game menu: *Options > AddOns > Barks*. The *Reactions...* button opens the reactions window.

## Commands

| Command | Effect |
|---|---|
| `/barks` | Open the options |
| `/barks on`, `/barks off` | Turn Barks on or off |
| `/barks test <category>` | Preview a few lines in your chat window, for you only |
| `/barks say <category>` | Say a line now; works in macros |
| `/barks reactions` | Open the reactions window |
| `/barks add <category> [class=X] [race=Y] [faction=Z] [ref=yes] <text>` | Add your own line; `ref=yes` marks it as a pop-culture reference |
| `/barks list <category>` | List your own lines |
| `/barks remove <category> <number>` | Remove one of your lines |
| `/barks emote add <category> [class=X] [race=Y] [faction=Z] <text>` | Add your own written emote |
| `/barks emote add <category> [class=X] [race=Y] [faction=Z] token=<emote>` | Add one of the game's emotes, such as `token=BOW` |
| `/barks emote list <category>`, `/barks emote remove <category> <number>` | List or remove your own emotes |
| `/barks spells` | List the spells Barks knows |
| `/barks learn <blessing\|heal\|ignore> <spell name>` | Tell Barks what a spell is |
| `/barks forget <spell name>` | Forget what Barks knows about a spell |

Categories are `battlecry`, `thanks`, `blessing` and `heal`. In a reaction, `%t` stands for the target's name and `%n` for yours; put the part that names the target between braces, as explained in *Naming your target*.

Examples:

```
/barks add battlecry class=PALADIN For Northshire!
/barks add thanks race=Dwarf,Gnome Ye're a true friend of Ironforge{, %t}!
/barks emote add heal class=PRIEST murmurs a prayer{ for %t}.
/barks learn ignore Battle Shout
```

Class tokens: `WARRIOR`, `PALADIN`, `HUNTER`, `ROGUE`, `PRIEST`, `SHAMAN`, `MAGE`, `WARLOCK`, `DRUID`.
Race tokens: `Human`, `Dwarf`, `NightElf`, `Gnome`, `Draenei`, `Orc`, `Scourge` (Forsaken), `Tauren`, `Troll`, `BloodElf`.
Game emote tokens: `APPLAUD`, `BOW`, `CHARGE`, `CHEER`, `CLAP`, `FLEX`, `GLARE`, `GREET`, `HAIL`, `KNEEL`, `NOD`, `PRAY`, `ROAR`, `SALUTE`, `SMILE`, `THANK`, `WAVE`.

## Contributing

To deploy a working copy to the game or to translate Barks into your language, see [CONTRIBUTING.md](CONTRIBUTING.md).

## License

Barks is free software, released under the [GNU General Public License v3.0 or later](LICENSE). You may modify and share it, but any modified version you distribute must be released under the same license, with its source code.
