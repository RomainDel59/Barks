<p align="center"><img src="media/logo-400.png" alt="Barks logo" width="200"></p>

# Barks

*Every hero has something to say.*

Barks is a World of Warcraft addon that makes your character speak up on their own, the way characters do in games: a battle cry as a fight begins, a word of thanks when a stranger buffs you, a blessing as you buff someone, a few words of comfort as you heal them, a polite answer when they thank you.

In game development, these short, spontaneous lines are called *barks*.

Barks is made for **World of Warcraft: Forever** (interface 1.60.1).

## What it does

Barks speaks in five situations, each with its own category of lines:

| Category | When | Where |
|---|---|---|
| Battle cries | At the first attack of a fight (10% of fights by default) | /say or /yell |
| Thanks | When another player buffs you (see below) | /say or whisper |
| Blessings | When you buff another player | /say or whisper |
| Healing | When you heal another player | /say or whisper |
| Politeness | When a player you just buffed or healed thanks you (see below) | /say or whisper |

Each category has its own chance, channel, cooldown and an optional emote performed with the line. Its channel can also be *Emote only*: the character then performs one of the category's emotes, without a line.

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

Barks does not need to know your spells. Any harmful spell or auto-attack opens a fight. Whether a friendly spell is a blessing or a heal, Barks learns the first time you cast it: a spell whose description says that it heals is a heal; otherwise Barks looks at its target right after, and a spell that left your buff on it is a blessing. Spells that only affect you, such as seals, are left aside. If Barks ever gets a spell wrong, you can correct it with `/barks learn`. In combat and in instances the game sometimes hides this information, and Barks then waits for a later cast.

### Who gets thanked

Barks thanks a player when one of their buffs appears on you. The game only tells an addon who cast a buff when it can point at that player: your target, a member of your group, or a player whose nameplate is shown. Showing friendly nameplates therefore lets Barks thank strangers it would otherwise not recognize.

### Answering thanks

Barks answers a thank-you only from a player you buffed or healed in the last minute, so that it never butts into an ordinary conversation. It recognizes their thanks in `/say`, in a whisper, which it answers by whisper, or as the game's `/thank` or `/bow` aimed at you. Thanks are recognized in English and in the language of your game. Each player is answered at most once every five minutes, so that two players with Barks who helped each other do not thank each other endlessly.

### Why some lines wait for a key press

Outside instances, the game only lets an addon `/say` or `/yell` from inside a key press or a click made by the player. Battle cries, blessings and heals come from your own action buttons, so they are said at once. Thanks and replies to thanks are a reaction to someone else's spell or words: whispers are sent at once, while a line in `/say`, or an emote, waits for your next key press or click (moving counts) and is dropped if none comes within a few seconds.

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
| `/barks log [count \| clear]` | Show the last entries of the journal (20 by default), or clear it |
| `/barks debug` | Turn the debug mode on or off |

Categories are `battlecry`, `thanks`, `blessing`, `heal` and `welcome` (politeness). In a reaction, `%t` stands for the target's name and `%n` for yours; put the part that names the target between braces, as explained in *Naming your target*.

Examples:

```
/barks add battlecry class=PALADIN For Northshire!
/barks add thanks race=Dwarf,Gnome Ye're a true friend of Ironforge{, %t}!
/barks emote add heal class=PRIEST murmurs a prayer{ for %t}.
/barks learn ignore Battle Shout
```

Class tokens: `WARRIOR`, `PALADIN`, `HUNTER`, `ROGUE`, `PRIEST`, `SHAMAN`, `MAGE`, `WARLOCK`, `DRUID`.
Race tokens: `Human`, `Dwarf`, `NightElf`, `Gnome`, `Draenei`, `Orc`, `Scourge` (Forsaken), `Tauren`, `Troll`, `BloodElf`.
Game emote tokens: `APPLAUD`, `BOW`, `CHARGE`, `CHEER`, `CLAP`, `FLEX`, `GLARE`, `GREET`, `HAIL`, `KNEEL`, `NOD`, `PRAY`, `ROAR`, `SALUTE`, `SMILE`, `THANK`, `WAVE`, `WELCOME`.

## When something goes wrong

Barks keeps a journal of what it does: when it loads, the spells it learns, the reactions you change, and every error, with the details needed to fix it. Errors are also announced in the chat, once each. Read the last entries with `/barks log`.

To understand why a line was or was not said, turn on the debug mode with `/barks debug`: every decision (the spell cast, the chance roll, the cooldown, the line chosen, or why none was) is then shown in grey in the chat and kept in the journal, until you turn it off.

The journal keeps its last 2000 entries in `WTF/Account/<account>/SavedVariables/Barks.lua`, in your game folder. The game writes this file on `/reload` or when you log out, so do one of them before sending it along with a bug report.

## Contributing

To deploy a working copy to the game or to translate Barks into your language, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Thanking the author

Barks is free. If you enjoy it, you can thank its author by sending some in-game gold to **Romanops Waldhari**, on the RP-PvE realm of WoW Forever.

## License

Barks is free software, released under the [GNU General Public License v3.0 or later](LICENSE). You may modify and share it, but any modified version you distribute must be released under the same license, with its source code.
