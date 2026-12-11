# Changelog

## 2.0.4

- Fix: since 2.0.2, the reminder stopped refreshing after its first update. It could stay on screen outside combat (for example on "Ready to fight" after a check) and no longer followed your buffs live. It refreshes again every 2 seconds and only shows when something is missing or a buff has less than 3 minutes left.
- The window's texts are now redrawn every time a window opens, instead of at most 20 times per session.

## 2.0.3

- Fix: some texts of the window still stayed empty the first time it opened after launching the game. The window now switches its texts to the game's font for an instant and back to its own font, which makes the game draw them (tested in game).

## 2.0.2

- Fix: the first time you opened the window after logging in, some of its texts could stay empty until a /reload. The window's fonts now load as soon as you log in, and its texts are written again once the fonts are ready.

## 2.0.1

- Hunter, Pets tab: Lone Wolf now says 15% more damage without a pet (was 20%), after the WoW Forever class hotfixes of December 2026.

## 2.0.0

- Hunter Ready becomes **Battle Ready**: one addon for every class of WoW Forever. Your class and specialization are detected automatically, and you can pick another one by hand in the window and in the game menu (saved per character).
- Reminders before a fight for each class and specialization: Warrior shout and stance; Paladin aura, Righteous Fury, Blessings on you and your group, Symbols of Kings; Rogue poisons on both weapons and powders; Priest Fortitude, Divine Spirit, Inner Fire, Shadowform, candles; Shaman imbue, shield, totems and Ankh; Mage Intellect, armor, Ice Barrier, mana gem, water, Arcane Powder; Warlock demon, armor, Soul Link, Healthstone, Soulstone, Firestone or Spellstone, Soul Shards; Druid Mark of the Wild, Thorns, form and reagents; a stone or oil on any weapon (optional).
- One-click fixes for each reminder: cast the buff on the group member who lacks it, use the group version, apply a poison, stone or oil from your bags, summon your demon, create a stone, gem or water, remove Righteous Fury.
- Group buffs: you and your group members in range are checked (option).
- WoW Forever changes taken into account: one-hour Blessings, Kings baseline, Divine Spirit at 30, 60-minute Shaman imbues, Water Shield, Firestone and Spellstone as weapon imbues, poisons with stones, new ranks of Trueshot Aura and Aspect of the Beast.
- Hunters keep everything: same checks, Pets tab, settings and positions. All Hunter Ready settings are kept.
- New commands `/pret` and `/bready`, and `/pret auto` to detect class and specialization again; `/chasseur` and `/hready` still work.
- New logo. Texts are drawn again when they change and when a window opens, so they never stay blank.

## 1.5.3

- Pets tab, French client: the beasts to tame now have their French name ("Ombregriffe", "Flagellant solécaille"). Beasts WoW Forever added since Classic keep their English name for now.

## 1.5.2

- State page: when the game hides your pet's health, the empty health bar under the tiles is hidden too.

## 1.5.1

- State page: taller tiles, so their second line no longer runs out of the tile; in French the "Pet happiness" and "Hunter's Mark" tiles get short names ("Humeur", "Marque") so they are no longer cut.
- Pets tab: zone names without the English name in brackets, decimal comma in French ("attaque 1,5 s"), and a shorter source line.
- French: numbers and their % sign stay on the same line.

## 1.5.0

- New layout: the tabs are three round buttons in the header.
- Status tab: a summary of how many things to fix, the pet's mood as a three-step selector, one tile per check (in two columns), your pet's health, and a large button that shows the reminder with its one-click fixes.
- Options: round check boxes. Pets: the use selector matches the mood selector.

## 1.4.0

- New look, "Elven ranger": deep forest green with fine gold corner flourishes, in the main window and the check panel, so it can be recognised at a glance.
- New fonts: Cinzel Decorative for titles and Spectral for text (SIL Open Font License, in Media\Fonts). If the game can't load them, it keeps its own font.

## 1.3.0

- New **Pets** tab: best pet families for leveling, dungeons and PvP (Wowhead's Best Hunter Pets guide for WoW Forever), what they eat, and the two best beasts you can tame at your level with zone, level, rare/elite and attack speed.
- Your current pet's family and level, and whether a better family exists for what you are doing.
- Abilities to teach your pet: best rank for its level and a beast you can tame now to learn it from.
- Lone Wolf reminder in the Dungeons view.

## 1.2.0

- Minimap button: left click opens or closes the window, right click opens the settings, drag it to move it around the minimap.
- Option to hide the minimap button, and new command `/hready minimap`.

## 1.1.0

- Sound volume setting (0 to 100%, steps of 10) with a Test button.
- New settings page in the game menu: Options > AddOns > Hunter Ready.
- New original alert chime, replacing the raid warning sound.

## 1.0.0

- First release for WoW Forever (interface 16001).
- Out-of-combat reminder for Hunters: aspect, pet, pet happiness, pet health, ammo, Hunter's Mark and Trueshot Aura.
- One-click fixes: cast Aspect of the Hawk, call or revive the pet, feed it, heal it, equip ammo, mark the target.
- Ready-check summary of every check.
- Status and Options tabs, English and French.

---

# Journal des modifications

## 2.0.4

- Correction : depuis la 2.0.2, le rappel ne se mettait plus à jour après son premier affichage. Il pouvait rester à l'écran hors combat (par exemple sur « Prêt à combattre » après une vérification) et ne suivait plus tes améliorations en direct. Il se met de nouveau à jour toutes les 2 secondes et ne s'affiche que s'il manque quelque chose ou qu'il reste moins de 3 minutes à une amélioration.
- Les textes de la fenêtre sont maintenant redessinés à chaque ouverture d'une fenêtre, au lieu de 20 fois au plus par session.

## 2.0.3

- Correction : certains textes de la fenêtre restaient encore vides à la première ouverture après le lancement du jeu. La fenêtre passe un instant ses textes sur la police du jeu puis revient à sa propre police, ce qui oblige le jeu à les dessiner (testé en jeu).

## 2.0.2

- Correction : à la première ouverture de la fenêtre après la connexion, certains textes pouvaient rester vides jusqu'à un /reload. Les polices se chargent maintenant dès la connexion, et les textes sont réécrits une fois les polices prêtes.

## 2.0.1

- Chasseur, onglet Familiers : Loup solitaire indique maintenant 15 % de dégâts en plus sans familier (au lieu de 20 %), après les correctifs de classe de WoW Forever de décembre 2026.

## 2.0.0

- Chasseur prêt devient **Prêt au combat** : un seul addon pour toutes les classes de WoW Forever. Ta classe et ta spécialisation sont détectées automatiquement, et tu peux en choisir une autre à la main dans la fenêtre et dans le menu du jeu (enregistré par personnage).
- Rappels avant le combat pour chaque classe et spécialisation : cri et posture du Guerrier ; aura, Fureur vertueuse, bénédictions sur toi et ton groupe, Symboles des rois du Paladin ; poisons sur les deux armes et poudres du Voleur ; Robustesse, Esprit divin, Feu intérieur, Forme d'Ombre, bougies du Prêtre ; imprégnation, bouclier, totems et Ankh du Chaman ; Intelligence, armure, Barrière de glace, gemme de mana, eau, Poudre des arcanes du Mage ; démon, armure, Lien spirituel, Pierre de soins, Pierre d'âme, Pierre de feu ou de sort, Fragments d'âme du Démoniste ; Marque du fauve, Épines, forme et composants du Druide ; une pierre ou une huile sur toute arme (en option).
- Corrections en un clic pour chaque rappel : lancer l'amélioration sur le membre du groupe qui ne l'a pas, utiliser la version de groupe, appliquer un poison, une pierre ou une huile de tes sacs, invoquer ton démon, créer une pierre, une gemme ou de l'eau, retirer la Fureur vertueuse.
- Améliorations de groupe : toi et les membres de ton groupe à portée êtes vérifiés (option).
- Changements de WoW Forever pris en compte : bénédictions d'une heure, Rois de base, Esprit divin au niveau 30, imprégnations du Chaman de 60 minutes, Bouclier d'eau, Pierre de feu et Pierre de sort comme imprégnations d'arme, poisons avec les pierres, nouveaux rangs de l'Aura de précision et de l'Aspect de la bête.
- Les Chasseurs gardent tout : mêmes vérifications, onglet Familiers, réglages et positions. Tous les réglages de Chasseur prêt sont repris.
- Nouvelles commandes `/pret` et `/bready`, et `/pret auto` pour détecter à nouveau la classe et la spécialisation ; `/chasseur` et `/hready` marchent toujours.
- Nouveau logo. Les textes sont redessinés quand ils changent et à l'ouverture d'une fenêtre, pour ne jamais rester vides.

## 1.5.3

- Onglet Familiers, client français : les bêtes à apprivoiser ont maintenant leur nom français (« Ombregriffe », « Flagellant solécaille »). Les bêtes ajoutées par WoW Forever depuis Classic gardent leur nom anglais pour l'instant.

## 1.5.2

- Page État : quand le jeu cache la vie de ton familier, la barre de vie vide sous les tuiles est cachée aussi.

## 1.5.1

- Page État : tuiles plus hautes, leur deuxième ligne ne dépasse plus ; les tuiles « Humeur du familier » et « Marque du chasseur » prennent des noms courts (« Humeur », « Marque ») pour ne plus être coupées.
- Onglet Familiers : noms de zone sans le nom anglais entre parenthèses, virgule décimale (« attaque 1,5 s ») et ligne de source plus courte.
- Les nombres et leur signe % restent sur la même ligne.

## 1.5.0

- Nouvelle mise en forme : les onglets sont trois boutons ronds dans l'en-tête.
- Onglet État : le nombre de choses à corriger, l'humeur du familier en sélecteur à trois crans, une tuile par vérification (sur deux colonnes), la vie de ton familier, et un grand bouton qui affiche le rappel avec ses corrections en un clic.
- Réglages : cases à cocher rondes. Familiers : le choix de l'usage reprend le style du sélecteur d'humeur.

## 1.4.0

- Nouvelle apparence, « Rôdeur elfe » : vert forêt profond avec de fines équerres dorées dans les coins, dans la fenêtre et dans le panneau de vérification, pour la reconnaître au premier coup d'œil.
- Nouvelles polices : Cinzel Decorative pour les titres et Spectral pour le texte (licence SIL Open Font License, dans Media\Fonts). Si le jeu ne peut pas les charger, il garde sa propre police.

## 1.3.0

- Nouvel onglet **Familiers** : meilleures familles pour la montée en niveau, les donjons et le JcJ (guide « Best Hunter Pets » de Wowhead pour WoW Forever), ce qu'elles mangent, et les deux meilleures bêtes à apprivoiser à ton niveau avec zone, niveau, rare/élite et vitesse d'attaque.
- Famille et niveau de ton familier actuel, et s'il existe une meilleure famille pour ce que tu fais.
- Techniques à apprendre à ton familier : meilleur rang pour son niveau et une bête à apprivoiser maintenant pour l'apprendre.
- Rappel Loup solitaire dans la vue Donjons.

## 1.2.0

- Bouton autour de la minicarte : clic gauche pour ouvrir ou fermer la fenêtre, clic droit pour les réglages, glisser pour le déplacer.
- Option pour cacher le bouton de la minicarte, et nouvelle commande `/chasseur minicarte`.

## 1.1.0

- Réglage du volume du son (de 0 à 100 %, par pas de 10) avec un bouton Tester.
- Nouvelle page de réglages dans le menu du jeu : Options > AddOns > Chasseur prêt.
- Nouveau carillon d'alerte original, à la place du son d'avertissement de raid.

## 1.0.0

- Première version pour WoW Forever (interface 16001).
- Rappel hors combat pour les Chasseurs : aspect, familier, humeur du familier, vie du familier, munitions, Marque du chasseur et Aura de précision.
- Corrections en un clic : lancer l'Aspect du faucon, appeler ou ranimer le familier, le nourrir, le soigner, équiper des munitions, marquer la cible.
- Résumé de toutes les vérifications pendant un appel « prêt ».
- Onglets « État » et « Réglages », en français et en anglais.
