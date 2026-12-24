-- ZENITH CLASH menus. Loaded by system.def ([Files] module). Every screen is drawn here, 1280x720 units.
local ART = assert(loadFile('data/zenith/art.lua'))()
local Z = {F = 0, cur = 'title', mi = 0, si = 0, ti = 1, ci = 0, sg = 0, n = 1, picks = {}, act = {}, vis = 0, busy = false}
ZENITH = Z
Z.art = ART.art
local DIR = 'data/zenith/'
local floor, min, max, abs, sin, rnd = math.floor, math.min, math.max, math.abs, math.sin, math.random
local W, RED, BLUE, GOLD, GREY, INK = {255, 255, 255}, {227, 19, 76}, {52, 67, 234}, {255, 210, 31}, {170, 165, 179}, {11, 10, 16}
Z.C = {W = W, RED = RED, BLUE = BLUE, GOLD = GOLD, GREY = GREY, INK = INK}
local PINK = {255, 95, 134}
local FT = ART.fighters
local function any() local r; for _ = 1, 300 do r = rnd(0, #FT - 1); if Z.REF[r] then break end end return r end -- a random fighter that is really there
Z.any = any
Z.FT = FT
-- guests: fighters of select.def without pixel art here. They come after the others and show their own portraits (sprites 9000,0 and 9000,1)
do
	local own, dummy = {}, tostring(gameOption('Config.TrainingChar') or ''):lower()
	for _, f in ipairs(FT) do own[f.id:lower()] = true end
	for _, c in ipairs(main.t_selChars) do
		local p = type(c) == 'table' and type(c.char) == 'string' and c.char:lower() or ''
		local ref = type(c) == 'table' and c.char_ref
		if ref and p ~= '' and p ~= 'randomselect' and p ~= dummy and not p:find('addon_zc_crowd', 1, true) and not own[p:match('addon_([%w_%-]+)') or ''] and (c.hidden or 0) < 2 then
			local ok, d = pcall(start.f_getCharData, ref)
			local n = ok and type(d) == 'table' and d.name or c.name or p:match('([^/]+)%.def$') or p
			FT[#FT + 1] = {id = 'guest_' .. p:gsub('[^%w]', '_'), name = n ~= '' and n or p, series = 'Guests', noevo = 1, sh = 100, pz = 1, i = {60}, p = {1}, iw = 40, pw = 40, pax = 20, fs = 48, by = type(c.author) == 'string' and c.author or '', tall = 224, guest = ref}
		end
	end
end
local function wrap(v, n) return v % n end
local function clamp(v, a, b) return max(a, min(b, v)) end
local function ease(t) t = clamp(t, 0, 1); return 1 - (1 - t) ^ 4 end
Z.wrap, Z.clamp, Z.ease = wrap, clamp, ease

----------------------------------------------------------------- pictures
local GRP, ANI = {}, {}
local function need(g)
	if not GRP[g] then GRP[g] = sffNew(DIR .. g .. '.sff'); ANI[g] = {} end
	return GRP[g]
end
-- keep only what the next screen uses, so the phone's memory stays free for the fighters
local function only(...)
	local k = {core = true, fighters = true}
	for _, g in ipairs({...}) do k[g] = true end
	if Z.inFight then k.hud, k.pause = true, true end
	local freed
	for g in pairs(GRP) do if not k[g] then GRP[g] = nil; ANI[g] = nil; freed = true end end
	if freed then collectgarbage() end
	for g in pairs(k) do need(g) end
end
Z.group, Z.only, Z.need = need, only, 0
local FXT = {
	shadow = {{40, 40, 130}, {150, 140, 210}},
	blue = {{256, 256, 256}, {34, 44, 150}}, white = {{256, 256, 256}, {256, 256, 256}}, gold = {{256, 256, 256}, {190, 156, 24}},
	red = {{256, 256, 256}, {150, 14, 52}}, d60 = {{0, 0, 0}, {156, 156, 156}}, d42 = {{0, 0, 0}, {108, 108, 108}}, d50 = {{0, 0, 0}, {128, 128, 128}}}
local function anim(g, a, b, al, fx)
	need(g)
	local aq = floor(clamp(al or 1, 0, 1) * 32 + .5)
	local key = (a * 1000 + b) * 40 + aq
	if fx then key = key .. (type(fx) == 'table' and table.concat(fx, '.') or fx) end
	local an = ANI[g][key]
	if not an then
		local s = a .. ',' .. b .. ', 0,0, -1'
		if aq < 32 then s = s .. ', , AS' .. aq * 8 .. 'D' .. 256 - aq * 8 end
		an = animNew(GRP[g], s)
		animSetLocalcoord(an, 1280, 720)
		if fx then
			local t = FXT[fx]
			if t then animSetPalFX(an, {time = -1, add = t[1], mul = t[2]})
			else animSetPalFX(an, {time = -1, add = {0, 0, 0}, mul = {fx[1] * 256 / 255, fx[2] * 256 / 255, fx[3] * 256 / 255}}) end
		end
		animUpdate(an, true)
		ANI[g][key] = an
	end
	return an, aq
end
local FULL = {-200, -200, 1480, 920}
-- captured piece, at its own place plus dx,dy. o: a alpha, s scale about its centre, sx, sy, r degrees clockwise about px,py, fx, w window
local function D(name, dx, dy, o)
	local t = ART.art[name]
	if not t then error('zenith: no picture ' .. name) end
	local a, sx, sy, fx, w = 1, 1, 1
	if o then a, fx, w = o.a or 1, o.fx, o.w; sx = (o.s or 1) * (o.sx or 1); sy = (o.s or 1) * (o.sy or 1) end
	if a <= .015 then return end
	local an = anim(t[1], 0, t[2], a, fx)
	local x, y = t[3] + (dx or 0), t[4] + (dy or 0)
	if sx ~= 1 or sy ~= 1 then x = x + t[5] / t[7] * (1 - sx) / 2; y = y + t[6] / t[7] * (1 - sy) / 2 end
	if o and o.r then
		local c, s = math.cos(math.rad(o.r)), math.sin(math.rad(o.r))
		local ux, uy = x - o.px, y - o.py
		x, y = o.px + ux * c - uy * s, o.py + ux * s + uy * c
		animSetAngle(an, -o.r)
	else animSetAngle(an, 0) end
	w = w or FULL
	animSetWindow(an, w[1], w[2], w[3], w[4])
	animSetScale(an, sx / t[7], sy / t[7])
	animSetPos(an, x, y)
	animDraw(an)
end
-- flat colour box, k = how far the top leans right per unit of height
local function B(x, y, w, h, c, a, k, win)
	if w <= 0 or h <= 0 then return end
	local t = ART.art.white
	local an = anim('core', 0, t[2], a, c)
	k = k or 0
	animSetXShear(an, k)
	win = win or FULL
	animSetWindow(an, win[1], win[2], win[3], win[4])
	animSetScale(an, w / 8, h / 8)
	animSetPos(an, x + k * h, y)
	animDraw(an)
end
-- a box with an outline
local function BO(x, y, w, h, c, o, t, k, a)
	k = k or 0
	B(x, y, w, h, o, a, k); B(x + t, y + t, w - 2 * t, h - 2 * t, c, a, k)
end
Z.D, Z.B, Z.BO, Z.anim = D, B, BO, anim

----------------------------------------------------------------- words
local FN = {}
for _, h in ipairs({28, 52, 110}) do
	local t = textImgNew()
	textImgSetLocalcoord(t, 1280, 720)
	textImgSetFont(t, fontNew(DIR .. 'zenith.def', h))
	FN[h] = t
end
local PLAIN = textImgNew()
textImgSetLocalcoord(PLAIN, 1280, 720)
textImgSetFont(PLAIN, fontNew(DIR .. 'zplain.def', 28))
local function fsize(s) return s <= 19 and 28 or s <= 35 and 52 or 110 end
local function TW(str, s) local h = fsize(s); return textImgGetTextWidth(FN[h], str) * s / h end
-- y is the line the letters stand on. al: 1 left, 0 middle, -1 right
local function T(str, x, y, s, c, al, a, win, plain)
	str = tostring(str)
	if str == '' then return end
	local h = plain and 28 or fsize(s)
	local t = plain and PLAIN or FN[h]
	c = c or W
	win = win or FULL
	textImgSetText(t, str)
	textImgSetAlign(t, al or 1)
	textImgSetScale(t, s / h, s / h)
	textImgSetColor(t, c[1], c[2], c[3], floor((a or 1) * 255))
	textImgSetWindow(t, win[1], win[2], win[3], win[4])
	textImgSetPos(t, x, y)
	textImgDraw(t)
end
local function TS(str, x, y, s, c, al, sh, d) T(str, x + (d or 2), y + (d or 2), s, sh or INK, al); T(str, x, y, s, c, al) end
local function crumb(l, x, y, right, wh)
	local w = 0
	for i, v in ipairs(l) do w = w + TW(v, 13) + (i < #l and 20 or 0) end
	if right then x = x - w end
	for i, v in ipairs(l) do
		T(v, x, y + 11, 13, wh and W or i == #l and RED or GREY)
		x = x + TW(v, 13)
		if i < #l then T('>', x + 5, y + 11, 13, wh and W or {109, 102, 118}); x = x + 20 end
	end
end
Z.T, Z.TS, Z.TW, Z.crumb = T, TS, TW, crumb

----------------------------------------------------------------- fighters
-- one still or moving fighter. k is the number in FT (from 0)
local function frameOf(t, e, loop)
	local tot = 0
	for _, v in ipairs(t) do tot = tot + v end
	if loop then e = e % tot elseif e >= tot then return nil, e - tot end
	for i, v in ipairs(t) do e = e - v; if e < 0 then return i - 1 end end
	return #t - 1
end
local GA = {}
local function guest(f, n) -- one portrait of a guest and its size. If it has none: nothing is drawn
	local key = f.guest .. '.' .. n
	if GA[key] == nil then
		local a = animGetPreloadedCharData(f.guest, 9000, n)
		if not a and n == 1 then a = animGetPreloadedCharData(f.guest, 9000, 0) end
		local s = a and animGetSpriteInfo(a)
		GA[key] = s and s.Size and s.Size[1] > 0 and {a, s.Size[1], s.Size[2], s.Offset[1], s.Offset[2]} or false
		if a then animSetLocalcoord(a, 1280, 720) end
	end
	return GA[key]
end
local function P(id, k, cx, fl, mh, o)
	o = o or {}
	local f = FT[k + 1]
	if f.guest then
		local g = guest(f, 1)
		if g then
			local z, w, d = min(mh / g[3], mh * 1.1 / g[2]), o.w or {-200, -200, 1480, 920}, o.flip and -1 or 1
			animSetFacing(g[1], d); animSetWindow(g[1], w[1], w[2], w[3], w[4]); animSetScale(g[1], z, z)
			animSetPos(g[1], cx - d * (g[2] / 2 - g[4]) * z, fl - (g[3] - g[5]) * z); animDraw(g[1])
		end
		return 1, 0, false
	end
	local s = Z.act[id]
	local key = k .. (o.pose and 'p' or 'i') .. (o.key or '')
	if not s or s.key ~= key then s = {key = key, t0 = Z.F}; Z.act[id] = s end
	local e = o.hold and 0 or Z.F - s.t0
	local pose, fr, rest = o.pose, 0, nil
	if pose then
		fr, rest = frameOf(f.p, e, o.loop)
		if not fr then pose = false; fr = frameOf(f.i, rest, true) end
	else fr = frameOf(f.i, e, true) end
	if o.hold then fr = 0 end
	local z = o.z or min(o.top or 11, mh / f.sh)
	if pose then z = z * f.pz end
	local dx, fx, t = 0, o.fx, Z.F - s.t0
	if o.pop then
		dx = (o.pop == 1 and 120 or -110) * (1 - ease(t / 16))
		if t < 9 then fx = 'blue' elseif t < 14 then fx = 'white' end
	end
	if k == 1000 then k, fx = 45, 'shadow' end
	local function one(ox, x)
		local an = anim('fighters', k * 2 + (pose and 1 or 0), fr, o.a, x)
		animSetFacing(an, o.flip and -1 or 1)
		local w = o.w or FULL
		animSetWindow(an, w[1], w[2], w[3], w[4])
		animSetScale(an, z, z)
		animSetPos(an, cx + dx + ox, fl)
		animDraw(an)
	end
	if o.edge then one(5, 'gold') end
	one(0, fx)
	return z, fr, pose
end
local function face(k, x, y, s, flip, fx, win, a)
	if k == 1000 then k, fx = 45, 'shadow' end
	if FT[k + 1].guest then
		local g = guest(FT[k + 1], 0)
		if g then
			local z, d = s * .84 / max(g[2], g[3]), flip and -1 or 1
			win = win or FULL
			animSetFacing(g[1], d); animSetWindow(g[1], max(win[1], x), max(win[2], y), min(win[3], x + s), min(win[4], y + s)); animSetScale(g[1], z, z)
			animSetPos(g[1], x + s / 2 - d * (g[2] / 2 - g[4]) * z, y + s * .88 - (g[3] - g[5]) * z); animDraw(g[1])
		end
		return
	end
	local an = anim('fighters', 1000, k, a, fx)
	animSetFacing(an, flip and -1 or 1)
	win = win or FULL
	animSetWindow(an, win[1], win[2], win[3], win[4])
	animSetScale(an, s / FT[k + 1].fs, s / FT[k + 1].fs)
	animSetPos(an, flip and x + s or x, y)
	animDraw(an)
end
Z.P, Z.face = P, face

----------------------------------------------------------------- sound
local SN = {}
for i, k in ipairs({'move', 'ok', 'back', 'start', 'whoosh', 'dots', 'pick', 'ready', 'vs', 'round', 'fight', 'swing', 'hit', 'beam', 'sup', 'evo', 'tag', 'slide', 'low', 'ko', 'win', 'cup', 'pause', 'resume'}) do SN[k] = i - 1 end
Z.snd = sndNew(DIR .. 'zenith.snd')
-- the engine halves every effect under the music, so menu sounds are asked for at double strength
local function sfx(n) sndPlay(Z.snd, 0, SN[n], 200) end
for i, k in ipairs({'r1', 'r2', 'r3', 'rf', 'fight', 'time', 'tie', 'win', 'winner', 'lose', 'perfect', 'over', 'pick', 'ready', 'prep', 'arcade', 'battle', 'cup', 'surv', 'death', 'ko', 'dko'}) do SN['v_' .. k] = i + 23 end
local said
SN.soul = 46; SN.soul2 = 47; SN.full = 48; SN.kosup = 49; SN.beat = 50; SN.dodge = 51; SN.burst = 52
Z.voices = true -- recorded by a voice actor (Kenney, CC0), see VOICE-LICENSE.txt
local function say(k) -- announcer, one line at a time
	if not Z.voices then return end
	if said then sndStop(Z.snd, 0, said) end
	said = SN['v_' .. k]
	sndPlay(Z.snd, 0, said, 200)
end
Z.say = say
local TR = {{'menu', 'RISING ZENITH', 181, '0:21', 'Menus'}, {'select', 'CHOOSE YOUR SIDE', 181, '0:21', 'Fighter and stage select'}, {'battle', 'POINT OF IMPACT', 181, '0:21', 'Fights'}, {'win', 'LAST ONE STANDING', 91, '0:21', 'Results'}}
Z.TR = TR
-- anime themes for the fight music MIX: series -> tracks, and how loud each is asked for so they all sound level
local UN = {Bleach = {'bleach', 'bleach2'}, ['Demon Slayer'] = {'demonslayer'}, ['Dragon Ball'] = {'dragonball'}, Fate = {'fate'}, ['Hunter x Hunter'] = {'hxh'}, ['Jujutsu Kaisen'] = {'jjk'}, ["JoJo's Bizarre Adventure"] = {'jojo'}, Naruto = {'naruto'}, ['Devil May Cry'] = {'vergil'}}
local UV = {un_bleach = 66, un_bleach2 = 60, un_demonslayer = 61, un_fate = 72, un_hxh = 81, un_jjk = 66, un_jojo = 87, un_naruto = 94}
Z.UN = UN
local function song(id)
	id = Z.force or id
	if Z.track == id then return end
	Z.track = id
	Z.trackAt = Z.F
	local un = id:sub(1, 3) == 'un_'
	playBgm({bgm = un and 'sound/' .. id .. '.mp3' or DIR .. id .. '.ogg', loop = 1, volume = UV[id] or (id == 'menu' or id == 'select') and 80 or 100, interrupt = true})
end
Z.sfx, Z.song = sfx, song

----------------------------------------------------------------- saved choices (profile, cup, hall of fame, fight display)
local SAVE = 'save/zenith.txt'
Z.set = {prof = 57, cutin = 1, marks = 1, rate = 1, fps = 0, fmusic = 2, soul = 1, close = 1, stq = 2, cine = 1, cool = 1, mver = 0, mdone = 0, c30 = 0, c60 = 0, c100 = 0}
Z.hall = {}
local function save()
	local t = {}
	for k, v in pairs(Z.set) do t[#t + 1] = k .. '=' .. v end
	local h = {}
	for _, k in ipairs(Z.hall) do h[#h + 1] = FT[k + 1].id end
	t[#t + 1] = 'hall=' .. table.concat(h, ',')
	if Z.cup and not Z.cup.done then
		local r = {}
		for _, l in ipairs(Z.cup.t) do r[#r + 1] = table.concat(l, ',') end
		t[#t + 1] = 'cup=' .. Z.cup.me .. ';' .. Z.cup.r .. ';' .. table.concat(r, '/')
	end
	pcall(main.f_fileWrite, SAVE, table.concat(t, '\n') .. '\n')
end
Z.save = save
local function load()
	local ok, s = pcall(main.f_fileRead, SAVE, 'r', true)
	if not ok or not s then return end
	local byId = {}
	for i, f in ipairs(FT) do byId[f.id] = i - 1 end
	for k, v in s:gmatch('([%w]+)=([^\n]*)') do
		v = v:gsub('\r', '')
		if Z.set[k] then Z.set[k] = tonumber(v) or Z.set[k]
		elseif k == 'hall' then for id in v:gmatch('[^,]+') do if byId[id] then table.insert(Z.hall, byId[id]) end end
		elseif k == 'cup' then
			local me, r, t = v:match('^(%d+);(%d+);(.+)$')
			if me then
				local c = {me = tonumber(me), r = tonumber(r), t = {}}
				for l in t:gmatch('[^/]+') do local q = {}; for d in l:gmatch('%d+') do q[#q + 1] = tonumber(d) end; c.t[#c.t + 1] = q end
				if #c.t == c.r + 1 and FT[c.me + 1] then Z.cup = c end
			end
		end
	end
	if not FT[Z.set.prof + 1] then Z.set.prof = 0 end
end
load()
if Z.set.mver == 0 then Z.set.fmusic, Z.set.mver = 2, 1 end -- 12-24: stage music and anime themes are the normal choice now

----------------------------------------------------------------- modes: name, face, icon, choices {name, fighter, size}, layout
-- size: fighters a side, T = ask on the team screen, R = random fighters, C K H = tournament
local M = {
	{'ARCADE', 57, 0, {{'SOLO RUN', 57, 1, 'arcade'}, {'TEAM RUN', 2, 'T', 'teamarcade'}, {'TIME ATTACK', 55, 1, 'timeattack'}}, 0},
	{'TAG 2V2', 4, 1, {{'TAG BATTLE', 4, 2, 'freebattle'}, {'TAG ARCADE', 3, 2, 'teamarcade'}}, 1},
	{'VERSUS', 36, 2, {{'1 VS 1', 36, 1, 'freebattle'}, {'TEAM BATTLE', 0, 'T', 'freebattle'}, {'QUICK MATCH', 26, 'R', 'freebattle'}, {'2 PLAYERS', 33, 1, 'versus'}}, 1},
	{'TOURNAMENT', 24, 3, {{'NEW CUP', 24, 'C', 'freebattle'}, {'CONTINUE', 24, 'K', 'freebattle'}, {'HALL OF FAME', 24, 'H'}}, 3},
	{'TRAINING', 5, 4, {{'FREE TRAINING', 5, 1, 'training'}, {'TAG TRAINING', 4, 2, 'training'}}, 2},
	{'WATCH', 39, 5, {{'CPU MATCH', 39, 1, 'watch'}, {'CPU TAG', 8, 2, 'watch'}, {'SURPRISE ME', 42, 'R', 'watch'}}, 2},
	{'SURVIVAL', 11, 6, {{'SOLO SURVIVAL', 11, 1, 'survival'}, {'TAG SURVIVAL', 41, 2, 'survival'}}, 0},
	{'MISSIONS', 12, 10, x = true}, {'CROWD BATTLE', 45, 11, x = true}, -- their own screens: zmission.lua
	{'WIKI', 54, 8}, {'SETTINGS', 42, 9}, {'UPDATE', 4, 12, x = true}} -- UPDATE: zupdate.lua
local MA = {[0] = 0, 1, 2, 3, 4, 5, 6, 9, 10, 7, 8, 11} -- which menu pictures belong to each entry
Z.M = M
local LN = #M
local TM = {{'SINGLE', 1, 0}, {'TAG', 2, 3}, {'SIMUL', 2, 1}, {'TURNS', 3, 2}} -- name, size, engine team mode
Z.TM = TM
local function MO() return M[Z.mi % LN + 1] end
local function MC() local m = MO(); if m.x then return Z.xc or {m[1], m[2], 1, 'freebattle'} end; return m[4] and m[4][Z.si + 1] or {m[1], 0, 1} end
Z.MO, Z.MC = MO, MC
local ST = ART.stages
Z.STNAMES, Z.STBY = ST, ART.stby
Z.STREF = {}
for i, d in ipairs(ART.stfiles) do Z.STREF[i] = start.f_getStageRef('stages/' .. d .. '.def') end
-- STAGE QUALITY: 0 Low (still pictures), 1 Medium (nothing in front of the fighters), 2 High. The lighter copies are added only when first used.
function Z.stageRef(i)
	local n = Z.set.stq
	if Z.set.cool == 1 and (Z.cool or 0) >= 2 then n = max(0, n - 1) end -- auto cooling: the last fight ended slow or hot
	local q = ({[0] = '_l', '_m'})[n]
	local f = q and ART.stfiles[i] and 'stages/' .. ART.stfiles[i] .. q .. '.def'
	return f and main.f_fileExists(f) and start.f_getStageRef(f) or Z.STREF[i]
end
-- the crowd is number 1000: not in the list of fighters, but every screen can ask for its name
local CROWD = setmetatable({name = 'SHADOW ARMY', series = 'CROWD BATTLE', noevo = 1}, {__index = FT[46]})
setmetatable(FT, {__index = function(_, k) if k == 1001 then return CROWD end end})
-- which entry of select.def each fighter is
Z.REF, Z.IDX = {}, {}
do
	local byId = {}
	for i, f in ipairs(FT) do byId[f.id:lower()] = i - 1 end
	for ref, c in pairs(main.t_selChars) do
		if type(c) == 'table' and c.char and c.char:lower():find('addon_zc_crowd', 1, true) and c.char_ref then Z.REF[1000] = c.char_ref; Z.IDX[c.char_ref] = 1000 end
		local id = type(c) == 'table' and c.char and c.char:lower():match('addon_([%w_%-]+)')
		local r = type(c) == 'table' and c.char_ref or nil
		if id and byId[id] and r then Z.REF[byId[id]] = r; Z.IDX[r] = byId[id] end
	end
	for i, f in ipairs(FT) do if f.guest then Z.REF[i - 1] = f.guest; Z.IDX[f.guest] = i - 1 end end
end

----------------------------------------------------------------- moving between screens
local DR, KEYS, ENTER, FROM = {}, {}, {}, nil
Z.DR, Z.KEYS, Z.ENTER = DR, KEYS, ENTER
local todo = {}
local function after(n, f) todo[#todo + 1] = {Z.F + n, f} end
Z.after = after
local WI = {['MAIN MENU'] = 0, ARCADE = 1, ['TAG 2V2'] = 2, VERSUS = 3, TOURNAMENT = 4, TRAINING = 5, WATCH = 6, SURVIVAL = 7, GUIDE = 8, SETTINGS = 9, MISSIONS = 22, ['CROWD BATTLE'] = 23, UPDATE = 24, WIKI = 17, ['YOU WIN'] = 18, ['YOU LOSE'] = 19, ['GAME OVER'] = 20, ['FLAWLESS VICTORY'] = 21, ['TEAM MODE'] = 10, ['CHOOSE STAGE'] = 11, ['THE DRAW'] = 12, ['SEMI-FINALS'] = 13, ['THE FINAL'] = 14, WINNER = 15, CHAMPION = 16}
local KI = {menu = 1, cards = 2, team = 3, stage = 4, config = 0, guide = 0, wiki = 0, cup = 5, win = 6, select = 7}
local LB = {menu = 'RETURNING', cards = 'SWITCHING', win = 'COUNTING UP'}
local SONG = {intro = 'battle', select = 'select', stage = 'select', cup = 'select', vs = 'battle', fight = 'battle', pause = 'battle', win = 'win'}
local TITLE = {menu = 'MAIN MENU', missions = 'MISSIONS', crowd = 'CROWD BATTLE', update = 'UPDATE', config = 'SETTINGS', pause = 'PAUSE', team = 'TEAM MODE', stage = 'STAGE', select = 'FIGHTERS'}
local GROUPS = {title = {'title'}, menu = {'menu'}, missions = {}, crowd = {}, update = {}, team = {'team'}, select = {'sel'}, stage = {'stage'}, vs = {'vs', 'sel'}, win = {'win', 'cup'}, cup = {'cup'}, config = {'cfg'}, guide = {'guide', 'cfg'}, pause = {'pause'}, wiki = {'wiki'}, wikix = {'wiki'}, about = {'wiki'}, credits = {'wiki', 'stage'}, chars = {'wiki'}, roster = {'wiki', 'stage'}}
local function show(s)
	Z.cur = s
	Z.t0 = Z.F
	if s == 'cards' then
		local ly = MO()[5]
		only('dc', 'd' .. Z.mi % LN, ly > 0 and 'p' .. ly or 'dc')
	elseif GROUPS[s] then only(unpack(GROUPS[s])) end
	if not Z.inFight then
		if s ~= 'config' then Z.force = nil end
		song(SONG[s] or 'menu')
	end
	if ENTER[s] then ENTER[s]() end
end
Z.show = show
local function go(s, word, icon, fn)
	if Z.busy then return end
	Z.busy = true
	sfx('whoosh')
	Z.wipe = {t0 = Z.F, s = s, word = word, icon = icon or MO()[3], from = FROM or TITLE[Z.cur] or MO()[1], fn = fn}
	FROM = nil
end
local function dots(s, fn)
	if Z.busy then return end
	Z.busy = true
	sfx('dots')
	Z.dots = {t0 = Z.F, s = s, fn = fn}
end
Z.go, Z.dotsTo = go, dots
local function wf(p) if p < .18 then return 0 elseif p < .26 then return (p - .18) / .08 elseif p < .72 then return 1 elseif p < .8 then return 1 - (p - .72) / .08 end return 0 end
local function drawWipe()
	local w = Z.wipe
	local e = Z.F - w.t0
	if e == 26 or (e > 26 and not w.done) then
		w.done = true
		if type(w.s) == 'function' then w.s() else show(w.s) end
		w.t0 = Z.F - 26 -- a slow load must not cut the banner short
		e = 26
	end
	local p = e / 69
	if p >= 1 then Z.wipe = nil; Z.busy = false; if w.fn then w.fn() end return end
	-- black
	local l, r = -520, 1600
	if p < .28 then r = 1600 * p / .28 elseif p > .68 then l = 1600 * (p - .68) / .32 end
	B(l - 256, 0, r - l, 720, INK, 1, 256 / 720)
	local n = WI[w.word]
	local q = wf(p)
	if n then for i = 0, 5 do D('b_g' .. n, i % 2 == 1 and -160 or 0, (i - 1) * 132 - 60, {a = q}) end end
	-- band, slides in along its own slope
	local bx
	if p < .28 then bx = -1.15 * (1 - ease(p / .28)) elseif p < .7 then bx = 0 else bx = 1.15 * ((p - .7) / .3) ^ 1.6 end
	bx = bx * 1500
	D('b_band', bx, -bx * .0875)
	D('b_brk', 0, 0, {a = q})
	D('b_ki' .. (KI[w.s] or 0), 0, 0, {a = q})
	T(w.from .. ' > ' .. w.word, 62, 68, 14, {201, 196, 210}, 1, q)
	local tx, ty, ta = 0, 0, 1
	if p < .3 then local k = ease(p / .3); tx = -1200 * (1 - k); ta = min(1, p / .15)
	elseif p < .7 then tx = 40 * (p - .3) / .4; ty = -6 * (p - .3) / .4
	else local k = ((p - .7) / .3) ^ 1.6; tx = 40 + 1360 * k; ty = -6 - 194 * k; ta = 1 - k end
	D('b_ic' .. ({[0] = 9, 0, 1, 2, 3, 4, 5, 6, 7, 8, 10, 11, 12})[w.icon], tx, ty, {a = ta})
	if n then D('b_w' .. n, tx, ty, {a = ta}) else T(w.word, 120 + tx, 400 + ty, min(118, 1050 / #w.word), W, 1, ta) end
	for i = 0, 9 do D(((Z.F + i * 7) % 22) < 11 and 'b_chev1' or 'b_chev2', i * 28.1, -i * 2.46, {a = q}) end
	T(LB[w.s] or 'OPENING', 1220, 644, 14, W, -1, q)
	for i = 0, 11 do B(1018 + i * 17, 650, 13, 14, e > 13 + i * 3 and (i > 9 and RED or W) or {58, 53, 65}, q, .249) end
end
local function drawDots()
	local w = Z.dots
	local e = Z.F - w.t0
	if e == 25 or (e > 25 and not w.done) then
		w.done = true
		if type(w.s) == 'function' then w.s() else show(w.s) end
		w.t0 = Z.F - 25
		e = 25
	end
	local p = e / 52
	if p >= 1 then Z.dots = nil; Z.busy = false; if w.fn then w.fn() end return end
	local function edge(t) return -60 + 2300 * t end -- x of the slanted edge at the top, leans 768 over the height
	local l, r = -2000, 3000
	if p < .44 then r = edge(p / .44) - 40 elseif p > .54 then l = edge((p - .54) / .46) end
	for i = 0, 23 do
		local y = i * 30
		local o = (y + 15) / 720 * 768
		local x1, x2 = max(0, l - o), min(1280, r - o)
		if x2 > x1 then D('b_tiles', 0, 0, {w = {x1, y, x2, y + 30}}) end
	end
	local bl, br
	if p > .22 and p < .48 then bl, br = -900, edge((p - .22) / .26) elseif p >= .48 and p <= .5 then bl, br = -900, 2300 elseif p > .5 and p < .76 then bl, br = edge((p - .5) / .26), 2300 end
	if bl then B(bl - 768, 0, br - bl, 720, INK, 1, 768 / 720) end
end
function Z.transition()
	if Z.wipe then drawWipe() elseif Z.dots then drawDots() end
	if Z.note and Z.F - Z.note[2] < 108 then
		local e = Z.F - Z.note[2]
		local a = e < 13 and e / 13 or e > 86 and 1 - (e - 86) / 22 or 1
		local w = TW(Z.note[1], 22) + 68
		BO(640 - w / 2, 70 - (e < 13 and 40 * (1 - e / 13) or 0), w, 54, W, BLUE, 4, 0, a)
		if a > .5 then T(Z.note[1], 640, 105, 22, INK, 0) end
	end
end

----------------------------------------------------------------- buttons
local KEYSET = {U = 'U', D = 'D', L = {'L', 'LS_X-'}, R = {'R', 'LS_X+'}, ok = {'a', 's'}, back = {'b', 'm'}, lb = 'd', rb = 's', any = {'a', 'b', 'c', 'x', 'y', 'z', 's', 'd', 'w'}, a = 'a'}
function Z.keys()
	local k = {}
	-- the engine answers a button only once a frame, so ask for each one once and share the answer between the names
	local hit = {}
	for _, v in pairs(KEYSET) do for _, b in ipairs(type(v) == 'table' and v or {v}) do if hit[b] == nil then hit[b] = getInput(-1, b) end end end
	for n, v in pairs(KEYSET) do
		k[n] = false
		for _, b in ipairs(type(v) == 'table' and v or {v}) do k[n] = k[n] or hit[b] end
	end
	if esc() then k.back = true; esc(false) end
	k.v = (k.D or k.R) and 1 or (k.U or k.L) and -1 or 0
	return k
end
-- tells the phone which touch buttons to show: 1 a menu (movement, A and B), 0 a fight, 2 a tag fight (TAG as well)
function Z.pad(n) if padMode and Z.padN ~= n then Z.padN = n; padMode(n) end end
function Z.frame(keysOn)
	Z.pad(1)
	Z.F = Z.F + 1
	local i = 1
	while i <= #todo do
		if Z.F >= todo[i][1] then local f = table.remove(todo, i)[2]; f() else i = i + 1 end
	end
	if keysOn and not Z.busy and not Z.out and KEYS[Z.cur] then KEYS[Z.cur](Z.keys()) elseif keysOn then Z.keys() end
	DR[Z.cur](Z.F - (Z.t0 or 0))
	Z.transition()
end
function Z.run()
	Z.out = nil
	while not Z.out do
		clearColor(0, 0, 0)
		Z.frame(true)
		refresh()
		if shutdown() then os.exit() end
	end
	return Z.out
end
local function desc(name, e, y) -- text boxes open from the left
	local p = floor(clamp(e / 22, 0, 1) * 14) / 14
	local t = ART.art[name]
	D(name, 0, 0, {w = {t[3], 0, t[3] + t[5] / t[7] * (.25 + .75 * p), 720}})
end
Z.desc = desc

----------------------------------------------------------------- title
DR.title = function(e)
	D('t_bg')
	D('t_fl' .. floor(Z.F / 12) % 8)
	D('t_bars')
	local k = ease(e / 20)
	D('t_logo', 0, -30 * (1 - k), {a = min(1, e / 12)})
	D('t_press', 0, 0, {a = Z.F % 84 < 42 and 1 or .35})
	D('t_sub')
end
local function spin()
	Z.busy = true
	local to = Z.mi
	local at = 0
	for i = 6, 0, -1 do
		after(at + 1, function() Z.mi = to - i; Z.quiet = i > 0; Z.mt = Z.F; sfx('move'); if i == 0 then Z.busy = false end end)
		at = at + (i > 3 and 3 or i > 1 and 5 or 7)
	end
end
KEYS.title = function(k) if k.any then sfx('start'); dots('menu', spin) end end
function Z.home() if Z.cup and Z.cup.done then Z.cup = nil end; Z.need = 0; Z.xc = nil; go('menu', 'MAIN MENU', 0, spin) end

----------------------------------------------------------------- main menu
ENTER.menu = function() Z.mt = Z.F; Z.vis = Z.mi end
DR.menu = function()
	local i, e = Z.mi % LN, Z.F - Z.mt
	Z.vis = Z.vis + (Z.mi - Z.vis) * .28
	if abs(Z.mi - Z.vis) < .004 then Z.vis = Z.mi end
	D('m_bg')
	D('m_red')
	D('m_ghost' .. MA[i])
	if not Z.quiet then
		local m = M[i + 1]
		if i == 1 then P('mbig2', 3, 880, 725, 520, {pop = 1, top = 9.5, fx = 'd60', key = Z.mt}); P('mbig', m[2], 1080, 735, 600, {pop = 1, top = 10.5, pose = true, key = Z.mt})
		else P('mbig', m[2], 1010, 745, 620, {pop = 1, top = 11.5, pose = true, key = Z.mt}) end
	end
	D('m_logo')
	local on
	for j = 0, LN - 1 do
		local d = (j - Z.vis) % LN
		if d > LN / 2 then d = d - LN end
		local n = (j - i) % LN
		if n > LN / 2 then n = n - LN end
		local y = 313 + d * 108 + (d > 0 and 34 * min(1, d) or d < 0 and -2 * min(1, -d) or 0)
		local x = 212 - 16 * max(0, 1 - abs(d)) - d * d * 7 - abs(d) * 4
		if y > 60 and y < 680 then
			if n == 0 then on = {j, x, y, d}
			else D((abs(n) == 1 and 'm_near' or 'm_off') .. MA[j], x - 200, y - 300, {a = abs(n) > 1 and .8 or 1, r = d * 5, px = x + 235, py = y + 39}) end
		end
	end
	if on then
		D('m_on' .. MA[on[1]], on[2] - 200, on[3] - 300, {r = on[4] * 5, px = on[2] + 235, py = on[3] + 39})
		if e < 12 then B(on[2] + 12, on[3] - 6, 510, 90, W, .55 * (1 - e / 12), .2) end
	end
	local hx = clamp(e / 14, .15, 1)
	D('m_hex' .. MA[i], 0, 0, {sx = ease(hx)})
	if not Z.quiet then desc('m_desc' .. MA[i], e) end
	T('ZENITH CLASH   -   ' .. #FT .. ' FIGHTERS   -   ' .. #ST .. ' STAGES', 30, 704, 12, GREY)
	D('m_top')
	face(Z.set.prof, 992, 24, 38)
	D('h_menu')
	if Z.upMenu then Z.upMenu() end
end
local function openCfg(back, i) Z.backTo = back; Z.cfi = i; Z.foc = false; Z.ri = 0; go('config', 'SETTINGS', 9) end
Z.openCfg = openCfg
KEYS.menu = function(k)
	if k.U or k.D then Z.mi = Z.mi + k.v; Z.mt = Z.F; Z.quiet = false; sfx('move')
	elseif k.back then sfx('back'); dots('title')
	elseif k.L or k.R then sfx('ok'); openCfg('menu', 0)
	elseif k.ok then
		sfx('ok')
		Z.si = 0
		local n = MO()[1]
		if n == 'WIKI' then Z.wc, Z.wn = 1, 1; go('wiki', 'WIKI', 8) elseif n == 'SETTINGS' then openCfg('menu', 1) elseif MO().x then go(n == 'MISSIONS' and 'missions' or n == 'UPDATE' and 'update' or 'crowd', n, MO()[3]) else go('cards', n, Z.mi % LN + 1) end
	end
end
for i = 1, 7 do M[i][3] = i end

----------------------------------------------------------------- mode screens
local function rival() local t = Z.cup.t[Z.cup.r + 1]; for i, k in ipairs(t) do if k == Z.cup.me then return t[i % 2 == 1 and i + 1 or i - 1] end end end
Z.rival = rival
local CALL = {ARCADE = 'arcade', SURVIVAL = 'surv'} -- only where the voice says the word on screen
ENTER.cards = function() if CALL[MO()[1]] then say(CALL[MO()[1]]) end; Z.st = Z.F; Z.mi = Z.mi % LN; Z.vis = Z.mi end
DR.cards = function()
	local m, i, si = MO(), Z.mi % LN, Z.si
	local c, ly, e = m[4], m[5], Z.F - Z.st
	local id = 'd_' .. i .. '_' .. si
	D('bg_dark')
	D('d_gear0', 0, 0, {r = (Z.F * 360 / 1560) % 45, px = 1035, py = 627})
	D('d_gear1', 0, 0, {r = -((Z.F * 360 / 1020) % 45), px = 1180, py = 511})
	if ly > 0 then D('d_pan' .. ly) end
	D('d_head' .. i)
	D('d_tabs' .. i)
	if ly == 0 then
		D('d_line')
		D(id .. '_row')
		local wide = 1062 - (#c - 1) * ((#c > 2 and 232 or 300) + 16)
		local x = ({[3] = {45.4, 293.4, 541.4}, [2] = {45.4, 361.4}})[#c][si + 1]
		P('cs', c[si + 1][2], x + wide * .62 + 4, 541, 390, {pose = true, loop = true, top = 7, edge = true, pop = 2, key = Z.st, w = {x, 96, x + wide, 540}})
		D(id .. '_top', -60 * (1 - ease(e / 14)))
	elseif ly == 1 then
		D(id .. '_col')
		local two = c[si + 1][3] == 2
		if two then P('cbig2', c[si + 1][2] == 4 and 3 or 9, 205, 610, 400, {top = 7, pop = 2, fx = 'd60', key = Z.st}) end
		P('cbig', c[si + 1][2], two and 400 or 330, 618, 470, {top = 8, pose = true, loop = true, pop = 2, key = Z.st})
	elseif ly == 2 then
		D(id .. '_tt', -40 * (1 - ease(e / 14)))
		D(id .. '_st')
		if c[si + 1][3] == 2 then P('cbig2', c[si + 1][2] == 4 and 3 or 6, 1130, 556, 380, {top = 7, pop = 1, fx = 'd60', key = Z.st}) end
		P('cbig', c[si + 1][2], 930, 560, 440, {top = 8, pose = true, loop = true, pop = 1, key = Z.st})
	else
		D('d_troph', 0, -4.5 + 4.5 * math.cos(Z.F * 2 * math.pi / 144))
		D(id .. '_k')
		D(id .. '_col')
		local L = {'IN 4 STEPS', Z.cup and 'ROUND ' .. Z.cup.r + 1 .. ' OF 3' or 'NOTHING STARTED', #Z.hall .. (#Z.hall == 1 and ' CHAMPION' or ' CHAMPIONS')}
		for j = 0, 2 do T(L[j + 1], ({186, 182, 142})[j + 1], 248 + j * 134, 13, j == si and {255, 190, 206} or GREY) end
		if si == 0 then D(id .. '_st')
		else
			local r = {}
			if si == 1 then
				if Z.cup then r = {{'PLAYING AS', FT[Z.cup.me + 1].name}, {'NEXT RIVAL', FT[rival() + 1].name}, {'ROUND', Z.cup.r + 1 .. ' of 3'}} else r = {{'NO CUP STARTED', 'Begin one with New Cup'}} end
			else
				for j = #Z.hall, max(1, #Z.hall - 3), -1 do r[#r + 1] = {FT[Z.hall[j] + 1].name:upper(), 'Cup champion'} end
				if #r == 0 then r = {{'NO CHAMPION YET', 'Win a cup to be the first'}} end
			end
			for j, v in ipairs(r) do
				local y = (j - 1) * 48
				D('d_st3', 0, y)
				T(j, 819, 490 + y, 19, GOLD); T(v[1], 855, 482 + y, 15); T(v[2], 853, 496 + y, 11, GREY)
			end
		end
	end
	if ly ~= 3 then desc(id .. '_ds', e) end
	crumb({'MAIN MENU', m[1]}, 1246, 70, true, ly == 3)
	D('h_cards')
end
local function swMode(d)
	local i = Z.mi
	repeat i = wrap(i + d, LN) until M[i + 1][4]
	FROM = MO()[1]
	sfx('slide')
	go(function() Z.mi = i; Z.si = 0; show('cards') end, M[i + 1][1], i + 1)
	Z.wipe.s2 = true
end
function Z.newCup(k)
	local a = {k}
	while #a < 8 do local r = any(); local ok = true; for _, v in ipairs(a) do if v == r then ok = false end end; if ok then a[#a + 1] = r end end
	for i = 8, 2, -1 do local j = rnd(1, i); a[i], a[j] = a[j], a[i] end
	Z.cup = {me = k, r = 0, t = {a}}
	save()
end
function Z.cupNext()
	local t, o = Z.cup.t[Z.cup.r + 1], {}
	for i = 1, #t, 2 do o[#o + 1] = (t[i] == Z.cup.me or t[i + 1] == Z.cup.me) and Z.cup.me or t[i + rnd(0, 1)] end
	table.insert(Z.cup.t, o)
	Z.cup.r = Z.cup.r + 1
	save()
end
local function other(k) local r repeat r = any() until r ~= k; return r end
KEYS.cards = function(k)
	local c, ly = MO()[4], MO()[5]
	local vert = ly == 1 or ly == 3
	if k.lb then return swMode(-1) elseif k.rb then return swMode(1) end
	if (vert and (k.U or k.D)) or (not vert and (k.L or k.R)) then Z.si = wrap(Z.si + k.v, #c); Z.st = Z.F; sfx('slide')
	elseif k.v ~= 0 then swMode(k.v)
	elseif k.back then sfx('back'); Z.home()
	elseif k.a then
		local x = MC()
		Z.picks, Z.need, Z.team = {}, 0, x[3] == 2 and 3 or 0 -- the engine's numbers: 0 single, 1 simul, 2 turns, 3 tag
		if x[3] == 'T' then sfx('ok'); Z.ti = 1; go('team', 'TEAM MODE', 2)
		elseif x[3] == 'R' then sfx('ok'); Z.n = 1; local a = any(); Z.picks = {a, other(a)}; Z.sg = rnd(0, #ST - 2); Z.fight()
		elseif x[3] == 'C' then sfx('ok'); Z.cup = nil; Z.n = 1; Z.need = 1; Z.ci = x[2]; dots('select')
		elseif x[3] == 'K' then if Z.cup then sfx('ok'); go('cup', 'THE DRAW', 4) else sfx('low') end
		elseif x[3] == 'H' then sfx('low')
		else sfx('ok'); Z.n = x[3]; Z.ci = x[2]; dots('select') end
	end
end

----------------------------------------------------------------- team mode
ENTER.team = function() Z.st = Z.F; Z.stamp = nil end
DR.team = function()
	local ti, t = Z.ti, TM[Z.ti + 1]
	D('bg_dark'); D('k_head'); D('k_list' .. ti); D('k_mem' .. ti); D('k_box'); D('k_gh' .. ti)
	local TF, n = {4, 3, 5}, t[2]
	local xs = n == 1 and {330} or n == 2 and {230, 450} or {330, 150, 520}
	for i = n, 1, -1 do P('t' .. i, TF[i], 545.6 + xs[i], 145.6 + 405 + (n == 3 and i > 1 and -14 or 0), 340, {top = 6, pop = 1, pose = i == 1, key = Z.st}) end
	if Z.stamp then local p = ease((Z.F - Z.stamp) / 10); D('k_stamp', 0, 0, {s = 2.6 - 1.6 * p, a = min(1, .2 + p)}) end
	desc('k_desc' .. ti, Z.F - Z.st)
	crumb({MO()[1], MC()[1], 'TEAM MODE'}, 1246, 20, true)
	D('h_cards')
end
KEYS.team = function(k)
	if k.v ~= 0 then Z.ti = wrap(Z.ti + k.v, 4); Z.st = Z.F; sfx('slide')
	elseif k.back then sfx('back'); go('cards', MO()[1], Z.mi % LN + 1)
	elseif k.ok then
		Z.busy = true; sfx('ready'); say('ready'); Z.stamp = Z.F
		after(45, function() Z.busy = false; Z.n = TM[Z.ti + 1][2]; Z.team = TM[Z.ti + 1][3]; Z.ci = MC()[2]; dots('select') end)
	end
end

----------------------------------------------------------------- fighter select
local NC = #FT + 1
local ROWS = math.ceil(NC / 5)
local SER, SERN = {}, {}
for _, f in ipairs(FT) do if not SERN[f.series] then SERN[f.series] = {n = 0}; SER[#SER + 1] = f.series end; SERN[f.series].n = SERN[f.series].n + 1 end
table.sort(SER, function(a, b) if SERN[a].n ~= SERN[b].n then return SERN[a].n > SERN[b].n end return a < b end)
for i, s in ipairs(SER) do SERN[s].i = i end
Z.SER, Z.SERN = SER, SERN
local roster = {arcade = true, teamarcade = true, timeattack = true, survival = true}
local function NEED() if Z.need > 0 then return Z.need end; return roster[MC()[4]] and Z.n or Z.n * 2 end
local function isR(i) return Z.need == 0 and i >= Z.n end
local function P2N() local m = MC()[4]; return m == 'versus' and 'P2' or 'CPU' end
ENTER.select = function() if not Z.pickSaid or #Z.picks == 0 then say('pick') end; Z.pickSaid = true; Z.st = Z.F; Z.scr = nil; Z.pk = nil end
local function big(k) return 'n_big' .. k end
-- the small name plates are pictures. A guest has none: its name is written
local OWN = 0; for _, f in ipairs(FT) do if not f.guest then OWN = OWN + 1 end end
local function plate(kind, i, x, y, w) -- x, y: the left end of the plate and the line of the letters
	if i < OWN or i == #FT then local n = kind .. (i == #FT and OWN or i); local l = ART.art[n]; return D(n, x - l[3], y - l[4], {w = w}) end
	local s = FT[i + 1].name:upper(); T(s, x + 10, y + 13, min(16.5, 16.5 * 118 / TW(s, 16.5)), W, 1, 1, w); T('GUEST', x + 10, y + 26, 9.5, kind == 'n_b' and W or PINK, 1, 1, w)
end
DR.select = function()
	local ci, f, rv = Z.ci, FT[Z.ci + 1], isR(#Z.picks)
	D('s_bg')
	local nm = f and f.name:upper() or 'RANDOM'
	T(nm, -10, 330, min(230, 230 * 760 / max(1, TW(nm, 230))), W, 1, .05)
	D('s_wash')
	if f then
		if Z.pk then
			local e = Z.F - Z.pk
			if e < 40 then
				P('sbig', ci, 250, 672, 560, {top = 10, hold = true, key = 'h' .. Z.pk})
				local p = e / 60 -- red scan from the feet up
				if p < .64 then
					local h = min(1, p / .52) * 560
					for y = 672 - h, 672, 10 do P('sscan', ci, 250, 672, 560, {top = 10, hold = true, key = 'h' .. Z.pk, fx = 'red', w = {0, y, 566, min(674, y + 7)}}) end
				end
			else P('sbig', ci, 250, 672, 560, {top = 10, pose = true, key = 'p' .. Z.pk}) end
		else P('sbig', ci, 250, 672, 560, {top = 10, pop = 2, key = Z.st}) end
	end
	-- name plate
	local w = 470
	local t = f and ART.art[big(ci)]
	if t then w = max(470, t[5] / t[7] + 54) end
	B(22, 520.4, w, 101.6, {13, 11, 16}, .86); B(22, 622, w, 6, rv and BLUE or RED)
	if t then D(big(ci)) elseif f then T(f.name:upper(), 42, 602, min(72, 72 * 420 / TW(f.name:upper(), 72)), W) else T('RANDOM', 42, 602, 72, W) end
	TS(rv and 'RIVAL' or 'P1', 44, 512, 22, rv and {111, 123, 255} or RED)
	local s = f and string.format('%02d  %s  -  %d', SERN[f.series].i, f.series:upper(), SERN[f.series].n) or ('ANY OF THE ' .. #FT .. ' FIGHTERS')
	B(38, 636, TW(s, 14) + 26, 26, {31, 199, 154}, 1, .21); T(s, 52, 654, 14, {6, 37, 28})
	-- chosen so far
	local n = Z.n
	local sw, tot = n > 2 and 104 or n > 1 and 164 or 200, NEED()
	for i = 0, tot - 1 do
		local p, x, r, now = Z.picks[i + 1], 566 + i * (sw + 10), isR(i), i == #Z.picks
		BO(x - 5, 17, sw, 58, now and (r and BLUE or RED) or {23, 21, 30}, now and W or {55, 49, 63}, 2, .176)
		if p then
			face(p, n > 2 and x + 28 or x + 8, 22, 48)
			if n < 3 then local pn = FT[p + 1].name:upper(); T(pn, x + 62, 52, min(16, 16 * (sw - 72) / TW(pn, 16))) end
		else T(r and (n > 1 and 'RIVAL ' .. i - n + 1 or 'RIVAL') or i > 0 and (n > 2 and 'TEAM ' .. i + 1 or 'PARTNER') or 'PLAYER 1', x + 12, 52, n > 2 and 14 or 16, now and W or GREY) end
	end
	-- cards
	local row = floor(ci / 5)
	local want = Z.scr or 0
	if row * 143 < want + 10 - 26 then want = row * 143 + 12 end
	if row * 143 + 26 + 134 > want + 568 then want = row * 143 + 26 + 134 - 562 end
	want = clamp(want, 0, (ROWS - 1) * 143 + 26 + 134 + 6 - 562)
	Z.scr = want
	Z.sy = Z.scr0 == nil and want or (Z.sy or want) + (want - (Z.sy or want)) * .35
	Z.scr0 = true
	local win = {548, 84, 1280, 662}
	local lift
	for i = 0, NC - 1 do
		local cx, cy = (i % 5) * 140, floor(i / 5) * 143 - Z.sy
		if cy > -170 and cy < 580 then
			if i == ci then lift = {cx, cy} else
				local dx, dy = cx - 420, cy
				D('s_card', dx, dy, {w = win})
				local cp
				for q, v in ipairs(Z.picks) do if v == i then cp = q - 1 end end
				if i < #FT then
					face(i, 593.5 + cx, 111.6 + cy, 96, false, cp and 'd42' or nil, win)
					if FT[i + 1].noevo == 0 then D('s_ev', dx, dy, {w = win}) end
				else T('?', 641 + cx, 188 + cy, 76, W, 0, 1, win) end
				plate('n_a', i, cx + 570, cy + 204, win)
				if cp then B(600 + cx, 176 + cy, 84, 22, isR(cp) and BLUE or RED, 1, .1, win); T(isR(cp) and 'RIVAL' or 'P1', 642 + cx, 192 + cy, 14, W, 0, 1, win) end
			end
		end
	end
	if lift then
		local dx, dy = lift[1] - 420, lift[2]
		local wn = {540, 70, 1280, 690}
		D('s_cardon', dx, dy, {w = wn})
		if ci < #FT then face(ci, 588.6 + lift[1], 107.7 + lift[2], 105.6, false, nil, wn); if f.noevo == 0 then D('s_ev', dx - 4, dy - 4, {w = wn, s = 1.1}) end
		else T('?', 641 + lift[1], 190 + lift[2], 84, W, 0, 1, wn) end
		plate('n_b', ci, lift[1] + 572, lift[2] + 202, wn)
		D('s_tag' .. (rv and P2N():lower() or 'p1'), dx, dy, {w = wn})
		if Z.pk and Z.F - Z.pk < 20 then local p = (Z.F - Z.pk) / 20; D('s_burst', 641 + lift[1] - 640, 170 + lift[2] - 360, {s = .5 + 1.1 * ease(p), a = 1 - p}) end
	end
	D('s_foot')
	T('ROW', 510, 709, 14, {119, 114, 126})
	for i = 0, ROWS - 1 do B(556 + i * 19, 702, 14, 6, i == row and RED or {58, 53, 65}) end
	T(string.format('%02d', row + 1), 808, 709, 14); T('/ ' .. ROWS .. '  -', 830, 709, 14, {119, 114, 126}); T(f and string.format('%03d', ci + 1) or '?', 884, 709, 14); T('/ 0' .. #FT, 918, 709, 14, {119, 114, 126})
	D('h_select')
	crumb({MO()[1], MC()[1], rv and 'RIVAL' or 'YOUR FIGHTER'}, 30, 22)
end
local function drop() if #Z.picks > 0 then table.remove(Z.picks) return true end end
KEYS.select = function(k)
	local ci, o = Z.ci, Z.ci
	if k.R then ci = wrap(ci + 1, NC) elseif k.L then ci = wrap(ci - 1, NC)
	elseif k.D then ci = ci + 5 < NC and ci + 5 or ci % 5
	elseif k.U then ci = ci - 5 >= 0 and ci - 5 or min(NC - 1, floor((NC - 1) / 5) * 5 + ci % 5)
	elseif k.back then sfx('back'); if drop() then return end; Z.need = 0; if MO().x then return go(MO()[1] == 'MISSIONS' and 'missions' or 'crowd', MO()[1], MO()[3]) end; return go('cards', MO()[1], Z.mi % LN + 1)
	elseif k.ok then
		Z.busy = true
		if ci >= #FT then ci = other(Z.picks[#Z.picks] or -1); Z.ci = ci end
		if not Z.REF[ci] or Z.xc and Z.xc.m and Z.xc.m.evo and FT[ci + 1].noevo ~= 0 then sfx('low'); Z.busy = false; return end
		sfx('pick')
		Z.pk = Z.F
		local last = #Z.picks + 1 >= NEED()
		after(40, function() table.insert(Z.picks, ci) end)
		after(last and 77 or 58, function()
			Z.busy = false
			if not last then Z.pk = nil; Z.st = Z.F; return end
			if Z.xc and Z.xc.m then return Z.missionGo() elseif Z.xc then return go('stage', 'CHOOSE STAGE', 6) end
			if Z.need > 0 then Z.newCup(ci); return go('cup', 'THE DRAW', 4) end
			go('stage', 'CHOOSE STAGE', 6)
		end)
		return
	end
	if ci ~= o then Z.ci = ci; Z.st = Z.F; sfx('move') end
end

----------------------------------------------------------------- stage viewer
ENTER.stage = function() Z.st = Z.F; Z.sgx = nil end
DR.stage = function()
	local sg, e = Z.sg, Z.F - Z.st
	if sg < #ST then D('g_back' .. sg) else D('bg_dark') end
	-- the picture leans 4 degrees and pans slowly, so it is drawn in thin rows
	local pan = .5 - .5 * math.cos(Z.F * math.pi / 960)
	if sg < #ST then
		local t = ART.art['g_pic' .. sg]
		local an = anim('stage', 0, t[2], 1, e < 6 and 'white' or nil)
		local s, k = 720 * 1.16 / 1280 / t[7], .0699
		local ox, oy = -115 * pan, -(65 * (.4 + .2 * pan))
		animSetXShear(an, k)
		animSetScale(an, s, s)
		for i = 0, 26 do
			local y = 96 + i * 15
			local lean = k * (202.5 - (i * 15 + 7.5))
			animSetPos(an, 500 + k * (202.5 - oy) + ox, 96 + oy)
			animSetWindow(an, 500 + lean, y, 1220 + lean, y + 15)
			animDraw(an)
		end
	else B(500 - 14, 96, 720, 405, {23, 21, 30}, 1, .0699); T('?', 860, 370, 200, {109, 102, 118}, 0) end
	D('g_line')
	D('g_frame')
	B(1150, 104, 62, 29, {0, 0, 0}, .7, .0699); T(sg < #ST and sg + 1 .. ' / ' .. #ST or 'ANY', 1181, 124, 17, W, 0)
	local cx = 507 + 54 * pan
	BO(cx, 427, 84, 44, {150, 150, 160}, W, 2, .07, .35)
	D('g_of' .. sg); D('g_head'); D('g_no' .. sg); D('g_name' .. sg, -40 * (1 - ease(e / 14)))
	-- five tiles at a time; the strip slides so the chosen one stays in the middle
	local top = clamp(sg - 2, 0, #ST - 4)
	Z.sgx = Z.sgx and Z.sgx + (top - Z.sgx) * .3 or top
	if abs(Z.sgx - top) > 5 then Z.sgx = top end
	for i = max(0, floor(Z.sgx) - 1), min(#ST, floor(Z.sgx) + 6) do if i ~= sg then D('g_tile' .. i .. 'a', (i - Z.sgx) * 232) end end
	D('g_tile' .. sg .. 'b', (sg - Z.sgx) * 232)
	crumb({MO()[1], MC()[1], 'STAGE'}, 1246, 20, true)
	D('h_stage')
end
KEYS.stage = function(k)
	if k.v ~= 0 then Z.sg = wrap(Z.sg + k.v, #ST + 1); Z.st = Z.F; sfx('slide')
	elseif k.back then sfx('back'); drop(); dots('select')
	elseif k.ok then sfx('ready'); Z.fight() end
end

----------------------------------------------------------------- versus: also hides the loading
function Z.fight()
	if Z.xc and Z.xc.crowd and #Z.picks == 1 then Z.picks[2] = 1000 end
	Z.launch = {xc = Z.xc, mode = MC()[4], n = Z.n, team = Z.n > 1 and (Z.team > 0 and Z.team or 3) or 0, picks = {unpack(Z.picks)}, stage = Z.sg < #ST and Z.sg + 1 or nil, cup = Z.need == -1, title = Z.need == -1 and ({'QUARTER-FINAL', 'SEMI-FINAL', 'THE FINAL'})[Z.cup.r + 1] or MC()[1]}
	dots(function() Z.out = 'fight'; Z.cur = 'black'; Z.t0 = Z.F end)
end
DR.black = function() B(0, 0, 1280, 720, INK) end
local function sideName(l, a, x, right, col)
	local t, w = {}, 0
	for i, k in ipairs(l) do local r = ART.art[big(k)]; t[i] = {k, r and r[5] / r[7] * .75 or TW(FT[k + 1].name:upper(), 62)}; w = w + t[i][2] + (i > 1 and 34 or 0) end
	local s = min(1, 560 / max(1, w))
	local pw = w * s + 80
	local px = right and 1280 - pw + x or -x
	B(px, 544, pw, 78, INK, .88); B(px, 622, pw, 6, col)
	local cx = px + 40
	for i, v in ipairs(t) do
		if i > 1 then T('+', cx + 7 * s, 598, 34 * s, GOLD); cx = cx + 34 * s end
		local r = ART.art[big(v[1])]
		if r then D(big(v[1]), cx - r[3] - r[5] / r[7] * (1 - .75 * s) / 2, 583 - r[4] - r[6] / r[7] / 2, {s = .75 * s}) else T(FT[v[1] + 1].name:upper(), cx, 605, 62 * s) end
		cx = cx + v[2] * s
	end
end
function Z.versus(l1, l2, e, bar)
	D('v_l'); D('v_r')
	local n, m = #l1, #l2
	if n > 2 then P('v1c', l1[3], 84, 620, 470, {fx = 'd42', key = Z.vk}) end
	if m > 2 then P('v2c', l2[3], 1196, 620, 470, {fx = 'd42', flip = true, key = Z.vk}) end
	if n > 1 then P('v1b', l1[2], n > 2 and 215 or 150, 660, 430, {fx = 'd60', key = Z.vk}) end
	if m > 1 then P('v2b', l2[2], m > 2 and 1070 or 1130, 660, 430, {fx = 'd60', flip = true, key = Z.vk}) end
	P('v1', l1[1], n > 1 and 390 or 310, 700, 520, {pop = 2, pose = true, key = Z.vk})
	if l2[1] == 1000 then for q, x in ipairs({1180, 800, 1100}) do P('v2x' .. q, 1000, x, 640, 400 + q * 20, {flip = true, key = Z.vk, a = .75}) end end
	P('v2', l2[1], m > 1 and 890 or 970, 700, 520, {pop = 1, pose = true, flip = true, key = Z.vk})
	local s = (1 - ease(e / 16)) * 500
	sideName(l1, 1, s, false, RED); sideName(l2, 1, s, true, BLUE)
	local p = ease((e - 14) / 12)
	if e > 14 then D('v_vs', 0, 0, {s = 2.6 - 1.6 * p, a = p}) end
	B(0, 708, 1280, 12, {0, 0, 0}); B(0, 708, 1280 * bar, 12, W)
end

----------------------------------------------------------------- tournament
DR.cup = function()
	local c = Z.cup
	D('bg_dark'); D('c_head')
	local Y = {{150, 202, 270, 322, 390, 442, 510, 562}, {176, 296, 416, 536}, {236, 476}}
	local X = {44, 344, 644}
	local L = {74, 68, 82}
	for r = 1, 3 do
		T(({'QUARTER-FINALS', 'SEMI-FINALS', 'FINAL'})[r], X[r] + 10, 132, 15, r - 1 == c.r and GOLD or {139, 134, 148})
		for i = 1, 8 / 2 ^ (r - 1) do
			local y, x = Y[r][i] + 22, X[r] + (r == 3 and 236 or 246) - 6
			local k = c.t[r] and c.t[r][i]
			local w = k and c.t[r + 1] and c.t[r + 1][floor((i - 1) / 2) + 1] == k
			local ty, tx = r == 3 and 378 or Y[r + 1][floor((i - 1) / 2) + 1] + 22, r == 3 and 934 or X[r + 1]
			local col, h = w and (k == c.me and GOLD or W) or {74, 68, 82}, w and 4 or 2
			B(x, y - h / 2, 32, h, col); B(x + 32 - h / 2, min(y, ty) - h / 2, h, abs(ty - y) + h, col); B(x + 32, ty - h / 2, tx - x - 32, h, col)
		end
	end
	for r = 1, 3 do
		for i = 1, 8 / 2 ^ (r - 1) do
			local x, y = X[r], Y[r][i]
			local k = c.t[r] and c.t[r][i]
			local w = r == 3 and 230 or 240
			local out = k and c.t[r + 1] and c.t[r + 1][floor((i - 1) / 2) + 1] ~= k
			local a = out and .38 or 1
			local st = k == c.me and 'me' or (k and r - 1 == c.r and k == rival()) and 'ri' or 'no'
			D('c_' .. st .. w, x - 100, y - 100, {a = a})
			if k then
				face(k, x + 12, y - 2, 46, false, out and 'd42' or nil)
				local nm = FT[k + 1].name:upper()
				T(nm, x + 66, y + 29, min(18, 18 * 150 / TW(nm, 18)), W, 1, a)
			else T('?', x + w / 2, y + 29, 18, {94, 88, 102}, 0) end
		end
	end
	D('c_trophy')
	D('c_next')
	local a, b = c.me, rival()
	if b then
		T('NEXT FIGHT  -  ' .. c.r + 1 .. ' / 3', 866, 549, 14)
		face(a, 861, 562, 72); face(b, 1146, 562, 72, true)
		T('VS', 1041, 594, 34, W, 0)
		local n1, n2 = FT[a + 1].name:upper(), FT[b + 1].name:upper()
		T(n1, 940, 632, min(12, 12 * 92 / TW(n1, 12))); T(n2, 1138, 632, min(12, 12 * 92 / TW(n2, 12)), W, -1)
	end
	crumb({'TOURNAMENT', ({'QUARTER-FINALS', 'SEMI-FINALS', 'THE FINAL'})[c.r + 1]}, 1246, 20, true)
	D('h_cup')
end
KEYS.cup = function(k)
	if k.ok then sfx('ready'); Z.n = 1; Z.need = -1; Z.team = 0; Z.picks = {Z.cup.me, rival()}; Z.sg = rnd(0, #ST - 2); Z.mi = 3; Z.si = 1; Z.fight()
	elseif k.back then sfx('back'); save(); Z.home() end
end
hook.add('main.menu.loop', 'zenith', function() Z.main() end)
require('data.zenith.zpanel')
require('data.zenith.zfight')
require('data.zenith.zwiki')
require('data.zenith.zintro')
require('data.zenith.zmission')
require('data.zenith.zhow')
require('data.zenith.zupdate')
return Z
