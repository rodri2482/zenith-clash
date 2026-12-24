-- ZENITH CLASH: MISSIONS (twelve small goals) and CROWD BATTLE (one fighter against an army of shadow soldiers, chars/addon_zc_crowd)
local Z = ZENITH
local D, B, BO, T, TW, P, face, crumb, sfx, go, C, FT = Z.D, Z.B, Z.BO, Z.T, Z.TW, Z.P, Z.face, Z.crumb, Z.sfx, Z.go, Z.C, Z.FT
local wrap, clamp, ease, DR, KEYS, ENTER, G = Z.wrap, Z.clamp, Z.ease, Z.DR, Z.KEYS, Z.ENTER, Z.fg
local floor, min, max = math.floor, math.min, math.max
local W, RED, BLUE, GOLD, GREY, INK = C.W, C.RED, C.BLUE, C.GOLD, C.GREY, C.INK
local PANEL, LINE, DIM = {16, 15, 20}, {45, 41, 52}, {109, 102, 118}

----------------------------------------------------------------- the goals
-- num: counts up to goal and is done at once.  ok: asked after a win.  ai 1 to 8.  pow: starts with full energy.  evo: only fighters who change form
local function best() return G.best[1] end
local L = {
	{'FIRST STEP', 'Win a fight.', ai = 1},
	{'CHAIN REACTION', 'Land 15 hits in one combo.', ai = 2, goal = 15, num = best},
	{'QUICK WORK', 'Win in 40 seconds.', ai = 2, time = 40},
	{'STILL STANDING', 'Win with half of your life left.', ai = 4, ok = function() return G.mlife >= .5 end},
	{'BEHIND YOU', 'Dodge twice: press RB while you are being hit.', ai = 5, goal = 2, pow = true, num = function() return G.escN[1] end},
	{'BREAK FREE', 'Burst out of a combo: hold BLOCK and press RB.', ai = 5, goal = 1, pow = true, num = function() return G.escN[2] end},
	{'DOUBLE POWER', 'Use 2 supers in one fight.', ai = 3, goal = 2, pow = true, num = function() return G.n_sup end},
	{'SOUL DESTROY', 'Break a third of the life bar with a super.', ai = 3, goal = 1, pow = true, num = function() return G.n_sd end},
	{'TRUE FORM', 'Change form with EVO, then win.', ai = 4, evo = true, pow = true, ok = function() return G.n_evo > 0 end},
	{'TAG TEAM', 'Win 2 against 2 and swap fighters twice.', ai = 3, n = 2, ok = function() return G.n_tag >= 2 end},
	{'UNTOUCHABLE', 'Win and keep three quarters of your life.', ai = 5, ok = function() return G.mlife >= .75 end},
	{'THE FINAL TEST', 'Beat Satoru Gojo at his strongest.', ai = 8, foe = 12}}
Z.missions = L
local function done(i) return floor(Z.set.mdone / 2 ^ (i - 1)) % 2 == 1 end
local function count() local n = 0; for i = 1, #L do if done(i) then n = n + 1 end end return n end
local function mark(i) if not done(i) then Z.set.mdone = Z.set.mdone + 2 ^ (i - 1); Z.save(); return true end end
local FACES = {57, 9, 21, 18, 0, 13, 16, 15, 58, 4, 12, 12}
local function xc(i) local m = L[i]; return {m[1], FACES[i], m.n or 1, 'freebattle', n = m.n or 1, time = m.time or 99, m = m, i = i} end
local CW = {{30, 99}, {60, 180}, {100, 300}}
Z.mni, Z.cwi = 1, 1

----------------------------------------------------------------- shared pieces of the two screens
local function head(t, sub)
	D('bg_dark')
	T(t, 47, 88, 66, RED); T(t, 42, 83, 66)
	B(44, 101, 200, 8, RED, 1, .2); B(252, 99, 26, 8, BLUE, 1, .2)
	T(sub, 300, 109, 15, GREY)
end
local function plate(t, d, x, y, w)
	B(x, y + 26, w, 50, RED); B(x, y, TW(t, 17) + 34, 28, W, 1, .21)
	T(t, x + 13, y + 21, 17, INK); T(d, x + 18, y + 58, 17, W, 1, 1, nil, true)
end
local function tick(x, y, s, c) -- a check mark made of two leaning bars
	for i = 0, 5 do B(x + i * s / 14, y + s * .55 + i * s / 14, s / 6, s / 5, c) end
	for i = 0, 10 do B(x + s * .42 + i * s / 14, y + s * .82 - i * s / 14, s / 6, s / 5, c) end
end

----------------------------------------------------------------- missions
ENTER.missions = function() Z.st = Z.F; Z.xc = nil; Z.need = 0 end
DR.missions = function()
	local s, m, e = Z.mni, L[Z.mni], Z.F - Z.st
	head('MISSIONS', count() .. ' OF ' .. #L .. ' CLEARED')
	for i, v in ipairs(L) do
		local c, r, on, ok = floor((i - 1) / 6), (i - 1) % 6, i == s, done(i)
		local x, y = 44 + c * 366 + (on and 5 or 0), 138 + r * 68
		if on then BO(x - 4, y - 4, 356, 64, RED, BLUE, 4, .12) else BO(x, y, 348, 56, PANEL, LINE, 2, .12) end
		T(string.format('%02d', i), x + 20, y + 37, 24, on and W or RED)
		local z = min(21, 21 * 226 / TW(v[1], 21))
		T(v[1], x + 62, y + 36, z, (on or ok) and W or {190, 186, 198})
		if ok then tick(x + 306, y + 15, 26, on and W or GOLD) else BO(x + 306, y + 17, 22, 22, on and RED or PANEL, on and W or DIM, 2, .12) end
	end
	-- the chosen one
	B(812, 138, 426, 408, {13, 12, 17}, .92); B(812, 138, 426, 4, RED)
	for q = 0, 20 do B(812 + q * 20.3, 470 - q * 5, 20.3, 76 + q * 5, RED, .9) end
	P('mis', xc(s)[2], 1044, 540, 330, {top = 6.4, pose = true, loop = true, pop = 1, key = Z.st, w = {814, 142, 1236, 545}})
	T(string.format('%02d', s), 1222, 214, 76, W, -1, .2)
	B(832, 160, 8, 8, GOLD); T('LEVEL', 848, 169, 14, GREY)
	for q = 1, 8 do B(910 + q * 11, 158, 8, 11, q <= m.ai and GOLD or LINE, 1, .2) end
	T(m.time and m.time .. ' SECONDS' or '99 SECONDS', 832, 198, 15, GREY)
	if m.pow then T('FULL ENERGY AT THE START', 832, 222, 15, {31, 199, 154}) end
	if m.evo then T('FIGHTERS WITH EVO ONLY', 832, 246, 15, {31, 199, 154}) end
	if m.n then T('2 AGAINST 2', 832, 246, 15, {31, 199, 154}) end
	local k = ease(clamp(e / 12, 0, 1))
	plate(m[1], m[2], 44 - 30 * (1 - k), 566, 1194 * (.5 + .5 * k))
	crumb({'MAIN MENU', 'MISSIONS'}, 1246, 20, true)
	D('h_cards')
end
KEYS.missions = function(k)
	local i = Z.mni - 1
	local c, r = floor(i / 6), i % 6
	if k.U or k.D then r = wrap(r + k.v, 6) elseif k.v ~= 0 then c = 1 - c
	elseif k.back then sfx('back'); return Z.home()
	elseif k.ok then
		sfx('ok')
		Z.xc = xc(Z.mni)
		Z.n, Z.need, Z.picks, Z.team = Z.xc.n, Z.xc.n, {}, Z.xc.n > 1 and 3 or 0
		Z.ci = Z.xc[2]
		return Z.dotsTo('select')
	end
	if c * 6 + r ~= i then Z.mni = c * 6 + r + 1; Z.st = Z.F; sfx('move') end
end
local function foes() -- fills the other side and picks a stage
	local x, p = Z.xc, Z.picks
	while #p > x.n do table.remove(p) end
	for i = 1, x.n do
		local k = x.m.foe
		while not k or (k ~= x.m.foe and (k == p[1] or k == p[2] or k == p[3])) do k = Z.any() end
		p[#p + 1] = k
	end
	Z.sg = math.random(0, #Z.STNAMES - 2)
end
function Z.missionGo() foes(); Z.fight() end

----------------------------------------------------------------- crowd battle
local function clock(s) return s >= 60 and floor(s / 60) .. ' MIN ' .. string.format('%02d', s % 60) or s .. ' SECONDS' end
ENTER.crowd = function() Z.st = Z.F; Z.xc = nil; Z.need = 0 end
DR.crowd = function()
	local e = Z.F - Z.st
	head('CROWD BATTLE', 'ONE FIGHTER AGAINST AN ARMY')
	for i, v in ipairs(CW) do
		local on = i == Z.cwi
		local x, y, w, h = 44 + (i - 1) * 404, on and 132 or 142, 386, on and 420 or 400
		if on then B(x - 5, y - 5, w + 10, h + 10, BLUE) end
		B(x, y, w, h, on and RED or PANEL); B(x + 4, y + 4, w - 8, h - 124, {13, 12, 17}, .96)
		for q = 0, 6 do B(x + 4, y + 4 + (h - 124) * (.3 + q * .1), w - 8, (h - 124) * .1, {30, 34, 120}, (q + 1) * (on and .07 or .035)) end
		local win = {x + 4, y + 4, x + w - 4, y + h - 120}
		-- more soldiers, more figures
		for q = ({3, 5, 8})[i], 1, -1 do
			local s = q % 2 == 0 and 1 or -1
			P('cw' .. i .. q, 1000, x + w / 2 + s * floor(q / 2) * (i == 3 and 38 or 48), y + h - 124 + 8 - floor(q / 2) * 5, 280 - floor(q / 2) * 16, {top = 5, w = win, flip = s > 0, a = on and 1 or .5, pose = on and q == 1, loop = true, key = on and Z.st or 0})
		end
		T(v[1], x + 20, y + h - 32, 92, W); T('SOLDIERS', x + 26 + TW(v[1], 92), y + h - 32, 28, on and W or GREY)
		local b = Z.set['c' .. v[1]]
		T(b > 0 and 'BEST  ' .. clock(b) or 'NOT BEATEN YET', x + 24, y + h - 10, 14, b > 0 and GOLD or on and {255, 190, 206} or DIM)
	end
	local k = ease(clamp(e / 12, 0, 1))
	plate(CW[Z.cwi][1] .. ' SOLDIERS', 'Beat them all in ' .. clock(CW[Z.cwi][2]):lower() .. '. Each one you beat gives a little life back. The last one is a captain.', 44 - 30 * (1 - k), 570, 1194 * (.5 + .5 * k))
	crumb({'MAIN MENU', 'CROWD BATTLE'}, 1246, 20, true)
	D('h_cards')
end
KEYS.crowd = function(k)
	if k.v ~= 0 then Z.cwi = wrap(Z.cwi - 1 + k.v, #CW) + 1; Z.st = Z.F; sfx('slide')
	elseif k.back then sfx('back'); Z.home()
	elseif k.ok then
		if not Z.REF[1000] then sfx('low') return end -- the soldiers' files are not there
		sfx('ok')
		local v = CW[Z.cwi]
		Z.xc = {v[1] .. ' SOLDIERS', 45, 1, 'freebattle', n = 1, crowd = v[1], time = v[2]}
		Z.n, Z.need, Z.picks, Z.team, Z.ci = 1, 1, {}, 0, Z.set.prof
		Z.dotsTo('select')
	end
end

----------------------------------------------------------------- during the fight
-- the right side of the display: how many soldiers are left
function Z.crowdHud(d, dy)
	local n = G.xc.crowd
	local ko = clamp(G.ko or 0, 0, n)
	local o = G.koAt and Z.F - G.koAt or 99
	face(1000, 1156, -1 + dy, 96, true, nil)
	D('x_frame1', 0, dy, nil)
	local x, w = 662, 448
	local f = 1 - ko / n
	D('x_red1', 0, dy); D('x_gold1', 0, dy, {w = {1280 - 170 - w * f, -200, 1280 - 170, 720}})
	T(n - ko, 1104, 94, 46 * (o < 8 and 1 + .3 * (1 - o / 8) or 1), o < 8 and GOLD or W, -1)
	local tw = TW(n - ko, 46)
	T(n - ko == 1 and 'SOLDIER LEFT' or 'SOLDIERS LEFT', 1094 - tw, 92, 20, W, -1)
	T('SHADOW ARMY', 1094 - tw, 70, 13, GREY, -1)
end
local function strip(t, a, col) -- the goal under the clock
	local y = Z.set.fps == 1 and 148 or 123
	local w = TW(t, 15) + (a and TW(a, 15) + 18 or 0) + 36
	B(640 - w / 2, y, w, 25, INK, .85, .3); B(640 - w / 2, y + 25, w, 3, col or RED, 1, .3)
	T(t, 640 - w / 2 + 20, y + 18, 15); if a then T(a, 640 + w / 2 - 16, y + 18, 15, GOLD, -1) end
end
function Z.missionRun(a, b, rs, dy)
	local x = G.xc
	local m = x.m
	if not G.mset and rs < 2 and b.on.pn then
		G.mset = true
		if x.crowd then player(b.on.pn); mapSet('_cw_total', x.crowd)
		else for _, q in ipairs(b.m) do if q.pn and player(q.pn) then setAILevel(m.ai) end end end
	end
	if rs == 2 and not G.mpow then
		G.mpow = true
		if m and m.pow then for _, q in ipairs(a.m) do if q.pn and player(q.pn) then setPower(powerMax()) end end end
	end
	if rs == 2 or rs == 3 then G.mlife = a.on.life; for _, q in ipairs(a.m) do if q.life < G.mlife then G.mlife = q.life end end end
	if x.crowd then
		if player(b.on.pn) then
			local n = map('_cw_ko')
			if n > (G.ko or 0) then G.koAt = Z.F; if n % 10 == 0 and n < x.crowd then G.ten = {n, Z.F}; sfx('full') end end
			G.ko = max(G.ko or 0, n)
		end
		if G.ten and Z.F - G.ten[2] < 70 and G.up == 0 then
			local e = Z.F - G.ten[2]
			T(G.ten[1] .. ' DOWN!', 640, 250, 58 * (1 + .5 * (1 - ease(e / 8))), W, 0, e > 50 and 1 - (e - 50) / 20 or 1)
		end
		return
	end
	local v = m.num and min(m.goal, m.num()) or nil
	if G.up < 1 and not G.goal then strip(m[2]:upper(), v and v .. ' / ' .. m.goal or nil) end
	if v and v >= m.goal and not G.goal and (rs == 2 or rs == 3) then G.goal = Z.F; mark(x.i); sfx('cup') end
	if G.goal then
		local e = Z.F - G.goal
		local k = ease(clamp(e / 12, 0, 1))
		B(0, 300, 1280 * k, 96, INK, .92); B(0, 300, 1280 * k, 6, GOLD); B(1280 - 1280 * k, 390, 1280 * k, 6, RED)
		T('MISSION CLEAR', 640 + 500 * (1 - k), 372, 64, W, 0)
		if e == 130 then endMatch() end
	end
end

----------------------------------------------------------------- afterwards
function Z.missionEnd(r, w)
	local x = G.xc
	local m, good, note = x.m
	if x.crowd then
		good = (G.ko or 0) >= x.crowd and w == 1
		if good then
			local s, k = max(1, floor(G.time / 60)), 'c' .. x.crowd
			note = clock(s)
			if Z.set[k] == 0 or s < Z.set[k] then Z.set[k] = s; Z.save(); note = note .. '   -   NEW BEST' end
		else note = (G.ko or 0) .. ' OF ' .. x.crowd .. ' BEATEN' end
	else
		good = G.goal ~= nil or m.num and m.num() >= m.goal or (not m.num and w == 1 and (not m.ok or m.ok()))
		if good then mark(x.i) end
		note = count() .. ' OF ' .. #L .. ' MISSIONS CLEARED'
	end
	local btn = x.crowd and {'REMATCH', 'CHANGE FIGHTERS', 'BACK TO MENU'} or good and (x.i < #L and {'NEXT FIGHT', 'BACK TO MENU'} or {'BACK TO MENU'}) or {'TRY AGAIN', 'CHANGE FIGHTERS', 'BACK TO MENU'}
	local all = good and not x.crowd and count() == #L
	Z.res = {head = good and (all and 1 or 0) or 2, who = {unpack(G.l1)}, foe = G.l2[1], s1 = x.crowd and G.ko or good and 1 or 0, s2 = x.crowd or good and 0 or 1, dmg = floor(G.dmg[1]), best = G.best[1], time = floor(G.time / 60), btn = btn,
		call = good and (all and 'winner' or 'win') or 'lose', good = good, note = note, stamp = x.crowd and (good and 'ARMY DEFEATED' or 'THE ARMY WINS') or good and 'MISSION CLEAR' or 'MISSION FAILED'}
	Z.cur, Z.track, Z.t0 = 'black', nil, Z.F
	Z.go('win', ({winner = 'WINNER', win = 'YOU WIN', lose = 'YOU LOSE'})[Z.res.call], x.crowd and 11 or 10)
	Z.run()
	local p = Z.res.pick
	if p == 'REMATCH' or p == 'TRY AGAIN' then Z.rematch = true return r end
	start.exit = true
	if p == 'CHANGE FIGHTERS' then Z.next = 'select'; Z.ci = G.l1[1]
	elseif p == 'NEXT FIGHT' then
		local me = {unpack(G.l1)}
		Z.mni = x.i + 1
		Z.xc = xc(Z.mni)
		Z.n, Z.team = Z.xc.n, Z.xc.n > 1 and 3 or 0
		if #me == Z.xc.n and not (Z.xc.m.evo and FT[me[1] + 1].noevo ~= 0) then
			Z.picks = me
			foes()
			Z.launch = {xc = Z.xc, mode = 'freebattle', n = Z.n, team = Z.team, picks = {unpack(Z.picks)}, stage = Z.sg + 1, title = Z.xc[1]}
			Z.next = 'again'
		else Z.ci = me[1]; Z.next = 'select' end
	else Z.next = x.crowd and 'crowd' or 'missions' end
	return r
end
