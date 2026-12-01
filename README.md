# Hunter Ready

**For World of Warcraft: Forever.** Out of combat, Hunter Ready checks what your Hunter needs before a pull and shows a small reminder with one-click fixes.

## What it checks

- **Aspect**: no aspect at all, or Aspect of the Cheetah / Aspect of the Pack still on (you get dazed when hit). One click casts Aspect of the Hawk.
- **Pet**: no pet out or pet dead. Buttons to call or revive it.
- **Pet happiness**: content (100% damage) or unhappy (75% damage) instead of happy (125%). One click feeds it with food from your bags that it likes.
- **Pet health**: pet below 70% health. One click casts Mend Pet.
- **Ammo**: no ammo equipped, out of ammo, or below your limit (200 by default). If you have ammo in your bags but none equipped, one click equips it.
- **Hunter's Mark**: your elite or boss target is not marked. One click marks it.
- **Trueshot Aura**: if you know it and it is not active.

## Pets tab

- Best pet families for **leveling**, **dungeons** and **PvP**, from Wowhead's Best Hunter Pets guide for WoW Forever: Cat and Raptor deal the most damage, Carrion Bird has Demoralizing Screech, Spider has Web for PvP.
- For each one: what it eats, and the two best beasts you can tame at your level, with their zone, level, rare or elite, and fast attack speed.
- Your current pet: its family and level, and whether a better family exists for what you are doing.
- Abilities to teach your pet at its level (Claw, Bite, Dash, Prowl, Savage Rend...): the best rank it can learn and a beast you can tame now to learn it from. The rest (Growl, Natural Armor, Great Stamina, resistances) comes from the pet trainer.
- With the Lone Wolf talent, the Dungeons view reminds you to dismiss your pet for 20% more damage.
- Data from Wowhead's WoW Forever Hunter Pets tool (701 tameable beasts).

## How it behaves

- The reminder only shows when something is missing, and only out of combat. It hides itself as soon as combat starts.
- The aspect check only runs when an enemy is targeted, inside a dungeon or raid, or during a ready check, so you can travel with Cheetah in peace.
- During a ready check, the reminder shows every check for a few seconds, even when everything is fine.
- Hidden while you are mounted, on a flight path, dead or in a vehicle.
- Everything is optional in the Options tab: each check, the ammo limit, the sound, the chat message, and the lock.
- **Sound volume** from 0 to 100% with a Test button, in the Options tab and in the game menu: Options > AddOns > Hunter Ready. The chime is the addon's own sound, so its volume does not change other game sounds.
- When the game hides some data (Forever uses Midnight's addon restrictions), the check is skipped instead of guessing.
- Spell names come from the game, so they appear in your client's language. The interface is in English and French.

## Commands

- `/hready` or `/chasseur`: show or hide the window (status, pets and options)
- `/hready check`: show the reminder now
- `/hready reset`: move the windows back to their default position
- `/hready help`: list the commands

You can also open it from the addon button next to the minimap.

## Install

Copy the `HunterReady` folder into `World of Warcraft\_forever_\Interface\AddOns`, then restart the game.

## Minimap button and settings

- A button sits around the minimap: left click opens or closes the window, right click opens the settings, and you can drag it around the minimap.
- Hunter Ready has its own page in the game menu: Options > AddOns > Hunter Ready.
- To hide or show the minimap button: the checkbox on that page, or `/hready minimap`.

## License

MIT. Made by Aipickk.

## Names in French

On a French client, the names of the beasts to tame are shown in French. They come from the French World of Warcraft Classic database of pfQuest (github.com/shagu/pfQuest, MIT license) and from Wowhead's French pages. Beasts that WoW Forever added since Classic keep their English name for now.

## Fonts

The window uses Cinzel Decorative and Spectral, under the SIL Open Font License (license files in Media/Fonts).

---

# Chasseur prêt

**Pour World of Warcraft: Forever.** Hors combat, Chasseur prêt vérifie ce dont ton Chasseur a besoin avant d'engager un combat, et affiche un petit rappel avec des corrections en un clic.

## Ce qu'il vérifie

- **Aspect** : aucun aspect actif, ou Aspect du guépard / Aspect de la meute encore actif (tu es hébété si on te frappe). Un clic lance l'Aspect du faucon.
- **Familier** : aucun familier invoqué, ou familier mort. Des boutons pour l'appeler ou le ranimer.
- **Humeur du familier** : satisfait (100 % de dégâts) ou mécontent (75 % de dégâts) au lieu d'heureux (125 %). Un clic le nourrit avec une nourriture de tes sacs qu'il aime.
- **Vie du familier** : familier sous 70 % de vie. Un clic lance Guérison du familier.
- **Munitions** : aucune munition équipée, plus de munitions, ou moins que ta limite (200 par défaut). Si tu as des munitions dans tes sacs mais aucune équipée, un clic les équipe.
- **Marque du chasseur** : ta cible élite ou boss n'est pas marquée. Un clic la marque.
- **Aura de précision** : si tu la connais et qu'elle n'est pas active.

## Onglet Familiers

- Les meilleures familles de familiers pour la **montée en niveau**, les **donjons** et le **JcJ**, d'après le guide « Best Hunter Pets » de Wowhead pour WoW Forever : le Félin et le Raptor font le plus de dégâts, le Charognard a Hurlement démoralisant, l'Araignée a Toile pour le JcJ.
- Pour chacune : ce qu'elle mange, et les deux meilleures bêtes que tu peux apprivoiser à ton niveau, avec leur zone, leur niveau, si elles sont rares ou élites, et leur vitesse d'attaque rapide.
- Ton familier actuel : sa famille et son niveau, et s'il existe une meilleure famille pour ce que tu fais.
- Les techniques à apprendre à ton familier à son niveau (Griffe, Morsure, Célérité, Rôder, Pourfendeur sauvage…) : le meilleur rang qu'il peut apprendre et une bête à apprivoiser maintenant pour l'apprendre. Le reste (Grondement, Armure naturelle, Endurance supérieure, résistances) s'apprend chez le maître des familiers.
- Avec le talent Loup solitaire, la vue Donjons te rappelle de renvoyer ton familier pour faire 20 % de dégâts en plus.
- Données de l'outil Hunter Pets de Wowhead pour WoW Forever (701 bêtes apprivoisables).

## Comment il se comporte

- Le rappel n'apparaît que s'il manque quelque chose, et seulement hors combat. Il se cache dès que le combat commence.
- L'aspect n'est vérifié que si un ennemi est ciblé, en donjon ou en raid, ou pendant un appel « prêt ». Tu peux donc voyager en Guépard tranquillement.
- Pendant un appel « prêt », le rappel montre toutes les vérifications pendant quelques secondes, même quand tout va bien.
- Caché quand tu es sur ta monture, en vol, mort ou dans un véhicule.
- Tout est réglable dans l'onglet « Réglages » : chaque vérification, la limite de munitions, le son, le message dans le chat et le verrouillage.
- **Volume du son** de 0 à 100 % avec un bouton Tester, dans l'onglet « Réglages » et dans le menu du jeu : Options > AddOns > Chasseur prêt. Le carillon est le son propre de l'addon : changer son volume ne touche pas aux autres sons du jeu.
- Quand le jeu cache certaines données (Forever applique les restrictions d'addons de Midnight), la vérification est ignorée au lieu de deviner.
- Les noms des sorts viennent du jeu, dans la langue de ton client. L'interface est en français et en anglais.

## Commandes

- `/chasseur` ou `/hready` : afficher ou cacher la fenêtre (état, familiers et réglages)
- `/chasseur verif` : afficher le rappel tout de suite
- `/chasseur reset` : replacer les fenêtres à leur position par défaut
- `/chasseur aide` : lister les commandes

Tu peux aussi l'ouvrir depuis le bouton des addons à côté de la minicarte.

## Installation

Copie le dossier `HunterReady` dans `World of Warcraft\_forever_\Interface\AddOns`, puis relance le jeu.

## Bouton de la minicarte et réglages

- Un bouton se trouve autour de la minicarte : clic gauche pour ouvrir ou fermer la fenêtre, clic droit pour les réglages, et tu peux le faire glisser autour de la minicarte.
- Chasseur prêt a sa propre page dans le menu du jeu : Options > AddOns > Chasseur prêt.
- Pour cacher ou afficher le bouton de la minicarte : la case de cette page, ou `/chasseur minicarte`.

## Licence

MIT. Créé par Aipickk.

## Noms en français

Sur un client français, les noms des bêtes à apprivoiser sont en français. Ils viennent de la base française de World of Warcraft Classic de pfQuest (github.com/shagu/pfQuest, licence MIT) et des pages françaises de Wowhead. Les bêtes que WoW Forever a ajoutées depuis Classic gardent leur nom anglais pour l'instant.

## Polices

La fenêtre utilise Cinzel Decorative et Spectral, sous licence SIL Open Font License (fichiers de licence dans Media/Fonts).
