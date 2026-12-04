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

L.CAT_DESC_battlecry = "At the first attack of a fight."
L.CAT_DESC_thanks = "When another player buffs you."
L.CAT_DESC_blessing = "When you buff another player."
L.CAT_DESC_heal = "When you heal another player."

-- Chat channels
L.CHANNEL_SAY = "Say"
L.CHANNEL_YELL = "Yell"
L.CHANNEL_WHISPER = "Whisper"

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
L.NAME_TARGET_TIP = "Turn off to never say the name of the player you speak to or of your enemy. Emotes still name their target."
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
L.EMOTE_TIP = "Also perform an emote with the line."
L.COOLDOWN_TIP = "Minimum time between two lines of this category."
L.TEST = "Test"
L.TEST_TIP = "Shows a few lines in your chat window only. Nothing is sent."
L.OPTIONS_FOOTER = "Type /barks help for commands: add your own lines, test, or teach Barks a spell."
L.SECONDS = "%ds"

-- Messages
L.ENABLED = "enabled."
L.DISABLED = "disabled."
L.PREVIEW = "Preview of %s (only you can see this):"
L.NO_LINE = "No line available for this category."
L.UNKNOWN_CATEGORY = "Unknown category \"%s\". Use one of: %s."
L.UNKNOWN_KIND = "Unknown kind \"%s\". Use one of: blessing, heal, ignore."
L.UNKNOWN_FILTER = "Unknown value \"%s\" for %s. Valid values: %s."
L.ADDED = "Line added to %s."
L.REMOVED = "Line removed from %s."
L.NO_SUCH_LINE = "There is no line number %s in %s."
L.CUSTOM_LIST = "Your lines for %s:"
L.CUSTOM_EMPTY = "You have not added any line to %s."
L.MISSING_TEXT = "Write the text of the line after the category."
L.SPELLS_HEADER = "Spells Barks knows:"
L.SPELLS_EMPTY = "Barks has not learned any spell yet. Cast your buffs and heals on someone: it learns them as it sees them."
L.SPELL_SET = "%s will now count as %s."
L.SPELL_FORGOTTEN = "%s forgotten. Barks will learn it again the next time you cast it."
L.SPELL_LEARNED_SUFFIX = "learned"
L.SPELL_SET_SUFFIX = "set by you"
L.KEYBOARD_DEFERRED = "Keyboard listener will start when you leave combat."

L.HELP = {
    "/barks - open the options",
    "/barks on | off - turn Barks on or off",
    "/barks test <category> - preview a few lines, for you only",
    "/barks say <category> - speak a line now (works in macros)",
    "/barks add <category> [class=X] [race=Y] [faction=Z] <text> - add your own line (%t = target, %n = your name, {...} = part left out when the target is not named)",
    "/barks list <category> - list your own lines",
    "/barks remove <category> <number> - remove one of your lines",
    "/barks spells - list the spells Barks knows",
    "/barks learn <blessing|heal|ignore> <spell name> - tell Barks what a spell is",
    "/barks forget <spell name> - forget what Barks knows about a spell",
    "Categories: battlecry, thanks, blessing, heal",
}
