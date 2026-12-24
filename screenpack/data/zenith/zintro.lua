-- ZENITH CLASH opening: ten seconds of real fighters doing their real attacks, cut on the beat of our battle track. Any button skips it.
local Z = ZENITH
local D, B, T, TW, P, face, sfx, C, FT = Z.D, Z.B, Z.T, Z.TW, Z.P, Z.face, Z.sfx, Z.C, Z.FT
local clamp, ease, anim = Z.clamp, Z.ease, Z.anim
local floor, min, max, sin = math.floor, math.min, math.max, math.sin
local W, RED, BLUE, GOLD, INK = C.W, C.RED, C.BLUE, C.GOLD, C.INK
local BEAT = 3600 / 181 -- frames in one beat of the track
local ID = {}
for i, f in ipairs(FT) do ID[f.id] = i - 1 end
local function who(id) return ID[id] or 0 end
-- fighter, stage picture, side (1 left, -1 right), panel colour, how large if the attack is a tall one
local CARDS = {
	{who 'db_goku', 4, 1, RED}, {who 'naruto_naruto', 6, -1, BLUE}, {who 'jjk_gojo_stardust', 0, 1, BLUE}, {who 'op_luffy_gear5_v2', 3, -1, RED, 5.4},
	{who 'bleach_ichigo_tybw', 1, 1, RED}, {who 'fate_saber_forms', 11, -1, BLUE}, {who 'ds_rengoku', 17, 1, RED}, {who 'jjk_sukuna_stardust', 9, -1, RED}}
local TEAM = {{who 'naruto_naruto', who 'db_goku'}, {who 'jjk_sukuna_stardust', who 'bleach_ulquiorra'}}
local ORDER = {}
for i = 0, #FT - 1 do ORDER[i + 1] = (i * 23) % #FT end -- the same anime never sits side by side
local FIRST, WALL, LOGO, LAST = 4, 24, 28, 32 -- beats

local function flash(e, n, a) if e < n then B(0, 0, 1280, 720, W, (a or 1) * (1 - e / n)) end end
-- a stage picture filling the screen, z = how far in
local function pic(st, z, px, dark)
	local t = Z.art['g_pic' .. st]
	local an = anim('stage', 0, t[2], 1)
	local s = 1280 * z / t[5]
	animSetXShear(an, 0)
	animSetWindow(an, 0, 0, 1280, 720)
	animSetScale(an, s, s)
	animSetPos(an, 640 - 640 * z + (px or 0), 360 - t[6] * s / 2)
	animDraw(an)
	B(0, 0, 1280, 720, INK, dark)
end
local function ring(x, y, e, n, size)
	if e < 0 or e >= n then return end
	local p = 1 - (1 - e / n) ^ 2
	for _, r in ipairs({{31, 1}, {30, .6}}) do
		local an = anim('zfx', r[1], 0, (1 - p) * (r[1] == 30 and .45 or 1))
		local s = size * r[2] * (.1 + p) / 200
		animSetWindow(an, 0, 0, 1280, 720)
		animSetScale(an, s, s)
		animSetPos(an, x, y)
		animDraw(an)
	end
end
local function lines(e, side, a)
	for i = 0, 15 do
		local l = 160 + (i * 97) % 340
		local x = (i * 211 + e * (34 + i % 5 * 9)) % (1280 + l) - l
		B(side > 0 and x or 1280 - x - l, 24 + (i * 173) % 680, l, i % 3 == 0 and 4 or 2, W, a)
	end
end
local function card(c, e, n)
	local k, side = c[1], c[3]
	local f, q = FT[k + 1], ease(e / 11)
	local nm = f.name:upper():gsub('%s*%b()', '')
	pic(c[2], 1.22 - .0022 * e, side * (-24 + e * 1.1), .42)
	-- the leaning colour panel behind the fighter
	local px = side > 0 and -330 + (1 - q) * -760 or 700 + (1 - q) * 900
	B(px, 0, 760, 720, c[4], .94, .22); B(side > 0 and px + 772 or px - 26, 0, 14, 720, W, 1, .22)
	T(nm, side > 0 and 1300 or -20, 300, min(250, 250 * 900 / TW(nm, 250)), W, side > 0 and -1 or 1, .1)
	lines(e, side, .32)
	P('intro', k, (side > 0 and 330 or 950) + side * e * .8, 712, 640, {top = 12, z = c[5], pose = true, loop = true, flip = side < 0, pop = side > 0 and 2 or 1, key = 'i' .. c[2]})
	-- the name
	local s = min(92, 92 * 560 / TW(nm, 92))
	local w = TW(nm, s) + 60
	local x = side > 0 and 1230 - w + (1 - q) * 700 or 50 - (1 - q) * 700
	B(x, 548, w, 92, INK, .92, .1); B(x, 640, w, 7, side > 0 and GOLD or W, 1, .1)
	T(nm, x + 30, 548 + 46 + s * .36, s, W)
	T(f.series:upper(), x + 14, 536, 20, GOLD)
	flash(e, 5)
end
local function clash(e)
	local hit = floor(BEAT * 2)
	local z = e - hit
	pic(2, z < 0 and 1.05 + .002 * e or 1.25 - .0015 * z, z >= 0 and z < 14 and sin(z * 2.6) * (14 - z) or 0, z >= 0 and z < 9 and .1 or .3)
	local run = clamp(e / hit, 0, 1) ^ 1.7
	lines(e, 1, .25); lines(e + 60, -1, .25)
	local fx = z >= 0 and z < 5 and 'white' or nil
	local back = z > 8 and (z - 8) * 1.4 or 0
	for i = 2, 1, -1 do
		local d = i == 2 and 190 or 0
		local fy = i == 2 and 640 or 700
		P('il' .. i, TEAM[1][i], -260 - d + run * 730 - back, fy, i == 2 and 430 or 520, {top = 10, pose = z >= -8, loop = true, fx = fx or (i == 2 and 'd60' or nil), key = z >= -8 and 'h' or 'r'})
		P('ir' .. i, TEAM[2][i], 1540 + d - run * 730 + back, fy, i == 2 and 430 or 520, {top = 10, flip = true, pose = z >= -8, loop = true, fx = fx or (i == 2 and 'd60' or nil), key = z >= -8 and 'h' or 'r'})
	end
	ring(640, 430, z, 30, 1100); ring(640, 430, z - 7, 26, 700)
	if z >= 0 then
		local p = ease(z / 12)
		local s = 150 * (2.2 - 1.2 * p)
		T('TAG 2V2', 646, 236, s, INK, 0, p); T('TAG 2V2', 640, 230, s, W, 0, p)
	end
	flash(e, 5); if z >= 0 then flash(z, 9) end
end
local function wall(e)
	B(0, 0, 1280, 720, INK)
	local n = 0
	for r = 0, 4 do
		for c = 0, 13 do
			local k = ORDER[(r * 14 + c) % #ORDER + 1]
			local d = e - (c + r * 2) * 1.2
			if d > 0 then
				local x = -70 + c * 108 + (r % 2 == 0 and 1 or -1) * e * .8
				local y = -4 + r * 146
				local q = ease(d / 8)
				B(x, y, 102, 140, (c + r) % 3 == 0 and RED or (c + r) % 3 == 1 and BLUE or {38, 34, 46}, .9 * q, .12)
				face(k, x + 8, y + 22 + (1 - q) * 40, 92, false, d < 5 and 'white' or nil, nil, q)
				n = n + 1
			end
		end
	end
	local q = ease((e - 14) / 10)
	if e > 14 then
		B(0, 280, 1280 * q, 160, INK, .95, .1); B(0, 440, 1280 * q, 8, RED, 1, .1)
		T(#FT .. ' FIGHTERS', 640, 402, 124, W, 0, q)
	end
	flash(e, 5)
end
local function logo(e)
	D('t_bg')
	D('t_fl' .. floor(Z.F / 12) % 8)
	D('t_bars')
	local p = clamp(e / 9, 0, 1)
	local sh = e >= 9 and e < 22 and sin(e * 2.4) * (22 - e) * .9 or 0
	D('t_logo', sh, sh * .5, {s = 3.2 - 2.2 * p * p, a = min(1, e / 6)})
	ring(640, 260, e - 9, 34, 1500); ring(640, 260, e - 14, 26, 900)
	if e >= 9 then flash(e - 9, 12, .9) end
	D('t_sub', 0, 0, {a = clamp((e - 40) / 12, 0, 1)})
	flash(e, 4)
end
-- what is heard, on which beat
local CUES = {{0, 'whoosh'}, {FIRST - .4, 'beam'}, {20, 'whoosh'}, {22, 'hit'}, {22.05, 'ko'}, {WALL, 'slide'}, {WALL + .8, 'vs'}, {LOGO, 'whoosh'}, {LOGO + .45, 'ko'}}
for i = 0, 7 do CUES[#CUES + 1] = {FIRST + i * 2, i % 2 == 0 and 'swing' or 'hit'} end

Z.ENTER.intro = function() Z.only('title', 'stage', 'zfx'); Z.cue = {} end
Z.DR.intro = function(e)
	local b = e / BEAT
	for i, c in ipairs(CUES) do if b >= c[1] and not Z.cue[i] then Z.cue[i] = true; sfx(c[2]) end end
	if b < FIRST then
		-- two shapes face each other in the dark
		pic(9, 1.3 - .001 * e, 0, .72)
		local q = ease(e / 40)
		P('ia', TEAM[1][2], -40 + 370 * q, 690, 560, {top = 10, fx = 'd42', key = 'o'}); P('ib', TEAM[2][1], 1320 - 370 * q, 690, 560, {top = 10, fx = 'd42', flip = true, key = 'o'})
		local h = 360 - 270 * ease(e / 34)
		B(0, 0, 1280, h, {0, 0, 0}); B(0, 720 - h, 1280, h, {0, 0, 0})
		local a = clamp((e - 14) / 10, 0, 1) * clamp((FIRST * BEAT - e) / 6, 0, 1)
		T('WHO REACHES THE ZENITH?', 640, 384, 58 + e * .06, W, 0, a)
	elseif b < 20 then
		local i = floor((b - FIRST) / 2)
		card(CARDS[i + 1], floor(e - (FIRST + i * 2) * BEAT), BEAT * 2)
	elseif b < WALL then clash(floor(e - 20 * BEAT))
	elseif b < LOGO then wall(floor(e - WALL * BEAT))
	else logo(floor(e - LOGO * BEAT)) end
	if b >= LAST and Z.cur == 'intro' and not Z.busy then Z.endIntro() end
end
-- the title starts where the opening ends, with the logo already in its place
function Z.endIntro() Z.show('title'); Z.t0 = Z.F - 60 end
Z.KEYS.intro = function(k) if k.any or k.back then sfx('start'); Z.endIntro() end end
