extends RefCounted
## Catalogue d'essai. Identités, prix et valeurs H, à équilibrer.
const CARDS: Array[Dictionary] = [
	{"id":"alliance.scout","faction":0,"type":6,"family":0,"name":"Rôdeur elfe","po":180,"role":"Tirs rapides à courte portée","tradeoff":"Plus rapide, mais moins de portée et plus cher à recruter que l’archer.","stats":{"price":60,"damage":6.0,"interval":0.7,"range":3.5}},
	{"id":"alliance.musketeer","faction":0,"type":7,"family":1,"name":"Mousquetaire nain","po":240,"role":"Tir lourd à longue portée","tradeoff":"Atteint plus loin, mais recharge lentement et coûte plus cher que l’arbalétrier.","stats":{"price":90,"damage":38.0,"interval":4.0,"range":6.0}},
	{"id":"horde.tracker","faction":1,"type":8,"family":3,"name":"Traqueur troll","po":180,"role":"Haches rapides et rebond léger","tradeoff":"Tire plus vite et plus loin, mais chaque impact et rebond est moins puissant.","stats":{"price":65,"damage":7.0,"interval":1.25,"range":4.0,"secondary_damage":2.8,"secondary_cap":1,"radius":1.0}},
	{"id":"horde.grenadier","faction":1,"type":9,"family":4,"name":"Grenadier gobelin","po":240,"role":"Explosions plus fréquentes et étendues","tradeoff":"Touche davantage de voisins, mais frappe moins fort et porte moins loin.","stats":{"price":75,"damage":18.0,"interval":2.0,"range":2.7,"secondary_damage":6.0,"secondary_cap":4,"radius":1.15}},
	{"id":"alliance.sentinel","faction":0,"type":10,"family":0,"name":"Sentinelle elfe","po":300,"unlock_missions":10,"role":"Longue vue sur les trajets","tradeoff":"Voit très loin, mais ses tirs sont faibles et espacés.","stats":{"price":60,"damage":10.0,"interval":1.6,"range":7.0}},
	{"id":"alliance.marksman","faction":0,"type":11,"family":1,"name":"Tireur d’élite elfe","po":360,"unlock_missions":20,"role":"Un coup décisif","tradeoff":"Un tir très fort, mais une très longue recharge : inefficace contre les groupes.","stats":{"price":95,"damage":64.0,"interval":5.0,"range":6.0}},
	{"id":"alliance.arquebusier","faction":0,"type":12,"family":0,"name":"Arquebusière naine","po":420,"unlock_missions":30,"role":"Rafale continue","tradeoff":"Cadence très élevée, mais chaque tir est minuscule et la portée courte.","stats":{"price":85,"damage":3.2,"interval":0.3,"range":3.0}},
	{"id":"alliance.bombard","faction":0,"type":13,"family":2,"name":"Bombardier nain","po":480,"unlock_missions":40,"role":"Explosion sur les groupes","tradeoff":"Très large zone, mais lente et peu précise sur une cible isolée.","stats":{"price":100,"damage":37.0,"interval":4.0,"range":4.0,"secondary_damage":25.5,"secondary_cap":5,"radius":1.6}},
	{"id":"alliance.pikeman","faction":0,"type":14,"family":0,"name":"Piquier humain","po":540,"unlock_missions":50,"role":"Défense bon marché","tradeoff":"Peu cher et efficace de près, mais sa portée est très courte.","stats":{"price":55,"damage":14.0,"interval":1.2,"range":2.2}},
	{"id":"alliance.pyromancer","faction":0,"type":15,"family":2,"name":"Pyromancien humain","po":600,"unlock_missions":60,"role":"Brûlure prolongée","tradeoff":"Dégâts surtout sur la durée : peu efficace pour achever une cible.","stats":{"price":85,"damage":9.0,"interval":2.0,"range":4.0,"curse_damage":8.0}},
	{"id":"horde.watcher","faction":1,"type":16,"family":3,"name":"Veilleur des cendres","po":300,"unlock_missions":10,"role":"Longue vue sur les trajets","tradeoff":"Voit très loin, mais ses tirs sont faibles et espacés.","stats":{"price":70,"damage":7.9,"interval":1.6,"range":7.0}},
	{"id":"horde.javelin","faction":1,"type":17,"family":3,"name":"Lanceur de javeline troll","po":360,"unlock_missions":20,"role":"Un coup décisif","tradeoff":"Un tir très fort, mais une longue recharge : inefficace contre les groupes.","stats":{"price":105,"damage":56.0,"interval":4.5,"range":5.0}},
	{"id":"horde.shardthrower","faction":1,"type":18,"family":3,"name":"Lance-éclats gobelin","po":420,"unlock_missions":30,"role":"Rafale continue","tradeoff":"Cadence très élevée, mais chaque tir est minuscule et la portée courte.","stats":{"price":85,"damage":2.7,"interval":0.35,"range":3.2}},
	{"id":"horde.catapult","faction":1,"type":19,"family":4,"name":"Catapulte gobeline","po":480,"unlock_missions":40,"role":"Explosion sur les groupes","tradeoff":"Très large zone, mais lente et peu précise sur une cible isolée.","stats":{"price":100,"damage":23.0,"interval":4.2,"range":4.2,"secondary_damage":16.0,"secondary_cap":5,"radius":1.7}},
	{"id":"horde.spearman","faction":1,"type":20,"family":3,"name":"Lance-épieu orc","po":540,"unlock_missions":50,"role":"Défense bon marché","tradeoff":"Peu cher et rapide, mais ses coups sont faibles et sa portée très courte.","stats":{"price":55,"damage":8.2,"interval":1.3,"range":2.2}},
	{"id":"horde.cinderburner","faction":1,"type":21,"family":5,"name":"Brûleur de cendres","po":600,"unlock_missions":60,"role":"Brûlure prolongée","tradeoff":"Dégâts surtout sur la durée : peu efficace pour achever une cible.","stats":{"price":105,"damage":7.6,"interval":2.0,"range":4.2,"curse_damage":11.0}},
	{"id":"alliance.lightning","faction":0,"type":22,"family":2,"name":"Mage de la foudre humain","po":660,"unlock_missions":70,"role":"Éclairs en chaîne","tradeoff":"Frappe plusieurs ennemis proches, mais chaque impact est réduit.","stats":{"price":85,"damage":17.0,"interval":1.8,"range":3.8,"secondary_damage":9.2,"secondary_cap":3,"radius":1.3}},
	{"id":"alliance.doublearcher","faction":0,"type":23,"family":0,"name":"Archer double","po":720,"unlock_missions":80,"role":"Achève les cibles déjà touchées","tradeoff":"Dégâts +90 % sur un ennemi déjà blessé, mais faible sur une cible intacte.","stats":{"price":80,"damage":6.5,"interval":1.1,"range":4.0,"wounded_bonus":0.9}},
	{"id":"alliance.heavycrossbow","faction":0,"type":24,"family":1,"name":"Arbalète lourde","po":780,"unlock_missions":90,"role":"Briseuse de cuirasses","tradeoff":"Dégâts ×1,8 contre les lourds, mais ×0,5 contre les petits ennemis.","stats":{"price":90,"damage":32.0,"interval":3.0,"range":4.5,"heavy_mult":1.8,"small_mult":0.5}},
	{"id":"alliance.sling","faction":0,"type":25,"family":0,"name":"Fronde elfe","po":840,"unlock_missions":100,"role":"Chasseuse de rapides","tradeoff":"Dégâts ×1,8 contre les rapides, mais ×0,5 contre les lourds.","stats":{"price":75,"damage":9.0,"interval":0.9,"range":4.5,"fast_mult":1.8,"heavy_mult":0.5}},
	{"id":"horde.chainaxe","faction":1,"type":26,"family":3,"name":"Hache en chaîne","po":660,"unlock_missions":70,"role":"Rebonds en chaîne","tradeoff":"Frappe plusieurs ennemis proches, mais chaque impact est réduit.","stats":{"price":90,"damage":9.3,"interval":1.8,"range":3.5,"secondary_damage":5.8,"secondary_cap":3,"radius":1.3}},
	{"id":"horde.doublethrower","faction":1,"type":27,"family":3,"name":"Lanceur double troll","po":720,"unlock_missions":80,"role":"Achève les cibles déjà touchées","tradeoff":"Dégâts +85 % sur un ennemi déjà blessé, mais faible sur une cible intacte.","stats":{"price":80,"damage":4.0,"interval":1.1,"range":4.0,"wounded_bonus":0.85}},
	{"id":"horde.maceman","faction":1,"type":28,"family":3,"name":"Lanceur de masse orc","po":780,"unlock_missions":90,"role":"Briseur de cuirasses","tradeoff":"Dégâts ×1,8 contre les lourds, mais ×0,5 contre les petits ennemis.","stats":{"price":100,"damage":32.0,"interval":3.2,"range":3.8,"heavy_mult":1.8,"small_mult":0.5}},
	{"id":"horde.blowgun","faction":1,"type":29,"family":3,"name":"Sarbacane gobeline","po":840,"unlock_missions":100,"role":"Chasseuse de rapides","tradeoff":"Dégâts ×1,8 contre les rapides, mais ×0,5 contre les lourds.","stats":{"price":75,"damage":5.0,"interval":0.9,"range":4.5,"heavy_mult":0.5,"fast_mult":1.8}},
	{"id":"alliance.frostmage","faction":0,"type":30,"family":2,"name":"Mage de givre","po":900,"unlock_missions":110,"role":"Ralentit la cible","tradeoff":"Ralentit l'ennemi touché de 40 % pendant 3 s, mais ne vise qu'un ennemi à la fois.","stats":{"price":85,"damage":19.5,"interval":1.6,"range":4.2,"slow_seconds":3.0}},
	{"id":"alliance.observer","faction":0,"type":31,"family":0,"name":"Éclaireur-observateur","po":960,"unlock_missions":120,"role":"Marque une cible","tradeoff":"Les autres défenseurs infligent +55 % à la cible marquée 4 s, mais il blesse peu.","stats":{"price":60,"damage":6.2,"interval":1.5,"range":5.0,"mark_seconds":4.0,"mark_bonus":0.55}},
	{"id":"alliance.priest","faction":0,"type":32,"family":2,"name":"Prêtre guerrier","po":1020,"unlock_missions":130,"role":"Bénit ses voisins","tradeoff":"+40 % de dégâts aux défenseurs à moins de 4,2 cases, mais perd sa valeur sans voisins.","stats":{"price":80,"damage":26.0,"interval":2.0,"range":3.5,"aura_radius":4.2,"aura_bonus":0.4}},
	{"id":"horde.swampshaman","faction":1,"type":33,"family":5,"name":"Chaman des marais","po":900,"unlock_missions":110,"role":"Ralentit et maudit","tradeoff":"Ralentit l'ennemi touché de 40 % pendant 3 s, mais ses dégâts sont très faibles.","stats":{"price":90,"damage":5.0,"interval":1.8,"range":4.2,"curse_damage":4.0,"slow_seconds":3.0}},
	{"id":"horde.wartotem","faction":1,"type":34,"family":3,"name":"Totem de guerre","po":960,"unlock_missions":120,"role":"Marque une cible","tradeoff":"Les autres défenseurs infligent +20 % à la cible marquée 4 s, mais il ne blesse presque pas.","stats":{"price":60,"damage":3.0,"interval":1.5,"range":5.0,"mark_seconds":4.0,"mark_bonus":0.2}},
	{"id":"horde.elder","faction":1,"type":35,"family":3,"name":"Ancien des tribus","po":1020,"unlock_missions":130,"role":"Bénit ses voisins","tradeoff":"+40 % de dégâts aux défenseurs à moins de 4,2 cases, mais perd sa valeur sans voisins.","stats":{"price":80,"damage":9.4,"interval":2.0,"range":3.5,"aura_radius":4.2,"aura_bonus":0.4}},
	{"id":"alliance.mercenary","faction":0,"type":36,"family":0,"name":"Marchand mercenaire","po":1080,"unlock_missions":140,"role":"Pille les dépouilles","tradeoff":"L'ennemi touché rapporte +120 % d'or s'il est éliminé dans les 4 s, mais le marchand frappe peu.","stats":{"price":70,"damage":11.0,"interval":1.8,"range":3.5,"loot_seconds":4.0,"loot_bonus":1.2}},
	{"id":"alliance.trapper","faction":0,"type":37,"family":1,"name":"Piégeur nain","po":1140,"unlock_missions":150,"role":"Pièges à l'entrée","tradeoff":"×1,8 contre les ennemis en début de trajet, ×0,4 contre ceux en fin de trajet.","stats":{"price":80,"damage":22.0,"interval":2.4,"range":3.8,"entrance_mult":1.8,"exit_mult":0.4}},
	{"id":"alliance.ballista","faction":0,"type":38,"family":1,"name":"Balliste royale","po":1200,"unlock_missions":160,"role":"Défense de la forteresse","tradeoff":"×1,8 contre les ennemis en fin de trajet, ×0,4 contre ceux en début de trajet.","stats":{"price":95,"damage":36.0,"interval":3.5,"range":5.5,"entrance_mult":0.4,"exit_mult":1.8}},
	{"id":"alliance.alchemist","faction":0,"type":39,"family":2,"name":"Alchimiste","po":1250,"unlock_missions":170,"role":"Réaction en chaîne","tradeoff":"L'ennemi touché explose à sa mort (80 dégâts autour de lui dans les 4 s), mais l'alchimiste tire lentement.","stats":{"price":90,"damage":17.5,"interval":2.0,"range":4.0,"volatile_seconds":4.0,"volatile_damage":80.0,"volatile_radius":1.4}},
	{"id":"alliance.veteran","faction":0,"type":40,"family":1,"name":"Vétéran royal","po":1300,"unlock_missions":180,"role":"Aguerri avec le temps","tradeoff":"+16 % de dégâts par vague survivée depuis son achat (jusqu'à +90 %), mais faible au début.","stats":{"price":60,"damage":13.5,"interval":2.0,"range":4.0,"pivot_bonus":0.16}},
	{"id":"horde.pillager","faction":1,"type":41,"family":3,"name":"Pillard gobelin","po":1080,"unlock_missions":140,"role":"Pille les dépouilles","tradeoff":"L'ennemi touché rapporte +120 % d'or s'il est éliminé dans les 4 s, mais le pillard frappe peu.","stats":{"price":70,"damage":6.3,"interval":1.8,"range":3.5,"loot_seconds":4.0,"loot_bonus":1.2}},
	{"id":"horde.minelayer","faction":1,"type":42,"family":4,"name":"Poseur de mines","po":1140,"unlock_missions":150,"role":"Mines à l'entrée","tradeoff":"×1,8 contre les ennemis en début de trajet, ×0,4 contre ceux en fin de trajet.","stats":{"price":90,"damage":22.0,"interval":2.4,"range":3.8,"entrance_mult":1.8,"exit_mult":0.4}},
	{"id":"horde.warballista","faction":1,"type":43,"family":3,"name":"Baliste de guerre","po":1200,"unlock_missions":160,"role":"Défense de la forteresse","tradeoff":"×1,8 contre les ennemis en fin de trajet, ×0,4 contre ceux en début de trajet.","stats":{"price":105,"damage":25.0,"interval":3.5,"range":5.5,"entrance_mult":0.4,"exit_mult":1.8}},
	{"id":"horde.kamikaze","faction":1,"type":44,"family":4,"name":"Gobelin des braises","po":1250,"unlock_missions":170,"role":"Réaction en chaîne","tradeoff":"L'ennemi touché explose à sa mort (80 dégâts autour de lui dans les 4 s), mais le gobelin frappe peu.","stats":{"price":90,"damage":6.0,"interval":2.0,"range":4.0,"volatile_seconds":4.0,"volatile_damage":80.0,"volatile_radius":1.4}},
	{"id":"horde.warveteran","faction":1,"type":45,"family":3,"name":"Chef de guerre vétéran","po":1300,"unlock_missions":180,"role":"Aguerri avec le temps","tradeoff":"+16 % de dégâts par vague survivée depuis son achat (jusqu'à +90 %), mais faible au début.","stats":{"price":60,"damage":8.1,"interval":2.0,"range":4.0,"pivot_bonus":0.16}},
]
## Unités retirées de la boutique (décision du porteur, 15 novembre 2026 : 20 unités par faction). Elles restent connues du modèle pour rejouer les anciens rapports
## et migrer les anciennes sauvegardes, mais ne sont plus proposées ni achetables.
const RETIRED: Array[Dictionary] = [
	{"id":"horde.skeleton","faction":1,"type":46,"family":3,"name":"Fantassin squelette","po":1350,"unlock_missions":190,"role":"Défense d'os très bon marché","tradeoff":"Très peu cher et très rapide de près, mais portée minuscule et coups faibles.","stats":{"price":40,"damage":6.0,"interval":0.6,"range":2.0}},
	{"id":"alliance.gnome","faction":0,"type":47,"family":0,"name":"Tirailleur gnome","po":1350,"unlock_missions":190,"role":"Escarmouche très bon marché","tradeoff":"Peu cher et très rapide de près, mais portée courte et coups faibles.","stats":{"price":45,"damage":6.0,"interval":0.65,"range":2.6}}
]
const BRANCHES: Dictionary = {
	6:[{"name":"Tir fulgurant","description":"Impact et portée renforcés, tirs moins fréquents.","damage":29.25,"interval":1.0,"range":4.5},{"name":"Éclaireur de volée","description":"Cadence renforcée, portée encore réduite.","damage":14.625,"interval":0.42,"range":3.0}],
	7:[{"name":"Tireur de précision","description":"Impact renforcé, rechargement plus long.","damage":180.0,"interval":4.8,"range":6.0},{"name":"Guetteur des crêtes","description":"Portée renforcée, dégâts et cadence conservés.","damage":123.5,"interval":4.0,"range":7.5}],
	8:[{"name":"Chasseur de têtes","description":"Impact principal renforcé au détriment du rebond.","damage":29.75,"secondary_damage":4.55},{"name":"Pisteur des ricochets","description":"Trois rebonds plus légers, impact principal réduit.","damage":21.0,"secondary_damage":6.44,"secondary_cap":3}],
	9:[{"name":"Bombardier de siège","description":"Impact renforcé, éclats moins puissants.","damage":78.0,"secondary_damage":16.9},{"name":"Éclats dispersés","description":"Explosion étendue à six voisins, impact principal réduit.","damage":48.75,"secondary_damage":19.5,"secondary_cap":6,"radius":1.4}],
	10:[{"name":"Longue vue","description":"Impact et portée renforcés, tirs moins fréquents.","damage":48.75,"interval":2.288,"range":8.0},{"name":"Veille rapprochée","description":"Cadence renforcée, portée réduite.","damage":24.375,"interval":0.96,"range":6.5}],
	11:[{"name":"Coup décisif","description":"Impact et portée renforcés, tirs moins fréquents.","damage":312.0,"interval":7.15,"range":7.0},{"name":"Tir enchaîné","description":"Cadence renforcée, portée réduite.","damage":156.0,"interval":3.0,"range":5.5}],
	12:[{"name":"Rafale lourde","description":"Impact et portée renforcés, tirs moins fréquents.","damage":15.6,"interval":0.429,"range":4.0},{"name":"Rafale vive","description":"Cadence renforcée, portée réduite.","damage":7.8,"interval":0.18,"range":2.5}],
	13:[{"name":"Pilonnage","description":"Impact renforcé, éclats plus puissants.","damage":180.375,"interval":5.72,"range":5.0,"secondary_damage":76.5},{"name":"Tir tendu","description":"Chaîne étendue à plus de voisins, impact réduit.","damage":90.188,"interval":2.4,"range":3.5,"secondary_damage":82.875,"secondary_cap":7,"radius":1.85}],
	14:[{"name":"Pointe lourde","description":"Impact et portée renforcés, tirs moins fréquents.","damage":68.25,"interval":1.716,"range":3.2},{"name":"Estoc rapide","description":"Cadence renforcée, portée réduite.","damage":34.125,"interval":0.72,"range":1.7}],
	15:[{"name":"Brasier profond","description":"Brûlure beaucoup plus forte, impact réduit.","damage":43.875,"interval":2.86,"range":5.0,"curse_damage":39.0},{"name":"Étincelles","description":"Brûlure plus modérée, tirs plus fréquents.","damage":21.938,"interval":1.2,"range":3.5,"curse_damage":19.5}],
	16:[{"name":"Longue vue","description":"Impact et portée renforcés, tirs moins fréquents.","damage":38.513,"interval":2.288,"range":8.0},{"name":"Veille rapprochée","description":"Cadence renforcée, portée réduite.","damage":19.256,"interval":0.96,"range":6.5}],
	17:[{"name":"Coup décisif","description":"Impact et portée renforcés, tirs moins fréquents.","damage":273.0,"interval":6.435,"range":6.0},{"name":"Tir enchaîné","description":"Cadence renforcée, portée réduite.","damage":136.5,"interval":2.7,"range":4.5}],
	18:[{"name":"Rafale lourde","description":"Impact et portée renforcés, tirs moins fréquents.","damage":13.163,"interval":0.5,"range":4.2},{"name":"Rafale vive","description":"Cadence renforcée, portée réduite.","damage":6.581,"interval":0.21,"range":2.7}],
	19:[{"name":"Pilonnage","description":"Impact renforcé, éclats plus puissants.","damage":112.125,"interval":6.006,"range":5.2,"secondary_damage":48.0},{"name":"Tir tendu","description":"Chaîne étendue à plus de voisins, impact réduit.","damage":56.062,"interval":2.52,"range":3.7,"secondary_damage":52.0,"secondary_cap":7,"radius":1.95}],
	20:[{"name":"Pointe lourde","description":"Impact et portée renforcés, tirs moins fréquents.","damage":39.975,"interval":1.859,"range":3.2},{"name":"Estoc rapide","description":"Cadence renforcée, portée réduite.","damage":19.987,"interval":0.78,"range":1.7}],
	21:[{"name":"Brasier profond","description":"Brûlure beaucoup plus forte, impact réduit.","damage":37.05,"interval":2.86,"range":5.2,"curse_damage":53.625},{"name":"Étincelles","description":"Brûlure plus modérée, tirs plus fréquents.","damage":18.525,"interval":1.2,"range":3.7,"curse_damage":26.812}],
	22:[{"name":"Foudre étendue","description":"Impact renforcé, éclats plus puissants.","damage":82.875,"interval":2.574,"range":4.8,"secondary_damage":27.6},{"name":"Étincelles rapides","description":"Chaîne étendue à plus de voisins, impact réduit.","damage":41.438,"interval":1.08,"range":3.3,"secondary_damage":29.9,"secondary_cap":5,"radius":1.55}],
	23:[{"name":"Coup de grâce","description":"Impact et portée renforcés, tirs moins fréquents.","damage":31.688,"interval":1.573,"range":5.0},{"name":"Tir enchaîné","description":"Cadence renforcée, portée réduite.","damage":15.844,"interval":0.66,"range":3.5}],
	24:[{"name":"Écrasement","description":"Impact et portée renforcés, tirs moins fréquents.","damage":156.0,"interval":4.29,"range":5.5},{"name":"Frappe nerveuse","description":"Cadence renforcée, portée réduite.","damage":78.0,"interval":1.8,"range":4.0}],
	25:[{"name":"Tir précis","description":"Impact et portée renforcés, tirs moins fréquents.","damage":43.875,"interval":1.287,"range":5.5},{"name":"Tir continu","description":"Cadence renforcée, portée réduite.","damage":21.938,"interval":0.54,"range":4.0}],
	26:[{"name":"Foudre étendue","description":"Impact renforcé, éclats plus puissants.","damage":45.338,"interval":2.574,"range":4.5,"secondary_damage":17.4},{"name":"Étincelles rapides","description":"Chaîne étendue à plus de voisins, impact réduit.","damage":22.669,"interval":1.08,"range":3.0,"secondary_damage":18.85,"secondary_cap":5,"radius":1.55}],
	27:[{"name":"Coup de grâce","description":"Impact et portée renforcés, tirs moins fréquents.","damage":19.5,"interval":1.573,"range":5.0},{"name":"Tir enchaîné","description":"Cadence renforcée, portée réduite.","damage":9.75,"interval":0.66,"range":3.5}],
	28:[{"name":"Écrasement","description":"Impact et portée renforcés, tirs moins fréquents.","damage":156.0,"interval":4.576,"range":4.8},{"name":"Frappe nerveuse","description":"Cadence renforcée, portée réduite.","damage":78.0,"interval":1.92,"range":3.3}],
	29:[{"name":"Tir précis","description":"Impact et portée renforcés, tirs moins fréquents.","damage":24.375,"interval":1.287,"range":5.5},{"name":"Tir continu","description":"Cadence renforcée, portée réduite.","damage":12.188,"interval":0.54,"range":4.0}],
	30:[{"name":"Givre profond","description":"Impact et portée renforcés, tirs moins fréquents.","damage":95.062,"interval":2.288,"range":5.2},{"name":"Givre vif","description":"Cadence renforcée, portée réduite.","damage":47.531,"interval":0.96,"range":3.7}],
	31:[{"name":"Marque profonde","description":"Impact et portée renforcés, tirs moins fréquents.","damage":30.225,"interval":2.145,"range":6.0},{"name":"Marque rapide","description":"Cadence renforcée, portée réduite.","damage":15.113,"interval":0.9,"range":4.5}],
	32:[{"name":"Bénédiction large","description":"Impact et portée renforcés, tirs moins fréquents.","damage":126.75,"interval":2.86,"range":4.5},{"name":"Bénédiction vive","description":"Cadence renforcée, portée réduite.","damage":63.375,"interval":1.2,"range":3.0}],
	33:[{"name":"Givre profond","description":"Brûlure beaucoup plus forte, impact réduit.","damage":24.375,"interval":2.574,"range":5.2,"curse_damage":19.5},{"name":"Givre vif","description":"Brûlure plus modérée, tirs plus fréquents.","damage":12.188,"interval":1.08,"range":3.7,"curse_damage":9.75}],
	34:[{"name":"Marque profonde","description":"Impact et portée renforcés, tirs moins fréquents.","damage":14.625,"interval":2.145,"range":6.0},{"name":"Marque rapide","description":"Cadence renforcée, portée réduite.","damage":7.312,"interval":0.9,"range":4.5}],
	35:[{"name":"Bénédiction large","description":"Impact et portée renforcés, tirs moins fréquents.","damage":45.825,"interval":2.86,"range":4.5},{"name":"Bénédiction vive","description":"Cadence renforcée, portée réduite.","damage":22.913,"interval":1.2,"range":3.0}],
	36:[{"name":"Butin profond","description":"Impact et portée renforcés, tirs moins fréquents.","damage":53.625,"interval":2.574,"range":4.5},{"name":"Butin rapide","description":"Cadence renforcée, portée réduite.","damage":26.812,"interval":1.08,"range":3.0}],
	37:[{"name":"Piège lourd","description":"Impact et portée renforcés, tirs moins fréquents.","damage":107.25,"interval":3.432,"range":4.8},{"name":"Piège vif","description":"Cadence renforcée, portée réduite.","damage":53.625,"interval":1.44,"range":3.3}],
	38:[{"name":"Trait de siège","description":"Impact et portée renforcés, tirs moins fréquents.","damage":175.5,"interval":5.005,"range":6.5},{"name":"Trait rapide","description":"Cadence renforcée, portée réduite.","damage":87.75,"interval":2.1,"range":5.0}],
	39:[{"name":"Cataclysme","description":"Impact et portée renforcés, tirs moins fréquents.","damage":85.312,"interval":2.86,"range":5.0},{"name":"Étincelles instables","description":"Cadence renforcée, portée réduite.","damage":42.656,"interval":1.2,"range":3.5}],
	40:[{"name":"Vétéran légendaire","description":"Impact et portée renforcés, tirs moins fréquents.","damage":65.812,"interval":2.86,"range":5.0},{"name":"Vétéran vif","description":"Cadence renforcée, portée réduite.","damage":32.906,"interval":1.2,"range":3.5}],
	41:[{"name":"Butin profond","description":"Impact et portée renforcés, tirs moins fréquents.","damage":30.712,"interval":2.574,"range":4.5},{"name":"Butin rapide","description":"Cadence renforcée, portée réduite.","damage":15.356,"interval":1.08,"range":3.0}],
	42:[{"name":"Piège lourd","description":"Impact et portée renforcés, tirs moins fréquents.","damage":107.25,"interval":3.432,"range":4.8},{"name":"Piège vif","description":"Cadence renforcée, portée réduite.","damage":53.625,"interval":1.44,"range":3.3}],
	43:[{"name":"Trait de siège","description":"Impact et portée renforcés, tirs moins fréquents.","damage":121.875,"interval":5.005,"range":6.5},{"name":"Trait rapide","description":"Cadence renforcée, portée réduite.","damage":60.938,"interval":2.1,"range":5.0}],
	44:[{"name":"Cataclysme","description":"Impact et portée renforcés, tirs moins fréquents.","damage":29.25,"interval":2.86,"range":5.0},{"name":"Étincelles instables","description":"Cadence renforcée, portée réduite.","damage":14.625,"interval":1.2,"range":3.5}],
	47:[{"name":"Tir appuyé","description":"Impact et portée renforcés, tirs moins fréquents.","damage":29.25,"interval":0.93,"range":3.6},{"name":"Tir de harcèlement","description":"Cadence renforcée, portée réduite.","damage":14.625,"interval":0.39,"range":2.1}],
	46:[{"name":"Os lourds","description":"Impact et portée renforcés, tirs moins fréquents.","damage":29.25,"interval":0.858,"range":3.0},{"name":"Cliquetis","description":"Cadence renforcée, portée réduite.","damage":14.625,"interval":0.36,"range":1.5}],
	45:[{"name":"Vétéran légendaire","description":"Impact et portée renforcés, tirs moins fréquents.","damage":39.487,"interval":2.86,"range":5.0},{"name":"Vétéran vif","description":"Cadence renforcée, portée réduite.","damage":19.744,"interval":1.2,"range":3.5}]
}

## Dégâts d'avant la v0.276 des unités rééquilibrées (O-031), pour rejouer les anciens rapports (`rules_v276` du modèle).
const VALUES_V275: Dictionary = {
	10:{"stats":{"damage":6.5},"branches":[{"damage":31.688},{"damage":15.844}]},
	13:{"stats":{"damage":26.0,"secondary_damage":18.0},"branches":[{"damage":126.75,"secondary_damage":54.0},{"damage":63.375,"secondary_damage":58.5}]},
	15:{"stats":{"damage":17.0,"curse_damage":22.0},"branches":[{"damage":82.875,"curse_damage":107.25},{"damage":41.438,"curse_damage":53.625}]},
	16:{"stats":{"damage":6.0},"branches":[{"damage":29.25},{"damage":14.625}]},
	21:{"stats":{"damage":5.0,"curse_damage":7.2},"branches":[{"damage":24.375,"curse_damage":35.1},{"damage":12.188,"curse_damage":17.55}]},
	22:{"stats":{"damage":13.0,"secondary_damage":7.0},"branches":[{"damage":63.375,"secondary_damage":21.0},{"damage":31.688,"secondary_damage":22.75}]},
	30:{"stats":{"damage":12.0},"branches":[{"damage":58.5},{"damage":29.25}]},
	31:{"stats":{"damage":3.0},"branches":[{"damage":14.625},{"damage":7.312}]},
	32:{"stats":{"damage":9.0},"branches":[{"damage":43.875},{"damage":21.938}]},
	35:{"stats":{"damage":9.0},"branches":[{"damage":43.875},{"damage":21.938}]},
	36:{"stats":{"damage":8.0},"branches":[{"damage":39.0},{"damage":19.5}]},
	39:{"stats":{"damage":6.0},"branches":[{"damage":29.25},{"damage":14.625}]},
	40:{"stats":{"damage":12.0},"branches":[{"damage":58.5},{"damage":29.25}]},
	41:{"stats":{"damage":7.0},"branches":[{"damage":34.125},{"damage":17.062}]}
}

## Dégâts de la v0.276 des unités reprises par la seconde passe (v0.277), pour rejouer ses rapports (`rules_v277` du modèle).
const VALUES_V276: Dictionary = {
	10:{"stats":{"damage":11.0},"branches":[{"damage":53.625},{"damage":26.812}]},
	22:{"stats":{"damage":16.0,"secondary_damage":8.7},"branches":[{"damage":78.0,"secondary_damage":26.1},{"damage":39.0,"secondary_damage":28.275}]},
	31:{"stats":{"damage":7.8},"branches":[{"damage":38.025},{"damage":19.012}]},
	36:{"stats":{"damage":11.5},"branches":[{"damage":56.062},{"damage":28.031}]}
}

## Valeurs des v0.277 à v0.355 des unités de la Fureur reprises en v0.356, pour rejouer les rapports antérieurs (`rules_v356` du modèle). Dégâts, sauf pour le Totem de guerre (marque).
const VALUES_V355: Dictionary = {
	8:{"stats":{"damage":10.0,"secondary_damage":4.0},"branches":[{"damage":42.5,"secondary_damage":6.5},{"damage":30.0,"secondary_damage":9.2}]},
	18:{"stats":{"damage":3.5},"branches":[{"damage":17.062},{"damage":8.531}]},
	20:{"stats":{"damage":15.0},"branches":[{"damage":73.125},{"damage":36.562}]},
	26:{"stats":{"damage":12.0,"secondary_damage":7.5},"branches":[{"damage":58.5,"secondary_damage":22.5},{"damage":29.25,"secondary_damage":24.375}]},
	27:{"stats":{"damage":6.2},"branches":[{"damage":30.225},{"damage":15.113}]},
	29:{"stats":{"damage":8.5},"branches":[{"damage":41.438},{"damage":20.719}]},
	34:{"stats":{"mark_bonus":0.55},"branches":[{},{}]},
	35:{"stats":{"damage":16.0},"branches":[{"damage":78.0},{"damage":39.0}]},
	41:{"stats":{"damage":10.5},"branches":[{"damage":51.188},{"damage":25.594}]},
	43:{"stats":{"damage":36.0},"branches":[{"damage":175.5},{"damage":87.75}]},
	45:{"stats":{"damage":11.0},"branches":[{"damage":53.625},{"damage":26.812}]}
}

## Anciennes valeurs d'une unité, vides si elle n'a pas changé depuis. `before` : 276, 277 ou 356 = valeurs d'avant cette version ; 0 = valeurs du jour.
static func values_before(type: int, before: int) -> Dictionary:
	if before == 276 and VALUES_V275.has(type): return VALUES_V275[type]
	if before == 277 and VALUES_V276.has(type): return VALUES_V276[type]
	return VALUES_V355.get(type,{}) if before > 0 else {}

static func family(type: int) -> int:
	if type >= 0 and type < 6: return type
	var entry: Dictionary = for_type(type)
	return int(entry.family) if not entry.is_empty() else -1

static func family_label(type: int) -> String:
	var names: Array[String] = ["Archer elfe","Arbalétrier nain","Mage humain","Lanceur de haches troll","Sapeur gobelin","Chaman orc"]
	var base: int = family(type)
	if base < 0: return "Unité inconnue"
	var label: String = names[base]
	var alternatives: Array[String] = []
	for entry in CARDS:
		if entry.family == base: alternatives.append(entry.name)
	# Au-delà de deux alternatives, le libellé reste court : la boutique en détaille chaque unité.
	if alternatives.size() > 2: return label+" et ses alternatives"
	for name in alternatives: label += " / "+name
	return label

static func talent_description(text: String, faction: int) -> String:
	var names: Array[String] = ["Archer elfe","Arbalétrier nain","Mage humain","Lanceur de haches","Sapeur gobelin","Chaman orc"]
	for base in ([0,1,2] if faction == 0 else [3,4,5]): text = text.replace(names[base],family_label(base))
	return text

## Unités héroïques (v0.269, décisions du porteur du 28 novembre 2026) : une par faction, débloquée quand les 200 missions héroïques de la faction sont réussies,
## une seule par mission, en plus des trois types habituels et de l'option de boutique, en Héroïque et en Mythique. Hors boutique (aucun achat en PO).
## Valeurs validées par le porteur, à confirmer en jeu ; rayon des auras aligné sur celui du Prêtre guerrier (4,2 cases, `AURA_RADIUS`) au lieu des 3,6 proposés, confirmé par le porteur le 28 novembre 2026. Dessins de Codex à venir : silhouettes provisoires du Prêtre guerrier et du Chef de guerre vétéran.
const HEROIC_UNITS: Array[Dictionary] = [
	{"id":"alliance.paladin","faction":0,"type":48,"family":-1,"name":"Paladin du Rempart","po":0,"heroic_unit":true,"role":"Héros du rempart","tradeoff":"Frappe fort de près et ralentit sa cible 1,5 s ; +20 % de dégâts aux défenseurs à moins de 4,2 cases. Un seul par mission.","stats":{"price":150,"damage":40.0,"interval":2.0,"range":2.5,"slow_seconds":1.5,"aura_radius":4.2,"aura_bonus":0.2}},
	{"id":"horde.warlord","faction":1,"type":49,"family":-1,"name":"Seigneur de guerre","po":0,"heroic_unit":true,"role":"Cri de guerre","tradeoff":"Coups lourds ; +20 % de dégâts et de cadence aux défenseurs à moins de 4,2 cases. Un seul par mission.","stats":{"price":150,"damage":40.0,"interval":2.0,"range":3.0,"aura_radius":4.2,"aura_bonus":0.2,"aura_rate":0.2}},
]

static func heroic_unit_for(faction: int) -> Dictionary:
	for entry in HEROIC_UNITS:
		if entry.faction == faction: return entry.duplicate(true)
	return {}

static func is_heroic_unit(type: int) -> bool:
	for entry in HEROIC_UNITS:
		if entry.type == type: return true
	return false

static func card(id: Variant) -> Dictionary:
	if not id is String: return {}
	for entry in CARDS:
		if entry.id == id: return entry.duplicate(true)
	return {}

static func for_faction(faction: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for entry in CARDS:
		if entry.faction == faction: result.append(entry.duplicate(true))
	return result

static func for_type(type: int) -> Dictionary:
	for entry in CARDS:
		if entry.type == type: return entry.duplicate(true)
	for entry in RETIRED:
		if entry.type == type: return entry.duplicate(true)
	for entry in HEROIC_UNITS:
		if entry.type == type: return entry.duplicate(true)
	return {}

static func retired_card(id: Variant) -> Dictionary:
	if not id is String: return {}
	for entry in RETIRED:
		if entry.id == id: return entry.duplicate(true)
	return {}

static func valid_inventory(faction: int, owned: Variant, selected: Variant) -> bool:
	if faction not in [0,1] or not owned is Dictionary or not selected is String or owned.size() > CARDS.size(): return false
	for id in owned:
		var entry: Dictionary = card(id)
		if entry.is_empty(): entry = retired_card(id) # tolérée à la lecture : la migration du profil la rembourse
		var paid: Variant = owned[id]
		if entry.is_empty() or entry.faction != faction or not (paid is int or paid is float) or not is_finite(float(paid)) or paid != floorf(float(paid)) or paid < 0 or paid > 1000000000: return false
	return selected.is_empty() or owned.has(selected)
