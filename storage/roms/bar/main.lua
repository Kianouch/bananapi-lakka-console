-- Cocktails : l'appli du bar de la console (Lutro, 640x360, mise à l'échelle par RetroArch).
-- Données : data/ingredients.lua, data/cocktails.lua, data/equivalences.lua (modifiables avec vim).
-- Contenu du bar : bar.txt (un id par ligne), écrit de façon sûre (bar.tmp puis renommage, ancien gardé en bar.bak).
-- Manette (disposition Super Nintendo) : croix = bouger, A = choisir / cocher, B = retour,
--   L / R = page précédente / suivante, X / Y = lettre suivante / précédente dans les listes,
--   Start = « Surprends-moi ! », Home ou Start+Select = menu RetroArch.

local W, H = 640, 360
local BASE = ((debug and debug.getinfo and debug.getinfo(1, "S").source) or ""):match("^@(.*/)") or ""
local loadstr = loadstring or load

local function readfile(path)
  local f = io.open(BASE .. path, "rb")
  if f then local s = f:read("*a"); f:close(); return s end
  if BASE ~= "" then return nil end
  -- repli (chemin du jeu inconnu) : l'API Lutro de 2021 plante sur un fichier absent, on vérifie d'abord
  if lutro.filesystem.exists and lutro.filesystem.exists(path) then return lutro.filesystem.read(path) end
  return nil
end
local function data(name)
  local src = assert(readfile("data/" .. name .. ".lua"), "data/" .. name .. ".lua introuvable")
  return assert(loadstr(src, "=" .. name))()
end

---------------------------------------------------------------------------- texte : UTF-8 -> octets de la police
local VALID, SPECIAL = {}, { [0x153] = 0x80, [0x152] = 0x81, [0x20AC] = 0x82, [0x2019] = 0x83, [0x2026] = 0x84,
  [0x2013] = 0x85, [0x2014] = 0x86, [0xA0] = 32, [0x2018] = 39, [0x201C] = 34, [0x201D] = 34 }
local memo = {}
local function enc(s)
  local m = memo[s]; if m then return m end
  local out, i, n = {}, 1, #s
  while i <= n do
    local c, cp, len = s:byte(i), nil, 1
    if c < 0x80 then cp = c
    elseif c >= 0xF0 then len = 4
    elseif c >= 0xE0 then cp = (c % 16) * 4096 + ((s:byte(i + 1) or 0) % 64) * 64 + ((s:byte(i + 2) or 0) % 64); len = 3
    elseif c >= 0xC0 then cp = (c % 32) * 64 + ((s:byte(i + 1) or 0) % 64); len = 2 end
    local b = cp and (SPECIAL[cp] or (cp < 256 and cp)) or 63
    if not VALID[b] then b = 63 end
    out[#out + 1] = string.char(b); i = i + len
  end
  m = table.concat(out); memo[s] = m; return m
end

local F = {}
local G = lutro.graphics
local function font(name)
  return G.newImageFont("fonts/" .. name .. ".png", readfile("fonts/chars.bin"))
end
local function text(f, s, x, y) G.setFont(f); G.print(enc(s), math.floor(x), math.floor(y)) end
local function width(f, s) G.setFont(f); return f:getWidth(enc(s)) end
local function rtext(f, s, xr, y) text(f, s, xr - width(f, s), y) end
local function ctext(f, s, y) text(f, s, (W - width(f, s)) / 2, y) end
local function wrap(f, s, maxw)
  local lines, cur = {}, ""
  for para in (s .. "\n"):gmatch("(.-)\n") do
    cur = ""
    for word in para:gmatch("%S+") do
      local try = (cur == "") and word or (cur .. " " .. word)
      if cur ~= "" and width(f, try) > maxw then lines[#lines + 1] = cur; cur = word else cur = try end
    end
    lines[#lines + 1] = cur
  end
  return lines
end
local function rect(r, g, b, x, y, w, h) G.setColor(r, g, b); G.rectangle("fill", x, y, w, h) end
local function fmt(q) -- 4.5 -> "4,5"
  local s = (q == math.floor(q)) and tostring(math.floor(q)) or string.format("%.2f", q):gsub("0+$", "")
  return (s:gsub("%.", ","))
end

---------------------------------------------------------------------------- données
local CATS, ING, EQ, COCKTAILS = {}, {}, {}, {}
local have = {}

local function load_bar()
  local s = readfile("bar.txt")
  if not s or not s:find("%S") then s = readfile("bar.bak") end
  if not s then s = "glacons\neau\nsucre\n" end -- premier lancement
  have = {}
  for id in s:gmatch("[%w_]+") do if ING[id] then have[id] = true end end
end
local dirty, dirty_t = false, 0
local function save_bar()
  local ids = {}
  for _, c in ipairs(CATS) do for _, it in ipairs(c.items) do if have[it.id] then ids[#ids + 1] = it.id end end end
  local body = "# Contenu du bar (écrit par l'appli Cocktails)\n" .. table.concat(ids, "\n") .. "\n"
  if BASE ~= "" then
    local f = io.open(BASE .. "bar.tmp", "wb")
    if f then
      f:write(body); f:close()
      os.rename(BASE .. "bar.txt", BASE .. "bar.bak")
      if os.rename(BASE .. "bar.tmp", BASE .. "bar.txt") then dirty = false; return end
    end
  end
  lutro.filesystem.write("bar.txt", body); dirty = false
end

local function alcohol(c) -- cl d'alcool pur
  local a = 0
  for _, e in ipairs(c.ing) do
    local it, q, u = ING[e[1]], e[2], e[3]
    if it and it.abv > 0 and not e.opt then
      local cl = 0
      if not q then cl = (u == "pour compléter") and 5 or 0 -- estimation : 5 cl de champagne pour compléter
      elseif not u or u:find("^cl") then cl = q
      elseif u:find("^trait") then cl = q * 0.1
      elseif u:find("soupe") then cl = q * 1.5
      elseif u:find("^c%. à café") or u:find("^cuillère") then cl = q * 0.5 end
      a = a + cl * it.abv / 100
    end
  end
  return a
end
local function force(c)
  local a = alcohol(c)
  if a == 0 then return "sans alcool", nil end
  local u = a * 0.789 -- unités d'alcool (10 g)
  local f = (u < 1.2) and "léger" or (u < 2.2) and "moyen" or "costaud"
  return f, u
end

local function status(c) -- manquants, remplacements
  local miss, subst = {}, {}
  for _, e in ipairs(c.ing) do
    if not e.opt then
      local id = e[1]
      if not have[id] then
        local alt
        for _, a in ipairs(EQ[id] or {}) do if have[a] then alt = a; break end end
        if alt then subst[id] = alt else miss[#miss + 1] = id end
      end
    end
  end
  return miss, subst
end

local function sorted_by_name(t)
  table.sort(t, function(a, b) return enc(a.nom):lower() < enc(b.nom):lower() end)
  return t
end

---------------------------------------------------------------------------- écrans
local stack = {}
local scr
local function push(s) stack[#stack + 1] = scr; scr = s end
local function pop() if #stack > 0 then scr = table.remove(stack) end end

local ROWS_TOP, ROW_H, ROWS = 54, 28, 9

local function list_screen(title, rows, empty)
  local s = { kind = "list", title = title, rows = rows, sel = 1, top = 1, empty = empty }
  for i, r in ipairs(rows) do if r.c then s.sel = i; break end end
  return s
end

local function fiche(c)
  return { kind = "fiche", c = c, scroll = 0 }
end

local function possible_rows()
  local ok, near = {}, {}
  for _, c in ipairs(COCKTAILS) do
    local miss = status(c)
    if #miss == 0 then ok[#ok + 1] = c elseif #miss == 1 then near[#near + 1] = { c = c, miss = miss[1] } end
  end
  local rows = {}
  rows[#rows + 1] = { head = "Faisables maintenant (" .. #ok .. ")" }
  for _, c in ipairs(ok) do rows[#rows + 1] = { c = c } end
  if #ok == 0 then rows[#rows + 1] = { info = "Aucun pour l'instant : coche ce que tu as dans « Contenu du bar »." } end
  rows[#rows + 1] = { head = "Il ne manque qu'un ingrédient (" .. #near .. ")" }
  table.sort(near, function(a, b) return enc(a.c.nom):lower() < enc(b.c.nom):lower() end)
  for _, n in ipairs(near) do rows[#rows + 1] = { c = n.c, sub = "manque : " .. ING[n.miss].nom:gsub("%s*%b()", "") } end
  return rows, #ok
end

local function all_rows(filter)
  local rows = {}
  for _, c in ipairs(COCKTAILS) do
    if not filter or filter(c) then
      local miss = status(c)
      rows[#rows + 1] = { c = c, mark = (#miss == 0) }
    end
  end
  return rows
end

-- Programme de l'examen (champ « examen » de cocktails.lua : M = liste officielle, T = tiré au sort en 2012)
local function exam_rows()
  local prog, ref = {}, {}
  for _, c in ipairs(COCKTAILS) do
    local r = { c = c, mark = (#status(c) == 0) }
    if c.examen then
      if c.examen:find("T") then r.sub = "tombé en 2012" elseif c.examen == "L" then r.sub = "dose non officielle" end
      r.grey = true; prog[#prog + 1] = r
    elseif c.ecole then ref[#ref + 1] = r end
  end
  local rows = { { head = "Mention complémentaire barman (" .. #prog .. ")" } }
  for _, r in ipairs(prog) do rows[#rows + 1] = r end
  rows[#rows + 1] = { head = "Autres classiques de l'école française (" .. #ref .. ")" }
  for _, r in ipairs(ref) do rows[#rows + 1] = r end
  return rows
end

-- Recherche par alcool : un cocktail est classé partout où l'un de ses alcools (non facultatif) apparaît
local FAMILLES = {
  { "Vodka", { "vodka", "vodka_vanille" } },
  { "Gin", { "gin", "pimms" } },
  { "Rhum et cachaça", { "rhum_blanc", "rhum_ambre", "rhum_brun", "rhum_vieux", "cachaca" } },
  { "Tequila et mezcal", { "tequila", "mezcal" } },
  { "Whisky et bourbon", { "scotch", "whisky_tourbe", "bourbon", "rye", "whiskey_irl" } },
  { "Cognac, calvados, pisco", { "cognac", "calvados", "pisco", "kirsch", "grappa" } },
  { "Champagne et bulles", { "champagne", "prosecco", "cremant" } },
  { "Campari, Aperol, Suze", { "campari", "aperol", "gentiane", "cynar", "amaro", "fernet", "picon" } },
  { "Vermouth, porto, vins", { "vermouth_rouge", "vermouth_dry", "vermouth_blanc", "lillet", "dubonnet", "porto_rouge", "xeres", "pineau", "vin_blanc", "vin_rouge" } },
  { "Pastis et absinthe", { "pastis", "absinthe" } },
  { "Bière", { "biere", "biere_blanche", "stout" } },
}
local function has_any(c, ids)
  for _, e in ipairs(c.ing) do
    if not e.opt then for _, id in ipairs(ids) do if e[1] == id then return true end end end
  end
  return false
end
local function famille_rows()
  local rows = {}
  for _, f in ipairs(FAMILLES) do
    local n, ok = 0, 0
    for _, c in ipairs(COCKTAILS) do
      if has_any(c, f[2]) then n = n + 1; if #status(c) == 0 then ok = ok + 1 end end
    end
    if n > 0 then rows[#rows + 1] = { fam = f, label = f[1], grey = true, sub = n .. " recettes, " .. ok .. " faisable" .. (ok > 1 and "s" or "") } end
  end
  return rows
end

-- « Défi du barman » : on montre les ingrédients et les doses, il faut trouver le nom
local function dose_text(e)
  local q, u = e[2], e[3]
  local nom = (ING[e[1]] or { nom = e[1] }).nom
  local prec = u and u:match("^cl (%(.*%))$")
  if prec then nom = nom:gsub("%s*%b()", "") .. " " .. prec; u = nil end
  if u and (u == "cl de jus" or u == "trait de jus") then -- « 2 cl  Jus de citron vert »
    nom = "Jus de " .. nom:sub(1, 1):lower() .. nom:sub(2); u = u:gsub(" de jus", "") end
  if q and (not u or u:find("^cl") or u:find("^trait")) then return fmt(q) .. " " .. (u or "cl") .. "  " .. nom
  elseif q then return nom .. " : " .. fmt(q) .. " " .. u
  elseif u then return nom .. ((u == "pour compléter") and " " or " : ") .. u end
  local id = e[1]
  if id == "eau_gazeuse" or id == "cola" or id == "limonade" or id == "tonic" or id == "ginger_beer" or id == "ginger_ale" then
    return nom .. " pour compléter" end
  return nom
end
local QUIZ_N = 10
local function quiz_key(c) -- mêmes ingrédients = réponses impossibles à départager
  local k = {}
  for _, e in ipairs(c.ing) do if not e.opt and e[1] ~= "glacons" and e[1] ~= "glace_pilee" then k[#k + 1] = e[1] end end
  table.sort(k); return table.concat(k, " "), #k
end
local function quiz_next(s)
  s.num = s.num + 1; s.answer = nil; s.sel = 1
  local c = table.remove(s.pool, math.random(#s.pool))
  local key = quiz_key(c)
  s.c, s.choices, s.lines = c, { c }, {}
  for _, e in ipairs(c.ing) do
    if not e.opt and e[1] ~= "glacons" and e[1] ~= "glace_pilee" then s.lines[#s.lines + 1] = dose_text(e) end
  end
  -- leurres : de préférence avec le même alcool principal, jamais avec exactement les mêmes ingrédients
  local base, best = nil, 0
  for _, e in ipairs(c.ing) do
    local it = ING[e[1]]
    if it and it.abv >= 15 and not e.opt and type(e[2]) == "number" and (not e[3] or e[3]:find("^cl")) and e[2] > best then base, best = e[1], e[2] end
  end
  local near, far = {}, {}
  for _, o in ipairs(COCKTAILS) do
    if o ~= c and o.quiz and quiz_key(o) ~= key then
      if base and has_any(o, { base }) then near[#near + 1] = o else far[#far + 1] = o end
    end
  end
  while #s.choices < 4 do
    local from = (#near > 0) and near or far
    s.choices[#s.choices + 1] = table.remove(from, math.random(#from))
  end
  for i = 4, 2, -1 do local j = math.random(i); s.choices[i], s.choices[j] = s.choices[j], s.choices[i] end
end
local function quiz_screen()
  local s = { kind = "quiz", num = 0, score = 0, pool = {} }
  for _, c in ipairs(COCKTAILS) do if c.quiz then s.pool[#s.pool + 1] = c end end
  quiz_next(s)
  return s
end

local function surprise()
  local ok = {}
  for _, c in ipairs(COCKTAILS) do if #status(c) == 0 then ok[#ok + 1] = c end end
  local pool = (#ok > 0) and ok or COCKTAILS
  local s = fiche(pool[math.random(#pool)])
  s.surprise = (#ok > 0) and "Surprise !" or "Surprise (rien n'est faisable avec le bar actuel)"
  push(s)
end

local function menu_screen()
  return { kind = "menu", sel = 1 }
end
local bar_version, menu_cache, menu_cache_v = 0, nil, -1
local function menu_items()
  if menu_cache_v == bar_version then return menu_cache end
  local n_have = 0
  for _ in pairs(have) do n_have = n_have + 1 end
  local _, n_ok = possible_rows()
  local n_sa = 0
  for _, c in ipairs(COCKTAILS) do if c.sans_alcool then n_sa = n_sa + 1 end end
  menu_cache_v = bar_version
  menu_cache = {
    { t = "Contenu du bar", sub = n_have .. " ingrédient" .. (n_have > 1 and "s" or "") .. " coché" .. (n_have > 1 and "s" or "") },
    { t = "Que peut-on faire ?", sub = n_ok .. " cocktail" .. (n_ok > 1 and "s" or "") .. " faisable" .. (n_ok > 1 and "s" or "") },
    { t = "Tous les cocktails", sub = #COCKTAILS .. " recettes" },
    { t = "Par alcool", sub = "vodka, gin, rhum, whisky…" },
    { t = "Sans alcool", sub = n_sa .. " recettes" },
    { t = "Programme de l'examen", sub = "les classiques à connaître" },
    { t = "Défi du barman", sub = "quel cocktail se cache là ?" },
    { t = "Surprends-moi !", sub = "un cocktail au hasard" },
  }
  return menu_cache
end

local function activate_menu(i)
  if i == 1 then push({ kind = "bar", cat = 1, item = 1, col = 1, top = 1 })
  elseif i == 2 then local rows = possible_rows(); push(list_screen("Que peut-on faire ?", rows))
  elseif i == 3 then push(list_screen("Tous les cocktails", all_rows()))
  elseif i == 4 then push(list_screen("Par alcool", famille_rows()))
  elseif i == 5 then push(list_screen("Sans alcool", all_rows(function(c) return c.sans_alcool end)))
  elseif i == 6 then push(list_screen("Programme de l'examen", exam_rows()))
  elseif i == 7 then push(quiz_screen())
  elseif i == 8 then surprise() end
end

---------------------------------------------------------------------------- dessin
local BG = { 18, 22, 36 }
local function header(title, info)
  rect(30, 35, 56, 0, 0, W, 44)
  rect(242, 193, 78, 0, 44, W, 2)
  text(F.b28g, title, 18, 4)
  if info then rtext(F.r16g, info, W - 16, 14) end
end
local function footer(hint)
  rect(30, 35, 56, 0, H - 24, W, 24)
  text(F.r16g, hint, 12, H - 23)
end

local function draw_menu(s)
  header("Le bar", "Cocktails")
  local items = menu_items()
  for i, it in ipairs(items) do
    local y = 55 + (i - 1) * 35
    if i == s.sel then
      rect(242, 193, 78, 50, y, 540, 31)
      text(F.b20d, it.t, 66, y + 2); rtext(F.b16d, it.sub, 576, y + 5)
    else
      rect(30, 35, 56, 50, y, 540, 31)
      text(F.b20w, it.t, 66, y + 2); rtext(F.r16g, it.sub, 576, y + 5)
    end
  end
  footer("A : choisir     Start : surprends-moi     Home : menu de la console")
end

local function draw_list(s)
  local total = 0
  for _, r in ipairs(s.rows) do if r.c then total = total + 1 end end
  header(s.title, (s.rows[1] and s.rows[1].fam) and "" or (total .. " cocktail" .. (total > 1 and "s" or "")))
  if #s.rows == 0 then ctext(F.r20g, s.empty or "Rien ici.", 150) end
  for k = 0, ROWS - 1 do
    local i = s.top + k
    local r = s.rows[i]
    if not r then break end
    local y = ROWS_TOP + k * ROW_H
    if r.head then
      text(F.b20g, r.head, 20, y)
    elseif r.info then
      text(F.r16g, r.info, 34, y + 4)
    else
      local sel = (i == s.sel)
      if sel then rect(242, 193, 78, 12, y, W - 24, ROW_H - 2) end
      if r.mark ~= nil then
        if r.mark then rect(sel and 27 or 126, sel and 31 or 212, sel and 46 or 145, 22, y + 9, 9, 9)
        else rect(sel and 27 or 70, sel and 31 or 76, sel and 46 or 96, 22, y + 9, 9, 9) end
      end
      text(sel and F.b20d or F.r20w, r.label or r.c.nom, 40, y)
      if r.sub then rtext(sel and F.rd or (r.grey and F.r20g or F.r20r), r.sub, W - 22, y) end
    end
  end
  -- ascenseur
  if #s.rows > ROWS then
    local h = math.max(16, math.floor(ROWS / #s.rows * (ROWS * ROW_H)))
    local y = ROWS_TOP + math.floor((s.top - 1) / (#s.rows - ROWS) * (ROWS * ROW_H - h))
    rect(60, 66, 88, W - 7, ROWS_TOP, 3, ROWS * ROW_H); rect(242, 193, 78, W - 7, y, 3, h)
  end
  local hint = "A : voir     B : retour     L/R : page"
  if s.rows[1] and s.rows[1].fam then hint = "A : choisir     B : retour"
  elseif #s.rows > 3 * ROWS then hint = hint .. "     X/Y : lettre" end
  if s.rows[#s.rows] and s.rows[#s.rows].mark ~= nil then hint = hint .. "     vert : faisable" end
  footer(hint)
end

local function draw_bar(s)
  local cat = CATS[s.cat]
  local n = 0
  for _, it in ipairs(cat.items) do if have[it.id] then n = n + 1 end end
  header("Contenu du bar", n .. " / " .. #cat.items .. " dans cette rubrique")
  for i, c in ipairs(CATS) do
    local y = ROWS_TOP + (i - 1) * 34
    local sel = (i == s.cat)
    if sel then rect(s.col == 1 and 242 or 70, s.col == 1 and 193 or 76, s.col == 1 and 78 or 96, 8, y, 200, 30) end
    text((sel and s.col == 1) and F.b16d or (sel and F.r16w or F.r16g), c.rubrique, 16, y + 5)
  end
  local x0 = 220
  for k = 0, ROWS - 1 do
    local i = s.top + k
    local it = cat.items[i]
    if not it then break end
    local y = ROWS_TOP + k * ROW_H
    local sel = (s.col == 2 and i == s.item)
    if sel then rect(242, 193, 78, x0, y, W - x0 - 12, ROW_H - 2) end
    -- case à cocher
    rect(sel and 27 or 90, sel and 31 or 96, sel and 46 or 118, x0 + 8, y + 5, 16, 16)
    if have[it.id] then rect(126, 212, 145, x0 + 11, y + 8, 10, 10)
    else rect(sel and 242 or 18, sel and 193 or 22, sel and 78 or 36, x0 + 10, y + 7, 12, 12) end
    text(sel and F.b20d or (have[it.id] and F.r20w or F.r20g), it.nom, x0 + 34, y)
  end
  if #cat.items > ROWS then
    local h = math.max(16, math.floor(ROWS / #cat.items * (ROWS * ROW_H)))
    local y = ROWS_TOP + math.floor((s.top - 1) / (#cat.items - ROWS) * (ROWS * ROW_H - h))
    rect(60, 66, 88, W - 7, ROWS_TOP, 3, ROWS * ROW_H); rect(242, 193, 78, W - 7, y, 3, h)
  end
  footer(s.col == 1 and "Haut/Bas : rubrique     Droite ou A : ingrédients     B : retour"
                     or "A : cocher / décocher     Gauche : rubriques     L/R : page     B : retour")
end

local function fiche_lines(c)
  -- construit la fiche en lignes { font, texte, x, couleur de pastille }
  local L = {}
  local miss, subst = status(c)
  local missing = {}
  for _, id in ipairs(miss) do missing[id] = true end
  local f, u = force(c)
  L[#L + 1] = { F.r16g, c.verre .. "  ·  " .. c.methode, 0 }
  local info = "Force : " .. f
  if u then info = info .. " (environ " .. fmt(math.floor(u * 10 + 0.5) / 10) .. " unité" .. (u >= 1.95 and "s" or "") .. " d'alcool)" end
  L[#L + 1] = { F.r16g, info, 0 }
  L[#L + 1] = { gap = 6 }
  L[#L + 1] = { F.b20g, "Ingrédients", 0 }
  for _, e in ipairs(c.ing) do
    local id, q, unit = e[1], e[2], e[3]
    local it = ING[id] or { nom = id }
    local line = dose_text(e)
    if e.opt then line = line .. " (facultatif)" end
    local dot = e.opt and "opt" or (missing[id] and "miss" or "ok")
    for k, l in ipairs(wrap(F.r20w, line, W - 80)) do
      if k == 1 then L[#L + 1] = { F.r20w, l, 18, dot = dot } else L[#L + 1] = { F.r20w, l, 28 } end
    end
    if subst[id] then L[#L + 1] = { F.r16g, "remplacé par : " .. ING[subst[id]].nom, 40 } end
  end
  L[#L + 1] = { gap = 6 }
  L[#L + 1] = { F.b20g, "Préparation", 0 }
  for _, l in ipairs(wrap(F.r20w, c.etapes, W - 60)) do L[#L + 1] = { F.r20w, l, 18 } end
  L[#L + 1] = { gap = 6 }
  L[#L + 1] = { F.b20g, "Goût", 0 }
  L[#L + 1] = { F.r20w, c.gout, 18 }
  if c.note and c.note ~= "" then
    L[#L + 1] = { gap = 4 }
    for _, l in ipairs(wrap(F.r20g, c.note, W - 60)) do L[#L + 1] = { F.r20g, l, 18 } end
  end
  L[#L + 1] = { gap = 6 }
  local function small(s) for _, l in ipairs(wrap(F.r16g, s, W - 50)) do L[#L + 1] = { F.r16g, l, 0 } end end
  if c.examen == "L" then small("Sur la liste de la mention complémentaire barman, mais la dose n'est pas celle de l'examen (introuvable)")
  elseif c.examen then small("Au programme de la mention complémentaire barman" .. (c.examen:find("T") and ", tombé en 2012" or "")) end
  if c.origine then small("Proportions d'origine : " .. c.origine) end
  if c.source then small("Source : " .. c.source) end
  if c.creation then small("Création maison. " .. c.creation) end
  if c.autre then small("Ailleurs, " .. c.autre) end
  return L
end

local function draw_fiche(s)
  local c = s.c
  local miss = status(c)
  header(c.nom, s.surprise or ((#miss == 0) and "faisable avec le bar" or ("il manque " .. #miss .. " ingrédient" .. (#miss > 1 and "s" or ""))))
  if not s.lines then s.lines = fiche_lines(c) end
  local y = ROWS_TOP - s.scroll
  local maxy = 0
  for _, l in ipairs(s.lines) do
    if l.gap then y = y + l.gap
    else
      if y > ROWS_TOP - 30 and y < H - 24 then
        if l.dot == "ok" then rect(126, 212, 145, 24, y + 9, 9, 9)
        elseif l.dot == "miss" then rect(239, 122, 107, 24, y + 9, 9, 9)
        elseif l.dot == "opt" then rect(90, 96, 118, 24, y + 9, 9, 9) end
        text(l[1], l[2], 20 + l[3] + (l.dot and 10 or 0), y)
      end
      y = y + ((l[1] == F.r16g) and 22 or 27)
    end
  end
  s.maxscroll = math.max(0, y + s.scroll - (H - 30))
  -- le titre et le pied restent au-dessus du texte qui défile
  header(c.nom, s.surprise or ((#miss == 0) and "faisable avec le bar" or ("il manque " .. #miss .. " ingrédient" .. (#miss > 1 and "s" or ""))))
  footer((s.maxscroll > 0 and "Haut/Bas : défiler     " or "") .. "B : retour     vert : on l'a, rouge : il manque")
end

local function draw_quiz(s)
  if s.num > QUIZ_N then
    header("Défi du barman", "terminé")
    ctext(F.b28g, s.score .. " / " .. QUIZ_N, 110)
    local m = (s.score == QUIZ_N) and "Sans faute : la mention, avec les félicitations du bar !"
      or (s.score >= 8) and "Mention très bien. Il y a du métier derrière ce comptoir."
      or (s.score >= 5) and "Reçu ! Encore un peu de shaker et c'est parfait."
      or "Recalé... mais le jury t'offre un verre d'eau."
    ctext(F.r20w, m, 160)
    footer("A : rejouer     B : retour")
    return
  end
  header("Défi du barman", "question " .. s.num .. " / " .. QUIZ_N .. "     score " .. s.score)
  for i, l in ipairs(s.lines) do text(F.r20w, l, 40, 52 + (i - 1) * 25) end
  text(F.r16g, s.c.verre .. "  ·  " .. s.c.methode, 40, 58 + #s.lines * 25)
  for i, c in ipairs(s.choices) do
    local x, y = 20 + ((i - 1) % 2) * 304, 256 + math.floor((i - 1) / 2) * 38
    local good, bad = s.answer and c == s.c, s.answer == i and c ~= s.c
    if good then rect(126, 212, 145, x, y, 296, 32)
    elseif bad then rect(239, 122, 107, x, y, 296, 32)
    elseif i == s.sel and not s.answer then rect(242, 193, 78, x, y, 296, 32)
    else rect(30, 35, 56, x, y, 296, 32) end
    text((good or bad or (i == s.sel and not s.answer)) and F.b20d or F.r20w, c.nom, x + 12, y + 2)
  end
  footer(s.answer and ((s.choices[s.answer] == s.c and "Bravo !" or "Raté !") .. "     A : question suivante     X : voir la recette     B : quitter")
    or "Croix : choisir     A : répondre     B : quitter")
end

---------------------------------------------------------------------------- manette
local BTN = { [0] = "B", [1] = "Y", [2] = "SELECT", [3] = "START", [4] = "UP", [5] = "DOWN", [6] = "LEFT", [7] = "RIGHT",
  [8] = "A", [9] = "X", [10] = "L", [11] = "R" }
local held, rep = {}, {}
local frame = 0
local REPEAT = { UP = true, DOWN = true, LEFT = true, RIGHT = true, L = true, R = true, X = true, Y = true }

local function list_move(s, d, rows, selectable)
  local n = #rows
  if n == 0 then return end
  local i = s.sel
  repeat
    i = i + d
    if i < 1 then i = selectable and s.sel or 1; break end
    if i > n then i = selectable and s.sel or n; break end
  until not selectable or selectable(rows[i])
  if i >= 1 and i <= n and (not selectable or selectable(rows[i])) then s.sel = i end
  if s.sel < s.top + 1 then s.top = math.max(1, s.sel - 1) end
  if s.sel > s.top + ROWS - 2 then s.top = math.min(math.max(1, n - ROWS + 1), s.sel - ROWS + 2) end
  if s.top < 1 then s.top = 1 end
  -- en haut de liste, montrer l'en-tête de section
  if s.sel <= 2 then s.top = 1 end
end
local function is_cocktail(r) return r.c ~= nil or r.fam ~= nil end
local FOLD = { [0xC0] = "A", [0xC2] = "A", [0xC9] = "E", [0xC8] = "E", [0xE9] = "E" }
local function initial(r) -- première lettre, sans accent (nil pour un titre de section)
  if not r or not r.c then return nil end
  local b = enc(r.c.nom):byte(1)
  return FOLD[b] or string.char(b):upper()
end
local function letter_jump(s, d) -- saute à la lettre suivante (d = 1) ou au début de la lettre précédente (d = -1)
  local rows, cur = s.rows, initial(s.rows[s.sel])
  if not cur then return end
  local i = s.sel
  if d == 1 then
    while rows[i] and (initial(rows[i]) == cur or not rows[i].c) do i = i + 1 end
    if not rows[i] then return end
  else
    if initial(rows[i - 1]) ~= cur then i = i - 1; while rows[i] and not rows[i].c do i = i - 1 end end
    if not rows[i] then return end
    local l = initial(rows[i])
    while initial(rows[i - 1]) == l do i = i - 1 end
  end
  local guard = 0
  while s.sel ~= i and guard < #rows do list_move(s, i > s.sel and 1 or -1, rows, is_cocktail); guard = guard + 1 end
end

local seeded = false
local function press(b)
  local s = scr
  -- sans réseau, l'horloge du Pi repart toujours pareil : le moment du premier appui rend le hasard vraiment hasardeux
  if not seeded then seeded = true; math.randomseed((os.time() + frame * 7919) % 2147483647); math.random(); math.random() end
  if b == "START" then surprise(); return end
  if s.kind == "menu" then
    local n = #menu_items()
    if b == "UP" then s.sel = (s.sel - 2) % n + 1
    elseif b == "DOWN" then s.sel = s.sel % n + 1
    elseif b == "A" then activate_menu(s.sel) end
  elseif s.kind == "list" then
    if b == "UP" then list_move(s, -1, s.rows, is_cocktail)
    elseif b == "DOWN" then list_move(s, 1, s.rows, is_cocktail)
    elseif b == "L" then for _ = 1, ROWS - 1 do list_move(s, -1, s.rows, is_cocktail) end
    elseif b == "R" then for _ = 1, ROWS - 1 do list_move(s, 1, s.rows, is_cocktail) end
    elseif b == "X" then letter_jump(s, 1)
    elseif b == "Y" then letter_jump(s, -1)
    elseif b == "A" then
      local r = s.rows[s.sel]
      if r and r.c then push(fiche(r.c))
      elseif r and r.fam then push(list_screen(r.label, all_rows(function(c) return has_any(c, r.fam[2]) end))) end
    elseif b == "B" then pop() end
  elseif s.kind == "bar" then
    local cat = CATS[s.cat]
    if s.col == 1 then
      if b == "UP" then s.cat = (s.cat - 2) % #CATS + 1; s.item, s.top = 1, 1
      elseif b == "DOWN" then s.cat = s.cat % #CATS + 1; s.item, s.top = 1, 1
      elseif b == "RIGHT" or b == "A" then s.col = 2
      elseif b == "B" then if dirty then save_bar() end; pop() end
    else
      local n = #cat.items
      local function fix() if s.item < s.top then s.top = s.item end; if s.item > s.top + ROWS - 1 then s.top = s.item - ROWS + 1 end end
      if b == "UP" then s.item = math.max(1, s.item - 1); fix()
      elseif b == "DOWN" then s.item = math.min(n, s.item + 1); fix()
      elseif b == "L" then s.item = math.max(1, s.item - (ROWS - 1)); fix()
      elseif b == "R" then s.item = math.min(n, s.item + (ROWS - 1)); fix()
      elseif b == "A" then
        local id = cat.items[s.item].id
        have[id] = (not have[id]) or nil
        dirty, dirty_t = true, 0
        bar_version = bar_version + 1
      elseif b == "LEFT" or b == "B" then s.col = 1; if dirty then save_bar() end end
    end
  elseif s.kind == "quiz" then
    if b == "B" then pop()
    elseif s.num > QUIZ_N then if b == "A" then scr = quiz_screen() end
    elseif s.answer then
      if b == "A" then if s.num == QUIZ_N then s.num = s.num + 1 else quiz_next(s) end
      elseif b == "X" then push(fiche(s.c)) end
    elseif b == "LEFT" or b == "RIGHT" then s.sel = (s.sel % 2 == 1) and s.sel + 1 or s.sel - 1
    elseif b == "UP" or b == "DOWN" then s.sel = (s.sel <= 2) and s.sel + 2 or s.sel - 2
    elseif b == "A" then s.answer = s.sel; if s.choices[s.sel] == s.c then s.score = s.score + 1 end end
  elseif s.kind == "fiche" then
    if b == "UP" then s.scroll = math.max(0, s.scroll - 27)
    elseif b == "DOWN" then s.scroll = math.min(s.maxscroll or 0, s.scroll + 27)
    elseif b == "L" then s.scroll = math.max(0, s.scroll - 135)
    elseif b == "R" then s.scroll = math.min(s.maxscroll or 0, s.scroll + 135)
    elseif b == "B" then pop() end
  end
end

function lutro.joystickpressed(j, u)
  local b = BTN[u]; if not b then return end
  held[b] = true
  if REPEAT[b] and not (scr and scr.kind == "quiz") then rep[b] = 0.35 end
  press(b)
end
function lutro.joystickreleased(j, u)
  local b = BTN[u]; if b then held[b] = nil; rep[b] = nil end
end

---------------------------------------------------------------------------- test automatique (qemu) : autotest.txt
-- Une ligne par appui : « <numéro d'image> <BOUTON> », ex. « 10 DOWN ». Sans ce fichier, rien ne se passe.
local script = {}
local function load_script()
  local s = readfile("autotest.txt")
  if not s then return end
  for f, b in s:gmatch("(%d+)%s+(%u+)") do script[#script + 1] = { tonumber(f), b } end
end

---------------------------------------------------------------------------- boucle
function lutro.load()
  local chars = readfile("fonts/chars.bin") or ""
  for i = 1, #chars do VALID[chars:byte(i)] = true end
  F.b28g = font("b28_gold"); F.b28w = font("b28_white")
  F.b20w = font("b20_white"); F.b20g = font("b20_gold"); F.b20d = font("b20_dark")
  F.r20w = font("r20_white"); F.r20g = font("r20_grey"); F.rd = font("r20_dark"); F.r20r = font("r20_red")
  F.r16w = font("r16_white"); F.r16g = font("r16_grey"); F.b16d = font("r16_dark")
  CATS = data("ingredients")
  for _, c in ipairs(CATS) do for _, it in ipairs(c.items) do ING[it.id] = it end end
  EQ = data("equivalences")
  COCKTAILS = sorted_by_name(data("cocktails"))
  for _, c in ipairs(COCKTAILS) do
    local src = c.source or ""
    c.ecole = (src:find("Socle") or src:find("Carnet") or src:find("Barmen de France")) and not src:find("sans l'alcool") and true
    local _, n = quiz_key(c)
    c.quiz = ((c.examen and c.examen ~= "L") or c.ecole or src:find("IBA")) and n >= 2 and n <= 7 and true
  end
  load_bar()
  math.randomseed(os.time())
  scr = menu_screen()
  load_script()
end

function lutro.update(dt)
  frame = frame + 1
  for _, st in ipairs(script) do if st[1] == frame then press(st[2]) end end
  for b, t in pairs(rep) do
    t = t - dt
    if t <= 0 then press(b); t = 0.07 end
    rep[b] = t
  end
  if dirty then dirty_t = dirty_t + dt; if dirty_t > 2 then save_bar() end end
end

function lutro.draw()
  G.setBackgroundColor(BG[1], BG[2], BG[3])
  G.clear()
  if not scr then return end
  if scr.kind == "menu" then draw_menu(scr)
  elseif scr.kind == "list" then draw_list(scr)
  elseif scr.kind == "bar" then draw_bar(scr)
  elseif scr.kind == "quiz" then draw_quiz(scr)
  elseif scr.kind == "fiche" then draw_fiche(scr) end
end
