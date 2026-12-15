# Barks

*Every hero has something to say.*

Barks makes your character speak up on their own, the way characters do in games: a battle cry as a fight begins, a word of thanks when a stranger buffs you, a blessing as you buff someone, a few words of comfort as you heal them, a polite answer when they thank you.

In game development, these short, spontaneous lines are called *barks*. Barks is made for **World of Warcraft: Forever**, and speaks **English** and **French**.

## When your character speaks

| Reaction | When | Where |
|---|---|---|
| Battle cries | At the first attack of a fight | /say or /yell |
| Thanks | When another player buffs you | /say or whisper |
| Blessings | When you buff another player | /say or whisper |
| Healing words | When you heal another player | /say or whisper |
| Politeness | When a player you just buffed or healed thanks you | /say or whisper |

Each kind of reaction has its own chance to trigger, chat channel and cooldown, and can come with an emote, or be an emote only, without a word. Barks avoids repeating what it said recently.

## Words that fit your character

A night elf priest prays to Elune, a Forsaken one no longer prays to the Light, a dwarf offers the first round, an orc shouts *Lok'tar*. Reactions can belong to a class, a race or a faction, and Barks only picks the ones that fit your character. You choose how often these lore lines are preferred over common ones.

For a lighter tone, Barks also knows a good number of **nods and references**, from famous films and games to Shakespeare, Cyrano or Henri IV. One switch turns them off for strict roleplay.

## Make it yours

The **reactions window** lists every line and emote Barks may use:

- add your own lines and emotes, for one or several classes, races or factions;
- change any of them, or remove the ones you do not like, built-in ones included;
- keep only your own reactions if you prefer, or restore the built-in ones at any time.

Your choices are kept for good, and the new reactions of later versions still reach you.

Emotes are either written after your name, like `/e`, or one of the game's own emotes, like `/bow`.

## To name, or not to name

Some players like to say *"Thank you, Arthas!"*, others prefer a plain *"Thank you!"*. One option decides whether your character says the name of the person they speak to. Barks adapts its reactions either way.

## No setup needed

Barks does not need a list of your spells: it recognizes your blessings and heals by itself the first time you cast them. If it ever gets one wrong, `/barks learn` corrects it.

Barks only answers the thanks of a player you just buffed or healed, whether they say it, whisper it or use `/thank` or `/bow` on you: it never butts into an ordinary conversation, and answers each player at most once every few minutes.

Outside instances, the game only lets an addon speak aloud right after a key press or a click. Thanks and answers said in /say therefore wait for your next action, and are dropped if none comes within a few seconds; whispered thanks are sent at once.

To thank a stranger, Barks has to know who buffed you, and the game only tells it for your target, your group, or a player whose nameplate is shown: turn on friendly nameplates to thank more people.

## Getting started

- `/barks` opens the options, also found in *Options > AddOns > Barks*.
- `/barks reactions` opens the reactions window.
- `/barks test <category>` previews a few lines, for you only.
- `/barks help` lists every command.

If something does not work as expected, `/barks log` shows what Barks did, and `/barks debug` explains each of its decisions in the chat. The journal is also saved in `WTF/Account/<account>/SavedVariables/Barks.lua`: attach it to your bug report.

## Feedback

Barks is free software, released under the GNU General Public License v3.0 or later. Its source code, issue tracker and translation guide are on GitHub: https://github.com/RomainDel59/Barks

## Thanking the author

Barks is free. If you enjoy it, you can thank its author by sending some in-game gold to **Romanops Waldhari**, on the RP-PvE realm of WoW Forever.
