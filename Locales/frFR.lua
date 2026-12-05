-- Interface strings, in French.

if GetLocale() ~= "frFR" then return end

local _, ns = ...
local L = ns.L

-- Categories
L.CAT_battlecry = "Cris de guerre"
L.CAT_thanks = "Remerciements"
L.CAT_blessing = "Bénédictions"
L.CAT_heal = "Soins"
L.CAT_welcome = "Politesse"

L.CAT_DESC_battlecry = "À la première attaque d'un combat."
L.CAT_DESC_thanks = "Quand un autre joueur vous améliore."
L.CAT_DESC_blessing = "Quand vous améliorez un autre joueur."
L.CAT_DESC_heal = "Quand vous soignez un autre joueur."
L.CAT_DESC_welcome = "Quand un joueur que vous venez d'aider vous remercie."

-- Chat channels
L.CHANNEL_SAY = "Dire"
L.CHANNEL_YELL = "Crier"
L.CHANNEL_WHISPER = "Chuchoter"

-- Spell kinds
L.KIND_blessing = "bénédiction"
L.KIND_heal = "soin"
L.KIND_ignore = "ignoré"

-- Options panel
L.OPTIONS_SUBTITLE = "Votre personnage prend la parole de lui-même. Les répliques sont tirées au hasard selon votre classe et votre race."
L.ENABLE = "Activer Barks"
L.USE_DEFAULTS = "Utiliser les répliques fournies"
L.USE_DEFAULTS_TIP = "Désactivez pour n'entendre que les répliques que vous avez ajoutées."
L.FUN = "Inclure les clins d'œil"
L.FUN_TIP = "Des répliques comme « Vous ne passerez pas ! » ou « Leeroy Jenkins ! ». Désactivez pour un jeu de rôle strict."
L.NAME_TARGET = "Nommer la cible dans mes répliques"
L.NAME_TARGET_TIP = "Désactivez pour ne jamais dire le nom du joueur à qui vous parlez ni de votre ennemi, dans les répliques et les emotes écrites. Les emotes du jeu visent toujours leur cible."
L.THANK_GROUP = "Remercier aussi les membres de mon groupe"
L.THANK_GROUP_TIP = "Les membres d'un groupe s'améliorent sans cesse. Par défaut, seuls les inconnus sont remerciés."
L.LORE_RATIO = "Répliques de lore"
L.LORE_RATIO_TIP = "Fréquence à laquelle une réplique propre à votre classe ou à votre race est préférée à une réplique commune, quand les deux existent."
L.HEADER_CATEGORY = "Catégorie"
L.HEADER_ON = "Actif"
L.HEADER_CHANCE = "Chance"
L.HEADER_CHANNEL = "Canal"
L.HEADER_EMOTE = "Émote"
L.HEADER_COOLDOWN = "Délai"
L.CHANCE_TIP = "Chance qu'une occasion donne lieu à une réplique."
L.CHANNEL_TIP = "Cliquez pour changer le canal de la réplique."
L.ENABLE_TIP = "Désactivez pour que votre personnage se taise. Vos réglages et vos réactions sont conservés."
L.CATEGORY_ON_TIP = "Activer ou désactiver cette catégorie."
L.COLON = " : "
L.CHANNEL_DESC_SAY = "entendu par les joueurs proches."
L.CHANNEL_DESC_YELL = "entendu plus loin, en rouge."
L.CHANNEL_DESC_WHISPER = "lu seulement par le joueur à qui vous parlez."
L.CHOOSE_EMOTE_TIP = "Cliquez pour choisir une des emotes du jeu."
L.ADD_TIP = "Ajoute cette réaction à la liste."
L.SAVE_TIP = "Enregistre vos modifications de la réaction sélectionnée."
L.REACTION_KIND_TIP_lines = "Ce que dit votre personnage."
L.REACTION_KIND_TIP_emotes = "Ce que fait votre personnage, affiché comme une emote avec la réplique quand l'option Emote de la catégorie est cochée."
L.EMOTE_TIP = "Accompagner la réplique d'une émote."
L.COOLDOWN_TIP = "Temps minimal entre deux répliques de cette catégorie."
L.TEST = "Tester"
L.TEST_TIP = "Affiche quelques répliques dans votre fenêtre de discussion, pour vous seul. Rien n'est envoyé."
L.OPTIONS_FOOTER = "La fenêtre des réactions permet d'ajouter, de modifier ou de retirer répliques et emotes. Tapez /barks help pour les commandes."
L.SECONDS = "%d s"

-- Messages
L.ENABLED = "activé."
L.DISABLED = "désactivé."
L.PREVIEW = "Aperçu de %s (visible par vous seul) :"
L.NO_LINE = "Aucune réplique disponible pour cette catégorie."
L.UNKNOWN_CATEGORY = "Catégorie « %s » inconnue. Catégories possibles : %s."
L.UNKNOWN_KIND = "Type « %s » inconnu. Types possibles : blessing (bénédiction), heal (soin), ignore (ignorer)."
L.UNKNOWN_FILTER = "Valeur « %s » inconnue pour %s. Valeurs possibles : %s."
L.ADDED_lines = "Réplique ajoutée à %s."
L.ADDED_emotes = "Emote ajoutée à %s."
L.REMOVED_lines = "Réplique retirée de %s."
L.REMOVED_emotes = "Emote retirée de %s."
L.NO_SUCH_LINE = "Il n'y a pas de numéro %s parmi vos réactions pour %s."
L.CUSTOM_LIST_lines = "Vos répliques pour %s :"
L.CUSTOM_LIST_emotes = "Vos emotes pour %s :"
L.CUSTOM_EMPTY_lines = "Vous n'avez ajouté aucune réplique à %s."
L.CUSTOM_EMPTY_emotes = "Vous n'avez ajouté aucune emote à %s."
L.MISSING_TEXT = "Écrivez le texte de la réplique après la catégorie."
L.SPELLS_HEADER = "Sorts connus de Barks :"
L.SPELLS_EMPTY = "Barks n'a encore appris aucun sort. Lancez vos améliorations et vos soins sur quelqu'un : il les apprend en les voyant."
L.SPELL_SET = "%s comptera désormais comme %s."
L.SPELL_FORGOTTEN = "%s oublié. Barks l'apprendra de nouveau la prochaine fois que vous le lancerez."
L.SPELL_LEARNED_SUFFIX = "appris"
L.SPELL_SET_SUFFIX = "défini par vous"
L.SEE_LOG = "(détails : /barks log)"
L.LOG_HEADER = "Dernières %d entrées du journal (gardé dans WTF/Account/<compte>/SavedVariables/Barks.lua) :"
L.LOG_EMPTY = "Le journal est vide."
L.LOG_CLEARED = "Journal vidé."
L.DEBUG_ON = "mode debug activé : chaque décision est affichée en gris et gardée dans le journal."
L.DEBUG_OFF = "mode debug désactivé."
L.KEYBOARD_DEFERRED = "L'écoute du clavier démarrera à la sortie du combat."

-- Validation
L.EMPTY_TEXT = "Écrivez d'abord le texte."
L.TEXT_TOO_LONG = "Le texte est trop long : %d caractères au plus."
L.UNBALANCED_BRACES = "Chaque { doit avoir son }."
L.NO_EMOTE_CHOSEN = "Choisissez d'abord une emote du jeu."
L.UNKNOWN_EMOTE = "Emote du jeu inconnue « %s »."
L.EMOTE_USAGE = "Utilisation : /barks emote add|list|remove <catégorie> ..."

-- Reactions window
L.OPEN_EDITOR = "Réactions..."
L.OPEN_EDITOR_TIP = "Voir, ajouter, modifier ou retirer les répliques et les emotes de chaque catégorie, y compris celles fournies."
L.EDITOR_TITLE = "Réactions de Barks"
L.REACTION_KIND_lines = "Répliques"
L.REACTION_KIND_emotes = "Emotes"
L.NEW_REACTION = "Nouvelle réaction"
L.EDIT_REACTION = "Modifier cette réaction"
L.WRITTEN_EMOTE = "Emote écrite"
L.WRITTEN_EMOTE_TIP = "Un texte affiché après votre nom, comme /e."
L.GAME_EMOTE = "Emote du jeu"
L.GAME_EMOTE_TIP = "Une des emotes du jeu, comme quand vous tapez /saluer. Elle vise toujours votre cible."
L.GAME_EMOTE_PREVIEW = "Joue l'emote du jeu « %s », vers votre cible."
L.CHOOSE_EMOTE = "Choisir une emote..."
L.TEXT_LABEL = "Texte"
L.TEXT_HELP_LINES = "%t est le nom de votre cible, %n le vôtre. Mettez entre accolades la partie qui nomme la cible, comme dans Merci{, %t}., pour que la réplique puisse encore être dite quand vous choisissez de ne pas nommer votre cible."
L.TEXT_HELP_EMOTES = "Écrit après votre nom. %t est le nom de votre cible. Mettez entre accolades la partie qui nomme la cible, comme dans salue{ %t} d'un signe de tête., pour que l'emote serve encore quand vous choisissez de ne pas nommer votre cible."
L.FILTER_class = "Classe"
L.FILTER_race = "Race"
L.FILTER_faction = "Faction"
L.FILTER_TIP = "La réaction n'est utilisée que par les personnages qui correspondent. Plusieurs valeurs peuvent être cochées."
L.ALL = "Toutes"
L.YOUR_CHARACTER = "votre personnage"
L.REFERENCE = "Clin d'œil"
L.REFERENCE_TIP = "Dit seulement quand les clins d'œil sont inclus dans les options."
L.PREVIEW_TITLE = "Aperçu"
L.PREVIEW_WITH = "Avec le nom :"
L.PREVIEW_WITHOUT = "Sans le nom :"
L.PREVIEW_NOT_SAID = "non utilisée, car le nom est hors des accolades"
L.SAMPLE_NAME = "Arthas"
L.ADD = "Ajouter"
L.SAVE = "Enregistrer"
L.NEW = "Nouvelle"
L.NEW_TIP = "Commencer une nouvelle réaction."
L.ADDED_REACTION = "Réaction ajoutée."
L.SAVED = "Réaction enregistrée."
L.REMOVED_REACTION = "Réaction retirée."
L.REMOVE_TIP = "Retirer cette réaction. Une réaction fournie revient avec « Restaurer les réactions fournies »."
L.BUILTIN = "Fournie"
L.OWN = "La vôtre"
L.COUNT = "%d réactions."
L.RESTORE_BUILTINS = "Restaurer les réactions fournies"
L.RESTORE_BUILTINS_TIP = "Fait revenir toutes les réactions fournies de cette liste que vous avez retirées."
L.REMOVE_BUILTINS = "Supprimer les réactions fournies"
L.REMOVE_BUILTINS_TIP = "Ne garde que vos propres réactions dans cette liste. Les réactions ajoutées par les futures versions de Barks n'y apparaîtront pas non plus, tant que vous ne les restaurez pas."
L.BUILTINS_RESTORED = "Réactions fournies restaurées."
L.BUILTINS_REMOVED = "Réactions fournies supprimées."
L.BUILTINS_REMOVED_NOTE = "Réactions fournies supprimées de cette liste."
L.BUILTINS_OFF_NOTE = "Les réactions fournies sont désactivées dans les options."

-- Classes, races and factions
L.CLASS_WARRIOR = "Guerrier"
L.CLASS_PALADIN = "Paladin"
L.CLASS_HUNTER = "Chasseur"
L.CLASS_ROGUE = "Voleur"
L.CLASS_PRIEST = "Prêtre"
L.CLASS_SHAMAN = "Chaman"
L.CLASS_MAGE = "Mage"
L.CLASS_WARLOCK = "Démoniste"
L.CLASS_DRUID = "Druide"
L.RACE_Human = "Humain"
L.RACE_Dwarf = "Nain"
L.RACE_NightElf = "Elfe de la nuit"
L.RACE_Gnome = "Gnome"
L.RACE_Draenei = "Draeneï"
L.RACE_Orc = "Orc"
L.RACE_Scourge = "Réprouvé"
L.RACE_Tauren = "Tauren"
L.RACE_Troll = "Troll"
L.RACE_BloodElf = "Elfe de sang"
L.FACTION_Alliance = "Alliance"
L.FACTION_Horde = "Horde"

-- Game emotes
L.EMOTE_APPLAUD = "Applaudir"
L.EMOTE_BOW = "S'incliner"
L.EMOTE_CHARGE = "Charger"
L.EMOTE_CHEER = "Acclamer"
L.EMOTE_CLAP = "Taper des mains"
L.EMOTE_FLEX = "Montrer ses muscles"
L.EMOTE_GLARE = "Lancer un regard noir"
L.EMOTE_GREET = "Saluer"
L.EMOTE_HAIL = "Héler"
L.EMOTE_KNEEL = "S'agenouiller"
L.EMOTE_NOD = "Hocher la tête"
L.EMOTE_PRAY = "Prier"
L.EMOTE_ROAR = "Rugir"
L.EMOTE_SALUTE = "Saluer militairement"
L.EMOTE_SMILE = "Sourire"
L.EMOTE_THANK = "Remercier"
L.EMOTE_WAVE = "Faire signe de la main"
L.EMOTE_WELCOME = "Souhaiter la bienvenue"

L.HELP = {
    "/barks - ouvrir les options",
    "/barks on | off - activer ou désactiver Barks",
    "/barks test <catégorie> - aperçu de quelques répliques, pour vous seul",
    "/barks say <catégorie> - dire une réplique maintenant (fonctionne dans une macro)",
    "/barks add <catégorie> [class=X] [race=Y] [faction=Z] [ref=yes] <texte> - ajouter votre réplique (%t = la cible, %n = votre nom, {...} = partie omise quand la cible n'est pas nommée)",
    "/barks list <catégorie> - lister vos répliques",
    "/barks remove <catégorie> <numéro> - retirer une de vos répliques",
    "/barks emote add|list|remove ... - la même chose pour les emotes ; token=BOW joue une emote du jeu",
    "/barks reactions - ouvrir la fenêtre des réactions",
    "/barks spells - lister les sorts connus de Barks",
    "/barks learn <blessing|heal|ignore> <nom du sort> - dire à Barks ce qu'est un sort",
    "/barks forget <nom du sort> - oublier ce que Barks sait d'un sort",
    "/barks log [nombre | clear] - afficher les dernières entrées du journal, ou le vider",
    "/barks debug - activer ou désactiver le mode debug : chaque décision est affichée et gardée dans le journal",
    "Catégories : battlecry (cri), thanks (merci), blessing (bénédiction), heal (soin), welcome (politesse)",
}
