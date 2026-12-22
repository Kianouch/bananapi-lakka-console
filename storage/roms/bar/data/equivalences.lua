-- Équivalences : « l'ingrédient de gauche est remplacé par n'importe lequel de ceux de droite ».
-- Exemple : sirop_sucre = { "sucre" } veut dire « pas de sirop de sucre ? du sucre fait l'affaire ».
-- Ça ne marche que dans ce sens (avoir du sirop ne remplace pas des morceaux de sucre).
-- Fichier modifiable (vim) : ajouter une ligne  id = { "autre_id", "encore_un_id" },  avec les id de ingredients.lua.
-- Quand un remplaçant est utilisé, la fiche du cocktail le dit (« remplacé par … »).
return {
  -- douceurs : on fait un sirop de sucre en dissolvant 1 part de sucre dans 1 part d'eau chaude
  sirop_sucre   = { "sucre", "sucre_canne" },
  sucre         = { "sucre_canne", "sirop_sucre" },
  sucre_canne   = { "sucre", "sirop_sucre" },
  miel          = { "sirop_agave" },
  sirop_agave   = { "miel", "sirop_sucre", "sucre" },

  -- orange : le Grand Marnier et le Cointreau sont tous deux des liqueurs d'orange
  triple_sec    = { "grand_marnier" },
  grand_marnier = { "triple_sec" },

  -- bulles : n'importe quel vin effervescent sec
  champagne     = { "cremant", "prosecco" },
  prosecco      = { "cremant", "champagne" },
  cremant       = { "champagne", "prosecco" },

  -- glace : des glaçons pilés dans un torchon font de la glace pilée
  glace_pilee   = { "glacons" },

  -- whiskies américains : le bourbon remplace le rye dans les classiques (goût plus rond)
  rye           = { "bourbon" },
  bourbon       = { "rye" },

  -- gingembre : la ginger ale est plus douce que la ginger beer, mais ça dépanne
  ginger_beer   = { "ginger_ale" },
  ginger_ale    = { "ginger_beer" },

  -- crèmes de fruits rouges proches
  creme_mure    = { "creme_cassis" },
  liqueur_framb = { "creme_mure", "creme_cassis" },

  -- bitters : le Peychaud's est plus anisé, l'Angostura dépanne
  peychaud      = { "angostura" },


  -- agave : le mezcal (fumé) remplace la tequila
  tequila       = { "mezcal" },

  -- sureau : la liqueur remplace le sirop (le cocktail devient un peu plus fort)
  sirop_sureau  = { "liqueur_sureau" },

  -- crème de menthe : la blanche et la verte ont le même goût, seule la couleur change
  menthe_blanche = { "menthe_verte" },
  menthe_verte   = { "menthe_blanche" },
  cacao_blanc    = { "cacao_brun" },
  cacao_brun     = { "cacao_blanc" },

  -- curaçao orange : même famille que le Cointreau et le Grand Marnier
  curacao_orange = { "triple_sec", "grand_marnier" },

  -- variantes proches : la version simple dépanne (vanille, tourbe ou épices en moins)
  vodka_vanille  = { "vodka" },
  whisky_tourbe  = { "scotch" },
  rhum_vieux     = { "rhum_brun" },
  orange_bitters = { "angostura" },
  biere_blanche  = { "biere" },
  puree_framb    = { "framboise" },

  -- absinthe : un pastis dépanne (plus doux et plus sucré)
  absinthe       = { "pastis" },
}
