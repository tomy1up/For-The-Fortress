extends RefCounted
## Séquence approuvée, valeurs d'équilibrage H. Type, quantité, intervalle.
const WAVES: Array = [
	[[1,10,2.5]],
	[[1,10,2.0],[0,8,0.65]],
	[[1,8,1.8],[2,8,1.4]],
	[[3,4,3.0],[0,16,0.5]],
	[[4,6,2.0],[3,4,3.0],[2,8,1.2]],
	[[5,2,4.0],[3,6,2.2],[0,12,0.5]],
	[[6,1,0.0],[5,2,4.0],[4,8,1.6]],
	[[0,24,0.35],[2,12,1.0],[4,8,1.2]],
	[[6,2,5.0],[5,2,4.0],[3,4,2.2],[4,6,1.4]],
	[[7,1,0.0],[6,2,5.0],[2,8,1.0]]
]
const BONUSES: Array[Dictionary] = [
	{"code":"R-01","name":"Armes affûtées","description":"+10 % à tous les dégâts, directs, secondaires et périodiques.","faction_descriptions":["+10 % aux dégâts des tirs et des explosions.","+10 % aux dégâts des impacts, rebonds, explosions et malédictions."]},
	{"code":"R-02","name":"Exercice de tir","description":"+8 % de fréquence d’attaque. Exclut le chaman orc de base et ses spécialisations ; ses alternatives de boutique en profitent.","faction_descriptions":["+8 % de fréquence d’attaque : archer elfe, rôdeur elfe, arbalétrier nain, mousquetaire nain et mage humain. Spécialisations incluses.","+8 % de fréquence d’attaque : lanceur de haches troll, traqueur troll, sapeur gobelin, grenadier gobelin, Brûleur de cendres et Chaman des marais. Le chaman orc de base et ses spécialisations sont exclus."]},
	{"code":"R-03","name":"Postes d’observation","description":"Tous les défenseurs attaquent plus loin. Leur portée augmente de 0,5 : par exemple, de 4 à 4,5 (+12,5 %)."},
	{"code":"R-04","name":"Éclats meurtriers","description":"+20 % aux dégâts des explosions du mage et du sapeur, et des rebonds du lanceur de haches.","faction_descriptions":["+20 % aux dégâts des explosions du mage.","+30 % aux dégâts des rebonds du lanceur de haches et du traqueur troll, et des explosions du sapeur et du grenadier gobelin ; +10 % à leurs impacts."]},
	{"code":"R-05","name":"Propagation","description":"+0,2 au rayon des explosions et à la portée de chaque rebond. Le nombre maximal d’ennemis touchés reste inchangé.","faction_descriptions":["+0,2 au rayon des explosions du mage. Le nombre maximal d’ennemis touchés reste inchangé.","+0,2 au rayon d’explosion du sapeur et du grenadier gobelin, et à la distance des rebonds du lanceur de haches et du traqueur troll. Nombre de cibles inchangé."]},
	{"code":"R-06","name":"Impacts appuyés","description":"+15 % aux dégâts principaux directs. Aucun gain secondaire ou périodique.","faction_descriptions":["+15 % aux dégâts directs des tirs. Les explosions restent inchangées.","+15 % aux dégâts directs. Les rebonds, explosions et malédictions restent inchangés."]},
	{"code":"R-07","name":"Recrues aguerries","description":"+15 % à tous les dégâts des défenseurs de niveaux 1 et 2, actuels et futurs. Le bonus cesse au niveau 3."},
	{"code":"R-08","name":"Vétérans","description":"+12 % à tous les dégâts des défenseurs de niveau 3 ou spécialisés (niveau 4), actuels et futurs.","faction_descriptions":["+12 % à tous les dégâts des défenseurs de niveau 3 ou spécialisés (niveau 4), actuels et futurs.","+20 % à tous les dégâts des défenseurs de niveau 2, 3 ou 4 (spécialisés), actuels et futurs."]},
	{"code":"R-09","name":"Maçonnerie renforcée","description":"+4 PV actuels et maximum de forteresse. Aucun soin automatique ultérieur.","faction_descriptions":["+4 PV actuels et maximum de forteresse. Aucun soin automatique ultérieur.","+4 PV actuels et maximum de forteresse, puis +1 PV à la fin de chaque vague gagnée, sans dépasser le maximum."]},
	{"code":"R-10","name":"Ateliers efficaces","description":"Réduit de 10 % le coût des prochaines améliorations et spécialisations. Le prix final est arrondi à la pièce d’or supérieure.","faction_descriptions":["Réduit de 10 % le coût des prochaines améliorations et spécialisations. Le prix final est arrondi à la pièce d’or supérieure.","Réduit de 30 % le coût des prochaines améliorations et spécialisations. Le prix final est arrondi à la pièce d’or supérieure."]},
	{"code":"R-11","name":"Recrutement organisé","description":"−10 % au prix des achats futurs. Aucun effet rétroactif. Arrondi supérieur."},
	{"code":"R-12","name":"Chasse aux colosses","description":"+20 % à tous les dégâts contre ours, unités lourdes, gardes d’élite et boss : coups directs, explosions, rebonds et malédictions. Priorité des cibles inchangée.","faction_descriptions":["+20 % aux dégâts des tirs et explosions contre ours, unités lourdes, gardes d’élite et boss. Priorité des cibles inchangée.","+20 % aux dégâts des impacts, explosions, rebonds et malédictions contre ours, unités lourdes, gardes d’élite et boss. Priorité des cibles inchangée."]},
	# Bonus 13 à 36 (règles v0.232 ; valeurs et noms de prototype à confirmer). `audience` : « all » (tous les défenseurs, effet selon la cible), « units » (calculé sur la défense actuelle), « immediate », « purchases » ou « upgrades ».
	{"code":"R-13","name":"Salves rapprochées","description":"+25 % à tous les dégâts des défenseurs rapides (intervalle d’attaque de 1,3 s ou moins), actuels et futurs.","effect":"Dégâts +25 %","scope":"Défenseurs à tir rapide.","note":"Intervalle de 1,3 s ou moins.","audience":"units"},
	{"code":"R-14","name":"Coups de maître","description":"+25 % à tous les dégâts des défenseurs lents (intervalle d’attaque de 2,4 s ou plus), actuels et futurs.","effect":"Dégâts +25 %","scope":"Défenseurs à tir lent.","note":"Intervalle de 2,4 s ou plus.","audience":"units"},
	{"code":"R-15","name":"Tir de barrage","description":"+1 victime secondaire maximale pour les défenseurs qui touchent plusieurs ennemis.","faction_descriptions":["+1 victime secondaire maximale des explosions du mage humain.","+1 victime secondaire maximale, et +0,2 au rayon des explosions et à la distance des rebonds de vos trolls et gobelins."],"effect":"+1 cible secondaire","scope":"Défenseurs à effet de zone.","note":"Dégâts inchangés.","audience":"units","horde_card":{"effect":"+1 cible secondaire\nRayon et rebond +0,2","scope":"Défenseurs à effet de zone.","note":"Dégâts inchangés."}},
	{"code":"R-16","name":"Sortilèges durables","description":"+35 % aux dégâts sur la durée.","faction_descriptions":["+35 % aux dégâts de brûlure du Pyromancien humain et de vos autres unités à dégâts sur la durée.","+35 % aux dégâts des malédictions du chaman orc, du Brûleur de cendres et de vos autres unités à dégâts sur la durée, et +8 % à tous les dégâts de tous vos défenseurs."],"effect":"Sur la durée +35 %","scope":"Défenseurs à dégâts sur la durée.","note":"Tirs directs inchangés.","audience":"units","horde_card":{"effect":"Malédictions +35 %\nTous : dégâts +8 %","scope":"Tous vos défenseurs.","note":"Les +8 % valent pour toute l’armée."}},
	{"code":"R-17","name":"Vue dégagée","description":"+20 % à tous les dégâts des défenseurs à longue portée (portée de base de 4,5 ou plus), actuels et futurs.","faction_descriptions":["+20 % à tous les dégâts des défenseurs à longue portée (portée de base de 4,5 ou plus), actuels et futurs.","+20 % à tous les dégâts des défenseurs à longue portée (portée de base de 4,5 ou plus) et +10 % à ceux des autres défenseurs, actuels et futurs."],"effect":"Dégâts +20 %","scope":"Défenseurs à longue portée.","note":"Portée de base de 4,5 ou plus.","audience":"units","horde_card":{"effect":"Longue portée : +20 %\nAutres : +10 %","scope":"Tous vos défenseurs.","note":"Longue portée : 4,5 ou plus."}},
	{"code":"R-18","name":"Mêlée acharnée","description":"+25 % à tous les dégâts des défenseurs à courte portée (portée de base de 3,6 ou moins), actuels et futurs.","effect":"Dégâts +25 %","scope":"Défenseurs à courte portée.","note":"Portée de base de 3,6 ou moins.","audience":"units"},
	{"code":"R-19","name":"Soutien efficace","description":"+30 % à la force des effets de soutien : marque, aura des gardiens, ralentissement, pillage et charge volatile.","effect":"Soutiens +30 %","scope":"Défenseurs de soutien.","note":"Dégâts directs inchangés.","audience":"units"},
	{"code":"R-20","name":"Pari risqué","description":"+20 % à tous les dégâts, mais −4 PV maximum de forteresse (PV actuels réduits d’autant, jamais sous 1).","effect":"Dégâts +20 %\nPV −4","scope":"Tous vos défenseurs.","note":"PV actuels jamais sous 1.","audience":"all"},
	{"code":"R-21","name":"Cadence effrénée","description":"+15 % de fréquence d’attaque pour tous les défenseurs, mais −0,5 de portée.","effect":"Cadence +15 %\nPortée −0,5","scope":"Tous vos défenseurs.","note":"Actuels et futurs.","audience":"units"},
	{"code":"R-22","name":"Tir tendu","description":"+1 de portée pour tous les défenseurs, mais −10 % à tous les dégâts.","effect":"Portée +1\nDégâts −10 %","scope":"Tous vos défenseurs.","note":"Actuels et futurs.","audience":"units"},
	{"code":"R-23","name":"Marché noir","description":"−25 % au prix des achats futurs, mais +5 % au prix des améliorations et spécialisations futures. Arrondi supérieur.","effect":"Recrues −25 %\nAméliorations +5 %","scope":"Vos prochains achats.","note":"Achats passés inchangés.","audience":"purchases"},
	{"code":"R-24","name":"Forteresse blindée","description":"+8 PV actuels et maximum de forteresse, mais −5 % à tous les dégâts.","faction_descriptions":["+8 PV actuels et maximum de forteresse, mais −5 % à tous les dégâts.","+8 PV actuels et maximum de forteresse, puis +2 PV à la fin de chaque vague gagnée (sans dépasser le maximum), mais −5 % à tous les dégâts."],"effect":"PV +8\nDégâts −5 %","scope":"Votre forteresse et vos défenseurs.","note":"Sans régénération automatique.","audience":"all","horde_card":{"effect":"PV +8, +2 par vague\nDégâts −5 %","scope":"Votre forteresse et vos défenseurs.","note":"Jamais au-delà du maximum."}},
	{"code":"R-25","name":"Élite sacrifiée","description":"+30 % aux dégâts des défenseurs de niveau 3 ou 4, mais −5 % à ceux des défenseurs de niveau 1 ou 2.","faction_descriptions":["+30 % aux dégâts des défenseurs de niveau 3 ou 4, mais −5 % à ceux des défenseurs de niveau 1 ou 2.","+30 % aux dégâts des défenseurs de niveau 2, 3 ou 4, mais −5 % à ceux des défenseurs de niveau 1."],"effect":"Niveau 3-4 : +30 %\nNiveau 1-2 : −5 %","scope":"Tous vos défenseurs.","note":"Actuels et futurs.","audience":"all","horde_card":{"effect":"Niveaux 2-4 : +30 %\nNiveau 1 : −5 %","scope":"Tous vos défenseurs.","note":"Actuels et futurs."}},
	{"code":"R-26","name":"Formation serrée","description":"+15 % à tous les dégâts d’un défenseur qui a un autre défenseur à 3 de distance ou moins.","effect":"Dégâts +15 %","scope":"Défenseurs groupés.","note":"Voisin à 3 de distance ou moins.","audience":"units"},
	{"code":"R-27","name":"Francs-tireurs","description":"+25 % à tous les dégâts et +0,5 de portée pour un défenseur sans autre défenseur à 4,2 de distance ou moins.","effect":"Dégâts +25 %\nPortée +0,5","scope":"Défenseurs isolés.","note":"Aucun voisin à 4,2 ou moins.","audience":"units"},
	{"code":"R-28","name":"Armée variée","description":"+5 % à tous les dégâts par type de défenseur différent déployé (jusqu’à +20 % avec quatre types).","effect":"Dégâts +5 % par type","scope":"Tous vos défenseurs.","note":"Quatre types au maximum.","audience":"all"},
	{"code":"R-29","name":"Dernier rempart","description":"+25 % aux dégâts contre les ennemis qui ont parcouru plus de 65 % de leur route.","effect":"Dégâts +25 %","scope":"Ennemis proches de la forteresse.","note":"Plus de 65 % du trajet.","audience":"all"},
	{"code":"R-30","name":"Embuscade","description":"+25 % aux dégâts contre les ennemis qui ont parcouru moins de 35 % de leur route.","faction_descriptions":["+25 % aux dégâts contre les ennemis qui ont parcouru moins de 35 % de leur route.","+25 % aux dégâts contre les ennemis qui ont parcouru moins de 50 % de leur route."],"effect":"Dégâts +25 %","scope":"Ennemis près de l’entrée.","note":"Moins de 35 % du trajet.","audience":"all","horde_card":{"effect":"Dégâts +25 %","scope":"Ennemis de la première moitié de route.","note":"Moins de 50 % du trajet."}},
	{"code":"R-31","name":"Premier sang","description":"+25 % aux dégâts directs contre les ennemis qui n’ont encore perdu aucun PV.","faction_descriptions":["+25 % aux dégâts directs contre les ennemis qui n’ont encore perdu aucun PV.","+40 % à tous les dégâts (impacts, rebonds, explosions et malédictions) contre les ennemis qui n’ont encore perdu aucun PV."],"effect":"Dégâts +25 %","scope":"Ennemis intacts.","note":"Les autres dégâts sont inchangés.","audience":"all","horde_card":{"effect":"Dégâts +40 %","scope":"Ennemis intacts.","note":"Impacts, rebonds, explosions et malédictions."}},
	{"code":"R-32","name":"Coup de grâce","description":"+30 % aux dégâts contre les ennemis dont les PV sont inférieurs à la moitié du maximum.","effect":"Dégâts +30 %","scope":"Ennemis gravement blessés.","note":"Moins de 50 % des PV.","audience":"all"},
	{"code":"R-33","name":"Moral montant","description":"+2 % à tous les dégâts par vague déjà jouée : le bonus grandit jusqu’à la dixième vague.","effect":"Dégâts +2 % par vague","scope":"Tous vos défenseurs.","note":"Cumul croissant, sans plafond propre.","audience":"all"},
	{"code":"R-34","name":"Chasseurs de rapides","description":"+30 % aux dégâts contre les ennemis rapides (grouillants, sprinters, maraudeurs et assimilés).","effect":"Dégâts +30 %","scope":"Ennemis rapides.","note":"Les autres cibles sont inchangées.","audience":"all"},
	{"code":"R-35","name":"Briseurs de hordes","description":"+25 % aux dégâts contre les petits ennemis (grouillants, pillards, sprinters, maraudeurs et assimilés).","effect":"Dégâts +25 %","scope":"Petits ennemis.","note":"Les autres cibles sont inchangées.","audience":"all"},
	{"code":"R-36","name":"Prime de butin","description":"+25 % à l’or gagné par chaque élimination (arrondi à l’or le plus proche), actuel et futur.","effect":"Or gagné +25 %","scope":"Toutes vos éliminations.","note":"Effet sur les futures éliminations.","audience":"all"},
	# Bonus 37 à 60 (règles v0.233, second lot demandé par le porteur le 21 novembre 2026 ; valeurs et noms de prototype à confirmer) : 16 rares et 8 épiques, effets uniques ou capacités nouvelles.
	# `rarity` : « rare » ou « epic » (absent : commun). Nouveaux publics : « fortress » (forteresse), « gold » (or), « enemies » (tous les ennemis).
	{"code":"R-37","name":"Lames runiques","rarity":"rare","description":"+12 % à tous les dégâts et +6 % de fréquence d’attaque pour tous les défenseurs.","effect":"Dégâts +12 %\nCadence +6 %","scope":"Tous vos défenseurs.","note":"Actuels et futurs.","audience":"units"},
	{"code":"R-38","name":"Écho des ricochets","rarity":"rare","description":"+2 victimes secondaires maximales et +25 % aux dégâts secondaires pour les défenseurs qui touchent plusieurs ennemis.","faction_descriptions":["+2 victimes secondaires maximales et +25 % aux dégâts des explosions du mage humain et de vos autres unités à effet de zone.","+2 victimes secondaires maximales, +50 % aux dégâts des rebonds et des explosions, et +0,2 au rayon et à la distance de rebond de vos trolls, gobelins et autres unités à effet de zone."],"effect":"+2 cibles secondaires\nSecondaires +25 %","scope":"Défenseurs à effet de zone.","note":"Tirs directs inchangés.","audience":"units","horde_card":{"effect":"+2 cibles, rayon +0,2\nSecondaires +50 %","scope":"Défenseurs à effet de zone.","note":"Tirs directs inchangés."}},
	{"code":"R-39","name":"Malédiction tenace","rarity":"rare","description":"Les dégâts sur la durée frappent une fois de plus (trois échéances au lieu de deux) et sont doublés (+100 %).","faction_descriptions":["La brûlure du Pyromancien humain et de vos autres unités à dégâts sur la durée frappe trois fois au lieu de deux, avec des dégâts doublés.","Les malédictions du chaman orc, du Brûleur de cendres et de vos autres unités à dégâts sur la durée frappent trois fois au lieu de deux, avec des dégâts doublés."],"effect":"3 échéances, dégâts\nsur la durée +100 %","scope":"Défenseurs à dégâts sur la durée.","note":"Tirs directs inchangés.","audience":"units"},
	{"code":"R-40","name":"Chausse-trappes","rarity":"rare","description":"Chaque ennemi est ralenti pendant 3 s au premier tir direct qu’il reçoit (vitesse ×0,6).","effect":"Premier tir reçu :\nralenti 3 s","scope":"Tous les ennemis.","note":"Vitesse ×0,6, une fois par ennemi.","audience":"enemies"},
	{"code":"R-41","name":"Réparations","rarity":"rare","description":"La forteresse regagne 2 PV à la fin de chaque vague gagnée, sans dépasser son maximum.","effect":"+2 PV par vague","scope":"Votre forteresse.","note":"Jamais au-delà du maximum.","audience":"fortress"},
	{"code":"R-42","name":"Trésor de guerre","rarity":"rare","description":"+100 or immédiatement.","effect":"+100 or","scope":"Votre trésor.","note":"Effet immédiat.","audience":"gold"},
	{"code":"R-43","name":"Intérêts","rarity":"rare","description":"À la fin de chaque vague gagnée, +10 % de l’or possédé (au plus 25 or, arrondi inférieur).","effect":"+10 % de votre or\npar vague gagnée","scope":"Votre trésor.","note":"25 or au plus par vague.","audience":"gold"},
	{"code":"R-44","name":"Promotion","rarity":"rare","description":"Tous vos défenseurs actuels de niveau 1 passent gratuitement au niveau 2.","effect":"Niveau 1 → niveau 2","scope":"Vos défenseurs actuels de niveau 1.","note":"Gratuit ; la revente reste calculée sur l’or payé.","audience":"immediate"},
	{"code":"R-45","name":"Exécution","rarity":"rare","description":"Un ennemi touché qui tombe sous 10 % de ses PV maximum est achevé. Le boss n’est pas concerné.","effect":"Achève sous 10 % PV","scope":"Tous les ennemis sauf le boss.","note":"Le revenant peut encore se relever.","audience":"enemies"},
	{"code":"R-46","name":"Tueur de géants","rarity":"rare","description":"+40 % aux dégâts contre les ennemis lourds et le boss.","effect":"Dégâts +40 %","scope":"Ennemis lourds et boss.","note":"Les autres cibles sont inchangées.","audience":"all"},
	{"code":"R-47","name":"Herse","rarity":"rare","description":"À chaque vague, le premier ennemi qui atteint la forteresse ne lui inflige aucun dégât.","effect":"1er passage bloqué\nà chaque vague","scope":"Votre forteresse.","note":"Le boss compris s’il arrive le premier.","audience":"fortress"},
	{"code":"R-48","name":"Tir de couverture","rarity":"rare","description":"+1 de portée et +15 % à tous les dégâts des défenseurs à longue portée (portée de base de 4,5 ou plus).","effect":"Portée +1\nDégâts +15 %","scope":"Défenseurs à longue portée.","note":"Portée de base de 4,5 ou plus.","audience":"units"},
	{"code":"R-49","name":"Rage du désespoir","rarity":"rare","description":"+3 % à tous les dégâts par PV de forteresse perdu (jusqu’à +45 %).","effect":"+3 % par PV perdu","scope":"Tous vos défenseurs.","note":"+45 % au plus.","audience":"all"},
	{"code":"R-50","name":"Levée en masse","rarity":"rare","description":"−30 % au prix des achats, des améliorations et des spécialisations futurs. Arrondi supérieur.","effect":"Achats −30 %\nAméliorations −30 %","scope":"Vos prochains achats.","note":"Achats passés inchangés.","audience":"purchases"},
	{"code":"R-51","name":"Marque du chasseur","rarity":"rare","description":"Chaque tir direct marque sa cible pendant 3 s : elle subit +10 % de dégâts de vos défenseurs. Les unités qui marquent déjà gardent leur propre marque.","effect":"Marque : +10 %","scope":"Tous vos défenseurs.","note":"Marque de 3 s, renouvelée à chaque tir.","audience":"all"},
	{"code":"R-52","name":"Prime de guerre","rarity":"rare","description":"+2 or par élimination, actuelle et future.","effect":"+2 or par élimination","scope":"Toutes vos éliminations.","note":"Ajouté avant les autres modificateurs d’or.","audience":"gold"},
	{"code":"R-53","name":"Dernier souffle","rarity":"epic","description":"Une fois par partie, quand la forteresse devrait tomber, elle reste debout à 1 PV et regagne 10 PV (sans dépasser son maximum).","faction_descriptions":["Une fois par partie, quand la forteresse devrait tomber, elle reste debout à 1 PV et regagne 10 PV (sans dépasser son maximum).","Une fois par partie, quand la forteresse devrait tomber, elle reste debout, gagne 6 PV maximum et regagne tous ses PV."],"effect":"Évite une défaite\npuis +10 PV","scope":"Votre forteresse.","note":"Une seule fois par partie.","audience":"fortress","horde_card":{"effect":"Évite une défaite\nsoin complet, PV +6","scope":"Votre forteresse.","note":"Une seule fois par partie."}},
	{"code":"R-54","name":"Armée d’élite","rarity":"epic","description":"+35 % à tous les dégâts et +20 % de fréquence d’attaque pour tous les défenseurs.","effect":"Dégâts +35 %\nCadence +20 %","scope":"Tous vos défenseurs.","note":"Actuels et futurs.","audience":"units"},
	{"code":"R-55","name":"Ascension","rarity":"epic","description":"Tous vos défenseurs actuels de niveau 1 ou 2 passent gratuitement au niveau 3.","effect":"Niveaux 1-2 → 3","scope":"Vos défenseurs actuels.","note":"Gratuit ; la revente reste calculée sur l’or payé.","audience":"immediate"},
	{"code":"R-56","name":"Frénésie sanguinaire","rarity":"epic","description":"+1 % à tous les dégâts par ennemi éliminé depuis le début de la partie (jusqu’à +50 %).","effect":"+1 % par élimination","scope":"Tous vos défenseurs.","note":"+50 % au plus.","audience":"all"},
	{"code":"R-57","name":"Forteresse imprenable","rarity":"epic","description":"+12 PV maximum de forteresse, et PV actuels remis au maximum.","faction_descriptions":["+12 PV maximum de forteresse, et PV actuels remis au maximum.","+12 PV maximum de forteresse et PV actuels remis au maximum, puis +3 PV à la fin de chaque vague gagnée (sans dépasser le maximum)."],"effect":"PV maximum +12\nSoin complet","scope":"Votre forteresse.","note":"Effet immédiat.","audience":"fortress","horde_card":{"effect":"PV +12, soin complet\n+3 PV par vague","scope":"Votre forteresse.","note":"Jamais au-delà du maximum."}},
	{"code":"R-58","name":"Pluie de feu","rarity":"epic","description":"+2 victimes secondaires maximales, +0,5 au rayon des explosions et à la distance des rebonds, et +40 % aux dégâts secondaires des défenseurs qui touchent plusieurs ennemis.","faction_descriptions":["+2 victimes secondaires, +0,5 de rayon et +40 % aux dégâts des explosions du mage humain et de vos autres unités à effet de zone.","+2 victimes secondaires, +0,5 de rayon ou de distance de rebond et +40 % aux dégâts secondaires de vos trolls, gobelins et autres unités à effet de zone."],"effect":"+2 cibles, rayon +0,5\nSecondaires +40 %","scope":"Défenseurs à effet de zone.","note":"Tirs directs inchangés.","audience":"units"},
	{"code":"R-59","name":"Fortune royale","rarity":"epic","description":"+150 or immédiatement, et −20 % au prix des achats, des améliorations et des spécialisations futurs. Arrondi supérieur.","effect":"+150 or\nPrix −20 %","scope":"Votre trésor et vos prochains achats.","note":"Achats passés inchangés.","audience":"gold"},
	{"code":"R-60","name":"Temps suspendu","rarity":"epic","description":"Chaque ennemi est ralenti pendant 8 s au premier tir direct qu’il reçoit (vitesse ×0,6), et vos ralentissements durent 50 % de plus.","effect":"Premier tir : ralenti 8 s\nRalentissements +50 %","scope":"Tous les ennemis.","note":"Vitesse ×0,6.","audience":"enemies"},
	# Bonus héroïques (v0.260, lot 4 du cadrage ; liste et valeurs validées par le porteur le 27 novembre 2026, « Tout valider » ; renforcés en v0.261, validation du même jour ; réglages de prototype à confirmer) :
	# proposés seulement en Héroïque, en second choix (deux cartes) après le choix ordinaire des vagues 4 et 8 ; `chapter` : chapitre qui les débloque. Fiches : `design/Bonus_heroiques_v0260.md`, `design/Bonus_heroiques_v0261.md`.
	{"code":"H-01","name":"Chasseur de champions","rarity":"heroic","chapter":1,"description":"+100 % à tous les dégâts contre les champions mutants et le boss.","effect":"Dégâts +100 %\ncontre champions et boss","scope":"Tous vos défenseurs.","note":"Tirs, explosions, rebonds et malédictions.","audience":"all"},
	{"code":"H-02","name":"Prime des champions","rarity":"heroic","chapter":1,"description":"Chaque champion mutant éliminé rapporte 50 or de plus, en plus de son or doublé.","effect":"+50 or par champion","scope":"Vos éliminations de champions.","note":"Ajouté après la brume marine.","audience":"gold"},
	{"code":"H-03","name":"Forge ardente","rarity":"heroic","chapter":2,"description":"À la fin de chaque vague gagnée, votre défenseur de plus bas niveau gagne gratuitement un niveau, jusqu'au niveau 3.","effect":"+1 niveau gratuit\npar vague gagnée","scope":"Votre défenseur le moins avancé.","note":"Gratuit ; la revente reste calculée sur l'or payé.","audience":"units"},
	{"code":"H-04","name":"Sceau des anciens","rarity":"heroic","chapter":3,"description":"L'affixe rappelé de l'Héroïque n'a plus d'effet, les attaquants rappelés ont 60 % de PV en moins, et vos défenseurs infligent +15 % de dégâts.","effect":"Affixe rappelé annulé\nDégâts +15 %","scope":"Les rappels de la mission.","note":"Attaquants rappelés : PV −60 %.","audience":"enemies"},
	{"code":"H-05","name":"Hiver éternel","rarity":"heroic","chapter":4,"description":"Tous les ennemis avancent 30 % moins vite.","effect":"Ennemis −30 % de vitesse","scope":"Tous les ennemis.","note":"Cumulable avec les ralentissements.","audience":"enemies"},
	{"code":"H-06","name":"Charges en chaîne","rarity":"heroic","chapter":5,"description":"Chaque ennemi éliminé explose et inflige 40 % de ses PV maximum aux ennemis à 1,5 case ou moins ; les explosions peuvent s'enchaîner.","effect":"Explosion à chaque mort\n40 % des PV max","scope":"Tous les ennemis éliminés.","note":"Chaque ennemi n'explose qu'une fois.","audience":"enemies"},
	{"code":"H-07","name":"Héros du rempart","rarity":"heroic","chapter":6,"description":"Votre défenseur le plus avancé (niveau, puis or investi) gagne +60 % à tous les dégâts et +1 de portée.","effect":"Héros : dégâts +60 %\nportée +1","scope":"Votre défenseur le plus avancé.","note":"Le héros change si un autre le dépasse.","audience":"units"},
	{"code":"H-08","name":"Doctrine unique","rarity":"heroic","chapter":7,"description":"+80 % à tous les dégâts si tous vos défenseurs sont de la même famille, spécialisations comprises.","effect":"Dégâts +80 %\narmée d'une seule famille","scope":"Tous vos défenseurs.","note":"Sans effet avec deux familles ou plus.","audience":"units"},
	{"code":"H-09","name":"Supériorité numérique","rarity":"heroic","chapter":8,"description":"+15 % à tous les dégâts par défenseur déployé, jusqu'à +90 % avec six.","effect":"+15 % par défenseur","scope":"Tous vos défenseurs.","note":"+90 % au plus.","audience":"units"},
	{"code":"H-10","name":"Perce-armures","rarity":"heroic","chapter":9,"description":"Vos dégâts ignorent les boucliers (Cor d'alarme, champions Bouclier) et le trait Blindé, et font +50 % contre les ennemis lourds.","effect":"Boucliers et Blindé ignorés\nLourds +50 %","scope":"Tous vos défenseurs.","note":"Les boucliers restent, mais n'absorbent plus vos dégâts.","audience":"all"},
	{"code":"H-11","name":"Muraille vivante","rarity":"heroic","chapter":10,"description":"Les cinq premiers ennemis qui atteignent la forteresse à chaque vague ne lui infligent aucun dégât.","effect":"5 arrivées sans dégâts\npar vague","scope":"Votre forteresse.","note":"S'ajoute à la Herse.","audience":"fortress"},
	{"code":"H-12","name":"Pacte de sang","rarity":"heroic","chapter":11,"description":"+100 % à tous les dégâts, mais la forteresse perd 1 PV maximum à la fin de chaque vague gagnée (jamais sous 1).","effect":"Dégâts +100 %\n−1 PV max par vague","scope":"Tous vos défenseurs et votre forteresse.","note":"Les PV actuels suivent le maximum.","audience":"all"},
	{"code":"H-13","name":"Arsenal royal","rarity":"heroic","chapter":12,"description":"−60 % au prix des améliorations et des spécialisations futures. Arrondi supérieur.","effect":"Améliorations −60 %","scope":"Vos prochaines améliorations.","note":"Achats inchangés.","audience":"upgrades"},
	{"code":"H-14","name":"Fléau","rarity":"heroic","chapter":13,"description":"Les malédictions infligent +100 %, et quand un ennemi maudit meurt, sa malédiction passe entière à l'ennemi le plus proche, à 2 cases ou moins.","effect":"Malédictions +100 %\nContagion à la mort","scope":"Défenseurs à malédiction.","note":"Une seule malédiction par source et par cible.","audience":"units"},
	{"code":"H-15","name":"Dernier carré","rarity":"heroic","chapter":14,"description":"+150 % à tous les dégâts contre les ennemis qui ont parcouru plus de 75 % de leur route.","effect":"Dégâts +150 %\nau-delà de 75 % de la route","scope":"Tous vos défenseurs.","note":"Selon la cible.","audience":"all"}
]
## Nombre de bonus des règles précédentes (avant la v0.232) : les rapports plus anciens se rejouent avec ce seul catalogue.
const LEGACY_BONUS_COUNT := 12
## Nombre de bonus des règles de la v0.232 (avant les rares et épiques) : les rapports de cette version tirent uniformément parmi ces 36 bonus.
const V232_BONUS_COUNT := 36
## Rareté des offres (règles v0.233, décision du porteur, 21 novembre 2026 ; réglage de prototype à confirmer) : pourcentages [commun, rare, épique] de chaque carte, selon le rang du choix dans la partie (1er à 4e).
## Moyenne sur les quatre choix : environ 68 % de communs, 26 % de rares et 6 % d’épiques ; les rares et les épiques deviennent plus fréquents en fin de partie.
const RARITY_WEIGHTS: Array = [[80,18,2],[72,24,4],[64,29,7],[56,34,10]]
const RARITIES: Array[String] = ["common","rare","epic"]
## Bonus héroïques (v0.260) : codes 60 à 74, hors des tirages ordinaires ; deux débloqués au chapitre 1, puis un par chapitre jusqu'au chapitre 14.
const HEROIC_FIRST: int = 60
const HEROIC_COUNT: int = 15
## Choix (vagues) suivis d'un choix héroïque en Héroïque (v0.261).
const HEROIC_OFFER_WAVES: Array[int] = [4,8]
## Renfort des bonus (v0.264, décision du porteur du 28 novembre 2026) : à partir du chapitre 11, où commencent les deux rappels par mission,
## un choix héroïque de plus, après le choix ordinaire de la vague 2 ; sept bonus par partie. Réglage de prototype à confirmer en jeu.
const HEROIC_LATE_CHAPTER := 11
const HEROIC_OFFER_WAVES_LATE: Array[int] = [2,4,8]

## Vagues dont le choix ordinaire est suivi d'un choix héroïque, selon le chapitre ; `rules_v264` faux : règle des v0.261 à v0.263 (rejeu).
static func heroic_offer_waves(chapter: int, rules_v264: bool = true) -> Array[int]:
	var waves: Array[int] = HEROIC_OFFER_WAVES_LATE if rules_v264 and chapter >= HEROIC_LATE_CHAPTER else HEROIC_OFFER_WAVES
	return waves.duplicate()

static func is_heroic_bonus(code: int) -> bool:
	return code >= HEROIC_FIRST and code < HEROIC_FIRST+HEROIC_COUNT

## Bonus héroïques débloqués au chapitre `chapter` (0 : aucun).
static func heroic_bonuses_for(chapter: int) -> Array[int]:
	var result: Array[int] = []
	for code in range(HEROIC_FIRST,HEROIC_FIRST+HEROIC_COUNT):
		if chapter >= 1 and int(BONUSES[code].chapter) <= chapter: result.append(code)
	return result
## Rareté d'un bonus : « common », « rare » ou « epic ».
static func bonus_rarity(code: int) -> String:
	if code < 0 or code >= BONUSES.size(): return ""
	return str(BONUSES[code].get("rarity","common"))
# Chaque côté décrit ses gains propres [direct, secondaire, périodique, portée].
const PROXIMITY: Array[Dictionary] = [
	{"code":"P-ALL-01","types":[0,1],"effects":[[0.08,0,0,0],[0.08,0,0,0]]},
	{"code":"P-ALL-02","types":[0,2],"effects":[[0.08,0,0,0],[0,0.08,0,0]]},
	{"code":"P-ALL-03","types":[1,2],"effects":[[0,0,0,0.25],[0.06,0,0,0]]},
	{"code":"P-HOR-01","types":[3,4],"effects":[[0,0.08,0,0],[0,0.08,0,0]]},
	{"code":"P-HOR-02","types":[3,5],"effects":[[0.08,0,0,0],[0,0,0.08,0]]},
	{"code":"P-HOR-03","types":[4,5],"effects":[[0.08,0,0,0],[0.08,0,0,0]]}
]
const SPECIALISATIONS: Array[Dictionary] = [
	{"code":"S-ALL-01","types":[0,1],"branches":[0,1],"effects":[[0,0,0,0.25],[0,0,0,0.25]]},
	{"code":"S-ALL-02","types":[0,2],"branches":[1,0],"effects":[[0.08,0,0,0],[0.08,0,0,0]]},
	{"code":"S-ALL-03","types":[1,2],"branches":[0,1],"effects":[[0.06,0.06,0.06,0],[0.06,0.06,0.06,0]]},
	{"code":"S-HOR-01","types":[3,5],"branches":[0,0],"effects":[[0.08,0,0,0],[0.08,0,0,0]]},
	{"code":"S-HOR-02","types":[3,4],"branches":[1,1],"effects":[[0,0.08,0,0],[0,0.08,0,0]]},
	{"code":"S-HOR-03","types":[4,5],"branches":[0,1],"effects":[[0.06,0.06,0.06,0],[0.06,0.06,0.06,0]]}
]
const Banks = preload("res://scripts/bank_encounters.gd")
const Drowned = preload("res://scripts/drowned_encounters.gd")
const Garrison = preload("res://scripts/garrison_encounters.gd")
const Eagle = preload("res://scripts/eagle_encounters.gd")
const Revenant = preload("res://scripts/revenant_encounters.gd")
const Attackers = preload("res://scripts/biome_attackers.gd")
const Unique = preload("res://scripts/unique_missions.gd")

static func waves_for(set_id: String = "ford") -> Array:
	if Unique.WAVES.has(set_id): return Unique.WAVES[set_id]
	return Banks.WAVES if set_id == Banks.ID else Drowned.WAVES if set_id == Drowned.ID else Garrison.WAVES if set_id == Garrison.ID else Eagle.WAVES if set_id == Eagle.ID else Revenant.WAVES if set_id == Revenant.ID else Attackers.WAVES[set_id] if Attackers.WAVES.has(set_id) else WAVES

## Renforts de mission (v0.252) : groupes `[vague, type, quantité, intervalle]` ajoutés après ceux du jeu de vagues, pour une mission et une faction
## (`CampaignCatalogue.WAVE_REINFORCEMENTS`). Types d'ennemis de base seulement, hors Seigneur de siège. Réglages de prototype à confirmer.
const REINFORCEMENT_TYPES: Array[int] = [0,1,2,3,4,5,6]
const REINFORCEMENT_MAX_COUNT: int = 30

static func valid_reinforcements(value: Variant) -> bool:
	if not value is Array or value.size() > 20: return false
	for extra in value:
		if not extra is Array or extra.size() != 4: return false
		for index in range(3):
			if not _whole_value(extra[index]): return false
		if not (extra[3] is int or extra[3] is float) or not is_finite(float(extra[3])): return false
		if int(extra[0]) < 1 or int(extra[0]) > WAVES.size() or int(extra[1]) not in REINFORCEMENT_TYPES: return false
		if int(extra[2]) < 1 or int(extra[2]) > REINFORCEMENT_MAX_COUNT or float(extra[3]) < 0.2 or float(extra[3]) > 5.0: return false
	return true

## Copie normalisée `[int, int, int, float]`, dans l'ordre reçu.
static func normalized_reinforcements(value: Array) -> Array:
	var result: Array = []
	for extra in value: result.append([int(extra[0]),int(extra[1]),int(extra[2]),float(extra[3])])
	return result

## Groupes d'une vague : ceux du jeu de vagues, puis les renforts de cette vague.
static func groups_for(wave: int, set_id: String = "ford", reinforcements: Array = []) -> Array:
	var groups: Array = waves_for(set_id)[wave-1].duplicate()
	for extra in reinforcements:
		if int(extra[0]) == wave: groups.append([int(extra[1]),int(extra[2]),float(extra[3])])
	return groups

static func schedule(wave: int, set_id: String = "ford", reinforcements: Array = []) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var time: float = 0.0
	for group in groups_for(wave,set_id,reinforcements):
		for index in range(group[1]):
			result.append({"type":group[0],"time":time+index*group[2]})
		time += (group[1]-1)*group[2]+4.0
	return result

## Affixes de biome créés en v0.245 (décision du porteur, 23 novembre 2026 : un affixe par biome). Valeurs : réglages de prototype à confirmer.
const BIOME_AFFIX_IDS: Array[String] = ["flood","miasma","alarm","updraft","souldrain"]
const BIOME_AFFIX_NAMES: Dictionary = {"flood":"Crue","miasma":"Vapeurs toxiques","alarm":"Cor d'alarme","updraft":"Courants ascendants","souldrain":"Drain d'âmes"}
## Nom de chaque affixe, pour la fiche de mission d'un chapitre pair (attaquant et affixe sur deux lignes).
const AFFIX_NAMES: Dictionary = {"headwinds":"Vents contraires","eruptions":"Éruptions","sandstorm":"Tempête de sable","rockfall":"Éboulement","seamist":"Brume marine","flood":"Crue","miasma":"Vapeurs toxiques","alarm":"Cor d'alarme","updraft":"Courants ascendants","souldrain":"Drain d'âmes"}
const BIOME_AFFIX_HINTS: Dictionary = {"flood":"ennemis plus rapides","miasma":"dégâts réduits","alarm":"boucliers ennemis","updraft":"bonds en avant","souldrain":"morts qui soignent"}

static func _whole_value(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value))

static func valid_biome_affix(value: Dictionary) -> bool:
	var id: String = str(value.get("id",""))
	var timed: bool = id in ["flood","miasma","souldrain"]
	var key: String = {"flood":"speed_percent","miasma":"damage_percent","souldrain":"heal_percent","alarm":"shield_percent","updraft":"tiles"}.get(id,"")
	var limit: int = {"flood":50,"miasma":60,"souldrain":30,"alarm":50,"updraft":3}.get(id,0)
	if key.is_empty() or value.size() != (5 if timed else 4): return false
	for field in ["interval","warning",key]+(["duration"] if timed else []):
		if not value.has(field) or not _whole_value(value[field]): return false
	if value.interval < 10 or value.interval > 40 or value.warning < 1 or value.warning > 4 or value[key] < 1 or value[key] > limit: return false
	if timed and (value.duration < 2 or value.duration > 12 or value.duration+value.warning+1 > value.interval): return false
	return timed or value.warning+1 <= value.interval

## Effet court, affiché dans le bandeau.
static func biome_affix_effect(affix: Dictionary) -> String:
	match str(affix.get("id","")):
		"flood": return "vitesse +%d %%" % int(affix.speed_percent)
		"miasma": return "dégâts −%d %%" % int(affix.damage_percent)
		"alarm": return "bouclier +%d %% PV" % int(affix.shield_percent)
		"updraft": return "bond d'une case" if int(affix.tiles) == 1 else "bond de %d cases" % int(affix.tiles)
		"souldrain": return "soins à chaque mort"
	return ""

## Ligne permanente sous le titre de la mission.
static func biome_affix_description(affix: Dictionary) -> String:
	match str(affix.get("id","")):
		"flood": return "Crue · ennemis +%d %% de vitesse %d s toutes les %d s" % [int(affix.speed_percent),int(affix.duration),int(affix.interval)]
		"miasma": return "Vapeurs toxiques · dégâts −%d %% pendant %d s toutes les %d s" % [int(affix.damage_percent),int(affix.duration),int(affix.interval)]
		"alarm": return "Cor d'alarme · bouclier de %d %% des PV toutes les %d s" % [int(affix.shield_percent),int(affix.interval)]
		"updraft": return "Courants ascendants · bond d'une case toutes les %d s" % int(affix.interval) if int(affix.tiles) == 1 else "Courants ascendants · bond de %d cases toutes les %d s" % [int(affix.tiles),int(affix.interval)]
		"souldrain": return "Drain d'âmes · chaque mort soigne ses voisins, %d s toutes les %d s" % [int(affix.duration),int(affix.interval)]
	return ""

## Règle complète : info-bulles et rapport de partie.
static func biome_affix_rule(affix: Dictionary) -> String:
	match str(affix.get("id","")):
		"flood": return "Toutes les %d s de combat, une crue fait avancer les ennemis %d %% plus vite pendant %d s. Elle est annoncée %d s avant." % [int(affix.interval),int(affix.speed_percent),int(affix.duration),int(affix.warning)]
		"miasma": return "Toutes les %d s de combat, des vapeurs toxiques réduisent de %d %% les dégâts des défenseurs pendant %d s. Elles sont annoncées %d s avant." % [int(affix.interval),int(affix.damage_percent),int(affix.duration),int(affix.warning)]
		"alarm": return "Toutes les %d s de combat, le cor d'alarme donne aux ennemis présents un bouclier de %d %% de leurs PV maximum, qui absorbe les dégâts et ne se cumule pas. Il est annoncé %d s avant." % [int(affix.interval),int(affix.shield_percent),int(affix.warning)]
		"updraft": return "Toutes les %d s de combat, un courant ascendant fait bondir les ennemis présents de %d case%s vers la forteresse, sans jamais les y déposer. Il est annoncé %d s avant." % [int(affix.interval),int(affix.tiles),"" if int(affix.tiles) == 1 else "s",int(affix.warning)]
		"souldrain": return "Toutes les %d s de combat, pendant %d s, chaque ennemi éliminé soigne ses voisins proches de %d %% de leurs PV maximum (boss exclus). Le drain est annoncé %d s avant." % [int(affix.interval),int(affix.duration),int(affix.heal_percent),int(affix.warning)]
	return ""

static func bonus_description(code: int, faction: int) -> String:
	if code < 0 or code >= BONUSES.size() or faction not in [0,1]: return ""
	var data: Dictionary = BONUSES[code]
	return data.faction_descriptions[faction] if data.has("faction_descriptions") else data.description
