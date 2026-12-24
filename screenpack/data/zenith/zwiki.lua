-- ZENITH CLASH: wiki map, about, credits, characters and roster screens
local Z = ZENITH
local D, B, BO, T, TW, P, face, sfx, go, dots, C, FT = Z.D, Z.B, Z.BO, Z.T, Z.TW, Z.P, Z.face, Z.sfx, Z.go, Z.dotsTo, Z.C, Z.FT
local wrap, clamp, ease, DR, KEYS, ENTER, ART = Z.wrap, Z.clamp, Z.ease, Z.DR, Z.KEYS, Z.ENTER, Z.art
local floor, min, max, abs = math.floor, math.min, math.max, math.abs
local W, RED, BLUE, GOLD, GREY, INK = C.W, C.RED, C.BLUE, C.GOLD, C.GREY, C.INK
local DARK, MID, PINK, LINE, TEAL = {22, 21, 30}, {104, 109, 124}, {255, 95, 134}, {45, 41, 52}, {31, 199, 154}
local STN = {'Shibuya Night', 'Soul Society Ruins', 'Final Valley', 'Marineford Plaza'}
local ST = Z.STNAMES
local ART_BY = Z.STBY
Z.wc, Z.wn, Z.wk, Z.wu, Z.wt3, Z.cr, Z.ct, Z.rt, Z.ru, Z.rs = 1, 1, 0, 0, 0, 0, 1, 1, 0, 0

----------------------------------------------------------------- small tools
local function pic(n, cx, cy, s, o) -- a picture by its middle
	local t = ART[n]
	o = o or {}
	o.s = s or 1
	D(n, cx - t[5] / t[7] / 2 - t[3], cy - t[6] / t[7] / 2 - t[4], o)
end
local function line(x1, y1, x2, y2, w, a) -- a straight line at any angle
	local dx, dy = x2 - x1, y2 - y1
	local an = Z.anim('core', 0, ART.white[2], a or 1, {121, 127, 143})
	animSetXShear(an, 0)
	animSetAngle(an, -math.deg(math.atan2(dy, dx)))
	animSetWindow(an, -200, -200, 1480, 920)
	animSetScale(an, math.sqrt(dx * dx + dy * dy) / 8, w / 8)
	animSetPos(an, x1, y1)
	animDraw(an)
end
local function fit(s, size, w) return min(size, size * w / max(1, TW(s, size))) end
local function para(s, x, y, w, size, c, gap) -- wrapped plain words; gives back the next free line
	local l = ''
	local function wd(t) return TW(t, size) * .93 end
	for q in s:gmatch('%S+') do
		if l ~= '' and wd(l .. ' ' .. q) > w then T(l, x, y, size, c, 1, 1, nil, true); l = q; y = y + (gap or size * 1.5) else l = l == '' and q or l .. ' ' .. q end
	end
	T(l, x, y, size, c, 1, 1, nil, true)
	return y + (gap or size * 1.5)
end
local CN = {['小银'] = 'y_cn0', ['刃下心'] = 'y_cn1'}
local function name(s, x, y, size, w, c, al, win) -- a name that shrinks to its place
	if CN[s] then
		local n = CN[s] .. (c == INK and 'k' or '')
		local t = ART[n]
		D(n, al == 0 and x - t[5] / t[7] / 2 or x, y - 15, {win = win, w = win})
	else T(s, x, y, fit(s, size, w), c, al, 1, win) end
end
local function foot(a, b, dark)
	T('ZENITH CLASH', 60, 700, 12, dark and DARK or W); T('//  ' .. a, 60 + TW('ZENITH CLASH', 12) + 8, 700, 12, RED)
	if b then T(b, 60, 714, 9, dark and MID or {120, 114, 126}) end
end
local hints
function Z.hintsAt(l) hints(l) end
function hints(l) -- button hints, right to left
	local x = 1250
	for i = #l, 1, -1 do
		local b, t = l[i][1], l[i][2]
		x = x - TW(t, 15); T(t, x, 703, 15)
		local bw = TW(b, 12) + 16
		x = x - bw - 7; B(x, 687, bw, 21, W); T(b, x + bw / 2, 702, 12, INK, 0)
		x = x - 20
	end
end
local function tabs(l, on, x2, y) -- LB [ ... ] RB, white plate on the open one
	local x = x2
	local function pad(t) local w = TW(t, 11) + 14; x = x - w; B(x, y + 4, w, 20, {58, 53, 65}, 1, .1); T(t, x + w / 2, y + 18, 11, W, 0); x = x - 8 end
	pad('RB')
	for i = #l, 1, -1 do
		local w = TW(l[i][1], 13) + TW(l[i][2], 13) + 36
		x = x - w
		if i == on then B(x + 3, y + 3, w, 28, RED, 1, .21); B(x, y, w, 28, W, 1, .21) else B(x, y, w, 28, {29, 26, 34}, 1, .21) end
		T(l[i][1], x + 15, y + 19, 13, i == on and INK or W); T(l[i][2], x + 21 + TW(l[i][1], 13), y + 19, 13, i == on and RED or GREY)
		x = x - 8
	end
	pad('LB')
end
local function bar(at, n, seen, x, y, h) if n > seen then B(x, y, 3, h, {58, 53, 65}); B(x, y + h * at / n, 3, h * seen / n, RED) end end

----------------------------------------------------------------- the map
local KEYW = {'CONTROLS', 'ATTACKS', 'SPECIALS', 'BIG SUPERS', 'ULTIMATE', 'EVO', 'TAG AND BLOCK'}
local function guide(i) return function() Z.gi = i; Z.fromWiki = true; dots('guide') end end
local WK = {
	{'THE GAME', 'WHAT IT IS AND WHO MADE IT', {
		{'ABOUT', 0, 210, 330, 'What Zenith Clash is', 'What Zenith Clash is, in one page: the modes, the roster and the numbers.', function() dots('about') end},
		{'CREDITS', 1, 640, 190, 'The people behind it', 'Every fighter creator, musician and tool behind the game, with thanks.', function() Z.ct, Z.cr = 1, 0; dots('credits') end},
		{'MUSIC', 2, 1010, 430, 'Four original tracks', 'Listen to the soundtrack and choose what plays next.', function() Z.openCfg('wiki', 6) end}}},
	{'THE ROSTER', 'EVERY FIGHTER AND STAGE', {
		{'CHARACTERS', 3, 230, 210, #FT .. ' fighters in motion', 'Meet the fighters one by one. Watch them move and see who made them.', function() dots('chars') end},
		{'ROSTER', 4, 620, 450, #Z.SER .. ' universes', 'The whole cast on one page, by fighter or by universe.', function() Z.rt = 1; Z.backTo = nil; dots('roster') end},
		{'STAGES', 5, 1020, 240, #ST .. ' places to fight', 'Look around every stage without a fight in the way.', function() Z.rt = 3; Z.backTo = nil; dots('roster') end}}},
	{'GUIDES', 'HOW TO PLAY', {
		{KEYW[1], 6, 170, 250, 'Where every button is', 'Where every button is and what it does.', guide(0)}, {KEYW[2], 7, 430, 440, 'Light, medium, heavy', 'Everyday hits and how to chain them.', guide(1)},
		{KEYW[3], 8, 600, 180, 'One button moves', 'Signature moves on a single button.', guide(2)}, {KEYW[4], 9, 800, 380, 'Spend the energy', 'Fill the bar, then spend it on something big.', guide(3)},
		{KEYW[5], 10, 1060, 200, 'The cinematic finish', 'The scene that ends a fight.', guide(4)}, {KEYW[6], 11, 1130, 440, 'Transform', 'Change form and hit harder.', guide(5)}, {KEYW[7], 12, 380, 590, 'Partner and defence', 'Swap partners and hold the line.', guide(6)}}}}
ENTER.wiki = function() Z.wt0 = Z.F; Z.fromWiki = nil end
DR.wiki = function()
	local c = WK[Z.wc]
	local l, e = c[3], Z.F - (Z.wt0 or Z.F)
	local on = l[Z.wn]
	Z.wx = (Z.wx or 0) + (((640 - on[3]) * .12) - (Z.wx or 0)) * .14
	Z.wy = (Z.wy or 0) + (((360 - on[4]) * .12) - (Z.wy or 0)) * .14
	local ox, oy = Z.wx + 220 * (1 - ease(e / 26)), Z.wy
	D('y_bg'); D('y_gwiki', ox * .4, 0)
	for i = 1, #l - 1 do
		local a, b = l[i], l[i + 1]
		local k = ease((e - 6 - i * 3) / 20)
		if k > 0 then line(a[3] + ox, a[4] + oy, a[3] + ox + (b[3] - a[3]) * k, a[4] + oy + (b[4] - a[4]) * k, 1.6, .8); T(floor(math.sqrt((a[3] - b[3]) ^ 2 + (a[4] - b[4]) ^ 2)), (a[3] + b[3]) / 2 + ox + 6, (a[4] + b[4]) / 2 + oy - 6, 9, MID) end
	end
	for i, n in ipairs(l) do
		local k = clamp((e - i * 3) / 8, 0, 1)
		local x, y, me = n[3] + ox, n[4] + oy, i == Z.wn
		if k > 0 then
			local s = (me and 1.12 or 1) * (.6 + .4 * ease(k))
			pic('y_node', x, y, s, {a = k}); pic('y_ic' .. n[2], x - 3, y - 4, s, {a = k})
			T(string.format('%02d', i), x + 50, y - 16, me and 30 or 24, me and RED or MID, 1, k)
			if me then
				local q = 1 + .05 * math.sin((Z.F - Z.wt0) * .12)
				pic('y_brk', x - 2, y - 2, q); pic('y_dia', x - 2, y - 72 - 3 * math.sin(Z.F * .1))
			end
			T(n[1], x - 40, y + 68, me and 18 or 14, DARK, 1, k); T(n[5], x - 40, y + 86, 11, MID, 1, k, nil, true)
		end
	end
	-- which map, and where on it
	T('WIKI', 60, 40, 15, DARK); T('+ +', 60 + TW('WIKI', 15) + 8, 39, 11, RED)
	local x = 60
	for i, v in ipairs(WK) do
		local t = '0' .. i .. '  ' .. v[1]
		local w, s = TW(t, 13) + 26, i == Z.wc
		if s then B(x + 3, 54, w, 26, BLUE, 1, .15); B(x, 51, w, 26, INK, 1, .15) else BO(x, 51, w, 26, {222, 227, 236}, {150, 156, 172}, 1, .15) end
		T(t, x + 13, 69, 13, s and W or DARK); x = x + w + 8
	end
	for i, n in ipairs(l) do local s = i == Z.wn; B(60 + (i - 1) * 30, 92, 20, 20, s and RED or DARK); if s then T(i, 70 + (i - 1) * 30, 107, 13, W, 0) end; if i < #l then B(82 + (i - 1) * 30, 101, 6, 2, MID) end end
	T(on[1], 60, 132, 13, RED)
	T('THE MAP', 560, 40, 12, DARK)
	for i, v in ipairs({{'PAGES', #l}, {'STATUS', 'OPEN'}, {'ABOUT', c[2]}}) do T(v[1], 560, 44 + i * 16, 10, MID); T(v[2], 630, 44 + i * 16, 10, i == 2 and RED or DARK) end
	T('NODE', 1232, 34, 11, MID, -1)
	T(string.format('%02d', Z.wn), 1172, 92, 66, DARK, -1); T('/ ' .. string.format('%02d', #l), 1184, 92, 26, MID)
	foot(c[1], nil, true); D('y_hmap')
end
KEYS.wiki = function(k)
	local l = WK[Z.wc][3]
	if k.back then sfx('back'); Z.home()
	elseif k.L or k.R then Z.wn = wrap(Z.wn - 1 + k.v, #l) + 1; sfx('move')
	elseif k.U or k.D then Z.wc = wrap(Z.wc - 1 + k.v, #WK) + 1; Z.wn = 1; Z.wt0 = Z.F; sfx('slide')
	elseif k.ok then sfx('ok'); Z.show('wikix') end
end
-- one node, opened
ENTER.wikix = function() Z.wt1 = Z.F; Z.busy = true; Z.after(16, function() Z.busy = false end) end
DR.wikix = function()
	local n = WK[Z.wc][3][Z.wn]
	local e = Z.F - Z.wt1
	local k = ease(e / 22)
	D('y_bg')
	local sx, sy = n[3] + (Z.wx or 0), n[4] + (Z.wy or 0)
	local x, y = sx + (960 - sx) * k, sy + (330 - sy) * k
	line(x, y, 1290, 200, 1.6, .7); line(x, y, 640, 730, 1.6, .7)
	pic('y_plate', x, y, .3 + .7 * k); pic('y_ib' .. n[2], x - 9, y - 9, .3 + .7 * k)
	pic('y_brk', x, y, 1 + 2 * k)
	T('NODE ' .. string.format('%02d', Z.wn) .. '  OF ' .. string.format('%02d', #WK[Z.wc][3]), x, y + 200, 13, MID, 0, k)
	local q = -80 * (1 - k)
	T(WK[Z.wc][1], 70 + q, 236, 15, RED, 1, k)
	T(n[1], 70 + q, 312, fit(n[1], 72, 580), DARK, 1, k)
	B(72 + q, 334, 210 * k, 5, RED); B(290 + q, 334, 34 * k, 5, BLUE)
	para(n[6], 72 + q, 378, 480, 19, DARK, 30)
	B(72, 474, 190, 44, BLUE, k, .2); B(68, 469, 190, 44, RED, k, .2); T('A   ENTER', 168, 498, 18, W, 0, k)
	T('0' .. Z.wc .. '.' .. Z.wn, 1232, 60, 26, MID, -1)
	foot(WK[Z.wc][1], nil, true); D('y_hx')
end
KEYS.wikix = function(k) if k.back then sfx('back'); Z.show('wiki'); Z.wt0 = Z.F - 60 elseif k.ok then sfx('ready'); WK[Z.wc][3][Z.wn][7]() end end

----------------------------------------------------------------- about
DR.about = function()
	local e = Z.F - Z.t0
	D('y_dark')
	P('ab', Z.set.prof, 1010, 668, 520, {top = 9, pop = 1, pose = true, loop = true})
	T('ABOUT', 62, 112, 20, PINK); T('WIKI', 70 + TW('ABOUT', 20), 112, 13, GREY)
	D('y_tabout', -70 * (1 - ease(e / 16)))
	local y = para('A crossover fighting game for Android. Heroes and villains from ' .. #Z.SER .. ' universes, drawn in pixels, with their biggest moves shown in full.', 64, 318, 560, 18, W, 28)
	para('Fight alone, in teams of two, or through a whole cup. Every super sits on one button, so anyone can play.', 64, y + 8, 560, 18, GREY, 28)
	for i, v in ipairs({{#FT, 'FIGHTERS'}, {#Z.SER, 'UNIVERSES'}, {#ST, 'STAGES'}, {7, 'MODES'}}) do
		local x = 64 + (i - 1) * 140
		B(x, 492, 126, 84, {24, 21, 29}); B(x, 492, 4, 84, i == 1 and RED or BLUE)
		T(floor(v[1] * ease((e - i * 4) / 40) + .5), x + 18, 540, 42); T(v[2], x + 18, 562, 12, GREY)
	end
	T('VERSION ' .. (Z.VER or ''), 64, 616, 14, GOLD); T('Runs on the Ikemen GO engine. A free fan project: every character belongs to its own creators.', 64, 640, 13, GREY, 1, 1, nil, true)
	foot('ABOUT', 'WIKI  /  THE GAME'); hints({{'A', 'CREDITS'}, {'B', 'BACK'}})
end
KEYS.about = function(k) if k.back then sfx('back'); dots('wiki') elseif k.ok then sfx('ok'); Z.ct, Z.cr = 1, 0; dots('credits') end end

----------------------------------------------------------------- credits
local CR
local WHO = {}
do local f = loadFile and loadFile('data/zenith/creators.lua') or loadfile('data/zenith/creators.lua'); if f then local ok, v = pcall(f); if ok and type(v) == 'table' then WHO = v end end end
do
	-- names as their makers wrote them, tidied where a file held notes as well
	local FIX = {['TSK Sonikku(Edited)'] = 'TSK Sonikku', ['Normandor(updated by Sonikku)'] = 'Normandor, Sonikku', ['Petamynx && Dano'] = 'Petamynx, Dano', ['JOEY JOSTAR,edit=MeowBlast, edit 2=SrChimuelo'] = 'Joey Jostar, MeowBlast, SrChimuelo', ['Normander, Edited By Kuro'] = 'Normandor, Kuro', ['Kennedy Mugen, F Neos 56 and Dark Night'] = 'Kennedy Mugen, F Neos 56, Dark Night', STAND_USER = 'STAND USER X'}
	local m, l = {}, {}
	for i, f in ipairs(FT) do
		local n = FIX[f.by] or (f.by ~= '' and f.by) or 'Unknown maker'
		f.made = n
		for p in (n .. ','):gmatch('%s*([^,]+),') do
			if p == 'Sonikku' then p = 'TSK Sonikku' end
			if not m[p] then m[p] = {p, {}}; l[#l + 1] = m[p] end
			table.insert(m[p][2], i - 1)
		end
	end
	table.sort(l, function(a, b) if #a[2] ~= #b[2] then return #a[2] > #b[2] end return a[2][1] < b[2][1] end)
	l[#l + 1] = {'Your name here', 'Made a fighter, a stage or a song? This place is open.', 1, open = true}
	CR = {
		{'CREATORS', l, 'FIGHTER CREATORS', 'This page is for the people who drew, coded and tuned these fighters. The game would be an empty stage without them. Thank you.'},
		{'SOUND', {{'Zenith Clash', 'Menu, fight and result music', 2}, {'MintoDog', 'Urban Boss Battle  -  CC0', 5, 0}, {'TAD', 'Samurai  -  CC-BY 4.0', 5, 1}, {'Matthew Pablo', 'Blackmoor Ninjas  -  CC-BY 3.0', 5, 2}, {'CleytonKauffman', 'Boss Battle Theme  -  CC0', 5, 3}, {'Kenney', 'Announcer voice  -  CC0', 3}}, 'MUSIC AND SOUND', 'Stage music comes from artists on OpenGameArt who share their work. The announcer was recorded by a voice actor for Kenney; K.O. comes from the Stardust screenpack. The menu music and effects were made for this game.'},
		{'TOOLS', {{'Ikemen GO team', 'The engine this game runs on', 6}, {'Elecbyte', 'M.U.G.E.N, where it all began', 7}, {'Steve Matteson', 'Open Sans, the lettering', 0}, {'XxayPixX', 'ShonenBreak, the menu style that pointed the way', 1, small = 'Menu inspiration'}, {'RizkyRaya', 'Shonen Clash: SOUL BREAK, stages, themes and effects. Shared under GPL-3.', 1, small = 'Shonen Clash'}, {'Vogel', '6 stages', 5, 5}, {'Excahm', '2 stages', 5, 4}, {'Beterhans', '3 stages', 5, 13}, {'suigin', '2 stages', 5, 14}, {'Eiton', 'Rainy Moon', 5, 16}, {'Hei Darker', 'Comet Rain, with N. K. Tokisaki', 5, 12}, {'Mugen Gamer', 'Quiet Forest, with om Hy', 5, 18}, {'David11', 'Training Field', 5, 21}}, 'ENGINE AND DESIGN', 'The engine, the letters and the menu style that pointed the way.'}}
end
Z.CR = CR
DR.credits = function()
	local c = CR[Z.ct]
	local l, e = c[2], Z.F - Z.t0
	D('y_dark'); D('y_thank', 30 * math.sin(Z.F * .01))
	D('y_tthank', -50 * (1 - ease(e / 14))); D('y_tthank2', -50 * (1 - ease(e / 18)))
	B(176, 98, 26, 1.5, GREY); T('WIKI  /  THE GAME', 212, 103, 11)
	local t = {}
	for i, v in ipairs(CR) do t[i] = {v[1], string.format('%02d', #v[2] - (v[2][#v[2]].open and 1 or 0))} end
	tabs(t, Z.ct, 1246, 34)
	local on, n = l[Z.cr + 1], #l - (l[#l].open and 1 or 0)
	T(c[3], 60, 150, 13, GREY); T(string.format('%02d', n), 56, 228, 80); B(60, 246, 44, 4, RED)
	para(c[4], 60, 276, 296, 14, W, 21)
	T(c[3], 424, 122, 11, GREY); T(on.open and 'OPEN' or string.format('%02d', Z.cr + 1) .. ' / ' .. n, 1240, 122, 11, W, -1)
	B(424, 130, 816, 1, LINE)
	-- tall cards: the maker's own picture, a name plate, what they made. The first one is double width
	local win = {404, 134, 1262, 676}
	local cw, ch, gap = 158, 214, 7
	local function at(i) if i == 0 then return 0, 0, 2 end; local q = i + 1; return q % 5, floor(q / 5), 1 end
	local _, row = at(Z.cr)
	local rows = floor(#l / 5) + 1
	local want = clamp(row * (ch + 12) - 160, 0, max(0, rows * (ch + 12) - 528))
	Z.cs = (Z.cs or 0) + (want - (Z.cs or 0)) * .25
	local top = l[1] and type(l[1][2]) == 'table' and #l[1][2] or 1
	for pass = 1, 2 do for i, v in ipairs(l) do
		local me = i - 1 == Z.cr
		if me == (pass == 2) then
			local cx, cy, wd = at(i - 1)
			local x, y, w = 424 + cx * (cw + gap), 144 + cy * (ch + 12) - Z.cs, wd * cw + (wd - 1) * gap
			if y > 134 - ch and y < 680 then
				local who, fc = WHO[v[1]], type(v[2]) == 'table' and v[2]
				local cut = {max(x, win[1]), max(y, win[2]), x + w, min(y + cw, win[4])}
				if me then B(x - 5, y - 5, w + 10, ch + 10, BLUE, 1, 0, win); B(x - 2, y - 2, w + 4, ch + 4, W, 1, 0, win) end
				B(x, y, w, ch, {24, 21, 29}, 1, 0, win)
				B(x, y, w, cw, i == 1 and {92, 14, 44} or {40, 35, 50}, 1, 0, win)
				if v.open then T('+', x + w / 2, y + 112, 96, {86, 78, 98}, 0, 1, cut)
				elseif who then
					if wd == 2 then D('y_big', x + 2, y, {s = 1, sx = 1, w = cut}) end
					D('y_av' .. who[1], x + (w - cw), y, {s = 1, sx = 1, w = cut})
				elseif fc then
					-- no public picture found: the first letters, and the fighters below take turns
					if wd == 2 then D('y_big', x + 2, y, {s = 1, sx = 1, w = cut}); for q = 0, 1 do face(fc[(floor(Z.F / 90) * 2 + q) % #fc + 1], x + 78 + q * 118, y + 22, 132, false, q == 0 and 'd60' or nil, cut) end
					else face(fc[floor(Z.F / 90) % #fc + 1], x + 12, y + 14, 144, false, nil, cut) end
				elseif v[4] then D('g_pic' .. v[4], x, y + 30, {s = 1, sx = 1, w = {cut[1], max(cut[2], y + 30), cut[3], min(cut[4], y + 148)}})
				else pic('y_ib' .. v[3], x + w / 2, y + 80, .74, {w = cut}) end
				B(x, y + cw, w, 30, me and W or {12, 11, 16}, 1, 0, win); B(x, y + cw, 4, 30, RED, 1, 0, win)
				name(v[1], x + 13, y + cw + 21, 16.5, w - 22, me and INK or W, 1, win)
				local s = fc and (#fc .. (#fc == 1 and ' FIGHTER' or ' FIGHTERS')) or v.open and 'OPEN PLACE' or v.small or v[2]
				T(s, x + 13, y + cw + 44, fc and 10.5 or v.open and 10.5 or fit(s, 11.5, (w - 22) / .95), GREY, 1, 1, win, not fc and not v.open)
				B(x + 13, y + ch - 7, w - 26, 3, {52, 47, 62}, 1, 0, win); B(x + 13, y + ch - 7, (w - 26) * (fc and max(.08, #fc / top) or v.open and 0 or 1), 3, i == 1 and GOLD or RED, 1, 0, win)
				if me then for q = 0, 3 do if q ~= 1 then local px, py, sx, sy = q % 2 == 0 and x + 6 or x + w - 6, q < 2 and y + 6 or y + cw - 6, q % 2 == 0 and 1 or -1, q < 2 and 1 or -1
					B(sx > 0 and px or px - 16, sy > 0 and py or py - 3, 16, 3, W, 1, 0, win); B(sx > 0 and px or px - 3, sy > 0 and py or py - 16, 3, 16, W, 1, 0, win) end end end
				B(x + w - 28, y, 28, 19, {12, 11, 16}, .8, 0, win); T(v.open and '--' or string.format('%02d', i), x + w - 6, y + 14, 11, i == 1 and GOLD or W, -1, 1, win)
			end
		end
	end end
	bar(row, rows, 2, 1254, 144, 526)
	-- who the chosen card is
	local who = WHO[on[1]]
	local y = 446
	B(60, y - 12, 296, 1, LINE)
	if who then pic('y_av' .. who[1], 97, y + 37, .47) else B(60, y, 74, 74, on.open and {40, 35, 50} or RED); if CN[on[1]] then face(on[2][1], 64, y + 4, 66) else local a, b = on[1]:match('^(%w)%w*%W*(%w?)'); T((on.open and '+' or (a or '?') .. (b or '')):upper(), 97, y + 49, 34, W, 0) end end
	name(on[1], 146, y + 22, 21, 210, W)
	T(who and 'YOUTUBE' or type(on[2]) == 'table' and 'FIGHTER MAKER' or on.open and 'JOIN IN' or c[3], 146, y + 44, 10, RED)
	if who then T(who[2], 146, y + 64, fit(who[2], 14, 214), GREY, 1, 1, nil, true) elseif type(on[2]) == 'table' then T('Credited in the fighter files', 146, y + 64, 13, GREY, 1, 1, nil, true) end
	if type(on[2]) == 'table' then
		local s = #on[2] > 12 and 32 or 46
		local per = s == 32 and 8 or 6
		for q, k in ipairs(on[2]) do local fx, fy = 60 + (q - 1) % per * (s + 4), y + 88 + floor((q - 1) / per) * (s + 4); if fy < 610 then B(fx, fy, s, s, {40, 35, 50}); face(k, fx, fy, s) end end
		local t = {}; for q, k in ipairs(on[2]) do if q <= 3 then t[q] = FT[k + 1].name end end
		if #on[2] <= 6 then para(table.concat(t, ', ') .. (#on[2] > 3 and ' and more' or ''), 60, y + 158, 296, 13, GREY, 18) end
	else para(on[2], 60, y + 104, 296, 14, GREY, 20) end
	foot('CREDITS', 'WIKI  /  SPECIAL THANKS'); hints({{'LEFT RIGHT', 'CARD AND TAB'}, {'B', 'BACK'}})
end
KEYS.credits = function(k)
	local l = CR[Z.ct][2]
	if k.back then sfx('back'); dots('wiki')
	elseif k.lb or k.rb then Z.ct = wrap(Z.ct - 1 + (k.lb and -1 or 1), #CR) + 1; Z.cr, Z.cs = 0, 0; sfx('slide')
	elseif k.L or k.R then
		if k.R and Z.cr == #l - 1 then Z.ct = wrap(Z.ct, #CR) + 1; Z.cr, Z.cs = 0, 0; sfx('slide')
		elseif k.L and Z.cr == 0 then Z.ct = wrap(Z.ct - 2, #CR) + 1; Z.cr, Z.cs = 0, 0; sfx('slide')
		else Z.cr = Z.cr + k.v; sfx('move') end
	elseif k.D then if Z.cr + 1 < #l then Z.cr = min(#l - 1, Z.cr == 0 and 4 or Z.cr + 5); sfx('move') end
	elseif k.U then if Z.cr > 0 then Z.cr = max(0, Z.cr - 5); sfx('move') end end
end

----------------------------------------------------------------- characters
ENTER.chars = function() Z.kt = Z.F; Z.kp = false end
DR.chars = function()
	local i, e = Z.wk, Z.F - (Z.kt or 0)
	local f = FT[i + 1]
	D('y_dark'); D('y_tchar')
	T('THE FIGHTERS', 60, 104, 14, RED); B(166, 99, 26, 1.5, GREY); T('WIKI  /  THE ROSTER', 202, 104, 11)
	T('FIGHTERS', 1140, 48, 10, GREY, -1); T(#FT, 1140, 78, 28, W, -1); T('UNIVERSES', 1236, 48, 10, RED, -1); T(#Z.SER, 1236, 78, 28, RED, -1)
	-- list
	T('ALL FIGHTERS', 60, 140, 11, GREY); T(string.format('%02d', i + 1) .. ' / ' .. #FT, 356, 140, 11, W, -1); B(60, 148, 296, 1, LINE)
	local st = clamp(i - 3, 0, #FT - 8)
	Z.ks = (Z.ks or st) + (st - (Z.ks or st)) * .3
	local win = {40, 154, 372, 664}
	for q = 0, #FT - 1 do
		local y = 160 + (q - Z.ks) * 63
		if y > 90 and y < 664 then
			local on = q == i
			if on then B(56, y - 3, 304, 60, BLUE, 1, 0, win); B(60, y, 296, 54, W, 1, 0, win) else B(60, y, 296, 54, {24, 21, 29}, 1, 0, win) end
			B(60, y, 54, 54, on and RED or {40, 35, 50}, 1, 0, win); face(q, 60, y, 54, false, not on and 'd60' or nil, win)
			local n = FT[q + 1].name:upper()
			T(n, 126, y + 27, fit(n, 16, 218), on and INK or W, 1, 1, win); T(FT[q + 1].series, 126, y + 45, 12, on and RED or GREY, 1, 1, win, true)
		end
	end
	bar(Z.ks, #FT, 8, 364, 160, 496)
	-- the fighter, in a frame
	T('IN MOTION', 402, 140, 11, GREY); B(402, 148, 400, 1, LINE)
	B(500, 160, 200, 470, RED, .9, .4); B(520, 160, 6, 470, BLUE, 1, .4)
	for _, c in ipairs({{402, 162, 1, 1}, {802, 162, -1, 1}, {402, 640, 1, -1}, {802, 640, -1, -1}}) do B(c[3] > 0 and c[1] or c[1] - 22, c[4] > 0 and c[2] or c[2] - 2, 22, 2, W); B(c[3] > 0 and c[1] or c[1] - 2, c[4] > 0 and c[2] or c[2] - 22, 2, 22, W) end
	P('kc', i, 602, 618, 400, {top = 7, pop = 2, pose = Z.kp, loop = Z.kp, key = Z.kt, w = {390, 90, 830, 676}})
	local s = Z.kp and 'ON THE MOVE' or 'STANDING'
	B(602 - TW(s, 12) / 2 - 12, 648, TW(s, 12) + 24, 24, W, 1, .2); T(s, 604, 664, 12, INK, 0)
	-- facts
	local x = 846
	T('THE FIGHTER', x, 140, 11, GREY); B(x, 148, 394, 1, LINE)
	B(x, 164, TW(f.series:upper(), 13) + 24, 26, RED, 1, .2); T(f.series:upper(), x + 12, 182, 13)
	local n = f.name:upper()
	T(n, x + 40 * (1 - ease(e / 14)), 244, fit(n, 52, 388), W); B(x, 262, 50, 4, RED)
	T('MADE BY', x, 298, 11, GREY); name(f.made, x, 322, 20, 388, GOLD)
	T('PLACE IN THE ROSTER', x, 356, 11, GREY); T(string.format('%03d', i + 1), x, 384, 26); T('OF ' .. #FT, x + 64, 384, 14, GREY)
	T('FROM THIS UNIVERSE', x + 200, 356, 11, GREY); T(Z.SERN[f.series].n, x + 200, 384, 26)
	T('MOVES', x, 424, 11, GREY); B(x, 432, 394, 1, LINE)
	local m = {{'LB', 'Special'}, {'LT', 'Big super'}, {'ULT', 'Ultimate'}}
	if f.noevo == 0 then m[4] = {'EVO', 'Transform or power up'} end
	for q, v in ipairs(m) do local y = 412 + q * 36; B(x, y + 1, 52, 25, W); T(v[1], x + 26, y + 19, 14, INK, 0); T(v[2], x + 66, y + 19, 16) end
	B(x + 4, 622, 256, 40, BLUE, 1, .2); B(x, 618, 256, 40, RED, 1, .2); T(Z.kp and 'A   STAND STILL' or 'A   SHOW A MOVE', x + 132, 644, 16, W, 0)
	foot('CHARACTERS', 'WIKI  /  THE ROSTER'); hints({{'UP DOWN', 'FIGHTER'}, {'L R', 'UNIVERSE'}, {'B', 'BACK'}})
end
KEYS.chars = function(k)
	local i = Z.wk
	if k.back then sfx('back'); return dots(Z.fromRoster and 'roster' or 'wiki') end
	if k.ok then Z.kp = not Z.kp; Z.kt = Z.F; return sfx('pick') end
	if k.U or k.D then Z.wk = wrap(i + k.v, #FT); sfx('move')
	elseif k.v ~= 0 then -- first fighter of the next or previous universe
		local s = Z.SERN[FT[i + 1].series].i
		local want = Z.SER[wrap(s - 1 + k.v, #Z.SER) + 1]
		for q, f in ipairs(FT) do if f.series == want then Z.wk = q - 1; break end end
		sfx('slide')
	end
	if Z.wk ~= i then Z.kt = Z.F; Z.kp = false end
end

----------------------------------------------------------------- roster
ENTER.roster = function() Z.rk = Z.F; Z.view = nil; Z.fromRoster = nil end
local function plate(tag, n, sub, rows)
	n = n:upper()
	T(tag, 60, 494, 13, RED)
	T(n, 56 - 40 * (1 - ease((Z.F - Z.rk) / 12)), 544, fit(n, 50, 400))
	T(sub, 60, 568, 14, GREY)
	for i, v in ipairs(rows) do T(v[1], 60, 580 + i * 20, 11, GREY); T(v[2], 420, 580 + i * 20, 13, W, -1); B(60, 585 + i * 20, 360, 1, LINE) end
end
local function frame() B(150, 124, 250, 340, {236, 238, 244}, 1, .28); B(136, 124, 10, 340, RED, 1, .28); B(406, 124, 6, 340, BLUE, 1, .28); B(60, 466, 372, 4, RED); B(438, 466, 26, 4, BLUE) end
DR.roster = function()
	local tb = Z.rt
	if Z.view then -- a stage, full screen
		local e = Z.F - Z.view
		local t = ART['g_pic' .. Z.rs]
		local pw, ph = t[5] / t[7], t[6] / t[7]
		local k = max(1280 / pw, 720 / ph) * 1.18
		local w, h = pw * k, ph * k
		Z.vx = Z.vx + (Z.vw - Z.vx) * .12
		D('g_pic' .. Z.rs, (1280 - w) * Z.vx + (w - pw) / 2, (720 - h) * .6 + (h - ph) / 2, {s = k})
		if e < 12 then B(0, 0, 1280, 720, W, 1 - e / 12) end
		B(0, 0, 1280, 64, INK, .8); B(0, 668, 1280, 52, INK, .8); B(0, 64, 1280, 3, RED)
		B(40, 16, 150, 32, RED, 1, .2); T('FREE CAMERA', 116, 38, 15, W, 0); T(ST[Z.rs + 1]:upper(), 214, 44, 28)
		B(1000, 32, 230, 3, {90, 84, 98}); B(1000 + 190 * Z.vx, 28, 40, 11, RED)
		return hints({{'L R', 'LOOK'}, {'UP DOWN', 'NEXT STAGE'}, {'B', 'BACK'}})
	end
	D('y_dark'); D('y_troster')
	tabs({{'CHARACTERS', #FT}, {'UNIVERSES', #Z.SER}, {'STAGES', #ST}}, tb, 1246, 34)
	T('WIKI  /  THE ROSTER', 60, 106, 11)
	local win = {470, 128, 1262, 676}
	if tb == 1 then
		local i = Z.wk
		local f = FT[i + 1]
		local s = Z.SERN[f.series]
		frame(); P('ro', i, 270, 462, 320, {top = 5.5, pop = 2, key = Z.rk, w = {40, 100, 470, 463}})
		plate(string.format('%02d', s.i) .. '  ' .. f.series:upper(), f.name, 'Made by ' .. (CN[f.made] and '' or f.made), {{'NUMBER', string.format('%03d', i + 1) .. ' / ' .. #FT}, {'UNIVERSE', f.series}, {'EVO', f.noevo == 0 and 'YES' or 'NO'}})
		if CN[f.made] then D(CN[f.made], 60 + TW('Made by ', 14), 553) end
		local row = floor(i / 6)
		local want = clamp(row * 132 - 198, 0, max(0, math.ceil(#FT / 6) * 132 - 540))
		Z.rsc = (Z.rsc or want) + (want - (Z.rsc or want)) * .25
		for pass = 1, 2 do for q = 0, #FT - 1 do
			local on = q == i
			if on == (pass == 2) then
				local x, y = 484 + q % 6 * 128, 136 + floor(q / 6) * 132 - Z.rsc
				if y > 0 and y < 676 then
					if on then B(x - 5, y - 5, 130, 134, BLUE, 1, 0, win); B(x - 2, y - 2, 124, 128, W, 1, 0, win) end
					B(x, y, 120, 124, on and RED or {30, 26, 36}, 1, 0, win); face(q, x + 12, y + 1, 96, false, nil, win)
					B(x, y + 98, 120, 26, on and W or {12, 11, 16}, 1, 0, win); B(x, y + 98, 3, 26, RED, 1, 0, win)
					local n = FT[q + 1].name:upper()
					T(n, x + 9, y + 116, fit(n, 12, 104), on and INK or W, 1, 1, win); T(string.format('%03d', q + 1), x + 6, y + 14, 10, on and W or GREY, 1, 1, win)
				end
			end
		end end
		bar(Z.rsc / 132, math.ceil(#FT / 6), 4.1, 1256, 136, 530)
		hints({{'PAD', 'MOVE'}, {'A', 'OPEN'}, {'UP', 'NEXT TAB'}, {'B', 'BACK'}})
	elseif tb == 2 then
		local s = Z.SER[Z.ru + 1]
		local l = {}
		for q, f in ipairs(FT) do if f.series == s then l[#l + 1] = q - 1 end end
		frame()
		for q = min(3, #l), 1, -1 do P('ru' .. q, l[q], ({270, 150, 390})[q], 462, q == 1 and 300 or 240, {top = 4.6, pop = 2, fx = q > 1 and 'd60' or nil, key = Z.rk, w = {40, 100, 470, 463}}) end
		plate('UNIVERSE ' .. string.format('%02d', Z.ru + 1), s, #l .. (#l == 1 and ' fighter' or ' fighters'), {{'NUMBER', string.format('%02d', Z.ru + 1) .. ' / ' .. #Z.SER}, {'FIGHTERS', #l}, {'SHARE OF THE CAST', floor(#l / #FT * 100 + .5) .. '%'}})
		local want = clamp(Z.ru * 50 - 200, 0, max(0, #Z.SER * 50 - 536))
		Z.rsu = (Z.rsu or want) + (want - (Z.rsu or want)) * .25
		for q, v in ipairs(Z.SER) do
			local y, on = 138 + (q - 1) * 50 - Z.rsu, q - 1 == Z.ru
			if y > 80 and y < 676 then
				if on then B(480, y - 3, 768, 50, BLUE, 1, 0, win); B(484, y, 760, 44, W, 1, 0, win) else B(484, y, 760, 44, {24, 21, 29}, 1, 0, win) end
				B(484, y, 4, 44, RED, 1, 0, win); T(string.format('%02d', q), 504, y + 28, 15, on and RED or GREY, 1, 1, win); local n = v:upper(); T(n, 544, y + 28, fit(n, 17, 330), on and INK or W, 1, 1, win)
				T(Z.SERN[v].n, 906, y + 28, 17, on and RED or GOLD, 0, 1, win)
				local c = 0
				for k, f in ipairs(FT) do if f.series == v and c < 8 then face(k - 1, 934 + c * 38, y + 3, 38, false, nil, win); c = c + 1 end end
			end
		end
		bar(Z.rsu / 50, #Z.SER, 10.7, 1256, 136, 530)
		hints({{'UP DOWN', 'MOVE'}, {'A', 'FIGHTERS'}, {'LEFT RIGHT', 'TAB'}, {'B', 'BACK'}})
	else
		local g = Z.rs
		local function shot(i, x, y, w, h, wd) local t = ART['g_pic' .. i]; local pw, ph = t[5] / t[7], t[6] / t[7]; local k = max(w / pw, h / ph); D('g_pic' .. i, x + (w - pw) / 2, y + (h - ph) / 2, {s = k, w = {x, max(y, 134), x + w, min(y + h, 672)}}) end
		BO(56, 150, 400, 230, INK, W, 3); shot(g, 59, 153, 394, 224); B(56, 386, 300, 5, RED); B(362, 386, 40, 5, BLUE)
		plate('STAGE ' .. string.format('%02d', g + 1), ST[g + 1], 'A place to fight', {{'NUMBER', string.format('%02d', g + 1) .. ' / ' .. #ST}, {'MADE BY', ART_BY[g + 1] ~= '' and ART_BY[g + 1]:upper() or 'ZENITH CLASH'}, {'VIEW', 'FREE CAMERA'}})
		local top = clamp(floor(g / 2), 0, floor((#ST - 1) / 2) - 1)
		for i = top * 2, min(#ST - 1, top * 2 + 3) do
			local x, y, on = 490 + i % 2 * 380, 146 + (floor(i / 2) - top) * 250, i == g
			if on then B(x - 7, y - 7, 374, 240, BLUE); B(x - 3, y - 3, 366, 232, W) end
			shot(i, x, y, 360, 190); B(x, y + 190, 360, 36, on and W or {12, 11, 16}); B(x, y + 190, 4, 36, RED); T(ST[i + 1]:upper(), x + 16, y + 214, 17, on and INK or W); T(string.format('%02d', i + 1), x + 346, y + 214, 15, RED, -1)
		end
		hints({{'PAD', 'MOVE'}, {'A', 'LOOK AROUND'}, {'UP', 'NEXT TAB'}, {'B', 'BACK'}})
	end
	foot('ROSTER', 'WIKI  /  THE ROSTER')
end
local function tab(d) Z.rt = wrap(Z.rt - 1 + d, 3) + 1; Z.rk = Z.F; sfx('slide') end
KEYS.roster = function(k)
	if Z.view then
		if k.back then sfx('back'); Z.view = nil
		elseif k.L or k.R then Z.vw = clamp(Z.vw + k.v * .25, 0, 1); sfx('move')
		elseif k.U or k.D then Z.rs = wrap(Z.rs + k.v, #ST); Z.view = Z.F; sfx('slide') end
		return
	end
	if k.back then
		sfx('back')
		if Z.backTo then return dots(function() Z.show('config'); Z.foc = false end) end
		return dots('wiki')
	elseif k.lb then return tab(-1) elseif k.rb then return tab(1) end
	local a, n, w = ({'wk', 'ru', 'rs'})[Z.rt], ({#FT, #Z.SER, #ST})[Z.rt], ({6, 1, 2})[Z.rt]
	local o = Z[a]
	if k.ok then
		if Z.rt == 1 then sfx('ok'); Z.fromRoster = true; local b = Z.fromRoster; dots(function() Z.show('chars'); Z.fromRoster = b end)
		elseif Z.rt == 2 then sfx('ok'); for q, f in ipairs(FT) do if f.series == Z.SER[Z.ru + 1] then Z.wk = q - 1; break end end; Z.rt = 1; Z.rk = Z.F
		else sfx('pick'); Z.view = Z.F; Z.vx, Z.vw = .5, .5 end
		return
	end
	if w == 1 then
		if k.U or k.D then Z[a] = wrap(o + k.v, n) elseif k.v ~= 0 then return tab(k.v) end
	elseif k.L or k.R then Z[a] = wrap(o + k.v, n)
	elseif k.D then if o + w < n then Z[a] = o + w elseif floor(o / w) < floor((n - 1) / w) then Z[a] = n - 1 end
	elseif k.U then if o >= w then Z[a] = o - w else return tab(1) end end -- the touch pad has no LB RB in the menus: up from the first row changes the tab
	if Z[a] ~= o then Z.rk = Z.F; sfx('move') end
end
