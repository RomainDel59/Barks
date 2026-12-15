-- Interface strings, in English. English is the default language: any string
-- that a translation leaves out falls back to the text below.

local _, ns = ...

local L = {}
ns.L = L

-- Categories
L.CAT_battlecry = "Battle cries"
L.CAT_thanks = "Thanks"
L.CAT_blessing = "Blessings"
L.CAT_heal = "Healing"
L.CAT_welcome = "Politeness"

L.CAT_DESC_battlecry = "At the first attack of a fight."
L.CAT_DESC_thanks = "When another player buffs you."
L.CAT_DESC_blessing = "When you buff another player."
L.CAT_DESC_heal = "When you heal another player."
L.CAT_DESC_welcome = "When a player you just buffed or healed thanks you."

-- Chat channels
L.CHANNEL_SAY = "Say"
L.CHANNEL_YELL = "Yell"
L.CHANNEL_WHISPER = "Whisper"
L.CHANNEL_NONE = "Emote only"

-- Spell kinds
L.KIND_blessing = "blessing"
L.KIND_heal = "healing"
L.KIND_ignore = "ignored"

-- Options panel
L.OPTIONS_SUBTITLE = "Your character speaks up on their own. Lines are picked at random for your class and race."
L.ENABLE = "Enable Barks"
L.USE_DEFAULTS = "Use the built-in lines"
L.USE_DEFAULTS_TIP = "Turn off to hear only the lines you added yourself."
L.FUN = "Include pop-culture references"
L.FUN_TIP = "Lines such as \"You shall not pass!\" or \"Leeroy Jenkins!\". Turn off for strict roleplay."
L.NAME_TARGET = "Name the target in my lines"
L.NAME_TARGET_TIP = "Turn off to never say the name of the player you speak to or of your enemy, in lines and written emotes. Game emotes always face their target."
L.THANK_GROUP = "Also thank members of my group"
L.THANK_GROUP_TIP = "Group members buff each other all the time. By default, only strangers are thanked."
L.LORE_RATIO = "Lore lines"
L.LORE_RATIO_TIP = "How often a line tied to your class or race is chosen over a common line, when both exist."
L.HEADER_CATEGORY = "Category"
L.HEADER_ON = "On"
L.HEADER_CHANCE = "Chance"
L.HEADER_CHANNEL = "Channel"
L.HEADER_EMOTE = "Emote"
L.HEADER_COOLDOWN = "Cooldown"
L.CHANCE_TIP = "Chance that an occasion leads to a line."
L.CHANNEL_TIP = "Click to change where the line is spoken."
L.ENABLE_TIP = "Turn off to keep your character silent. Your settings and reactions are kept."
L.CATEGORY_ON_TIP = "Turn this category on or off."
L.COLON = ": "
L.CHANNEL_DESC_SAY = "heard by players nearby."
L.CHANNEL_DESC_YELL = "heard further away, in red."
L.CHANNEL_DESC_WHISPER = "read only by the player you speak to."
L.CHANNEL_DESC_NONE = "no line, only an emote of the category."
L.CHOOSE_EMOTE_TIP = "Click to choose one of the game's emotes."
L.ADD_TIP = "Adds this reaction to the list."
L.SAVE_TIP = "Saves your changes to the selected reaction."
L.REACTION_KIND_TIP_lines = "What your character says."
L.REACTION_KIND_TIP_emotes = "What your character does, shown as an emote with the line when the category's Emote option is checked, or alone when its channel is Emote only."
L.EMOTE_TIP = "Also perform an emote with the line. Always on when the channel is Emote only."
L.COOLDOWN_TIP = "Minimum time between two lines of this category."
L.TEST = "Test"
L.TEST_TIP = "Shows a few lines, or emotes when the channel is Emote only, in your chat window only. Nothing is sent."
L.OPTIONS_FOOTER = "Use the reactions window to add, change or remove lines and emotes. Type /barks help for the commands."
L.SECONDS = "%ds"

-- Messages
L.ENABLED = "enabled."
L.DISABLED = "disabled."
L.PREVIEW = "Preview of %s (only you can see this):"
L.NO_LINE = "No line available for this category."
L.NO_EMOTE = "No emote available for this category."
L.UNKNOWN_CATEGORY = "Unknown category \"%s\". Use one of: %s."
L.UNKNOWN_KIND = "Unknown kind \"%s\". Use one of: blessing, heal, ignore."
L.UNKNOWN_FILTER = "Unknown value \"%s\" for %s. Valid values: %s."
L.ADDED_lines = "Line added to %s."
L.ADDED_emotes = "Emote added to %s."
L.REMOVED_lines = "Line removed from %s."
L.REMOVED_emotes = "Emote removed from %s."
L.NO_SUCH_LINE = "There is no number %s among your reactions for %s."
L.CUSTOM_LIST_lines = "Your lines for %s:"
L.CUSTOM_LIST_emotes = "Your emotes for %s:"
L.CUSTOM_EMPTY_lines = "You have not added any line to %s."
L.CUSTOM_EMPTY_emotes = "You have not added any emote to %s."
L.MISSING_TEXT = "Write the text of the line after the category."
L.SPELLS_HEADER = "Spells Barks knows:"
L.SPELLS_EMPTY = "Barks has not learned any spell yet. Cast your buffs and heals on someone: it learns them as it sees them."
L.SPELL_SET = "%s will now count as %s."
L.SPELL_FORGOTTEN = "%s forgotten. Barks will learn it again the next time you cast it."
L.SPELL_LEARNED_SUFFIX = "learned"
L.SPELL_SET_SUFFIX = "set by you"
L.SEE_LOG = "(details: /barks log)"
L.LOG_HEADER = "Last %d entries of the journal (kept in WTF/Account/<account>/SavedVariables/Barks.lua):"
L.LOG_EMPTY = "The journal is empty."
L.LOG_CLEARED = "Journal cleared."
L.DEBUG_ON = "debug mode on: every decision is shown in grey and kept in the journal."
L.DEBUG_OFF = "debug mode off."
L.KEYBOARD_DEFERRED = "Keyboard listener will start when you leave combat."

-- Validation
L.EMPTY_TEXT = "Write the text first."
L.TEXT_TOO_LONG = "The text is too long: %d characters at most."
L.UNBALANCED_BRACES = "Each { needs its }."
L.NO_EMOTE_CHOSEN = "Choose a game emote first."
L.UNKNOWN_EMOTE = "Unknown game emote \"%s\"."
L.EMOTE_USAGE = "Usage: /barks emote add|list|remove <category> ..."

-- Reactions window
L.OPEN_EDITOR = "Reactions..."
L.OPEN_EDITOR_TIP = "See, add, change or remove the lines and emotes of each category, built-in ones included."
L.EDITOR_TITLE = "Barks reactions"
L.REACTION_KIND_lines = "Lines"
L.REACTION_KIND_emotes = "Emotes"
L.NEW_REACTION = "New reaction"
L.EDIT_REACTION = "Change this reaction"
L.WRITTEN_EMOTE = "Written emote"
L.WRITTEN_EMOTE_TIP = "A text shown after your name, like /e."
L.GAME_EMOTE = "Game emote"
L.GAME_EMOTE_TIP = "One of the game's emotes, as when you type /bow. It always faces your target."
L.GAME_EMOTE_PREVIEW = "Plays the game emote \"%s\", facing your target."
L.CHOOSE_EMOTE = "Choose an emote..."
L.TEXT_LABEL = "Text"
L.TEXT_HELP_LINES = "%t is your target's name, %n yours. Put the part that names the target between braces, as in Thank you{, %t}., so that the line can still be said when you choose not to name your target."
L.TEXT_HELP_EMOTES = "Written after your name. %t is your target's name. Put the part that names the target between braces, as in nods{ to %t}., so that the emote can still be used when you choose not to name your target."
L.FILTER_class = "Class"
L.FILTER_race = "Race"
L.FILTER_faction = "Faction"
L.FILTER_TIP = "The reaction is only used by characters that match. Several values can be checked."
L.ALL = "All"
L.YOUR_CHARACTER = "your character"
L.REFERENCE = "Pop-culture reference"
L.REFERENCE_TIP = "Said only when pop-culture references are included in the options."
L.PREVIEW_TITLE = "Preview"
L.PREVIEW_WITH = "With the name:"
L.PREVIEW_WITHOUT = "Without the name:"
L.PREVIEW_NOT_SAID = "not used, as the name is outside braces"
L.SAMPLE_NAME = "Arthas"
L.ADD = "Add"
L.SAVE = "Save"
L.NEW = "New"
L.NEW_TIP = "Start a new reaction."
L.ADDED_REACTION = "Reaction added."
L.SAVED = "Reaction saved."
L.REMOVED_REACTION = "Reaction removed."
L.REMOVE_TIP = "Remove this reaction. A built-in one comes back with \"Restore built-in reactions\"."
L.BUILTIN = "Built-in"
L.OWN = "Yours"
L.COUNT = "%d reactions."
L.RESTORE_BUILTINS = "Restore built-in reactions"
L.RESTORE_BUILTINS_TIP = "Brings back every built-in reaction of this list that you removed."
L.REMOVE_BUILTINS = "Remove built-in reactions"
L.REMOVE_BUILTINS_TIP = "Keeps only your own reactions in this list. Built-in reactions added by later versions of Barks will not appear either, until you restore them."
L.BUILTINS_RESTORED = "Built-in reactions restored."
L.BUILTINS_REMOVED = "Built-in reactions removed."
L.BUILTINS_REMOVED_NOTE = "Built-in reactions removed from this list."
L.BUILTINS_OFF_NOTE = "Built-in reactions are turned off in the options."

-- Classes, races and factions
L.CLASS_WARRIOR = "Warrior"
L.CLASS_PALADIN = "Paladin"
L.CLASS_HUNTER = "Hunter"
L.CLASS_ROGUE = "Rogue"
L.CLASS_PRIEST = "Priest"
L.CLASS_SHAMAN = "Shaman"
L.CLASS_MAGE = "Mage"
L.CLASS_WARLOCK = "Warlock"
L.CLASS_DRUID = "Druid"
L.RACE_Human = "Human"
L.RACE_Dwarf = "Dwarf"
L.RACE_NightElf = "Night Elf"
L.RACE_Gnome = "Gnome"
L.RACE_Draenei = "Draenei"
L.RACE_Orc = "Orc"
L.RACE_Scourge = "Forsaken"
L.RACE_Tauren = "Tauren"
L.RACE_Troll = "Troll"
L.RACE_BloodElf = "Blood Elf"
L.FACTION_Alliance = "Alliance"
L.FACTION_Horde = "Horde"

-- Game emotes
L.EMOTE_APPLAUD = "Applaud"
L.EMOTE_BOW = "Bow"
L.EMOTE_CHARGE = "Charge"
L.EMOTE_CHEER = "Cheer"
L.EMOTE_CLAP = "Clap"
L.EMOTE_FLEX = "Flex"
L.EMOTE_GLARE = "Glare"
L.EMOTE_GREET = "Greet"
L.EMOTE_HAIL = "Hail"
L.EMOTE_KNEEL = "Kneel"
L.EMOTE_NOD = "Nod"
L.EMOTE_PRAY = "Pray"
L.EMOTE_ROAR = "Roar"
L.EMOTE_SALUTE = "Salute"
L.EMOTE_SMILE = "Smile"
L.EMOTE_THANK = "Thank"
L.EMOTE_WAVE = "Wave"
L.EMOTE_WELCOME = "Welcome"

L.HELP = {
    "/barks - open the options",
    "/barks on | off - turn Barks on or off",
    "/barks test <category> - preview a few lines, for you only",
    "/barks say <category> - speak a line now (works in macros)",
    "/barks add <category> [class=X] [race=Y] [faction=Z] [ref=yes] <text> - add your own line (%t = target, %n = your name, {...} = part left out when the target is not named)",
    "/barks list <category> - list your own lines",
    "/barks remove <category> <number> - remove one of your lines",
    "/barks emote add|list|remove ... - the same for emotes; token=BOW plays a game emote",
    "/barks reactions - open the reactions window",
    "/barks spells - list the spells Barks knows",
    "/barks learn <blessing|heal|ignore> <spell name> - tell Barks what a spell is",
    "/barks forget <spell name> - forget what Barks knows about a spell",
    "/barks log [count | clear] - show the last entries of the journal, or clear it",
    "/barks debug - turn the debug mode on or off: every decision is shown and kept in the journal",
    "Categories: battlecry, thanks, blessing, heal, welcome",
}
