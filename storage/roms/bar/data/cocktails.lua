-- Cocktails : recettes exactes, chacune avec sa source. Aucune recette ni dose inventée.
-- Priorité des sources : référentiels de l'école française (programme de la mention complémentaire barman),
-- puis IBA (International Bartenders Association), puis The Savoy Cocktail Book (1930).
-- Fichier modifiable (vim). Un cocktail = un bloc { … }, ingrédients avec les id de ingredients.lua.
--   ing     : { id, quantité, unité }  (unité absente = cl ; quantité absente = « à compléter » ou « quelques »)
--             unité « cl (précision) » : la précision s'affiche après l'ingrédient, ex. rhum blanc (agricole)
--             opt = true : facultatif (déco), ne compte pas pour savoir si le cocktail est faisable
--   methode : Shaker / Verre à mélange / Directement dans le verre / Pilé dans le verre / Blender / En couches
--   examen  : M = liste officielle retenue pour l'examen (livret de 2008), T = tombé au tirage au sort de 2012,
--             L = sur la liste du livret, mais dose tirée d'une autre publication (pas de dose officielle retrouvée)
--   creation : création maison (pas de source publiée) ; remplace « source »
--   source  : d'où viennent les doses ; autre = doses d'une autre source reconnue
--   origine : proportions du texte d'origine quand il compte en dixièmes ou en tiers
--             (converties ici sur 7 cl pour un verre court ou à compléter, 12 cl pour un verre long, arrondies à 0,1)
-- La force (léger / moyen / costaud) est calculée toute seule à partir des degrés de ingredients.lua.
local C = {}
local function add(t) C[#C + 1] = t end

-------------------------------------------------------------------------------- programme de l'examen français (socle 2025, carnet apeb 2020, liste abf 2012)
add{ nom = "Alexander", verre = "Coupe", methode = "Shaker",
  ing = { {"creme",2}, {"cacao_brun",2}, {"cognac",5}, {"glacons"}, {"muscade",nil,"râpée",opt=true} },
  etapes = "Secouer fort avec des glaçons, filtrer dans une coupe, râper un peu de muscade dessus.",
  gout = "Crémeux, chocolaté, doux", note = "Un cocktail-dessert. Le carnet APEB l'appelle « Brandy Alexander » : l'Alexander d'origine est au gin.",
  examen = "MT", source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 3 cl de chaque" }
add{ nom = "Amaretto Sour", verre = "Tumbler", methode = "Shaker",
  ing = { {"citron_jaune",2,"cl de jus"}, {"amaretto",5}, {"sucre",1,"cuillère de bar",opt=true}, {"oeuf",nil,"2 cl de blanc",opt=true}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Secouer (sans glace d'abord s'il y a du blanc d'œuf), puis avec glaçons ; servir sur glace.",
  gout = "Amande, acidulé, doux", note = "Facile à aimer, même sans aimer les cocktails.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Americano", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"vermouth_rouge",2}, {"campari",5}, {"eau_gazeuse",5}, {"glacons"}, {"orange",1,"demi-tranche",opt=true}, {"citron_jaune",1,"demi-tranche",opt=true} },
  etapes = "Verser Campari et vermouth sur des glaçons, compléter d'eau gazeuse, remuer doucement, ajouter l'orange.",
  gout = "Amer, doux-amer, léger", note = "Créé à Milan ; servi avec de l'eau gazeuse aux clients américains, d'où son nom.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 3 cl de Campari, 3 cl de vermouth, un trait d'eau gazeuse" }
add{ nom = "Apple Colada", verre = "Verre haut", methode = "Shaker",
  ing = { {"creme_coco",2}, {"jus_pomme",6,"cl (trouble)"}, {"rhum_blanc",4}, {"glacons"} },
  etapes = "Secouer avec des glaçons, verser dans un verre haut rempli de glace.",
  gout = "Pomme, coco, doux", note = "La Piña Colada où le jus de pomme trouble remplace l'ananas.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Aviation", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_jaune",1,"cl de jus"}, {"marasquin",1.5}, {"creme_violette",0.5}, {"gin",4}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Secouer avec des glaçons, filtrer dans un verre rafraîchi, garnir d'une cerise.",
  gout = "Sec, acidulé, floral", note = "Recette publiée par Hugo Ensslin à New York en 1916.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4,5 cl gin, 1,5 marasquin, 1,5 citron, 1 cuillère de violette" }
add{ nom = "B-52", verre = "Verre à shot", methode = "En couches",
  ing = { {"liqueur_cafe",2}, {"creme_irl",2}, {"grand_marnier",2} },
  etapes = "Verser dans l'ordre, doucement sur le dos d'une cuillère, pour faire trois couches.",
  gout = "Café, crème, orange, sucré", note = "Un shot en trois couches : liqueur de café, crème de whiskey, Grand Marnier.",
  examen = "M", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Bacardi Cocktail", verre = "Coupe", methode = "Shaker",
  ing = { {"grenadine",1}, {"citron_vert",2,"cl de jus"}, {"rhum_blanc",4,"cl (Bacardi)"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Acidulé, fruité, rose", note = "Aux États-Unis, la justice a tranché : seul le rhum Bacardi donne droit au nom.",
  examen = "MT", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Balalaïka", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_jaune",2.1,"cl de jus"}, {"triple_sec",2.1}, {"vodka",2.8}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Agrumes, vif, sec", note = "Aussi appelé « Troïka ». Un Sidecar passé à la vodka.",
  examen = "MT", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "3/10 jus de citron jaune, 3/10 triple sec, 4/10 vodka" }
add{ nom = "Bamboo", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"xeres",3.5,"cl (fino)"}, {"vermouth_dry",3.5}, {"orange_bitters",2,"traits"}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer dans un verre rafraîchi, exprimer un zeste de citron.",
  gout = "Vineux, sec, épicé", note = "Popularisé au Japon par Louis Eppinger au début des années 1900.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Banana Bliss", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"creme_banane",3.5}, {"cognac",3.5}, {"glacons"} },
  etapes = "Remuer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Banane, chaleureux, sucré", note = "Moitié-moitié : le digestif gourmand de la liste ABF.",
  source = "Liste des classiques, Association des Barmen de France (2012)", origine = "5/10 crème de banane, 5/10 cognac" }
add{ nom = "B & B", verre = "Verre à dégustation", methode = "Directement dans le verre",
  ing = { {"benedictine",3.5}, {"cognac",3.5} },
  etapes = "Verser les deux dans un verre à dégustation et remuer.",
  gout = "Herbacé, miel, chaleureux", note = "« Bénédictine & Brandy ».",
  source = "Liste des classiques, Association des Barmen de France (2012)", origine = "5/10 bénédictine, 5/10 cognac" }
add{ nom = "Barbotage", verre = "Flûte", methode = "Shaker",
  ing = { {"grenadine",1}, {"citron_jaune",2,"cl de jus"}, {"jus_orange",4}, {"champagne",5}, {"glacons"} },
  etapes = "Secouer tout sauf le champagne avec des glaçons, passer dans une flûte, compléter de champagne, remuer légèrement.",
  gout = "Orangé, acidulé, pétillant", note = "Un Florida au champagne : c'est écrit « Barbottage » sur les sujets d'examen.",
  examen = "MT", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Bellini", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"puree_peche",4}, {"champagne",8} },
  etapes = "Verser la pêche bien fraîche puis le champagne, remuer légèrement.",
  gout = "Fruité (pêche), pétillant, doux", note = "Créé au Harry's Bar de Venise.",
  examen = "M", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 10 cl de prosecco, 5 cl de purée de pêche blanche" }
add{ nom = "Black Russian", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"liqueur_cafe",2}, {"vodka",5}, {"glacons"} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Café, sucré, fort", note = "Créé vers 1950 par Gustave Tops, barman au Métropole de Bruxelles.",
  examen = "M", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Bloody Maria", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"tabasco",2,"gouttes"}, {"worcester",1,"trait"}, {"citron_jaune",1,"cl de jus"}, {"tequila",4}, {"jus_tomate",7}, {"sel",nil,"au céleri"}, {"glacons"}, {"celeri",1,"branche",opt=true} },
  etapes = "Assaisonner sur la glace, verser les ingrédients, mélanger.",
  gout = "Salé, épicé, agave", note = "Le Bloody Mary à la tequila.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Bloody Mary", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"tabasco",2,"gouttes"}, {"worcester",1,"trait"}, {"citron_jaune",1,"cl de jus"}, {"vodka",4}, {"jus_tomate",7}, {"sel",nil,"au céleri"}, {"glacons"}, {"celeri",1,"branche",opt=true} },
  etapes = "Assaisonner sur la glace, verser les ingrédients, mélanger, ajuster au goût.",
  gout = "Salé, épicé, tomaté", note = "Le cocktail du brunch et du lendemain de fête.",
  examen = "M", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4,5 cl vodka, 9 cl tomate, 1,5 cl citron" }
add{ nom = "Blue Lagoon", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_jaune",0.7,"cl de jus"}, {"curacao_bleu",2.1}, {"vodka",4.2}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Agrumes, sec, puissant", note = "Surprise : à l'examen, c'est un short drink au citron, sans limonade.",
  examen = "MT", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "1/10 jus de citron jaune, 3/10 curaçao bleu, 6/10 vodka" }
add{ nom = "Bonneveine", verre = "Verre haut", methode = "Shaker",
  ing = { {"framboise",4,"pièces"}, {"sirop_mure",1}, {"jus_cranberry",7}, {"pastis",3}, {"glacons"} },
  etapes = "Piler les framboises avec le sirop dans le shaker, ajouter le reste, secouer, filtrer finement sur glace.",
  gout = "Anisé, fruits rouges, frais", note = "Création d'Henri Di Nola, Meilleur Ouvrier de France barman.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Bourbon Old Fashioned", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"sucre",0.25,"morceau"}, {"angostura",nil,"quelques gouttes"}, {"bourbon",5}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true}, {"orange",1,"demi-tranche",opt=true}, {"cerise",1,"cerise",opt=true} },
  etapes = "Écraser le sucre imbibé d'Angostura, ajouter glace et une partie du bourbon, remuer, compléter de glace et de bourbon, remuer encore.",
  gout = "Boisé, doux, épicé", note = "L'un des plus anciens cocktails : alcool, sucre, bitter, dilution.",
  examen = "M", source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 4,5 cl de bourbon ou rye, 1 sucre, Angostura, un peu d'eau" }
add{ nom = "Boulevardier", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"vermouth_rouge",3}, {"campari",3}, {"bourbon",3}, {"glacons"}, {"orange",1,"demi-tranche",opt=true} },
  etapes = "Verser sur des glaçons et mélanger.",
  gout = "Amer, boisé, rond", note = "Le cousin du Negroni, avec du bourbon à la place du gin.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4,5 cl bourbon, 3 cl Campari, 3 cl vermouth" }
add{ nom = "Bramble", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"sirop_sucre",0.5}, {"citron_jaune",1.5,"cl de jus"}, {"gin",4}, {"creme_mure",1}, {"glace_pilee"}, {"citron_jaune",1,"demi-tranche",opt=true} },
  etapes = "Mélanger sirop, citron et gin sur glace pilée, compléter de glace, verser la crème de mûre sans mélanger.",
  gout = "Fruité (mûre), acidulé", note = "Créé à Londres dans les années 1980 par Dick Bradsell.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 5 cl gin, 2,5 citron, 1,25 sirop, 1,5 mûre" }
add{ nom = "Brandy Egg Nogg", verre = "Verre haut", methode = "Shaker",
  ing = { {"sucre",1,"c. à café"}, {"oeuf",1,"jaune"}, {"cognac",4}, {"lait",nil,"pour compléter"}, {"glacons"}, {"muscade",nil,"râpée",opt=true} },
  etapes = "Secouer sucre, jaune et cognac avec des glaçons, verser dans un verre haut, compléter de lait, muscade râpée.",
  gout = "Onctueux, doux, épicé", note = "Le lait de poule de Noël, version barman.",
  source = "Liste des classiques, Association des Barmen de France (2012)" }
add{ nom = "Brave Bull", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"liqueur_cafe",2}, {"tequila",5}, {"glacons"} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Café, agave, puissant", note = "Le Black Russian à la tequila.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Bronx", verre = "Coupe", methode = "Shaker",
  ing = { {"jus_orange",0.5}, {"vermouth_rouge",1.5}, {"vermouth_dry",1.5}, {"gin",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Sec, orangé, herbacé", note = "Créé, dit-on, par Johnnie Solon au Waldorf Astoria de New York.",
  examen = "MT", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Bull Shot", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"tabasco",2,"gouttes"}, {"worcester",1,"trait"}, {"citron_jaune",1,"cl de jus"}, {"vodka",4}, {"bouillon",7}, {"sel",nil,"au céleri"}, {"glacons"} },
  etapes = "Assaisonner sur la glace, verser les ingrédients, mélanger.",
  gout = "Salé, corsé, surprenant", note = "Un Bloody Mary au bouillon de bœuf. Oui, vraiment.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Caipirinha", verre = "Tumbler", methode = "Pilé dans le verre",
  ing = { {"citron_vert",nil,"un demi, en morceaux"}, {"sucre",1,"cuillère de bar"}, {"cachaca",4}, {"glace_pilee"} },
  etapes = "Piler le citron avec le sucre, remplir de glace pilée, verser la cachaça, mélanger, compléter de glace.",
  gout = "Acidulé, sucré, vif", note = "Le cocktail national du Brésil.",
  examen = "M", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 6 cl de cachaça, 1 citron vert, 4 cuillères de sucre" }
add{ nom = "Caipirissima", verre = "Tumbler", methode = "Pilé dans le verre",
  ing = { {"citron_vert",nil,"un demi, en morceaux"}, {"sucre",1,"cuillère de bar"}, {"rhum_blanc",4}, {"glace_pilee"} },
  etapes = "Piler le citron avec le sucre, remplir de glace pilée, verser le rhum, mélanger.",
  gout = "Acidulé, sucré, vif", note = "La Caipirinha au rhum cubain.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Caipiroska", verre = "Tumbler", methode = "Pilé dans le verre",
  ing = { {"citron_vert",nil,"un demi, en morceaux"}, {"sucre",1,"cuillère de bar"}, {"vodka",4}, {"glace_pilee"} },
  etapes = "Comme une Caipirinha : citron et sucre écrasés, glace pilée, vodka, remuer.",
  gout = "Acidulé, sucré, neutre", note = "La Caipirinha à la vodka, « Caïpirovska » dans le socle.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Cardinale", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"vermouth_dry",3}, {"campari",3}, {"gin",3}, {"glacons"} },
  etapes = "Verser sur des glaçons et mélanger.",
  gout = "Sec, amer, puissant", note = "Le Negroni au vermouth sec.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4 cl gin, 2 cl vermouth sec, 1 cl Campari" }
add{ nom = "Champagne Cocktail", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"sucre",1,"morceau"}, {"angostura",1,"trait"}, {"cognac",1}, {"champagne",11}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Imbiber le sucre d'Angostura au fond de la flûte, ajouter le cognac, compléter de champagne frais.",
  gout = "Pétillant, sec, légèrement épicé", note = "Mentionné dès 1855 : le premier cocktail au champagne.",
  examen = "M", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 9 cl champagne, 1 cl cognac, 2 traits d'Angostura" }
add{ nom = "Chi Chi", verre = "Verre haut", methode = "Shaker",
  ing = { {"creme_coco",2}, {"jus_ananas",6}, {"vodka",4}, {"glacons"} },
  etapes = "Secouer avec des glaçons et verser dans un verre rempli de glace.",
  gout = "Coco, ananas, doux", note = "La Piña Colada à la vodka.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Chilcano de Pisco", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"citron_vert",1.5,"cl de jus"}, {"pisco",4}, {"ginger_beer",10}, {"glacons"}, {"angostura",2,"traits",opt=true} },
  etapes = "Verser sur des glaçons et mélanger.",
  gout = "Gingembre, raisin, frais", note = "Le Moscow Mule au pisco ; le bitter d'origine est l'amargo chuncho péruvien.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Blue Hawaiian", verre = "Verre haut", methode = "Shaker",
  ing = { {"creme_coco",2}, {"jus_ananas",6}, {"rhum_blanc",4}, {"curacao_bleu",1.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et verser dans un verre rempli de glace.",
  gout = "Coco, ananas, orange", note = "La Piña Colada du socle, avec 1,5 cl de curaçao bleu.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Clin d'œil", verre = "Verre haut", methode = "Shaker",
  ing = { {"sirop_cannelle",1}, {"jus_cranberry",4}, {"grand_marnier",3}, {"biere_blanche",6}, {"glacons"}, {"orange",1,"zeste",opt=true} },
  etapes = "Secouer tout sauf la bière avec des glaçons, verser sur glace, compléter de bière, remuer légèrement.",
  gout = "Orange, cannelle, houblon", note = "Un cocktail à la bière, signé Henri Di Nola, Meilleur Ouvrier de France.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Cognac Julep", verre = "Tumbler ou timbale", methode = "Pilé dans le verre",
  ing = { {"menthe",nil,"quelques feuilles"}, {"sucre",1,"cuillère de bar"}, {"cognac",5}, {"glace_pilee"} },
  etapes = "Piler légèrement la menthe avec le sucre, remplir de glace pilée, verser le cognac, mélanger.",
  gout = "Mentholé, chaleureux, frais", note = "Le Mint Julep au cognac, comme dans les premières recettes.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Cognac Old Fashioned", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"sucre_canne",1,"morceau"}, {"angostura",2,"traits"}, {"cognac",5}, {"glacons"}, {"orange",1,"zeste",opt=true}, {"cerise",1,"cerise",opt=true} },
  etapes = "Piler le sucre imbibé de bitter, ajouter glace et 2 cl de cognac, mélanger, compléter de glace et du reste de cognac, mélanger.",
  gout = "Rond, fruité, épicé", note = "Tombé au tirage au sort de la mention complémentaire en 2012.",
  examen = "T", source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Corpse Reviver n°2", verre = "Coupe", methode = "Shaker",
  ing = { {"absinthe",1,"trait"}, {"citron_jaune",2,"cl de jus"}, {"lillet",2}, {"triple_sec",2}, {"gin",2}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Rincer le verre à l'absinthe et la vider. Secouer le reste avec des glaçons et filtrer dedans.",
  gout = "Acidulé, agrumes, anisé", note = "« Quatre d'affilée, et le mort retombe raide » : l'avertissement du Savoy Cocktail Book.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 3 cl de chaque, 1 trait d'absinthe" }
add{ nom = "Corsica", verre = "Verre haut", methode = "Shaker",
  ing = { {"sirop_chataigne",2}, {"jus_orange",7}, {"puree_peche",5,"cl (nectar)"}, {"glacons"}, {"orange",1,"tranche",opt=true} },
  etapes = "Secouer avec des glaçons, verser dans un verre haut rempli de glace.",
  gout = "Châtaigne, pêche, rond", note = "L'un des trois sans-alcool du carnet officiel.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", sans_alcool = true }
add{ nom = "Cosmopolitan", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_vert",0.5,"cl de jus"}, {"jus_cranberry",2}, {"triple_sec",1.5}, {"vodka",3}, {"glacons"}, {"citron_vert",1,"zeste",opt=true} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe, zeste de citron vert.",
  gout = "Fruité (cranberry), acidulé", note = "Rendu célèbre par la série Sex and the City.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4 cl vodka citron, 1,5 Cointreau, 1,5 citron vert, 3 cranberry" }
add{ nom = "Daiquiri", verre = "Coupe", methode = "Shaker",
  ing = { {"sucre",1,"cuillère de bar"}, {"citron_vert",2,"cl de jus"}, {"rhum_blanc",4}, {"glacons"} },
  etapes = "Dissoudre le sucre dans le citron et le rhum, ajouter la glace, secouer fort, filtrer dans une coupe rafraîchie.",
  gout = "Acidulé, frais, équilibré", note = "Nommé d'après la plage de Daiquirí, à Cuba. Trois ingrédients, aucun droit à l'erreur.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 6 cl rhum, 2 cl citron vert, 2 cuillères de sucre" }
add{ nom = "Dark 'n' Stormy", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"citron_vert",1.5,"cl de jus"}, {"ginger_beer",10}, {"rhum_brun",4}, {"glacons"}, {"citron_vert",1,"quartier",opt=true} },
  etapes = "Citron et ginger beer sur glace, mélanger, puis verser le rhum brun sans remuer (l'« orage »).",
  gout = "Gingembre, rhum, épicé", note = "Le cocktail des Bermudes.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 6 cl de rhum brun, 10 cl de ginger beer" }
add{ nom = "Dirty Martini", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"saumure",1.5}, {"gin",5.5}, {"glacons"}, {"olive",1,"olive",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer dans un verre rafraîchi, garnir d'une olive.",
  gout = "Salé, sec, puissant", note = "La saumure d'olive remplace le vermouth.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Dry Martini", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"vermouth_dry",1.5}, {"gin",5.5}, {"glacons"}, {"olive",1,"olive",opt=true} },
  etapes = "Remuer longuement avec beaucoup de glaçons, filtrer dans une coupe glacée, ajouter une olive ou un zeste de citron.",
  gout = "Très sec, herbacé, fort", note = "Plus il y a de vermouth, moins il est « dry ».",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 6 cl gin, 1 cl vermouth dry" }
add{ nom = "Dubonnet Cocktail", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"dubonnet",3.5}, {"gin",3.5}, {"glacons"} },
  etapes = "Remuer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Vineux, épicé, puissant", note = "Moitié-moitié. Sorti deux fois au tirage de l'examen en 2012.",
  examen = "MT", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "5/10 dubonnet, 5/10 gin" }
add{ nom = "Espresso Martini", verre = "Coupe", methode = "Shaker",
  ing = { {"sirop_sucre",0.5}, {"cafe",2.5,"cl d'expresso"}, {"liqueur_cafe",1}, {"vodka",3}, {"glacons"} },
  etapes = "Secouer très fort avec des glaçons pour faire mousser, filtrer dans une coupe, 3 grains de café.",
  gout = "Café, amer, mousseux", note = "Créé à Londres dans les années 1980 par Dick Bradsell.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 5 cl vodka, 3 cl Kahlúa, 1 cl sirop, 1 expresso" }
add{ nom = "Fellini", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"puree_framb",4}, {"champagne",8} },
  etapes = "Verser la framboise fraîche puis le champagne, remuer légèrement.",
  gout = "Framboise, pétillant", note = "Le Bellini à la framboise.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Florida", verre = "Verre haut", methode = "Shaker",
  ing = { {"grenadine",2.4}, {"citron_jaune",3.6,"cl de jus"}, {"jus_orange",6}, {"glacons"} },
  etapes = "Secouer avec des glaçons, verser dans un verre haut rempli de glace, garnir de fruits de saison.",
  gout = "Orangé, acidulé, sucré", note = "Le sans-alcool classique de l'examen.",
  examen = "M", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "2/10 sirop de grenadine, 3/10 jus de citron jaune, 5/10 jus d'orange", sans_alcool = true }
add{ nom = "Formule 3", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"jus_pamp",2.1}, {"liqueur_fraise",1.4}, {"vodka",3.5}, {"tonic"}, {"glacons"} },
  etapes = "Verser sur des glaçons, remuer, compléter de tonic.",
  gout = "Fraise, pamplemousse, amer léger", note = "Classé « nouveau » sur la liste des barmen de France.",
  source = "Liste des classiques, Association des Barmen de France (2012)", origine = "3/10 jus de pamplemousse, 2/10 liqueur de fraise des bois, 5/10 vodka" }
add{ nom = "French 75", verre = "Flûte", methode = "Shaker",
  ing = { {"sirop_sucre",1}, {"citron_jaune",2,"cl de jus"}, {"gin",4}, {"champagne",5}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Secouer gin, citron et sirop avec des glaçons, filtrer dans une flûte, compléter de champagne.",
  gout = "Citronné, pétillant, sec", note = "Nommé d'après le canon de 75 mm de l'armée française.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 3 cl gin, 1,5 citron, 1,5 sirop, 6 cl champagne" }
add{ nom = "French Connection", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"amaretto",2}, {"cognac",5}, {"glacons"} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Amande, doux, chaleureux", note = "Le Godfather au cognac.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 3,5 cl de chaque" }
add{ nom = "French Mule", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"citron_vert",1,"cl de jus"}, {"cognac",4}, {"ginger_beer",7}, {"glacons"}, {"angostura",nil,"quelques gouttes",opt=true} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Gingembre, chaleureux, frais", note = "Le Moscow Mule au cognac.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Garibaldi", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"jus_orange",8}, {"campari",4}, {"glacons"}, {"orange",1,"demi-tranche",opt=true} },
  etapes = "Verser le jus d'orange puis le Campari sur glace, sans mélanger, pour garder le dégradé.",
  gout = "Doux-amer, orangé", note = "Porte le nom de Garibaldi, héros de l'unité italienne.",
  examen = "M", source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 4,5 cl Campari, 12 cl d'orange pressée" }
add{ nom = "Georgia Mint Julep", verre = "Tumbler ou timbale", methode = "Pilé dans le verre",
  ing = { {"menthe",nil,"quelques feuilles"}, {"sucre",1,"cuillère de bar"}, {"cognac",4}, {"liqueur_peche",2}, {"glace_pilee"} },
  etapes = "Piler légèrement la menthe avec le sucre, remplir de glace pilée, verser les alcools, mélanger.",
  gout = "Pêche, menthe, frais", note = "Le Julep de l'État de la pêche.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Gibson", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"vermouth_dry",1.5}, {"gin",5.5}, {"oignon_grelot",1,"oignon"}, {"glacons"} },
  etapes = "Remuer avec des glaçons, filtrer dans un verre rafraîchi, garnir d'un oignon grelot.",
  gout = "Très sec, herbacé", note = "Un Dry Martini où l'oignon remplace l'olive : la garniture change le nom.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Gin Basil Smash", verre = "Tumbler", methode = "Shaker",
  ing = { {"sirop_sucre",1.5}, {"citron_jaune",2,"cl de jus"}, {"gin",5}, {"basilic",10,"feuilles"}, {"glacons"} },
  etapes = "Écraser le basilic avec citron et sirop, ajouter gin et glaçons, secouer fort, filtrer sur glace.",
  gout = "Herbacé, citronné, frais", note = "Créé par Jörg Meyer à Hambourg en 2008 ; tout vert.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 6 cl gin, 2,25 citron, 2,25 sirop, 10 feuilles" }
add{ nom = "Gin Fizz", verre = "Verre haut", methode = "Shaker",
  ing = { {"sirop_sucre",1}, {"citron_jaune",2,"cl de jus"}, {"gin",4}, {"eau_gazeuse",5}, {"glacons"}, {"citron_jaune",1,"tranche",opt=true} },
  etapes = "Secouer gin, citron et sirop avec des glaçons, verser dans un verre haut avec glaçons, compléter d'eau gazeuse.",
  gout = "Citronné, pétillant, frais", note = "Une limonade pour adultes.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4,5 cl gin, 3 cl citron, 1 cl sirop, servi sans glace" }
add{ nom = "Gin-Gin Mule", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"citron_vert",1.5,"cl de jus"}, {"gin",4}, {"ginger_beer",10}, {"menthe",nil,"quelques feuilles"}, {"glacons"} },
  etapes = "Verser sur des glaçons avec la menthe et mélanger.",
  gout = "Gingembre, menthe, vif", note = "Le Moscow Mule au gin et à la menthe.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Godfather", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"amaretto",2}, {"scotch",5}, {"glacons"} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Amande, malté, doux", note = "Deux ingrédients, aucun risque de le rater.",
  examen = "M", source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA (2011) : 3,5 cl de chaque" }
add{ nom = "Godmother", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"amaretto",2}, {"vodka",5}, {"glacons"} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Amande, doux", note = "Le Godfather à la vodka.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA (2011) : 3,5 cl de chaque" }
add{ nom = "Golden Fizz", verre = "Verre haut", methode = "Shaker",
  ing = { {"sucre",1,"c. à café"}, {"citron_jaune",nil,"le jus d'un citron"}, {"gin",4}, {"oeuf",1,"jaune"}, {"eau_gazeuse"}, {"glacons"} },
  etapes = "Secouer longuement tout sauf l'eau gazeuse avec des glaçons, passer dans un verre sans glace, compléter.",
  gout = "Citronné, onctueux", note = "Un Gin Fizz avec un jaune d'œuf.",
  source = "Liste des classiques, Association des Barmen de France (2012)" }
add{ nom = "Grasshopper", verre = "Coupe", methode = "Shaker",
  ing = { {"creme",1,"c. à café"}, {"cacao_blanc",2.1}, {"menthe_verte",4.9}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Menthe-chocolat, crémeux, doux", note = "« La sauterelle » : vert tendre, goût After Eight.",
  examen = "MT", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "3/10 crème de cacao blanche, 7/10 crème de menthe verte", autre = "IBA : 2 cl de chaque" }
add{ nom = "Harvey Wallbanger", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"vodka",4.8}, {"jus_orange",7.2}, {"galliano",1,"trait"}, {"glacons"} },
  etapes = "Vodka et jus d'orange sur glace, faire flotter le Galliano dessus.",
  gout = "Orangé, vanillé", note = "Un vodka-orange avec une touche de vanille-anis.",
  examen = "M", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "4/10 vodka, 6/10 jus d'orange", autre = "IBA (2011) : 4,5 cl vodka, 9 cl orange, 1,5 cl Galliano" }
add{ nom = "Hemingway Special", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_vert",1,"cl de jus"}, {"jus_pamp",2}, {"marasquin",0.5}, {"rhum_blanc",4}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Acidulé, amer (pamplemousse), sec", note = "Un Daiquiri sans sucre, créé au Floridita de La Havane pour Hemingway.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 6 cl rhum, 4 pamplemousse, 1,5 marasquin, 1,5 citron vert" }
add{ nom = "Horse's Neck", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"angostura",3,"traits"}, {"cognac",4}, {"ginger_ale",10}, {"citron_jaune",1,"long zeste"}, {"glacons"} },
  etapes = "Placer un long ruban de zeste de citron dans le verre, glaçons, cognac, compléter de ginger ale.",
  gout = "Gingembre, pétillant, doux", note = "Le zeste qui dépasse du verre évoque une encolure de cheval.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4 cl cognac, 12 cl ginger ale" }
add{ nom = "Jack Rose", verre = "Coupe", methode = "Shaker",
  ing = { {"grenadine",1}, {"citron_jaune",2,"cl de jus"}, {"calvados",4}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Pomme, acidulé, rose", note = "Le Pink Lady au calvados. Un pilier de l'examen.",
  examen = "MT", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "John Collins", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"sirop_sucre",1}, {"citron_jaune",2,"cl de jus"}, {"gin",4}, {"eau_gazeuse",5}, {"glacons"}, {"citron_jaune",1,"tranche",opt=true}, {"cerise",1,"cerise",opt=true} },
  etapes = "Verser gin, citron et sirop sur des glaçons, compléter d'eau gazeuse, remuer.",
  gout = "Citronné, pétillant, léger en bouche", note = "Proche du Gin Fizz, servi plus long et sur glace.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 4,5 cl gin, 3 citron, 1,5 sirop, 6 eau gazeuse" }
add{ nom = "Last Word", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_vert",2,"cl de jus"}, {"marasquin",2}, {"chartreuse",2}, {"gin",2}, {"glacons"} },
  etapes = "Quatre ingrédients à parts égales : secouer avec des glaçons, filtrer dans une coupe.",
  gout = "Herbacé, acidulé, intense", note = "Né au Detroit Athletic Club, ressuscité à Seattle en 2004 par Murray Stenson.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 2,25 cl de chaque" }
add{ nom = "Macca", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"creme_cassis",0.7}, {"vermouth_dry",2.1}, {"vermouth_rouge",2.1}, {"gin",2.1}, {"eau_gazeuse"}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Verser sur des glaçons, ajouter un peu d'eau gazeuse, remuer, presser un zeste de citron.",
  gout = "Cassis, herbacé, long", note = "Un Martini parfait qui a rencontré la Bourgogne.",
  source = "Liste des classiques, Association des Barmen de France (2012)", origine = "1/10 crème de cassis, 3/10 vermouth blanc sec, 3/10 vermouth rouge, 3/10 gin" }
add{ nom = "Mai Tai", verre = "Tumbler", methode = "Shaker",
  ing = { {"citron_vert",2.5,"cl de jus"}, {"orgeat",1.5}, {"curacao_orange",1.5}, {"rhum_ambre",2.5,"cl (vieux agricole)"}, {"rhum_brun",2.5}, {"glace_pilee"}, {"menthe",1,"tête",opt=true} },
  etapes = "Secouer avec des glaçons, verser sur glace pilée, garnir de menthe et de citron vert.",
  gout = "Amande, agrumes, rhum", note = "Créé par Victor Bergeron, dit « Trader Vic ».",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 3 + 3 cl rhums, 3 citron vert, 1,5 curaçao, 1,5 orgeat, 0,75 sirop" }
add{ nom = "Manhattan", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"angostura",2,"traits"}, {"vermouth_rouge",2}, {"rye",5}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer dans une coupe, ajouter une cerise.",
  gout = "Rond, épicé, légèrement sucré", note = "Le grand classique au whiskey, à siroter.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Margarita", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_vert",1,"cl de jus"}, {"triple_sec",2}, {"tequila",4}, {"glacons"}, {"sel",nil,"pour le bord",opt=true} },
  etapes = "Givrer le bord du verre au sel (facultatif), secouer avec des glaçons, filtrer.",
  gout = "Acidulé, salé, agrumes", note = "Le classique mexicain.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 5 cl tequila, 2 cl triple sec, 1,5 cl citron vert" }
add{ nom = "Martinez", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"angostura",nil,"quelques gouttes"}, {"vermouth_rouge",2}, {"marasquin",1}, {"gin",4}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer, exprimer un zeste de citron.",
  gout = "Rond, vineux, épicé", note = "L'ancêtre du Dry Martini, dans les années 1880.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 4,5 cl gin, 4,5 vermouth, 1 cuillère marasquin, orange bitters" }
add{ nom = "Mexican Mule", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"citron_vert",1,"cl de jus"}, {"tequila",4}, {"ginger_beer",7}, {"glacons"}, {"angostura",nil,"quelques gouttes",opt=true} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Gingembre, agave, frais", note = "Le Moscow Mule à la tequila.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Mezcal Negroni", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"vermouth_rouge",3}, {"campari",3}, {"mezcal",3}, {"glacons"}, {"orange",1,"demi-tranche",opt=true} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Fumé, amer, puissant", note = "Le Negroni au mezcal.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Mimosa", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"jus_orange",4,"cl (frais)"}, {"champagne",8} },
  etapes = "Jus d'orange bien froid, puis champagne, remuer légèrement.",
  gout = "Orangé, pétillant, léger", note = "Le Bellini à l'orange, dans le socle.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 7,5 cl de chaque" }
add{ nom = "Mint Julep", verre = "Tumbler ou timbale", methode = "Pilé dans le verre",
  ing = { {"menthe",10,"feuilles"}, {"sucre",2,"cuillères de bar"}, {"bourbon",5}, {"glace_pilee"} },
  etapes = "Piler légèrement menthe et sucre, remplir de glace pilée, verser le bourbon, mélanger jusqu'à givrer la timbale.",
  gout = "Mentholé, boisé, frais", note = "La boisson officielle du Derby du Kentucky.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 6 cl bourbon, 4 brins de menthe, 1 c. de sucre, 2 c. d'eau" }
add{ nom = "Mojidos", verre = "Verre haut", methode = "Pilé dans le verre",
  ing = { {"menthe",10,"feuilles"}, {"citron_vert",nil,"un demi, coupé en 4"}, {"sirop_sucre",1}, {"sucre_canne",1,"cuillère de bar"}, {"calvados",4}, {"ginger_ale",7}, {"glacons"} },
  etapes = "Piler menthe, citron vert, sirop et cassonade, remplir de glace, ajouter le calvados, compléter de ginger ale, remuer.",
  gout = "Pomme, menthe, gingembre", note = "Le Mojito normand, créé par Marc Jean et baptisé par Laurent Gerra.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Mojito", verre = "Verre haut", methode = "Pilé dans le verre",
  ing = { {"menthe",10,"feuilles"}, {"sucre",1,"cuillère de bar"}, {"citron_vert",2,"cl de jus"}, {"rhum_blanc",5}, {"eau_gazeuse",5}, {"glacons"} },
  etapes = "Piler légèrement menthe et sucre, ajouter le citron, mélanger, remplir de glace, rhum, eau gazeuse, mélanger.",
  gout = "Mentholé, acidulé, frais", note = "« Petit jus » en espagnol ; publié à Cuba en 1929.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4,5 cl rhum, 2 cl citron vert, 6 brins de menthe, 2 c. de sucre" }
add{ nom = "Moscow Mule", verre = "Mug en cuivre ou verre haut", methode = "Directement dans le verre",
  ing = { {"citron_vert",1.5,"cl de jus"}, {"vodka",4}, {"ginger_beer",10}, {"glacons"}, {"angostura",2,"traits",opt=true} },
  etapes = "Vodka et citron sur des glaçons, compléter de ginger beer, quartier de citron vert.",
  gout = "Gingembre, piquant, frais", note = "Inventé aux États-Unis dans les années 1940 pour faire vendre de la vodka.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4,5 cl vodka, 12 cl ginger beer, 1 cl citron vert" }
add{ nom = "Negroni", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"vermouth_rouge",3}, {"campari",3}, {"gin",3}, {"glacons"}, {"orange",1,"demi-tranche",opt=true} },
  etapes = "Verser les trois sur des glaçons, remuer, ajouter une demi-rondelle d'orange.",
  gout = "Amer, doux-amer, puissant", note = "Né à Florence ; trois ingrédients à parts égales, facile à retenir.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Negroni Sbagliato", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"vermouth_rouge",3}, {"campari",3}, {"prosecco",3}, {"glacons"} },
  etapes = "Campari et vermouth sur des glaçons, compléter de prosecco, remuer doucement.",
  gout = "Amer, pétillant, doux-amer", note = "« Negroni raté » : né au Bar Basso de Milan, avec du mousseux à la place du gin.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Orange Blossom", verre = "Coupe", methode = "Shaker",
  ing = { {"jus_orange",4.2}, {"gin",2.8}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Orangé, franc, facile", note = "« Fleur d'oranger » : gin et jus d'orange, point.",
  examen = "M", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "6/10 jus d'orange, 4/10 gin" }
add{ nom = "Paloma", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"jus_pamp",5}, {"sirop_agave",1}, {"citron_vert",1,"cl de jus"}, {"tequila",4}, {"eau_gazeuse",5}, {"glacons"}, {"sel",nil,"une pincée",opt=true} },
  etapes = "Verser sur des glaçons et mélanger.",
  gout = "Pamplemousse, acidulé, salé", note = "« Colombe » en espagnol. À l'origine, avec un soda au pamplemousse.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 5 cl tequila, 0,5 citron vert, sel, 10 cl soda pamplemousse" }
add{ nom = "Paradise", verre = "Coupe", methode = "Shaker",
  ing = { {"jus_orange",1}, {"liqueur_abricot",2}, {"gin",4}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Fruité (abricot, orange), doux", note = "Un gin adouci, facile à aimer.",
  examen = "MT", source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 3 cl gin, 2 cl abricot, 1,5 cl orange" }
add{ nom = "Pâtissez !", verre = "Verre haut", methode = "Shaker",
  ing = { {"sirop_caramel",1}, {"citron_jaune",1,"cl de jus"}, {"jus_ananas",2}, {"nectar_poire",5}, {"jus_pomme",5}, {"glacons"} },
  etapes = "Secouer avec des glaçons, verser dans un verre haut rempli de glace.",
  gout = "Poire, pomme, caramel", note = "Une tarte à boire, dans le carnet officiel.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", sans_alcool = true }
add{ nom = "Penicillin", verre = "Tumbler", methode = "Shaker",
  ing = { {"citron_jaune",2,"cl de jus"}, {"miel",1,"cl (en sirop)"}, {"gingembre",1,"cl de jus"}, {"scotch",4}, {"whisky_tourbe",1}, {"glacons"} },
  etapes = "Secouer tout sauf le whisky tourbé, passer sur glace, puis verser le tourbé dessus sans mélanger.",
  gout = "Fumé, miel, gingembre", note = "Créé par Sam Ross au Milk & Honey de New York en 2005. Le remède qu'on préfère.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 6 cl scotch, 0,75 tourbé, 2,25 citron, 2,25 sirop de miel" }
add{ nom = "Perfect Manhattan", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"angostura",nil,"quelques gouttes"}, {"vermouth_rouge",1}, {"vermouth_dry",1}, {"rye",5}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer, garnir d'une cerise.",
  gout = "Sec, épicé, rond", note = "« Perfect » veut dire : moitié vermouth rouge, moitié dry.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Pick Me Up", verre = "Flûte", methode = "Shaker",
  ing = { {"grenadine",0.7}, {"jus_orange",2.8}, {"cognac",3.5}, {"champagne",nil,"pour compléter"}, {"glacons"} },
  etapes = "Secouer tout sauf le champagne, passer dans une flûte, compléter de champagne.",
  gout = "Orangé, chaleureux, pétillant", note = "« Remonte-moi » : tout est dans le titre.",
  examen = "M", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "1/10 sirop de grenadine, 4/10 jus d'orange, 5/10 cognac" }
add{ nom = "Pimm's n°1", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"pimms",4}, {"eau_gazeuse"}, {"glacons"}, {"orange",1,"demi-tranche",opt=true}, {"cerise",2,"cerises",opt=true}, {"concombre",nil,"une pelure",opt=true}, {"menthe",nil,"fraîche",opt=true} },
  etapes = "Verser le Pimm's sur des glaçons, compléter, garnir et presser un zeste de citron.",
  gout = "Herbacé, fruité, léger", note = "Une salade de fruits anglaise dans un verre.",
  source = "Liste des classiques, Association des Barmen de France (2012)" }
add{ nom = "Piña Colada", verre = "Verre haut", methode = "Shaker",
  ing = { {"creme_coco",2}, {"jus_ananas",6}, {"rhum_blanc",4}, {"glacons"} },
  etapes = "Secouer avec des glaçons et verser dans un verre rempli de glace (ou mixer avec un peu de glace pilée).",
  gout = "Coco, ananas, crémeux, sucré", note = "Attribuée à Ramón Marrero Pérez, au Hilton de San Juan, en 1954.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 5 cl rhum, 3 cl coco, 5 cl ananas, au blender" }
add{ nom = "Pineau Colada", verre = "Verre haut", methode = "Shaker",
  ing = { {"pineau",3.6}, {"creme_coco",2.4}, {"jus_ananas",4.8}, {"citron_vert",1.2,"cl de jus"}, {"sirop_fraise",1,"trait"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et verser dans un verre haut, sans glace.",
  gout = "Coco, raisin, doux", note = "La Piña Colada des Charentes.",
  source = "Liste des classiques, Association des Barmen de France (2012)", origine = "3/10 pineau des charentes, 2/10 crème de coco, 4/10 jus d'ananas, 1/10 jus de citron vert" }
add{ nom = "Pink Gin", verre = "Coupe", methode = "Directement dans le verre",
  ing = { {"angostura",2,"traits"}, {"gin",4}, {"eau",nil,"un verre glacé, à côté"} },
  etapes = "Faire tourner l'Angostura dans le verre, puis verser le gin. Servir avec un verre d'eau glacée.",
  gout = "Sec, épicé, brut", note = "Minimaliste, pour qui aime vraiment le gin.",
  source = "Liste des classiques, Association des Barmen de France (2012)" }
add{ nom = "Pink Lady", verre = "Coupe", methode = "Shaker",
  ing = { {"grenadine",1}, {"citron_jaune",2,"cl de jus"}, {"gin",4}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Acidulé, fruité, rose", note = "Au calvados, il devient Jack Rose.",
  examen = "M", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Planter's Punch", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"angostura",2,"traits"}, {"jus_orange",4}, {"jus_ananas",4}, {"rhum_blanc",4,"cl (agricole)"}, {"rhum_ambre",1,"trait"}, {"glacons"} },
  etapes = "Verser tout sauf le rhum ambré sur glace, mélanger, finir d'un trait de rhum ambré sans mélanger.",
  gout = "Exotique, fruité, complexe", note = "La version française, à l'orange et à l'ananas.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4,5 cl rhum jamaïcain, 1,5 citron vert, 3 jus de canne" }
add{ nom = "Pornstar Martini", verre = "Coupe", methode = "Shaker",
  ing = { {"sirop_vanille",1}, {"jus_passion",3,"cl (purée ou nectar)"}, {"liqueur_passion",2}, {"vodka_vanille",3}, {"glacons"}, {"champagne",nil,"un shot, à côté",opt=true} },
  etapes = "Secouer avec des glaçons, filtrer dans une coupe, accompagner d'un shot de champagne.",
  gout = "Fruit de la passion, vanille, acidulé", note = "« Maverick Martini » dans le carnet officiel. Créé par Douglas Ankrah à Londres.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 5 cl vodka vanille, 2 liqueur, 5 purée de passion, sucre vanillé" }
add{ nom = "Porto Flip", verre = "Coupe", methode = "Shaker",
  ing = { {"sucre",1,"c. à café"}, {"oeuf",1,"jaune"}, {"porto_rouge",4}, {"cognac",2}, {"glacons"}, {"muscade",nil,"râpée",opt=true} },
  etapes = "Secouer fort avec des glaçons, filtrer dans une coupe, muscade râpée.",
  gout = "Velouté, vineux, doux", note = "Un « flip » contient un œuf entier ou un jaune : texture de crème.",
  examen = "MT", source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 4,5 cl porto, 1,5 cognac, 1 cl de jaune d'œuf" }
add{ nom = "Presidente", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"grenadine",1,"trait"}, {"vermouth_blanc",2}, {"rhum_blanc",4}, {"grand_marnier",1}, {"glacons"}, {"orange",1,"zeste",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer, exprimer un zeste d'orange.",
  gout = "Vineux, rond, orangé", note = "Né à La Havane dans les années 1910.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Prohibition", verre = "Verre haut", methode = "Shaker",
  ing = { {"sirop_framb",2}, {"citron_vert",2,"cl de jus"}, {"jus_orange",5}, {"jus_ananas",5}, {"glace_pilee"}, {"orange",1,"demi-tranche",opt=true} },
  etapes = "Secouer avec des glaçons, verser sur glace pilée.",
  gout = "Framboise, exotique, vif", note = "Sans alcool, forcément.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", sans_alcool = true }
add{ nom = "Pussy Foot", verre = "Verre haut", methode = "Shaker",
  ing = { {"oeuf",1,"jaune"}, {"citron_jaune",3.6,"cl de jus"}, {"jus_orange",8.4}, {"grenadine",1,"trait"}, {"glacons"} },
  etapes = "Secouer énergiquement avec des glaçons, verser sur glace, finir d'un trait de grenadine.",
  gout = "Orangé, onctueux, acidulé", note = "Sans alcool, mais avec du corps grâce au jaune d'œuf.",
  source = "Liste des classiques, Association des Barmen de France (2012)", origine = "3/10 jus de citron jaune, 7/10 jus d'orange", sans_alcool = true }
add{ nom = "Red Lion", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_jaune",1.5,"cl de jus"}, {"jus_orange",1.5}, {"grand_marnier",2}, {"gin",2}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Orange, vif, équilibré", note = "Vainqueur d'un concours à Londres en 1933, par Arthur Tarling.",
  examen = "MT", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Red Snapper", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"tabasco",2,"gouttes"}, {"worcester",1,"trait"}, {"citron_jaune",1,"cl de jus"}, {"gin",4}, {"jus_tomate",7}, {"sel",nil,"au céleri"}, {"glacons"}, {"celeri",1,"branche",opt=true} },
  etapes = "Assaisonner sur la glace, verser les ingrédients, mélanger.",
  gout = "Salé, épicé, herbacé", note = "Le Bloody Mary au gin.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Rob Roy", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"angostura",nil,"quelques gouttes"}, {"vermouth_rouge",1.5}, {"scotch",5.5}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer dans une coupe, cerise.",
  gout = "Rond, malté, légèrement sucré", note = "Un Manhattan au whisky écossais.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Rose", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"vermouth_dry",4.2}, {"kirsch",1.4}, {"liqueur_cerise",1.4}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer, garnir d'une cerise.",
  gout = "Cerise, sec, délicat", note = "Le classique français de l'examen.",
  examen = "MT", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "6/10 vermouth blanc sec, 2/10 kirsch, 2/10 liqueur de cerise", autre = "IBA (2011) : 4 cl vermouth sec, 2 cl kirsch, 3 traits de sirop de fraise" }
add{ nom = "Roselin", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"creme_cassis",1}, {"vermouth_dry",3}, {"marasquin",1}, {"kirsch",2}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer, garnir d'une cerise.",
  gout = "Cassis, cerise, sec", note = "La variante contemporaine du Rose.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Rossini", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"puree_fraise",4}, {"champagne",8} },
  etapes = "Verser la fraise fraîche puis le champagne, remuer légèrement.",
  gout = "Fraise, pétillant", note = "Le Bellini à la fraise.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Rum Swizzle", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"sirop_sucre",2}, {"citron_vert",3,"cl de jus"}, {"falernum",2}, {"rhum_ambre",5}, {"angostura",2,"traits"}, {"glace_pilee"}, {"orange",1,"zeste",opt=true}, {"menthe",1,"tête",opt=true} },
  etapes = "Verser sur glace pilée et mélanger vivement avec un bâton lélé (ou une cuillère de bar).",
  gout = "Épicé, acidulé, puissant", note = "Le « swizzle » est le bois lélé des Antilles.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Rusty Nail", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"drambuie",3.5}, {"scotch",3.5}, {"glacons"} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Miel, épices, whisky", note = "Le Drambuie est une liqueur de whisky au miel.",
  examen = "M", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "5/10 drambuie, 5/10 whisky écossais", autre = "IBA : 4,5 cl scotch, 2,5 cl Drambuie" }
add{ nom = "Salty Dog", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"vodka",3.6}, {"jus_pamp",8.4}, {"glacons"}, {"sel",nil,"fin, pour givrer le bord"} },
  etapes = "Givrer le bord au sel fin, remplir de glace, verser, remuer.",
  gout = "Pamplemousse, salé, amer", note = "Le sel fait ressortir le fruit.",
  source = "Liste des classiques, Association des Barmen de France (2012)", origine = "3/10 vodka, 7/10 jus de pamplemousse" }
add{ nom = "Sazerac", verre = "Tumbler", methode = "Verre à mélange",
  ing = { {"absinthe",1,"trait"}, {"sucre",0.25,"morceau"}, {"peychaud",1,"trait"}, {"rye",5,"cl (ou cognac)"}, {"glacons"}, {"orange",1,"zeste",opt=true} },
  etapes = "Parfumer un verre glacé d'absinthe et la vider. Écraser le sucre avec le bitter, ajouter whiskey et glaçons, remuer, filtrer dedans.",
  gout = "Anisé, épicé, puissant", note = "Le cocktail emblématique de La Nouvelle-Orléans.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)", autre = "IBA : 5 cl cognac, 1 cl absinthe, 1 sucre, 2 traits de Peychaud's" }
add{ nom = "Scotch Sour", verre = "Coupe", methode = "Shaker",
  ing = { {"sucre",1,"cuillère de bar"}, {"citron_jaune",2,"cl de jus"}, {"scotch",5}, {"glacons"}, {"cerise",2,"cerises",opt=true} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Acidulé, malté", note = "Toutes les eaux-de-vie peuvent se servir en Sour.",
  examen = "M", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Screwdriver", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"vodka",4.8}, {"jus_orange",7.2}, {"glacons"} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Orangé, simple", note = "Le « vodka-orange ».",
  examen = "M", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "4/10 vodka, 6/10 jus d'orange", autre = "IBA (2011) : 5 cl vodka, 10 cl orange" }
add{ nom = "Sex on the Beach", verre = "Verre haut", methode = "Shaker",
  ing = { {"jus_orange",4}, {"jus_cranberry",4}, {"liqueur_peche",1}, {"vodka",4}, {"glacons"}, {"orange",1,"demi-tranche",opt=true} },
  etapes = "Secouer avec des glaçons et verser sur glace.",
  gout = "Fruité (pêche), sucré", note = "Le classique des soirées.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4 cl vodka, 2 cl pêche, 4 cl orange, 4 cl cranberry" }
add{ nom = "Sidecar", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_jaune",1,"cl de jus"}, {"triple_sec",2}, {"cognac",4}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe (bord sucré si on veut).",
  gout = "Agrumes, sec, chaleureux", note = "Très populaire en France dès 1922, écrivait Robert Vermeire.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 5 cl cognac, 2 cl triple sec, 2 cl citron" }
add{ nom = "Silver Fizz", verre = "Verre haut", methode = "Shaker",
  ing = { {"sucre",1,"c. à café"}, {"citron_jaune",nil,"le jus d'un citron"}, {"gin",4}, {"oeuf",1,"blanc"}, {"eau_gazeuse"}, {"glacons"} },
  etapes = "Secouer longuement tout sauf l'eau gazeuse avec des glaçons, passer dans un verre sans glace, compléter.",
  gout = "Citronné, mousseux, léger", note = "Un Gin Fizz avec un blanc d'œuf.",
  source = "Liste des classiques, Association des Barmen de France (2012)" }
add{ nom = "Singapore Sling", verre = "Verre haut", methode = "Shaker",
  ing = { {"citron_jaune",1.4,"cl de jus"}, {"liqueur_cerise",2.8}, {"gin",2.8}, {"eau_gazeuse"}, {"glacons"} },
  etapes = "Secouer tout sauf l'eau gazeuse avec des glaçons, verser dans un verre haut sans glace, compléter.",
  gout = "Cerise, citron, pétillant", note = "Associé au Raffles de Singapour. La version française est bien plus sèche que celle de l'IBA.",
  examen = "M", source = "Liste des classiques, Association des Barmen de France (2012)", origine = "2/10 jus de citron jaune, 4/10 liqueur de cerise, 4/10 gin", autre = "IBA : 3 gin, 1,5 cerise, 0,75 Cointreau, 0,75 Bénédictine, 12 ananas, 1,5 citron vert, 1 grenadine" }
add{ nom = "Spritz", verre = "Verre à vin", methode = "Directement dans le verre",
  ing = { {"aperol",5}, {"prosecco",6}, {"eau_gazeuse",2}, {"glacons"}, {"orange",1,"demi-tranche",opt=true} },
  etapes = "Verser sur des glaçons et mélanger.",
  gout = "Doux-amer, orangé, pétillant", note = "L'apéritif de Vénétie.",
  source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 6 cl Aperol, 9 cl prosecco, un trait d'eau gazeuse" }
add{ nom = "Stinger", verre = "Coupe", methode = "Shaker",
  ing = { {"menthe_blanche",2.1}, {"cognac",4.9}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Mentholé, chaleureux, digestif", note = "Un digestif : cognac et menthe.",
  source = "Liste des classiques, Association des Barmen de France (2012)", origine = "3/10 crème de menthe blanche, 7/10 cognac", autre = "IBA : 5 cl cognac, 2 cl menthe blanche, au verre à mélange" }
add{ nom = "Summit", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"gingembre",4,"lamelles"}, {"citron_vert",1,"zeste"}, {"cognac",4}, {"limonade",6}, {"glacons"}, {"concombre",nil,"une pelure",opt=true} },
  etapes = "Verser 2 cl de cognac sur gingembre et zeste, piler légèrement, remplir de glace, ajouter le reste et la limonade, remuer.",
  gout = "Gingembre, frais, léger", note = "Créé en 2008 par des barmen du monde entier réunis à Cognac.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Sunset Boulevard", verre = "Verre haut", methode = "Shaker",
  ing = { {"jus_orange",4}, {"jus_cranberry",4}, {"liqueur_peche",1}, {"creme_mure",1}, {"vodka",4}, {"glacons"}, {"orange",1,"tranche",opt=true} },
  etapes = "Secouer avec des glaçons et verser dans un verre rempli de glace.",
  gout = "Pêche, mûre, fruité", note = "Le Sex on the Beach du carnet officiel, avec un nom plus présentable.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Tampico", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"citron_jaune",2,"cl de jus"}, {"campari",3}, {"triple_sec",2}, {"tonic",5}, {"glacons"}, {"orange",1,"demi-tranche",opt=true} },
  etapes = "Verser sur des glaçons, remuer, garnir d'une demi-tranche d'orange.",
  gout = "Amer, agrumes, frais", note = "Créé par Rudolf Slavik, chef barman du George V à Paris.",
  examen = "MT", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Tequila Sunrise", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"jus_orange",8}, {"tequila",4}, {"grenadine",1,"trait"}, {"glacons"}, {"orange",1,"demi-tranche",opt=true}, {"cerise",1,"cerise",opt=true} },
  etapes = "Tequila et jus d'orange sur glace ; verser la grenadine doucement : elle coule au fond (le « lever de soleil »).",
  gout = "Fruité (orange), sucré", note = "Le dégradé rouge-orange se fait tout seul.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4,5 cl tequila, 9 cl orange, 1,5 cl grenadine" }
add{ nom = "Tequini", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"vermouth_dry",1.5}, {"tequila",5.5}, {"glacons"}, {"olive",1,"olive",opt=true} },
  etapes = "Remuer avec des glaçons et filtrer dans un verre rafraîchi.",
  gout = "Agave, sec, puissant", note = "Le Dry Martini à la tequila.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Ti' Punch contemporain", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"sucre_canne",1,"cuillère de bar"}, {"eau_gazeuse",1}, {"citron_vert",3,"cl de jus"}, {"sirop_sucre",2}, {"rhum_blanc",6,"cl (agricole)"}, {"glacons"}, {"citron_vert",2,"quartiers",opt=true} },
  etapes = "Dissoudre la cassonade dans l'eau gazeuse et le citron, ajouter glace, sirop et la moitié du rhum, remuer, compléter de glace et de rhum, remuer.",
  gout = "Rhum, sucré, acidulé", note = "La version sur glace de Marc Jean et Max Messier ; le traditionnel, sans glace, se dose à l'instinct.",
  source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Tom Collins", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"sucre",1,"c. à café"}, {"citron_jaune",nil,"le jus d'un citron"}, {"gin",4}, {"eau_gazeuse"}, {"glacons"}, {"citron_jaune",1,"tranche",opt=true}, {"cerise",1,"cerise",opt=true} },
  etapes = "Verser sucre, citron et gin sur des glaçons, compléter d'eau gazeuse, remuer.",
  gout = "Citronné, pétillant, frais", note = "Se fait avec n'importe quelle eau-de-vie : c'est toute une famille.",
  examen = "MT", source = "Liste des classiques, Association des Barmen de France (2012)" }
add{ nom = "Tommy's Margarita", verre = "Tumbler", methode = "Shaker",
  ing = { {"tequila",6}, {"citron_vert",3,"cl de jus"}, {"sirop_agave",3}, {"glacons"} },
  etapes = "Secouer avec des glaçons et servir sur glace.",
  gout = "Acidulé, agave, frais", note = "La Margarita sans triple sec, au sirop d'agave, créée à San Francisco.",
  source = "IBA, liste officielle" }
add{ nom = "Virgin Colada", verre = "Verre haut", methode = "Shaker",
  ing = { {"creme_coco",2}, {"jus_ananas",6}, {"glacons"} },
  etapes = "Secouer avec des glaçons et verser dans un verre rempli de glace.",
  gout = "Coco, ananas, crémeux", note = "La Piña Colada du socle, sans le rhum.",
  source = "d'après le Socle des cocktails de référence (éd. 2025), sans l'alcool", sans_alcool = true }
add{ nom = "Virgin Mary", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"tabasco",2,"gouttes"}, {"worcester",1,"trait"}, {"citron_jaune",1,"cl de jus"}, {"jus_tomate",7}, {"sel",nil,"au céleri"}, {"glacons"}, {"celeri",1,"branche",opt=true} },
  etapes = "Assaisonner sur la glace, verser, mélanger, ajuster au goût.",
  gout = "Salé, épicé, tomaté", note = "Le Bloody Mary sans vodka.",
  source = "Socle des cocktails de référence (éd. 2025)", sans_alcool = true }
add{ nom = "Virgin Mojito", verre = "Verre haut", methode = "Pilé dans le verre",
  ing = { {"menthe",10,"feuilles"}, {"sucre",1,"cuillère de bar"}, {"citron_vert",2,"cl de jus"}, {"eau_gazeuse",5}, {"glacons"} },
  etapes = "Piler légèrement menthe et sucre, ajouter le citron, remplir de glace, eau gazeuse, mélanger.",
  gout = "Mentholé, acidulé, frais", note = "Le Mojito du socle, sans le rhum. Allonger d'eau gazeuse à volonté.",
  source = "d'après le Socle des cocktails de référence (éd. 2025), sans l'alcool", sans_alcool = true }
add{ nom = "Virgin Mule", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"citron_vert",1.5,"cl de jus"}, {"ginger_beer",10}, {"glacons"} },
  etapes = "Verser sur des glaçons et mélanger.",
  gout = "Gingembre, piquant, acidulé", note = "Le Moscow Mule du socle, sans la vodka.",
  source = "d'après le Socle des cocktails de référence (éd. 2025), sans l'alcool", sans_alcool = true }
add{ nom = "Vodkatini", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"vermouth_dry",1.5}, {"vodka",5.5}, {"glacons"}, {"olive",1,"olive",opt=true} },
  etapes = "Remuer avec des glaçons et filtrer dans un verre rafraîchi.",
  gout = "Très sec, pur", note = "Le Dry Martini à la vodka.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "Whiskey Sour", verre = "Tumbler", methode = "Shaker",
  ing = { {"sucre",1,"cuillère de bar"}, {"citron_jaune",2,"cl de jus"}, {"oeuf",nil,"2 cl de blanc"}, {"bourbon",5}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Dissoudre le sucre, secouer une fois sans glace, puis avec glaçons ; passer dans un verre rempli de glace.",
  gout = "Acidulé, doux, boisé", note = "Publié dès 1862. Le blanc d'œuf donne la mousse.",
  examen = "T", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4,5 cl bourbon, 2,5 citron, 2 sirop, blanc d'œuf facultatif" }
add{ nom = "White Lady", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_jaune",1,"cl de jus"}, {"triple_sec",2}, {"gin",4}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Agrumes, sec, frais", note = "Un Sidecar au gin.",
  examen = "MT", source = "Socle des cocktails de référence (éd. 2025)", autre = "IBA : 4 cl gin, 3 cl triple sec, 2 cl citron" }
add{ nom = "White Negroni", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"vermouth_blanc",3}, {"gentiane",3}, {"gin",3}, {"glacons"} },
  etapes = "Verser sur des glaçons et mélanger.",
  gout = "Amer, floral, racinaire", note = "Le Negroni à la gentiane (Suze) : l'amertume française.",
  source = "Socle des cocktails de référence (éd. 2025)" }
add{ nom = "White Russian", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"liqueur_cafe",2}, {"vodka",5}, {"creme",3,"cl, légèrement fouettée"}, {"glacons"} },
  etapes = "Verser vodka et liqueur sur des glaçons, faire flotter la crème dessus.",
  gout = "Café, crémeux, doux", note = "La boisson fétiche du « Dude » dans The Big Lebowski.",
  examen = "M", source = "Carnet de cocktails des professeurs de bar, APEB (2020)" }
add{ nom = "Alaska", verre = "Coupe", methode = "Shaker",
  ing = { {"gin",5.2}, {"chartreuse_jaune",1.8}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Herbacé, miel, puissant", note = "Dans le livret de l'examen. Le Savoy précise que ce n'est « pas la boisson de base des Esquimaux ».",
  examen = "M", source = "Savoy Cocktail Book (Londres, 1930), p. 18", origine = "3/4 gin, 1/4 chartreuse jaune" }

-------------------------------------------------------------------------------- liste officielle de l'iba
add{ nom = "Angel Face", verre = "Coupe", methode = "Shaker",
  ing = { {"gin",3}, {"liqueur_abricot",3}, {"calvados",3}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Fruité (abricot, pomme), sec, puissant", note = "Trois alcools à parts égales : petit verre, gros effet.",
  source = "IBA, liste officielle" }
add{ nom = "Bee's Knees", verre = "Coupe", methode = "Shaker",
  ing = { {"gin",5.25}, {"miel",2,"c. à café (en sirop)"}, {"citron_jaune",2.25,"cl de jus"}, {"jus_orange",2.25}, {"glacons"} },
  etapes = "Diluer le miel dans les jus, ajouter le gin, secouer avec des glaçons, filtrer.",
  gout = "Miel, agrumes, doux", note = "Un classique de la Prohibition.",
  source = "IBA, liste officielle" }
add{ nom = "Between the Sheets", verre = "Coupe", methode = "Shaker",
  ing = { {"rhum_blanc",3}, {"cognac",3}, {"triple_sec",3}, {"citron_jaune",2,"cl de jus"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Agrumes, sec, puissant", note = "Un Sidecar renforcé au rhum.",
  source = "IBA, liste officielle" }
add{ nom = "Brandy Crusta", verre = "Coupe givrée au sucre", methode = "Verre à mélange",
  ing = { {"cognac",5.25}, {"marasquin",0.75}, {"curacao_orange",1,"cuillère de bar"}, {"citron_jaune",1.5,"cl de jus"}, {"sirop_sucre",1,"cuillère de bar"}, {"angostura",2,"traits"}, {"glacons"}, {"sucre",nil,"pour le bord",opt=true} },
  etapes = "Givrer le bord au sucre, tapisser le verre d'un long zeste. Remuer avec des glaçons et filtrer.",
  gout = "Agrumes, rond, élégant", note = "L'un des ancêtres du Sidecar.",
  source = "IBA, liste officielle" }
add{ nom = "Canchánchara", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"rhum_blanc",6,"cl (aguardiente cubaine)"}, {"citron_vert",1.5,"cl de jus"}, {"miel",1.5}, {"eau",5}, {"glace_pilee"}, {"citron_vert",1,"quartier",opt=true} },
  etapes = "Mélanger miel, eau et citron vert dans le verre, ajouter la glace puis l'alcool, remuer énergiquement de bas en haut.",
  gout = "Miel, acidulé, rustique", note = "Cuba, version miel.",
  source = "IBA, liste officielle" }
add{ nom = "Casino", verre = "Tumbler", methode = "Shaker",
  ing = { {"gin",4,"cl (Old Tom)"}, {"marasquin",1}, {"citron_jaune",1,"cl de jus"}, {"orange_bitters",2,"traits"}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Secouer avec des glaçons, filtrer sur glace, zeste de citron et cerise.",
  gout = "Sec, floral, acidulé", note = "Cousin de l'Aviation, sans violette.",
  source = "IBA, liste officielle" }
add{ nom = "Chartreuse Swizzle", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"chartreuse",4.5}, {"jus_ananas",3}, {"citron_vert",2.25,"cl de jus"}, {"falernum",1.5}, {"glace_pilee"}, {"menthe",nil,"quelques feuilles",opt=true}, {"muscade",nil,"râpée",opt=true} },
  etapes = "Verser sur glace pilée, mélanger vivement avec un bâton lélé ou une cuillère, compléter de glace.",
  gout = "Herbacé, ananas, épicé", note = "Les moines de Chartreuse partent en vacances.",
  source = "IBA, liste officielle" }
add{ nom = "Clover Club", verre = "Coupe", methode = "Shaker",
  ing = { {"gin",4.5}, {"sirop_framb",1.5}, {"citron_jaune",1.5,"cl de jus"}, {"oeuf",nil,"quelques gouttes de blanc"}, {"glacons"} },
  etapes = "Secouer énergiquement avec des glaçons, filtrer dans une coupe rafraîchie.",
  gout = "Fruité (framboise), acidulé, mousseux", note = "Rose et mousseux, plus sec qu'il n'en a l'air.",
  source = "IBA, liste officielle" }
add{ nom = "Cuba Libre", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"rhum_blanc",5}, {"cola",12}, {"citron_vert",1,"cl de jus"}, {"glacons"} },
  etapes = "Verser le rhum et le citron sur des glaçons, compléter de cola, quartier de citron vert.",
  gout = "Sucré, cola, acidulé", note = "Plus qu'un rhum-coca : le citron vert fait toute la différence.",
  source = "IBA, liste officielle" }
add{ nom = "Don's Special Daiquiri", verre = "Coupe", methode = "Blender",
  ing = { {"rhum_ambre",3,"cl (jamaïcain)"}, {"rhum_blanc",1.5,"cl (cubain)"}, {"sirop_passion",1.5}, {"citron_vert",1.5,"cl de jus"}, {"miel",1.5,"cl (en sirop)"}, {"glace_pilee"} },
  etapes = "Mixer quelques secondes avec de la glace pilée, verser, compléter de glace.",
  gout = "Passion, miel, exotique", note = "Un Daiquiri à deux rhums, passion et miel.",
  source = "IBA, liste officielle" }
add{ nom = "Fernandito", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"fernet",5}, {"cola"}, {"glacons"} },
  etapes = "Verser le Fernet sur glace, compléter de cola, remuer doucement.",
  gout = "Amer, mentholé, sucré", note = "La boisson nationale officieuse de l'Argentine.",
  source = "IBA, liste officielle" }
add{ nom = "French Martini", verre = "Coupe", methode = "Shaker",
  ing = { {"vodka",4.5}, {"liqueur_framb",1.5}, {"jus_ananas",1.5}, {"glacons"} },
  etapes = "Secouer fort avec des glaçons et filtrer dans une coupe.",
  gout = "Fruité (framboise, ananas), mousseux", note = "Le jus d'ananas secoué fait une jolie mousse.",
  source = "IBA, liste officielle" }
add{ nom = "Grand Margarita", verre = "Tumbler givré au sel", methode = "Shaker",
  ing = { {"tequila",4.5}, {"grand_marnier",3}, {"citron_vert",1.5,"cl de jus"}, {"glacons"}, {"sel",nil,"pour le bord",opt=true} },
  etapes = "Givrer le verre au sel, secouer 10 secondes avec des glaçons, filtrer sur glace.",
  gout = "Orange, agave, rond", note = "La Margarita au Grand Marnier.",
  source = "IBA, liste officielle" }
add{ nom = "Hanky Panky", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"gin",4.5}, {"vermouth_rouge",4.5}, {"fernet",0.75}, {"glacons"}, {"orange",1,"zeste",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer dans une coupe, zeste d'orange.",
  gout = "Doux-amer, herbacé, mentholé", note = "Créé à l'hôtel Savoy de Londres par Ada Coleman, l'une des premières grandes barmaids.",
  source = "IBA, liste officielle" }
add{ nom = "IBA Tiki", verre = "Verre tiki", methode = "Shaker",
  ing = { {"rhum_brun",3,"cl (Profundo)"}, {"rhum_ambre",3,"cl (fumé)"}, {"amaretto",1.5}, {"frangelico",0.5}, {"marasquin",5,"gouttes"}, {"jus_passion",3,"cl (purée)"}, {"jus_ananas",9}, {"citron_vert",3,"cl de jus"}, {"gingembre",1,"lamelle"}, {"glace_pilee"} },
  etapes = "Piler le gingembre dans le shaker, ajouter le reste, secouer fort avec des glaçons, filtrer sur glace pilée.",
  gout = "Exotique, noisette, complexe", note = "Le tiki maison des barmen du monde entier. Neuf ingrédients : courage.",
  source = "IBA, liste officielle" }
add{ nom = "Illegal", verre = "Coupe", methode = "Shaker",
  ing = { {"mezcal",3}, {"rhum_blanc",1.5,"cl (jamaïcain overproof)"}, {"falernum",1.5}, {"marasquin",1,"cuillère de bar"}, {"citron_vert",2.25,"cl de jus"}, {"sirop_sucre",1.5}, {"oeuf",nil,"quelques gouttes de blanc",opt=true}, {"glacons"} },
  etapes = "Secouer vigoureusement avec des glaçons, filtrer dans une coupe rafraîchie.",
  gout = "Fumé, épicé, acidulé", note = "Parfaitement légal, rassure-toi.",
  source = "IBA, liste officielle" }
add{ nom = "Irish Coffee", verre = "Verre à Irish coffee", methode = "Directement dans le verre",
  ing = { {"whiskey_irl",5}, {"cafe",12,"cl de café chaud"}, {"creme",5,"cl, bien froide"}, {"sucre",1,"c. à café"} },
  etapes = "Dissoudre le sucre dans le café chaud, ajouter le whiskey, faire flotter la crème à peine fouettée sur le dessus.",
  gout = "Café, chaud, crémeux", note = "Né en Irlande, à l'aéroport de Foynes, pour réchauffer les voyageurs.",
  examen = "M", source = "IBA, liste officielle" }
add{ nom = "Jungle Bird", verre = "Tumbler", methode = "Shaker",
  ing = { {"rhum_brun",4.5,"cl (blackstrap)"}, {"campari",2.25}, {"jus_ananas",4.5}, {"citron_vert",1.5,"cl de jus"}, {"sirop_sucre",1.5,"cl (demerara)"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer sur glace.",
  gout = "Amer, ananas, rhum", note = "Le tiki qui aime le Campari.",
  source = "IBA, liste officielle" }
add{ nom = "Kir", verre = "Verre à vin", methode = "Directement dans le verre",
  ing = { {"creme_cassis",1}, {"vin_blanc",9} },
  etapes = "Verser la crème de cassis puis le vin blanc bien frais.",
  gout = "Fruité (cassis), léger", note = "Porte le nom du chanoine Kir, maire de Dijon.",
  source = "IBA, liste officielle" }
add{ nom = "Kir Royal", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"creme_cassis",1}, {"champagne",9} },
  etapes = "Crème de cassis au fond de la flûte, compléter de champagne.",
  gout = "Fruité (cassis), pétillant", note = "Le Kir des grands jours.",
  source = "IBA, liste officielle" }
add{ nom = "Lemon Drop Martini", verre = "Coupe", methode = "Shaker",
  ing = { {"vodka",3}, {"triple_sec",2}, {"citron_jaune",1.5,"cl de jus"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe rafraîchie.",
  gout = "Citronné, vif", note = "Un bonbon au citron en cocktail.",
  source = "IBA, liste officielle" }
add{ nom = "Long Island Iced Tea", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"vodka",1.5}, {"tequila",1.5}, {"rhum_blanc",1.5}, {"gin",1.5}, {"triple_sec",1.5}, {"citron_jaune",2.5,"cl de jus"}, {"sirop_sucre",3}, {"cola"}, {"glacons"} },
  etapes = "Verser tout sauf le cola sur des glaçons, remuer, compléter d'un trait de cola.",
  gout = "Sucré, citronné, très fort", note = "Ressemble à du thé glacé, mais contient cinq alcools : prudence.",
  source = "IBA, liste officielle" }
add{ nom = "Mary Pickford", verre = "Coupe", methode = "Shaker",
  ing = { {"rhum_blanc",4.5}, {"jus_ananas",4.5}, {"marasquin",0.75}, {"grenadine",0.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Fruité (ananas), doux", note = "Porte le nom d'une star du cinéma muet.",
  source = "IBA, liste officielle" }
add{ nom = "Missionary's Downfall", verre = "Grande coupe", methode = "Blender",
  ing = { {"rhum_blanc",3}, {"liqueur_peche",1.5}, {"citron_vert",1.5,"cl de jus"}, {"miel",3,"cl (en sirop)"}, {"menthe",10,"feuilles"}, {"ananas",3,"morceaux"}, {"glace_pilee"} },
  etapes = "Mixer avec une demi-tasse de glace pilée et servir.",
  gout = "Menthe, ananas, miel", note = "« La chute du missionnaire ».",
  source = "IBA, liste officielle" }
add{ nom = "Monkey Gland", verre = "Coupe", methode = "Shaker",
  ing = { {"gin",4.5}, {"jus_orange",4.5}, {"absinthe",1,"cuillère à soupe"}, {"grenadine",1,"cuillère à soupe"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Orangé, anisé, sec", note = "Un classique des années folles, créé au Harry's Bar de Paris.",
  source = "IBA, liste officielle" }
add{ nom = "Naked and Famous", verre = "Coupe", methode = "Shaker",
  ing = { {"mezcal",2.25}, {"chartreuse_jaune",2.25}, {"aperol",2.25}, {"citron_vert",2.25,"cl de jus"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe rafraîchie.",
  gout = "Fumé, herbacé, acidulé", note = "Le Last Word parti au Mexique avec un Italien.",
  source = "IBA, liste officielle" }
add{ nom = "New York Sour", verre = "Tumbler", methode = "Shaker",
  ing = { {"rye",6,"cl (ou bourbon)"}, {"sirop_sucre",2.25}, {"citron_jaune",3,"cl de jus"}, {"oeuf",nil,"quelques gouttes de blanc"}, {"vin_rouge",1.5}, {"glacons"} },
  etapes = "Secouer tout sauf le vin, filtrer sur glace, faire flotter le vin rouge dessus.",
  gout = "Acidulé, boisé, vineux", note = "Le Whiskey Sour en robe de soirée.",
  source = "IBA, liste officielle" }
add{ nom = "Old Cuban", verre = "Coupe", methode = "Shaker",
  ing = { {"menthe",6,"feuilles"}, {"rhum_ambre",4.5}, {"citron_vert",2.25,"cl de jus"}, {"sirop_sucre",3}, {"angostura",2,"traits"}, {"champagne",6}, {"glacons"} },
  etapes = "Secouer tout sauf le champagne avec des glaçons, filtrer dans une coupe, compléter de champagne.",
  gout = "Mentholé, pétillant, épicé", note = "Un Mojito chic au champagne, créé à New York par Audrey Saunders.",
  source = "IBA, liste officielle" }
add{ nom = "Paper Plane", verre = "Coupe", methode = "Shaker",
  ing = { {"bourbon",3}, {"amaro",3,"cl (Nonino)"}, {"aperol",3}, {"citron_jaune",3,"cl de jus"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe rafraîchie.",
  gout = "Doux-amer, vif, équilibré", note = "Parts égales, comme le Last Word. Décollage immédiat.",
  source = "IBA, liste officielle" }
add{ nom = "Pisco Punch", verre = "Verre à vin", methode = "Shaker",
  ing = { {"pisco",6}, {"jus_ananas",2.25}, {"sirop_sucre",1.5}, {"citron_jaune",1.5,"cl de jus"}, {"vin_blanc",3}, {"girofle",3,"clous"}, {"glacons"} },
  etapes = "Écraser doucement les clous dans le sirop, ajouter le reste sauf le vin, secouer, filtrer finement, verser le vin, remuer.",
  gout = "Ananas, girofle, vineux", note = "Le pisco péruvien passé par San Francisco.",
  source = "IBA, liste officielle" }
add{ nom = "Pisco Sour", verre = "Coupe", methode = "Shaker",
  ing = { {"pisco",6}, {"citron_jaune",3,"cl de jus"}, {"sirop_sucre",2}, {"oeuf",1,"blanc"}, {"glacons"}, {"angostura",nil,"quelques gouttes",opt=true} },
  etapes = "Secouer sans glace, puis avec des glaçons ; filtrer, quelques gouttes d'Angostura sur la mousse.",
  gout = "Acidulé, mousseux, vif", note = "Le Pérou et le Chili s'en disputent la paternité.",
  source = "IBA, liste officielle" }
add{ nom = "Puccini", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"jus_mandarine",5,"cl (frais)"}, {"prosecco",10} },
  etapes = "Verser le jus de mandarine puis le prosecco, remuer doucement.",
  gout = "Mandarine, pétillant", note = "Le Bellini à la mandarine.",
  source = "IBA, liste officielle" }
add{ nom = "Tintoretto", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"jus_grenade",5,"cl (frais)"}, {"prosecco",10} },
  etapes = "Verser le jus de grenade puis le prosecco, remuer doucement.",
  gout = "Grenade, pétillant", note = "Le Bellini à la grenade.",
  source = "IBA, liste officielle" }
add{ nom = "Rabo de Galo", verre = "Tumbler", methode = "Directement dans le verre",
  ing = { {"cachaca",6}, {"vermouth_rouge",2}, {"cynar",1.5}, {"angostura",2,"gouttes",opt=true}, {"glacons"}, {"orange",1,"zeste",opt=true} },
  etapes = "Verser sur glace et remuer brièvement.",
  gout = "Végétal, amer, puissant", note = "« Queue de coq » en portugais, soit « cocktail » mot à mot.",
  source = "IBA, liste officielle" }
add{ nom = "Ramos Fizz", verre = "Verre haut", methode = "Shaker",
  ing = { {"gin",4.5}, {"citron_vert",1.5,"cl de jus"}, {"citron_jaune",1.5,"cl de jus"}, {"sirop_sucre",3}, {"creme",6}, {"oeuf",nil,"3 cl de blanc"}, {"fleur_oranger",3,"traits"}, {"vanille",2,"gouttes"}, {"eau_gazeuse"}, {"glacons"} },
  etapes = "Secouer 2 minutes avec des glaçons, filtrer, resecouer 1 minute sans glace, verser et compléter d'eau gazeuse.",
  gout = "Mousseux, floral, crémeux", note = "À La Nouvelle-Orléans, on se passait le shaker de barman en barman pendant 12 minutes.",
  source = "IBA, liste officielle" }
add{ nom = "Remember the Maine", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"rye",6}, {"vermouth_rouge",2.25}, {"liqueur_cerise",1.5}, {"absinthe",0.75}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Rincer la coupe à l'absinthe et la vider. Remuer le reste avec des glaçons et filtrer dedans.",
  gout = "Cerise, anisé, puissant", note = "Un Manhattan qui a pris la mer.",
  source = "IBA, liste officielle" }
add{ nom = "Russian Spring Punch", verre = "Verre haut", methode = "Shaker",
  ing = { {"vodka",2.5}, {"citron_jaune",2.5,"cl de jus"}, {"creme_cassis",1.5}, {"sirop_sucre",1}, {"champagne",nil,"pour compléter"}, {"glacons"} },
  etapes = "Secouer tout sauf le champagne, verser sur glace, compléter de champagne.",
  gout = "Fruité (cassis), pétillant, acidulé", note = "Encore une création de Dick Bradsell.",
  source = "IBA, liste officielle" }
add{ nom = "Sea Breeze", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"vodka",4}, {"jus_cranberry",12}, {"jus_pamp",3}, {"glacons"} },
  etapes = "Verser sur des glaçons et remuer.",
  gout = "Fruité, acidulé, léger en bouche", note = "Long, frais et facile.",
  source = "IBA, liste officielle" }
add{ nom = "Sherry Cobbler", verre = "Tumbler ou timbale", methode = "Shaker",
  ing = { {"xeres",9,"cl (moitié amontillado, moitié palo cortado)"}, {"sucre",1,"c. à café"}, {"orange",0.5,"rondelle"}, {"citron_jaune",0.5,"rondelle"}, {"glace_pilee"} },
  etapes = "Secouer avec les agrumes et des glaçons, filtrer sur glace pilée, garnir de fruits rouges.",
  gout = "Noix, agrumes, vineux", note = "Se sert traditionnellement avec des pailles.",
  source = "IBA, liste officielle" }
add{ nom = "Southside", verre = "Coupe", methode = "Shaker",
  ing = { {"gin",6}, {"citron_jaune",3,"cl de jus"}, {"sirop_sucre",1.5}, {"menthe",5,"feuilles"}, {"oeuf",nil,"quelques gouttes de blanc",opt=true}, {"glacons"} },
  etapes = "Secouer avec la menthe et des glaçons, filtrer finement dans une coupe.",
  gout = "Mentholé, acidulé, frais", note = "Un Sour au gin et à la menthe.",
  source = "IBA, liste officielle" }
add{ nom = "Spicy Fifty", verre = "Coupe", methode = "Shaker",
  ing = { {"vodka_vanille",5}, {"sirop_sureau",1.5}, {"citron_vert",1.5,"cl de jus"}, {"miel",1,"cl (en sirop)"}, {"piment",2,"tranches fines"}, {"glacons"} },
  etapes = "Secouer avec des glaçons, filtrer finement dans une coupe rafraîchie.",
  gout = "Vanille, floral, piquant", note = "Doux à l'attaque, piment en finale.",
  source = "IBA, liste officielle" }
add{ nom = "Suffering Bastard", verre = "Verre haut", methode = "Shaker",
  ing = { {"cognac",3}, {"gin",3}, {"citron_vert",1.5,"cl de jus"}, {"angostura",2,"traits"}, {"ginger_beer"}, {"glacons"}, {"menthe",1,"brin",opt=true} },
  etapes = "Secouer tout sauf la ginger beer avec des glaçons, verser sans filtrer, compléter.",
  gout = "Gingembre, épicé, long", note = "Long, épicé, au gingembre : bien plus aimable que son nom.",
  source = "IBA, liste officielle" }
add{ nom = "Three Dots and a Dash", verre = "Coupe", methode = "Blender",
  ing = { {"rhum_ambre",4.5,"cl (agricole)"}, {"rhum_brun",1.5}, {"falernum",0.75}, {"pimento",0.75}, {"citron_vert",1.5,"cl de jus"}, {"jus_orange",1.5}, {"miel",1.5,"cl (en sirop)"}, {"angostura",2,"traits"}, {"glace_pilee"}, {"cerise",3,"cerises",opt=true} },
  etapes = "Mixer rapidement avec de la glace pilée, verser, garnir de trois cerises et d'un morceau d'ananas.",
  gout = "Épicé, miel, rhum", note = "Trois points, un trait : la lettre V de « victoire » en morse.",
  source = "IBA, liste officielle" }
add{ nom = "Tipperary", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"whiskey_irl",5}, {"vermouth_rouge",2.5}, {"chartreuse",1.5}, {"angostura",2,"traits"}, {"glacons"}, {"orange",1,"tranche",opt=true} },
  etapes = "Remuer avec des glaçons et filtrer dans un verre rafraîchi.",
  gout = "Herbacé, malté, rond", note = "L'Irlande par la Chartreuse.",
  source = "IBA, liste officielle", autre = "Savoy (1930) : un tiers de chaque, sans bitter" }
add{ nom = "Trinidad Sour", verre = "Coupe", methode = "Shaker",
  ing = { {"angostura",4.5,"cl"}, {"orgeat",3}, {"citron_jaune",2.25,"cl de jus"}, {"rye",1.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe rafraîchie.",
  gout = "Épicé, amande, étonnant", note = "Oui, 4,5 cl d'Angostura. Ce n'est pas une faute de frappe.",
  source = "IBA, liste officielle" }
add{ nom = "Tuxedo", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"gin",3,"cl (Old Tom)"}, {"vermouth_dry",3}, {"marasquin",0.5,"cuillère de bar"}, {"absinthe",0.25,"cuillère de bar"}, {"orange_bitters",3,"traits"}, {"glacons"}, {"cerise",1,"cerise",opt=true}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Remuer avec des glaçons et filtrer dans un verre rafraîchi.",
  gout = "Sec, anisé, élégant", note = "Le Martini en smoking.",
  source = "IBA, liste officielle" }
add{ nom = "Ve.n.to", verre = "Tumbler", methode = "Shaker",
  ing = { {"grappa",4.5}, {"citron_jaune",2.25,"cl de jus"}, {"miel",1.5,"cl (en sirop)"}, {"sirop_camomille",1.5}, {"oeuf",nil,"quelques gouttes de blanc",opt=true}, {"glacons"} },
  etapes = "Secouer vigoureusement avec des glaçons et filtrer sur glace.",
  gout = "Camomille, miel, vif", note = "La grappa en version infusion du soir.",
  source = "IBA, liste officielle" }
add{ nom = "Vesper", verre = "Coupe", methode = "Shaker",
  ing = { {"gin",4.5}, {"vodka",1.5}, {"lillet",0.75}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Secouer avec des glaçons, filtrer dans une coupe, zeste de citron.",
  gout = "Très sec, fort", note = "Imaginé par Ian Fleming pour James Bond dans Casino Royale.",
  source = "IBA, liste officielle" }
add{ nom = "Vieux Carré", verre = "Tumbler", methode = "Verre à mélange",
  ing = { {"rye",3}, {"cognac",3}, {"vermouth_rouge",3}, {"benedictine",1,"cuillère de bar"}, {"peychaud",2,"traits"}, {"glacons"}, {"orange",1,"zeste",opt=true} },
  etapes = "Remuer avec des glaçons et filtrer dans un verre rafraîchi.",
  gout = "Riche, épicé, herbacé", note = "Le « Vieux Carré » est le quartier français de La Nouvelle-Orléans.",
  source = "IBA, liste officielle" }
add{ nom = "Zombie", verre = "Verre haut", methode = "Blender",
  ing = { {"rhum_brun",4.5,"cl (jamaïcain)"}, {"rhum_ambre",4.5,"cl (portoricain)"}, {"rhum_vieux",3,"cl (demerara)"}, {"citron_vert",2,"cl de jus"}, {"falernum",1.5}, {"jus_pamp",1}, {"sirop_cannelle",0.5}, {"grenadine",1,"c. à café"}, {"angostura",1,"trait"}, {"pastis",6,"gouttes"}, {"glace_pilee"}, {"menthe",nil,"quelques feuilles",opt=true} },
  etapes = "Mixer quelques secondes avec 170 g de glace, servir dans un grand verre, garnir de menthe.",
  gout = "Rhum, cannelle, très puissant", note = "Trois rhums, 12 cl. Un seul par personne.",
  source = "IBA, liste officielle" }

-------------------------------------------------------------------------------- ancienne liste officielle de l'iba (2011-2020)
add{ nom = "Derby", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"gin",6}, {"peach_bitters",2,"gouttes"}, {"menthe",2,"feuilles"}, {"glacons"} },
  etapes = "Remuer avec des glaçons, filtrer, garnir de feuilles de menthe.",
  gout = "Sec, pêche, mentholé", note = "Trois ingrédients, le jour des courses.",
  source = "IBA, liste officielle de 2011" }
add{ nom = "Golden Dream", verre = "Coupe", methode = "Shaker",
  ing = { {"galliano",2}, {"triple_sec",2}, {"jus_orange",2}, {"creme",1}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Vanillé, orangé, crémeux", note = "Un cocktail-dessert doré.",
  source = "IBA, liste officielle de 2011" }
add{ nom = "Kamikaze", verre = "Verre à shot ou coupe", methode = "Shaker",
  ing = { {"vodka",3}, {"triple_sec",3}, {"citron_vert",3,"cl de jus"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer.",
  gout = "Acidulé, agrumes", note = "Parts égales, se sert en shot ou en coupe.",
  source = "IBA, liste officielle de 2011" }
add{ nom = "Vampiro", verre = "Verre haut", methode = "Shaker",
  ing = { {"tequila",5}, {"jus_tomate",7}, {"jus_orange",3}, {"citron_vert",1,"cl de jus"}, {"miel",1,"c. à café"}, {"oignon",0.5,"tranche hachée"}, {"piment",nil,"quelques tranches"}, {"worcester",nil,"quelques gouttes"}, {"sel",nil,"une pincée"}, {"glacons"} },
  etapes = "Secouer longuement avec des glaçons pour libérer le piment, filtrer sur glace.",
  gout = "Épicé, salé, vif", note = "Le cousin mexicain et mordant du Bloody Mary.",
  source = "IBA, liste officielle de 2011" }
add{ nom = "Yellow Bird", verre = "Coupe", methode = "Shaker",
  ing = { {"rhum_blanc",3}, {"galliano",1.5}, {"triple_sec",1.5}, {"citron_vert",1.5,"cl de jus"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans une coupe.",
  gout = "Vanillé, agrumes", note = "Jaune vif grâce au Galliano.",
  source = "IBA, liste officielle de 2011" }

-------------------------------------------------------------------------------- the savoy cocktail book (harry craddock, londres, 1930)
add{ nom = "Adonis", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"orange_bitters",1,"trait"}, {"vermouth_rouge",2.3}, {"xeres",4.7}, {"glacons"} },
  etapes = "Remuer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Vineux, noix, léger", note = "Le cousin plus doux du Bamboo.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 17", origine = "1/3 vermouth rouge, 2/3 xérès sec" }
add{ nom = "Affinity", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"vermouth_dry",2.3}, {"vermouth_rouge",2.3}, {"scotch",2.3}, {"angostura",2,"traits"}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer, presser un zeste de citron.",
  gout = "Malté, vineux, rond", note = "Un Rob Roy « parfait », plus léger.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 17", origine = "1/3 vermouth blanc sec, 1/3 vermouth rouge, 1/3 whisky écossais" }
add{ nom = "Bentley", verre = "Coupe", methode = "Shaker",
  ing = { {"calvados",3.5}, {"dubonnet",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Pomme, vineux, épicé", note = "Moitié calvados, moitié Dubonnet : très français pour une anglaise.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 27", origine = "1/2 calvados, 1/2 dubonnet" }
add{ nom = "Bijou", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"gin",2.3}, {"chartreuse",2.3}, {"vermouth_rouge",2.3}, {"orange_bitters",1,"trait"}, {"glacons"}, {"cerise",1,"cerise",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer, ajouter une cerise et presser un zeste de citron.",
  gout = "Herbacé, intense, rond", note = "« Bijou » : gin, Chartreuse et vermouth, à parts égales.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 28", origine = "1/3 gin, 1/3 chartreuse verte, 1/3 vermouth rouge" }
add{ nom = "Black Velvet", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"stout",6}, {"champagne",6} },
  etapes = "Verser la Guinness puis le champagne, très doucement.",
  gout = "Torréfié, pétillant, sec", note = "La Guinness invitée au réveillon.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 29", origine = "1/2 stout, 1/2 champagne" }
add{ nom = "Blood and Sand", verre = "Coupe", methode = "Shaker",
  ing = { {"jus_orange",1.8}, {"scotch",1.8}, {"liqueur_cerise",1.8}, {"vermouth_rouge",1.8}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Cerise, orange, malté", note = "« Du sang et du sable » : quatre quarts, dont un d'orange.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 30", origine = "1/4 jus d'orange, 1/4 whisky écossais, 1/4 liqueur de cerise, 1/4 vermouth rouge" }
add{ nom = "Bobby Burns", verre = "Coupe", methode = "Shaker",
  ing = { {"vermouth_rouge",3.5}, {"scotch",3.5}, {"benedictine",3,"traits"}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Secouer avec des glaçons, filtrer, presser un zeste de citron.",
  gout = "Malté, herbacé, doux", note = "« L'un des tout meilleurs cocktails au whisky », selon Craddock.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 33", origine = "1/2 vermouth rouge, 1/2 whisky écossais" }
add{ nom = "Brooklyn", verre = "Coupe", methode = "Shaker",
  ing = { {"picon",1,"trait"}, {"marasquin",1,"trait"}, {"rye",4.7,"cl (ou whisky canadien)"}, {"vermouth_dry",2.3}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Sec, épicé, amer léger", note = "Le voisin du Manhattan, avec un trait de Picon.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 38", origine = "2/3 whiskey de seigle, 1/3 vermouth blanc sec" }
add{ nom = "Corpse Reviver n°1", verre = "Coupe", methode = "Shaker",
  ing = { {"vermouth_rouge",1.8}, {"calvados",1.8}, {"cognac",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Pomme, chaleureux, puissant", note = "« À prendre avant 11 h, ou dès qu'on a besoin de vapeur et d'énergie. »",
  source = "Savoy Cocktail Book (Londres, 1930), p. 51", origine = "1/4 vermouth rouge, 1/4 calvados, 1/2 cognac" }
add{ nom = "Damn the Weather", verre = "Coupe", methode = "Shaker",
  ing = { {"curacao_orange",3,"traits"}, {"jus_orange",1.8}, {"vermouth_rouge",1.8}, {"gin",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Orangé, herbacé", note = "« Maudit temps ! » Idéal un 31 décembre.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 55", origine = "1/4 jus d'orange, 1/4 vermouth rouge, 1/2 gin" }
add{ nom = "Dempsey", verre = "Coupe", methode = "Shaker",
  ing = { {"absinthe",2,"traits"}, {"grenadine",2,"traits"}, {"gin",3.5}, {"calvados",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Pomme, anisé, musclé", note = "En hommage au boxeur Jack Dempsey. Il cogne.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 57", origine = "1/2 gin, 1/2 calvados" }
add{ nom = "East India", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"jus_ananas",0.9}, {"curacao_orange",0.9}, {"angostura",1,"trait"}, {"cognac",5.2}, {"glacons"} },
  etapes = "Remuer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Cognac, ananas, épicé", note = "Un parfum de Compagnie des Indes.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 64", origine = "1/8 jus d'ananas, 1/8 curaçao orange, 3/4 cognac" }
add{ nom = "Hawaiian", verre = "Coupe", methode = "Shaker",
  ing = { {"gin",4}, {"jus_orange",2}, {"curacao_orange",1}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Orange, sec", note = "Aucun ananas : Hawaï vu de Londres.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 82", origine = "4/7 gin, 2/7 jus d'orange, 1/7 curaçao orange" }
add{ nom = "Hoop La!", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_jaune",1.8,"cl de jus"}, {"lillet",1.8}, {"triple_sec",1.8}, {"cognac",1.8}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Agrumes, vif, rond", note = "Le Corpse Reviver n°2 au cognac.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 84", origine = "1/4 jus de citron jaune, 1/4 lillet blanc, 1/4 triple sec, 1/4 cognac" }
add{ nom = "Hoots Mon", verre = "Coupe", methode = "Shaker",
  ing = { {"lillet",1.8}, {"vermouth_rouge",1.8}, {"scotch",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Malté, floral, vineux", note = "À prononcer avec l'accent écossais.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 84", origine = "1/4 lillet blanc, 1/4 vermouth rouge, 1/2 whisky écossais" }
add{ nom = "Leap Year", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_jaune",1,"trait de jus"}, {"gin",4.7}, {"grand_marnier",1.2}, {"vermouth_rouge",1.2}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Secouer avec des glaçons, filtrer, presser un zeste de citron.",
  gout = "Orange, sec, puissant", note = "Créé par Harry Craddock pour une année bissextile.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 94", origine = "2/3 gin, 1/6 grand marnier, 1/6 vermouth rouge" }
add{ nom = "Maiden's Prayer", verre = "Coupe", methode = "Shaker",
  ing = { {"jus_orange",0.9}, {"citron_jaune",0.9,"cl de jus"}, {"triple_sec",2.6}, {"gin",2.6}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Orange, vif, puissant", note = "« Si au début tu ne réussis pas, pleure, pleure encore. »",
  source = "Savoy Cocktail Book (Londres, 1930), p. 99", origine = "1/8 jus d'orange, 1/8 jus de citron jaune, 3/8 triple sec, 3/8 gin" }
add{ nom = "Monte Carlo Imperial", verre = "Coupe", methode = "Shaker",
  ing = { {"gin",3.5}, {"citron_jaune",1.8,"cl de jus"}, {"menthe_blanche",1.8}, {"champagne",nil,"pour compléter"}, {"glacons"} },
  etapes = "Secouer tout sauf le champagne, filtrer, compléter de champagne.",
  gout = "Menthe, citron, pétillant", note = "Pour fêter la nouvelle année comme au casino.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 108", origine = "1/2 gin, 1/4 jus de citron jaune, 1/4 crème de menthe blanche" }
add{ nom = "Olympic", verre = "Coupe", methode = "Shaker",
  ing = { {"jus_orange",2.3}, {"curacao_orange",2.3}, {"cognac",2.3}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Orange, rond, chaleureux", note = "Le Sidecar à l'orange.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 115", origine = "1/3 jus d'orange, 1/3 curaçao orange, 1/3 cognac" }
add{ nom = "Opera", verre = "Coupe", methode = "Shaker",
  ing = { {"marasquin",1.2}, {"dubonnet",1.2}, {"gin",4.7}, {"glacons"}, {"orange",1,"zeste",opt=true} },
  etapes = "Secouer avec des glaçons, filtrer, presser un zeste d'orange.",
  gout = "Cerise, vineux, sec", note = "Le Dubonnet Cocktail en tenue de gala.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 116", origine = "1/6 marasquin, 1/6 dubonnet, 2/3 gin" }
add{ nom = "Palmetto", verre = "Coupe", methode = "Shaker",
  ing = { {"orange_bitters",2,"traits"}, {"vermouth_rouge",3.5}, {"rhum_ambre",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Rhum, vineux, épicé", note = "Le Manhattan au rhum.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 118", origine = "1/2 vermouth rouge, 1/2 rhum ambré" }
add{ nom = "Panama", verre = "Coupe", methode = "Shaker",
  ing = { {"cacao_brun",2.3}, {"creme",2.3}, {"cognac",2.3}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Chocolat, crémeux, doux", note = "Le frère jumeau de l'Alexander.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 118", origine = "1/3 crème de cacao brune, 1/3 crème liquide, 1/3 cognac" }
add{ nom = "Parisian", verre = "Coupe", methode = "Shaker",
  ing = { {"vermouth_dry",2.3}, {"creme_cassis",2.3}, {"gin",2.3}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Cassis, herbacé", note = "Paris vu du Savoy : cassis, vermouth, gin.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 119", origine = "1/3 vermouth blanc sec, 1/3 crème de cassis, 1/3 gin" }
add{ nom = "Pegu Club", verre = "Coupe", methode = "Shaker",
  ing = { {"angostura",1,"trait"}, {"orange_bitters",1,"trait"}, {"citron_vert",1,"c. à café de jus"}, {"curacao_orange",2.3}, {"gin",4.7}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Orange, sec, épicé", note = "Le cocktail du club anglais de Rangoun, « demandé dans le monde entier ».",
  source = "Savoy Cocktail Book (Londres, 1930), p. 120", origine = "1/3 curaçao orange, 2/3 gin" }
add{ nom = "Princeton", verre = "Coupe", methode = "Verre à mélange",
  ing = { {"orange_bitters",2,"traits"}, {"porto_rouge",2.3}, {"gin",4.7,"cl (Old Tom)"}, {"glacons"}, {"citron_jaune",1,"zeste",opt=true} },
  etapes = "Remuer avec des glaçons, filtrer, presser un zeste de citron.",
  gout = "Vineux, fruité, sec", note = "Porto et gin : une matière à option.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 129", origine = "1/3 porto rouge, 2/3 gin" }
add{ nom = "Quaker's", verre = "Coupe", methode = "Shaker",
  ing = { {"cognac",2.3}, {"rhum_ambre",2.3}, {"citron_jaune",1.2,"cl de jus"}, {"sirop_framb",1.2}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Framboise, vif, puissant", note = "Pas du tout sobre, malgré son nom.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 130", origine = "1/3 cognac, 1/3 rhum ambré, 1/6 jus de citron jaune, 1/6 sirop de framboise" }
add{ nom = "Queen Elizabeth", verre = "Coupe", methode = "Shaker",
  ing = { {"absinthe",1,"trait"}, {"citron_jaune",1.8,"cl de jus"}, {"triple_sec",1.8}, {"gin",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Agrumes, anisé, sec", note = "La White Lady qui aurait croisé une fée verte.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 130", origine = "1/4 jus de citron jaune, 1/4 triple sec, 1/2 gin" }
add{ nom = "Rolls Royce", verre = "Coupe", methode = "Shaker",
  ing = { {"benedictine",1,"trait"}, {"vermouth_dry",1.8}, {"vermouth_rouge",1.8}, {"gin",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Herbacé, vineux, rond", note = "Le Martini parfait, avec chauffeur.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 136", origine = "1/4 vermouth blanc sec, 1/4 vermouth rouge, 1/2 gin" }
add{ nom = "Satan's Whiskers", verre = "Coupe", methode = "Shaker",
  ing = { {"vermouth_rouge",1.6}, {"vermouth_dry",1.6}, {"gin",1.6}, {"jus_orange",1.6}, {"grand_marnier",0.8}, {"orange_bitters",1,"trait"}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Orange, herbacé, souple", note = "« Les moustaches de Satan », version raides. Bouclées, c'est au curaçao.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 142", origine = "2/9 vermouth rouge, 2/9 vermouth blanc sec, 2/9 gin, 2/9 jus d'orange, 1/9 grand marnier" }
add{ nom = "Savoy Hotel", verre = "Verre à shot", methode = "En couches",
  ing = { {"cacao_brun",2.3}, {"benedictine",2.3}, {"cognac",2.3} },
  etapes = "Verser doucement dans l'ordre, sur le dos d'une cuillère, sans mélanger.",
  gout = "Chocolat, herbes, puissant", note = "Le B-52 des années 1930.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 142", origine = "1/3 crème de cacao brune, 1/3 bénédictine, 1/3 cognac" }
add{ nom = "Scoff-Law", verre = "Coupe", methode = "Shaker",
  ing = { {"orange_bitters",1,"trait"}, {"rye",2.3,"cl (ou whisky canadien)"}, {"vermouth_dry",2.3}, {"citron_jaune",1.2,"cl de jus"}, {"grenadine",1.2}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Fruité, acidulé, sec", note = "Le « hors-la-loi » : surnom de ceux qui buvaient pendant la Prohibition.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 143", origine = "1/3 whiskey de seigle, 1/3 vermouth blanc sec, 1/6 jus de citron jaune, 1/6 sirop de grenadine" }
add{ nom = "Soul Kiss", verre = "Coupe", methode = "Shaker",
  ing = { {"jus_orange",1.2}, {"dubonnet",1.2}, {"vermouth_dry",2.3}, {"vermouth_rouge",2.3}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Vineux, orangé, léger", note = "Aucun alcool fort : un baiser tout en douceur.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 151", origine = "1/6 jus d'orange, 1/6 dubonnet, 1/3 vermouth blanc sec, 1/3 vermouth rouge" }
add{ nom = "Trinity", verre = "Coupe", methode = "Shaker",
  ing = { {"vermouth_dry",2.3}, {"vermouth_rouge",2.3}, {"gin",2.3}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Herbacé, vineux", note = "Trois tiers égaux.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 163", origine = "1/3 vermouth blanc sec, 1/3 vermouth rouge, 1/3 gin" }
add{ nom = "Valencia", verre = "Coupe", methode = "Shaker",
  ing = { {"orange_bitters",4,"traits"}, {"jus_orange",2.3}, {"liqueur_abricot",4.7}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Abricot, orange, doux", note = "Un verger dans une coupe.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 165", origine = "1/3 jus d'orange, 2/3 liqueur d'abricot" }
add{ nom = "Ward Eight", verre = "Coupe", methode = "Shaker",
  ing = { {"grenadine",1,"c. à café"}, {"jus_orange",1.8}, {"citron_jaune",1.8,"cl de jus"}, {"rye",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Acidulé, fruité, boisé", note = "Un Whiskey Sour à l'orange et à la grenadine.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 169", origine = "1/4 jus d'orange, 1/4 jus de citron jaune, 1/2 whiskey de seigle" }
add{ nom = "Whizz-Bang", verre = "Coupe", methode = "Shaker",
  ing = { {"absinthe",2,"traits"}, {"grenadine",2,"traits"}, {"orange_bitters",2,"traits"}, {"vermouth_dry",2.3}, {"scotch",4.7}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Malté, sec, anisé", note = "Le nom d'un obus de la Grande Guerre.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 177", origine = "1/3 vermouth blanc sec, 2/3 whisky écossais" }
add{ nom = "Whizz-Doodle", verre = "Coupe", methode = "Shaker",
  ing = { {"scotch",1.8}, {"creme",1.8}, {"cacao_blanc",1.8}, {"gin",1.8}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Chocolat, crémeux, malté", note = "Quatre quarts, comme le gâteau.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 176", origine = "1/4 whisky écossais, 1/4 crème liquide, 1/4 crème de cacao blanche, 1/4 gin" }
add{ nom = "X.Y.Z.", verre = "Coupe", methode = "Shaker",
  ing = { {"citron_jaune",1.8,"cl de jus"}, {"triple_sec",1.8}, {"rhum_blanc",3.5}, {"glacons"} },
  etapes = "Secouer avec des glaçons et filtrer dans un verre à cocktail.",
  gout = "Agrumes, rhum, sec", note = "Le Sidecar au rhum, et le mot de la fin.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 178", origine = "1/4 jus de citron jaune, 1/4 triple sec, 1/2 rhum blanc" }
add{ nom = "Parson's Special", verre = "Verre à vin", methode = "Shaker",
  ing = { {"grenadine",4,"traits"}, {"jus_orange",nil,"un verre"}, {"oeuf",1,"jaune"}, {"glacons"} },
  etapes = "Secouer énergiquement avec des glaçons et filtrer.",
  gout = "Orangé, onctueux", note = "« Le spécial du pasteur » : sans alcool, évidemment.",
  source = "Savoy Cocktail Book (Londres, 1930), p. 184", sans_alcool = true }

-------------------------------------------------------------------------------- autres sources
add{ nom = "Baby Guinness", verre = "Verre à shot", methode = "En couches",
  ing = { {"liqueur_cafe",3}, {"creme_irl",1} },
  etapes = "Liqueur de café, puis une fine couche de crème de whiskey versée sur le dos d'une cuillère.",
  gout = "Café, crémeux, sucré", note = "Ressemble à une mini pinte de Guinness.",
  source = "Wikipédia (en), 3 parts pour 1" }
add{ nom = "Gin Tonic", verre = "Verre ballon ou haut", methode = "Directement dans le verre",
  ing = { {"gin",5}, {"tonic",10}, {"glacons"}, {"citron_vert",nil,"un quartier",opt=true} },
  etapes = "Beaucoup de glaçons, le gin, puis le tonic versé doucement le long d'une cuillère.",
  gout = "Amer (quinine), sec, pétillant", note = "Plus il y a de glace, moins il se dilue.",
  source = "Wikipédia (fr), 1/3 gin pour 2/3 tonic" }
add{ nom = "Mauresque", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"pastis",2}, {"orgeat",1}, {"eau",10}, {"glacons",opt=true} },
  etapes = "Pastis et sirop d'orgeat, puis l'eau fraîche ; les glaçons en dernier.",
  gout = "Anisé, amande, doux", note = "Pastis + orgeat.",
  source = "magazine Punch (punchdrink.com)" }
add{ nom = "Perroquet", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"pastis",4}, {"sirop_menthe",1}, {"eau",15}, {"glacons",opt=true} },
  etapes = "Pastis et sirop de menthe, puis l'eau fraîche ; les glaçons en dernier.",
  gout = "Anisé, mentholé", note = "Pastis + menthe : vert comme un perroquet.",
  source = "Wikipédia (fr)" }
add{ nom = "Shirley Temple", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"grenadine",2}, {"ginger_ale",6}, {"limonade",6}, {"glacons"}, {"citron_jaune",1,"rondelle",opt=true}, {"cerise",1,"cerise",opt=true} },
  etapes = "Verser sur des glaçons, remuer, garnir de citron et d'une cerise.",
  gout = "Sucré, gingembre, fruité", note = "Porte le nom de l'enfant star d'Hollywood.",
  source = "Wikipédia (fr)", sans_alcool = true }

-------------------------------------------------------------------------------- sur la liste de l'examen, mais sans dose officielle retrouvée (examen = "l") : autres recettes publiées
add{ nom = "Champagne Cup", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"cognac",2}, {"triple_sec",1}, {"champagne",9,"cl (demi-sec)"}, {"citron_jaune",1,"long zeste",opt=true} },
  etapes = "Verser le cognac, le triple sec puis le champagne dans une flûte, garnir d'un long zeste de citron.",
  gout = "Orangé, vineux, pétillant", note = "La version au verre d'une boisson qui se préparait en pichet.",
  examen = "L", source = "Cocktail Mag (cocktailmag.fr)", autre = "Savoy (1930), en pichet : 1 verre de cognac, 2 verres à liqueur de curaçao, 1 de marasquin, 1 de Grand Marnier, 1 c. à soupe de sucre, 1 quart de champagne (environ 1 litre)" }
add{ nom = "Izarra Sour", verre = "Coupe", methode = "Shaker",
  ing = { {"izarra_jaune",6}, {"citron_jaune",3,"cl de jus"}, {"oeuf",nil,"3 cl de blanc"}, {"angostura",4,"traits"}, {"glacons"} },
  etapes = "Secouer avec des glaçons, filtrer deux fois dans une coupe avec des glaçons, décorer d'un anis étoilé.",
  gout = "Miel, herbes, acidulé", note = "L'Izarra, liqueur du Pays basque. La liste de l'examen dit juste « Izarra », sans préciser la recette.",
  examen = "L", source = "Vedrenne, la maison qui produit l'Izarra (vedrenne.com)" }
add{ nom = "Kir Impérial", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"liqueur_framb",1.5}, {"champagne",12}, {"framboise",1,"framboise",opt=true} },
  etapes = "Verser la liqueur au fond d'une flûte, puis le champagne bien frais, doucement.",
  gout = "Framboise, pétillant", note = "Le Kir Royal, avec de la framboise à la place du cassis.",
  examen = "L", source = "Cocktail Corner (cocktailcorner.fr)" }
add{ nom = "Pimm's Royal", verre = "Flûte", methode = "Directement dans le verre",
  ing = { {"pimms",3}, {"champagne",9}, {"fraise",2,"fraises",opt=true}, {"glacons",opt=true} },
  etapes = "Verser le Pimm's, ajouter le champagne, puis les fraises et un glaçon.",
  gout = "Herbacé, fruité, pétillant", note = "Le Pimm's n°1 où le champagne remplace le soda.",
  examen = "L", source = "Vinatis, caviste (vinatis.com)" }
add{ nom = "Suissesse", verre = "Verre haut", methode = "Shaker",
  ing = { {"sucre",1,"c. à café"}, {"grenadine",4,"gouttes"}, {"absinthe",2.5}, {"oeuf",1,"blanc"}, {"eau_gazeuse"}, {"glace_pilee"} },
  etapes = "Frapper fort le tout, sauf l'eau gazeuse, avec de la glace pilée. Passer dans un verre, compléter d'eau gazeuse.",
  gout = "Anisé, mousseux, frais", note = "Recette parisienne de 1904. Sans absinthe, un pastis dépanne.",
  examen = "L", source = "Frank Newman, American Bar (Paris, 1904), n° 286 bis" }
add{ nom = "Suze Tonic", verre = "Verre haut", methode = "Directement dans le verre",
  ing = { {"gentiane",4.5}, {"tonic"}, {"glacons"} },
  etapes = "Remplir un verre haut de glaçons, verser la Suze, compléter de tonic.",
  gout = "Amer, racinaire, pétillant", note = "La gentiane à la française. La liste de l'examen dit juste « Suze », sans préciser la recette.",
  examen = "L", source = "Punch (punchdrink.com), 1 once et demie de Suze" }

-------------------------------------------------------------------------------- créations maison
add{ nom = "Tabass", verre = "Verre à shot", methode = "Directement dans le verre",
  ing = { {"vodka",4}, {"tabasco",3,"traits"} },
  etapes = "Verser la vodka, ajouter le Tabasco, trinquer, regretter.",
  gout = "Piquant, brutal", note = "Tabasco, vodka, et beaucoup de mauvaise foi. À ne pas présenter au jury de l'examen.",
  creation = "Shot de bourracho" }

return C
