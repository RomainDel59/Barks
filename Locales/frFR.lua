-- Interface strings, in French.

if GetLocale() ~= "frFR" then return end

local _, ns = ...
local L = ns.L

-- Categories
L.CAT_battlecry = "Cris de guerre"
L.CAT_thanks = "Remerciements"
L.CAT_blessing = "Bénédictions"
L.CAT_heal = "Soins"

L.CAT_DESC_battlecry = "À la première attaque d'un combat."
L.CAT_DESC_thanks = "Quand un autre joueur vous améliore."
L.CAT_DESC_blessing = "Quand vous améliorez un autre joueur."
L.CAT_DESC_heal = "Quand vous soignez un autre joueur."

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
L.FUN = "Inclure les références et clins d'œil"
L.FUN_TIP = "Des répliques comme « Vous ne passerez pas ! » ou « Leeroy Jenkins ! ». Désactivez pour un jeu de rôle strict."
L.NAME_TARGET = "Nommer la cible dans mes répliques"
L.NAME_TARGET_TIP = "Désactivez pour ne jamais dire le nom du joueur à qui vous parlez ni de votre ennemi. Les emotes nomment toujours leur cible."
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
L.EMOTE_TIP = "Accompagner la réplique d'une émote."
L.COOLDOWN_TIP = "Temps minimal entre deux répliques de cette catégorie."
L.TEST = "Tester"
L.TEST_TIP = "Affiche quelques répliques dans votre fenêtre de discussion, pour vous seul. Rien n'est envoyé."
L.OPTIONS_FOOTER = "Tapez /barks help pour les commandes : ajouter vos répliques, tester, ou apprendre un sort à Barks."
L.SECONDS = "%d s"

-- Messages
L.ENABLED = "activé."
L.DISABLED = "désactivé."
L.PREVIEW = "Aperçu de %s (visible par vous seul) :"
L.NO_LINE = "Aucune réplique disponible pour cette catégorie."
L.UNKNOWN_CATEGORY = "Catégorie « %s » inconnue. Catégories possibles : %s."
L.UNKNOWN_KIND = "Type « %s » inconnu. Types possibles : blessing (bénédiction), heal (soin), ignore (ignorer)."
L.UNKNOWN_FILTER = "Valeur « %s » inconnue pour %s. Valeurs possibles : %s."
L.ADDED = "Réplique ajoutée à %s."
L.REMOVED = "Réplique retirée de %s."
L.NO_SUCH_LINE = "Il n'y a pas de réplique numéro %s dans %s."
L.CUSTOM_LIST = "Vos répliques pour %s :"
L.CUSTOM_EMPTY = "Vous n'avez ajouté aucune réplique à %s."
L.MISSING_TEXT = "Écrivez le texte de la réplique après la catégorie."
L.SPELLS_HEADER = "Sorts connus de Barks :"
L.SPELLS_EMPTY = "Barks n'a encore appris aucun sort. Lancez vos améliorations et vos soins sur quelqu'un : il les apprend en les voyant."
L.SPELL_SET = "%s comptera désormais comme %s."
L.SPELL_FORGOTTEN = "%s oublié. Barks l'apprendra de nouveau la prochaine fois que vous le lancerez."
L.SPELL_LEARNED_SUFFIX = "appris"
L.SPELL_SET_SUFFIX = "défini par vous"
L.KEYBOARD_DEFERRED = "L'écoute du clavier démarrera à la sortie du combat."

L.HELP = {
    "/barks - ouvrir les options",
    "/barks on | off - activer ou désactiver Barks",
    "/barks test <catégorie> - aperçu de quelques répliques, pour vous seul",
    "/barks say <catégorie> - dire une réplique maintenant (fonctionne dans une macro)",
    "/barks add <catégorie> [class=X] [race=Y] [faction=Z] <texte> - ajouter votre réplique (%t = la cible, %n = votre nom, {...} = partie omise quand la cible n'est pas nommée)",
    "/barks list <catégorie> - lister vos répliques",
    "/barks remove <catégorie> <numéro> - retirer une de vos répliques",
    "/barks spells - lister les sorts connus de Barks",
    "/barks learn <blessing|heal|ignore> <nom du sort> - dire à Barks ce qu'est un sort",
    "/barks forget <nom du sort> - oublier ce que Barks sait d'un sort",
    "Catégories : battlecry (cri), thanks (merci), blessing (bénédiction), heal (soin)",
}
