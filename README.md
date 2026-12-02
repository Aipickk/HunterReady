# Battle Ready

**For World of Warcraft: Forever.** Out of combat, Battle Ready checks what your character needs before a pull, for every class and specialization, and shows a small reminder with one-click fixes. It used to be Hunter Ready: Hunters keep everything they had. On CurseForge, the project is called **Battle Ready Forever**.

## Class and specialization

- Your class and specialization are detected automatically (class, then the talent tree with the most points).
- You can pick another one by hand, in the window (Status and Options tabs) and in the game menu (Options > AddOns > Battle Ready). The choice is saved for each character. "Automatic" or `/pret auto` goes back to the detection.

## What it checks

- **Warrior**: Battle Shout; the stance of your specialization (Battle for Arms, Berserker for Fury, Defensive for Protection).
- **Paladin**: an aura (Concentration for Holy, Devotion for Protection, Retribution for Retribution); Righteous Fury for Protection, and a warning when another specialization leaves it on in a group; your own Blessing; Blessings on your group members (Might for Warriors, Rogues and Hunters, Wisdom for the others, Kings as a second choice; Greater Blessing for the whole class when you have Symbols of Kings); Oath of Light (Holy); Symbols of Kings in stock.
- **Hunter**: aspect (Cheetah or Pack still on), pet (out, alive, happy, healthy), ammo, Hunter's Mark on elites and bosses, Trueshot Aura, and the Pets tab (best pets, where to tame them, abilities).
- **Rogue**: a poison on each weapon (Instant on the main hand, Deadly on the off hand by default, with what you have in your bags), Flash Powder, Blinding Powder (optional).
- **Priest**: Power Word: Fortitude and Divine Spirit on you and your group (Prayer for the whole group with candles), Inner Fire, Shadowform (Shadow), Shadow Protection (optional), candles in stock.
- **Shaman**: weapon imbue (Windfury for Enhancement, Flametongue for Elemental and Restoration), Lightning Shield or Water Shield (Restoration), the Earth, Fire, Water and Air Totems in your bags, an Ankh for Reincarnation.
- **Mage**: Arcane Intellect on you and your group (Arcane Brilliance with Arcane Powder), Mage Armor or Ice Armor, Ice Barrier (Frost), a mana gem, conjured water, Arcane Powder in stock.
- **Warlock**: a demon out (Succubus for Affliction, Felhunter for Demonology, Imp for Destruction; an active Demonic Sacrifice counts), Demon Armor or Demon Skin, Soul Link, a Healthstone, a Soulstone (used on someone or ready in your bags), a Firestone or Spellstone on your weapon, Soul Shards.
- **Druid**: Mark of the Wild on you and your group (Gift of the Wild with its reagents), Thorns (Feral tank), the form of your specialization (Moonkin, Cat or Dire Bear).
- **Everyone with a melee weapon**: a stone or oil on your weapon (optional, off by default).

Spells are checked only once you know them; before that, the tile shows the level where you learn them.

## One-click fixes

- Each reminder has a button: cast the buff (on the group member who lacks it), use the group version, apply a poison, stone or oil from your bags, summon your demon, create a Healthstone, Soulstone, mana gem or water, call or feed your pet, equip ammo, remove Righteous Fury...
- The buttons follow the game's rules: they only change out of combat, and the reminder hides as soon as combat starts.

## What changed in Forever (taken into account)

- Blessings last one hour, Blessing of Kings is baseline, Salvation is no longer a Blessing.
- Divine Spirit is baseline at level 30; Omen of Clarity is now passive.
- Shaman imbues last 60 minutes and stack with stones and oils; Water Shield is a Restoration talent.
- Firestone and Spellstone are weapon imbues; poisons stack with stones.
- Trueshot Aura has new lower ranks; Aspect of the Beast has new ranks.
- Pets can no longer receive player buffs, so only players are checked.

## How it behaves

- The reminder only shows when something is missing, and only out of combat.
- Stances, forms, aspects, shouts and Ice Barrier are only checked with an enemy targeted, inside a dungeon or raid, or during a ready check (option).
- During a ready check, the reminder shows every check for a few seconds.
- Hidden while you are mounted, on a flight path, dead or in a vehicle.
- Everything can be turned on or off in the Options tab: each check, group buffs, the sound and its volume, the chat message, the lock.
- When the game hides some data (Forever uses Midnight's addon restrictions), the check is skipped instead of guessing.
- Spell and item names come from the game, so they appear in your client's language. The interface is in English and French.

## Your settings are kept

Battle Ready is the same addon as Hunter Ready (same folder, same saved settings): your positions, sound, volume, ammo limit and Hunter checks are kept as they were.

## Commands

- `/pret` or `/bready`: show or hide the window (`/chasseur` and `/hready` still work)
- `/pret check`: show the reminder now
- `/pret auto`: detect class and specialization again
- `/pret reset`: move the windows back to their default position
- `/pret minimap`: show or hide the minimap button
- `/pret help`: list the commands

## Install

Copy the `HunterReady` folder into `World of Warcraft\_forever_\Interface\AddOns`, then restart the game. (The folder keeps its name so your settings and CurseForge updates keep working.)

## Minimap button and settings

- Left click on the minimap button opens or closes the window, right click opens the settings, and you can drag it around the minimap.
- Battle Ready has its own page in the game menu: Options > AddOns > Battle Ready.

## Sources

Spells, ranks, levels, reagents and items come from the Wowhead WoW Forever database (class ability and talent lists, item lists, 2 December 2026) and Blizzard's WoW Forever class deep dives. Spells and items are referenced by their ID.

## Names in French

On a French client, the names of the beasts to tame (Hunter Pets tab) are shown in French. They come from the French World of Warcraft Classic database of pfQuest (github.com/shagu/pfQuest, MIT license) and from Wowhead's French pages.

## Fonts

The window uses Cinzel Decorative and Spectral, under the SIL Open Font License (license files in Media/Fonts).

## License

MIT. Made by Aipickk.

---

# Prêt au combat

**Pour World of Warcraft: Forever.** Hors combat, Prêt au combat vérifie ce dont ton personnage a besoin avant d'engager un combat, pour toutes les classes et toutes les spécialisations, et affiche un petit rappel avec des corrections en un clic. C'était Chasseur prêt : les Chasseurs gardent tout ce qu'ils avaient. Sur CurseForge, le projet s'appelle **Battle Ready Forever**.

## Classe et spécialisation

- Ta classe et ta spécialisation sont détectées automatiquement (la classe, puis l'arbre de talents qui a le plus de points).
- Tu peux en choisir une autre à la main, dans la fenêtre (onglets État et Réglages) et dans le menu du jeu (Options > AddOns > Prêt au combat). Le choix est enregistré pour chaque personnage. « Automatique » ou `/pret auto` revient à la détection.

## Ce qu'il vérifie

- **Guerrier** : Cri de guerre ; la posture de ta spécialisation (combat pour Armes, berserker pour Fureur, défensive pour Protection).
- **Paladin** : une aura (Concentration pour Sacré, Dévotion pour Protection, Vindicte pour Vindicte) ; Fureur vertueuse pour Protection, et un avertissement quand une autre spécialisation la laisse active en groupe ; ta propre bénédiction ; les bénédictions des membres de ton groupe (Puissance pour les Guerriers, Voleurs et Chasseurs, Sagesse pour les autres, Rois en second choix ; bénédiction supérieure pour toute la classe quand tu as des Symboles des rois) ; le Serment de Sacré (Oath of Light, talent Sacré) ; les Symboles des rois en réserve.
- **Chasseur** : aspect (Guépard ou Meute encore actif), familier (invoqué, vivant, heureux, en forme), munitions, Marque du chasseur sur les élites et les boss, Aura de précision, et l'onglet Familiers (meilleurs familiers, où les apprivoiser, techniques).
- **Voleur** : un poison sur chaque arme (Instantané en main droite, Mortel en main gauche par défaut, avec ce que tu as dans tes sacs), Poudre éclipsante, Poudre aveuglante (en option).
- **Prêtre** : Mot de pouvoir : Robustesse et Esprit divin sur toi et ton groupe (Prière pour tout le groupe avec des bougies), Feu intérieur, Forme d'Ombre (Ombre), Protection contre l'Ombre (en option), bougies en réserve.
- **Chaman** : arme imprégnée (Furie-des-vents pour Amélioration, Langue de feu pour Élémentaire et Restauration), Bouclier de foudre ou Bouclier d'eau (Restauration), les totems de terre, de feu, d'eau et d'air dans tes sacs, un Ankh pour la Réincarnation.
- **Mage** : Intelligence des Arcanes sur toi et ton groupe (Illumination des Arcanes avec de la Poudre des arcanes), Armure du mage ou Armure de glace, Barrière de glace (Givre), une gemme de mana, de l'eau invoquée, de la Poudre des arcanes en réserve.
- **Démoniste** : un démon invoqué (Succube pour Affliction, Chasseur corrompu pour Démonologie, Diablotin pour Destruction ; un Sacrifice démoniaque actif compte), Armure démoniaque ou Peau de démon, Lien spirituel, une Pierre de soins, une Pierre d'âme (posée sur quelqu'un ou prête dans tes sacs), une Pierre de feu ou de sort sur ton arme, des Fragments d'âme.
- **Druide** : Marque du fauve sur toi et ton groupe (Don du fauve avec ses composants), Épines (Farouche tank), la forme de ta spécialisation (sélénien, félin ou ours redoutable).
- **Toute arme de mêlée** : une pierre ou une huile sur ton arme (en option, désactivé par défaut).

Les sorts ne sont vérifiés qu'une fois appris ; avant, la tuile indique le niveau où tu les apprends.

## Corrections en un clic

- Chaque rappel a un bouton : lancer l'amélioration (sur le membre du groupe qui ne l'a pas), utiliser la version de groupe, appliquer un poison, une pierre ou une huile de tes sacs, invoquer ton démon, créer une Pierre de soins, une Pierre d'âme, une gemme de mana ou de l'eau, appeler ou nourrir ton familier, équiper des munitions, retirer la Fureur vertueuse…
- Les boutons respectent les règles du jeu : ils ne changent qu'hors combat, et le rappel se cache dès que le combat commence.

## Ce qui a changé dans Forever (pris en compte)

- Les bénédictions durent une heure, la Bénédiction des rois est de base, le Salut n'est plus une bénédiction.
- Esprit divin est de base au niveau 30 ; Augure de clarté est désormais passif.
- Les imprégnations du Chaman durent 60 minutes et s'ajoutent aux pierres et huiles ; Bouclier d'eau est un talent Restauration.
- Pierre de feu et Pierre de sort sont des imprégnations d'arme ; les poisons s'ajoutent aux pierres.
- L'Aura de précision a de nouveaux rangs inférieurs ; l'Aspect de la bête a de nouveaux rangs.
- Les familiers ne peuvent plus recevoir les améliorations des joueurs : seuls les joueurs sont vérifiés.

## Comment il se comporte

- Le rappel n'apparaît que s'il manque quelque chose, et seulement hors combat.
- Les postures, formes, aspects, cris et la Barrière de glace ne sont vérifiés qu'avec un ennemi ciblé, en donjon ou en raid, ou pendant un appel « prêt » (option).
- Pendant un appel « prêt », le rappel montre toutes les vérifications pendant quelques secondes.
- Caché quand tu es sur ta monture, en vol, mort ou dans un véhicule.
- Tout se règle dans l'onglet Réglages : chaque vérification, les améliorations de groupe, le son et son volume, le message dans le chat, le verrouillage.
- Quand le jeu cache certaines données (Forever applique les restrictions d'addons de Midnight), la vérification est ignorée au lieu de deviner.
- Les noms des sorts et des objets viennent du jeu, dans la langue de ton client. L'interface est en français et en anglais.

## Tes réglages sont gardés

Prêt au combat est le même addon que Chasseur prêt (même dossier, mêmes réglages enregistrés) : tes positions, ton son, ton volume, ta limite de munitions et tes vérifications de Chasseur restent comme avant.

## Commandes

- `/pret` ou `/bready` : afficher ou cacher la fenêtre (`/chasseur` et `/hready` marchent toujours)
- `/pret verif` : afficher le rappel tout de suite
- `/pret auto` : détecter à nouveau la classe et la spécialisation
- `/pret reset` : replacer les fenêtres à leur position par défaut
- `/pret minicarte` : afficher ou cacher le bouton de la minicarte
- `/pret aide` : lister les commandes

## Installation

Copie le dossier `HunterReady` dans `World of Warcraft\_forever_\Interface\AddOns`, puis relance le jeu. (Le dossier garde son nom pour que tes réglages et les mises à jour CurseForge continuent de marcher.)

## Bouton de la minicarte et réglages

- Clic gauche sur le bouton de la minicarte pour ouvrir ou fermer la fenêtre, clic droit pour les réglages, et tu peux le faire glisser autour de la minicarte.
- Prêt au combat a sa propre page dans le menu du jeu : Options > AddOns > Prêt au combat.

## Sources

Les sorts, rangs, niveaux, composants et objets viennent de la base Wowhead de WoW Forever (listes des techniques et talents de chaque classe, listes d'objets, 2 décembre 2026) et des présentations détaillées des classes de WoW Forever par Blizzard. Les sorts et objets sont désignés par leur ID.

## Noms en français

Sur un client français, les noms des bêtes à apprivoiser (onglet Familiers du Chasseur) sont en français. Ils viennent de la base française de World of Warcraft Classic de pfQuest (github.com/shagu/pfQuest, licence MIT) et des pages françaises de Wowhead.

## Polices

La fenêtre utilise Cinzel Decorative et Spectral, sous licence SIL Open Font License (fichiers de licence dans Media/Fonts).

## Licence

MIT. Créé par Aipickk.
