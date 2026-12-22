-- Réglages : petite appli Lutro (640x360) de l'onglet « Réglages » de la console, tout à la manette.
--   Sortie du son : prise jack / écran (HDMI) / les deux
--   Résolution de l'écran : 1280x720 (conseillé) / 1920x1080 / 1024x768 / 1280x1024
--   Paramètres par défaut [720p / jack+HDMI]
-- L'appli n'applique rien elle-même : elle écrit la demande dans /storage/.config/reglages.request
-- (« son jack », « res 1920x1080p60 », « defaut ») ; reglages.sh (lancé au boot) l'applique :
-- redémarrage du menu pour le son, redémarrage de la console pour la résolution, avec retour automatique
-- à l'ancienne résolution si personne ne confirme à la manette (écran noir…).
-- Manette : croix haut/bas = choisir, A = valider, B = annuler / retour, Home = menu de la console.

local W, H = 640, 360
local BASE = ((debug and debug.getinfo and debug.getinfo(1, "S").source) or ""):match("^@(.*/)") or ""
local CONF = "/storage/.config/"

local function readfile(path)
  local f = io.open(path, "rb")
  if f then local s = f:read("*a"); f:close(); return s end
  return nil
end

---------------------------------------------------------------------------- texte (polices de l'appli Bar)
local VALID, SPECIAL = {}, { [0x153] = 0x80, [0x152] = 0x81, [0x2019] = 0x83, [0x2026] = 0x84, [0x2013] = 0x85,
  [0x2014] = 0x86, [0xA0] = 32 }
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
local function font(name) return G.newImageFont("fonts/" .. name .. ".png", readfile(BASE .. "fonts/chars.bin")) end
local function text(f, s, x, y) G.setFont(f); G.print(enc(s), math.floor(x), math.floor(y)) end
local function width(f, s) G.setFont(f); return f:getWidth(enc(s)) end
local function rtext(f, s, xr, y) text(f, s, xr - width(f, s), y) end
local function ctext(f, s, y) text(f, s, (W - width(f, s)) / 2, y) end
local function rect(r, g, b, x, y, w, h) G.setColor(r, g, b); G.rectangle("fill", x, y, w, h) end
local function wrap(f, s, maxw)
  local lines = {}
  for para in (s .. "\n"):gmatch("(.-)\n") do
    local cur = ""
    for word in para:gmatch("%S+") do
      local try = (cur == "") and word or (cur .. " " .. word)
      if cur ~= "" and width(f, try) > maxw then lines[#lines + 1] = cur; cur = word else cur = try end
    end
    lines[#lines + 1] = cur
  end
  return lines
end

---------------------------------------------------------------------------- état actuel
local function cur_son()
  local s = (readfile(CONF .. "son.mode") or ""):match("%a+")
  if s == "jack" or s == "hdmi" or s == "both" then return s end
  return "both"     -- son.sh : « les deux » quand rien n'est choisi
end
local function cur_res()
  return (readfile("/flash/uEnv.txt") or ""):match("disp%.screen0_output_mode=([%w:]+)") or "?"
end

local ROWS = {
  { head = "Sortie du son" },
  { t = "Prise jack (enceinte, casque)", req = "son jack", is = function() return cur_son() == "jack" end,
    msg = "Le son passera par la prise jack seulement. Le menu de la console va redémarrer (quelques secondes)." },
  { t = "Écran (HDMI)", req = "son hdmi", is = function() return cur_son() == "hdmi" end,
    msg = "Le son passera par l'écran (HDMI) seulement. Le menu de la console va redémarrer (quelques secondes)." },
  { t = "Les deux (jack + HDMI)", req = "son both", is = function() return cur_son() == "both" end,
    msg = "Le son passera par la prise jack ET par l'écran. Le menu de la console va redémarrer (quelques secondes)." },
  { head = "Résolution de l'écran" },
}
local RES = {
  { "1280x720p60", "1280 x 720 (720p, conseillé)" },
  { "1920x1080p60", "1920 x 1080 (1080p, plus lent)" },
  { "1024x768p60", "1024 x 768 (vieux moniteur 4/3)" },
  { "1280x1024p60", "1280 x 1024 (moniteur 5/4)" },
}
for _, r in ipairs(RES) do
  local mode, label = r[1], r[2]
  ROWS[#ROWS + 1] = { t = label, req = "res " .. mode, is = function() return cur_res() == mode end,
    msg = "La console va redémarrer en " .. label:match("^[%d x]+") .. ". Ensuite, appuie sur un bouton de la manette "
      .. "pour garder ce réglage. Si l'écran reste noir, ne touche à rien : au bout d'une minute environ, "
      .. "la console revient toute seule à l'ancienne résolution." }
end
ROWS[#ROWS + 1] = { head = "Remise à zéro" }
ROWS[#ROWS + 1] = { t = "Paramètres par défaut [720p / jack+HDMI]", req = "defaut",
  is = function() return cur_son() == "both" and cur_res() == "1280x720p60" end,
  msg = "Retour aux réglages d'origine : écran en 1280 x 720 et son par la prise jack + l'écran. "
    .. "La console va redémarrer." }

---------------------------------------------------------------------------- écrans
local scr = { kind = "list", sel = 2 }
local function selectable(i) return ROWS[i] and not ROWS[i].head end
local function move(d)
  local i = scr.sel
  repeat i = i + d until selectable(i) or i < 1 or i > #ROWS
  if selectable(i) then scr.sel = i end
end

local function send(req)
  local f = io.open(CONF .. "reglages.request.tmp", "wb")
  if not f then return false end
  f:write(req, "\n"); f:close()
  return os.rename(CONF .. "reglages.request.tmp", CONF .. "reglages.request")
end

local function header(title)
  rect(30, 35, 56, 0, 0, W, 44)
  rect(242, 193, 78, 0, 44, W, 2)
  text(F.b28g, title, 18, 4)
end
local function footer(hint)
  rect(30, 35, 56, 0, H - 24, W, 24)
  text(F.r16g, hint, 12, H - 23)
end

local function draw_list()
  header("Réglages")
  local y = 52
  for i, r in ipairs(ROWS) do
    if r.head then
      y = y + 3; text(F.b20g, r.head, 20, y); y = y + 24
    else
      local on = r.is()
      if i == scr.sel then rect(242, 193, 78, 30, y, 580, 23) end
      local fnt = (i == scr.sel) and F.b20d or F.r20w
      text(fnt, r.t, 44, y + 1)
      if on then rtext((i == scr.sel) and F.b16d or F.r16w, "actuel", 600, y + 4) end
      y = y + 23
    end
  end
  footer("Croix : choisir     A : valider     Home : menu de la console")
end

local function draw_confirm()
  local r = ROWS[scr.sel]
  header("Réglages")
  text(F.b20g, r.t, 30, 66)
  local y = 110
  for _, l in ipairs(wrap(F.r20w, r.msg, 580)) do text(F.r20w, l, 30, y); y = y + 26 end
  rect(242, 193, 78, 30, 290, 580, 30)
  ctext(F.b20d, "A : c'est parti      B : annuler", 293)
end

local function draw_done()
  header("Réglages")
  ctext(F.b28w, scr.ok and "C'est noté !" or "Oups, impossible d'enregistrer", 130)
  ctext(F.r20g, scr.ok and "Un instant, la console s'en occupe…" or "Réessaie, ou demande de l'aide.", 180)
end

---------------------------------------------------------------------------- manette
local BTN = { [0] = "B", [3] = "START", [4] = "UP", [5] = "DOWN", [8] = "A" }
local function press(b)
  if scr.kind == "list" then
    if b == "UP" then move(-1) elseif b == "DOWN" then move(1)
    elseif b == "A" or b == "START" then scr.kind = "confirm" end
  elseif scr.kind == "confirm" then
    if b == "B" then scr.kind = "list"
    elseif b == "A" then scr.ok = send(ROWS[scr.sel].req) and true or false; scr.kind = "done" end
  elseif scr.kind == "done" and not scr.ok and b == "B" then scr.kind = "list" end
end
function lutro.joystickpressed(j, u) local b = BTN[u]; if b then press(b) end end

-- test automatique (qemu) : autotest.txt, une ligne par appui « <numéro d'image> <BOUTON> »
local script, frame = {}, 0

function lutro.load()
  local chars = readfile(BASE .. "fonts/chars.bin") or ""
  for i = 1, #chars do VALID[chars:byte(i)] = true end
  F.b28g = font("b28_gold"); F.b28w = font("b28_white")
  F.b20w = font("b20_white"); F.b20g = font("b20_gold"); F.b20d = font("b20_dark")
  F.r20w = font("r20_white"); F.r20g = font("r20_grey")
  F.r16w = font("r16_white"); F.r16g = font("r16_grey"); F.b16d = font("r16_dark")
  local s = readfile(BASE .. "autotest.txt")
  if s then for f, b in s:gmatch("(%d+)%s+(%u+)") do script[#script + 1] = { tonumber(f), b } end end
  if s and s:match("CONF=(%S+)") then CONF = s:match("CONF=(%S+)") end
  for i, r in ipairs(ROWS) do if not r.head and r.is() then scr.sel = i; break end end
end

function lutro.update(dt)
  frame = frame + 1
  for _, st in ipairs(script) do if st[1] == frame then press(st[2]) end end
end

function lutro.draw()
  G.setBackgroundColor(18, 22, 36)
  G.clear()
  if scr.kind == "list" then draw_list() elseif scr.kind == "confirm" then draw_confirm() else draw_done() end
end
