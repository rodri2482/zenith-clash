-- ZENITH CLASH: starting fights, the fight display, the pause hand-over and what happens after a match
local Z = ZENITH
local D, B, BO, T, TW, P, face, sfx, C, FT, M = Z.D, Z.B, Z.BO, Z.T, Z.TW, Z.P, Z.face, Z.sfx, Z.C, Z.FT, Z.M
local clamp, ease = Z.clamp, Z.ease
local floor, min, max, abs = math.floor, math.min, math.max, math.abs
local W, RED, BLUE, GOLD, GREY, INK = C.W, C.RED, C.BLUE, C.GOLD, C.GREY, C.INK
local G = {}
Z.fg = G

----------------------------------------------------------------- starting a mode
local function list(p) local l = {}; for _, v in ipairs(start.p[p].t_selected) do l[#l + 1] = Z.IDX[v.ref] or 0 end return l end
local function put(side, picks, team)
	local p = start.p[side]
	p.teamMode, p.numChars, p.t_selected, p.t_selTemp, p.teamEnd, p.selEnd = team, #picks, {}, {}, true, true
	for i, k in ipairs(picks) do
		p.t_selected[i] = {ref = Z.REF[k], pal = start.f_selectPal(Z.REF[k]), pn = start.f_getPlayerNo(side, i)}
	end
end
function start.f_selectScreen()
	local L = Z.launch
	if not L or L.used then return false end
	L.used = true
	put(1, {unpack(L.picks, 1, L.n)}, L.team)
	if main.makeRoster then start.p[2].teamMode, start.p[2].numChars, start.p[2].teamEnd = L.team, L.n, true
	else put(2, {unpack(L.picks, L.n + 1, L.n * 2)}, L.team) end
	return true
end
-- the engine answers -1 until a button was really pressed, and then refuses to start a mode
local lastPad = getLastInputController
function getLastInputController() return math.max(1, lastPad() or 1) end
local function run()
	local L = Z.launch
	L.used, L.m1 = false, true
	main.f_default()
	local id = L.mode == 'teamarcade' and 'arcade' or L.mode
	local f = main.t_itemname[id]({{itemname = L.mode}}, 1)
	main.f_unlock(false)
	for _, k in ipairs({'challenger', 'continuescreen', 'hiscore', 'victoryscreen', 'winscreen', 'losescreen', 'demo', 'dialogue'}) do main.motif[k] = false end
	main.motif.vsscreen = true
	for k in pairs(main.storyboard) do main.storyboard[k] = false end
	main.orderSelect = {false, false}
	main.fightscreen.bars, main.fightscreen.mode = false, false
	main.charparam.arcadepath = false
	main.stageMenu = false
	main.selectMenu = {true, false}
	main.persistMusic = Z.set.fmusic == 0
	main.luaPath = 'data/zenith/fight.lua'
	Z.next = nil
	f()
	main.f_default()
	main.f_unlock(false)
end
-- one run of fights: called by fight.lua
function Z.fights()
	if not main.makeRoster then
		launchFight{continue = true, quickcontinue = true}
		setMatchNo(-1)
		return
	end
	for i = matchNo(), #start.t_roster do
		if start.t_roster[i][1] == -1 then return end
		local t = {}
		for _, v in ipairs(start.t_roster[i]) do t[#t + 1] = start.f_getCharData(v).char end
		main.f_tableShuffle(t)
		if not launchFight{p2char = t, p2numchars = #t, continue = true, quickcontinue = true} then return end
	end
	setMatchNo(-1)
end
local function enter(s)
	Z.busy, Z.out, Z.cur, Z.track, Z.wipe = true, nil, 'black', nil, nil
	Z.dots = {t0 = Z.F - 24, s = function() Z.show(s) end}
end
function Z.main()
	if not Z.begun then Z.begun = true; Z.show('title') end
	while true do
		Z.run()
		run()
		while Z.next == 'again' do run() end
		local s = Z.next or 'menu'
		Z.next = nil
		if Z.xc and s ~= 'select' and s ~= 'missions' and s ~= 'crowd' then Z.xc = nil end
		if Z.xc then Z.picks = {}; Z.need = s == 'select' and Z.xc.n or 0
		elseif s == 'select' then Z.picks = {}; if Z.need < 0 then Z.need = 0 end
		elseif s == 'menu' then Z.need = 0; if Z.cup and Z.cup.done then Z.cup = nil end end
		if not Z.xc and s == 'select' and Z.MC()[3] == 'R' then s = 'cards' end
		enter(s)
	end
end

----------------------------------------------------------------- engine steps we take over
local gw, cn = getWinnerTeam, continued
function getWinnerTeam() if Z.rematch then return 2 end return gw() end
function continued() if Z.rematch then return true end return cn() end
function start.f_setStage()
	local L = Z.launch
	local i = L.m1 and L.stage or Z.rematch and G.stage or math.random(1, #Z.STREF - 1) -- the last one is the training field, never drawn by chance
	-- MIX: half the fights play the theme of one of the two sides' anime, the others the stage's own music
	G.theme = nil
	if Z.set.fmusic == 2 and math.random() < .5 then
		local t = {}
		for _, k in ipairs(L.picks or {}) do for _, u in ipairs(k and FT[k + 1] and Z.UN[FT[k + 1].series] or {}) do t[#t + 1] = 'un_' .. u end end
		if #t > 0 then G.theme = t[math.random(#t)] end
	end
	main.persistMusic = Z.set.fmusic == 0 or G.theme ~= nil
	L.m1 = false
	G.stage = i
	local r = Z.stageRef(i)
	selectStage(r)
	main.f_preloadBoostStage(r)
	return r
end
-- missions and crowds: one round, their own clock
local rounds0 = start.f_setRounds
function start.f_setRounds(...)
	local r = rounds0(...)
	local x = Z.launch and Z.launch.xc
	if x then setMatchWins(1, 1); setMatchWins(2, 1); setRoundTime(x.time * 60) end
	return r
end
local function matchWins()
	if Z.launch and Z.launch.xc then return 1 end
	if gameMode('training') then return 0 elseif gameMode('survival') then return 1 end
	return gameOption(start.p[2].teamMode == 1 and 'Options.Simul.Match.Wins' or start.p[2].teamMode == 3 and 'Options.Tag.Match.Wins' or 'Options.Match.Wins')
end
local vs0 = start.f_selectVersus
function start.f_selectVersus(_, _, arg)
	Z.rematch = false
	local L = Z.launch
	local mode = M[Z.mi % #M + 1][1]
	for k in pairs(G) do if k ~= 'stage' then G[k] = nil end end
	G.l1, G.l2, G.team, G.team2, G.cup, G.mode = list(1), list(2), start.p[1].teamMode, start.p[2].teamMode, L.cup, mode
	G.n = #G.l1
	G.two, G.watch, G.train, G.surv = gameMode('versus'), gameMode('watch'), gameMode('training'), gameMode('survival')
	G.title = main.makeRoster and (G.surv and L.title .. '  ' .. matchNo() or L.title .. '  ' .. matchNo() .. ' / ' .. #start.t_roster) or L.title
	G.wins = matchWins()
	G.nolimit = main.roundTime < 0 and not L.xc
	G.xc = L.xc
	Z.only('vs', 'sel')
	motif.vs_screen.time = 99999
	motif.vs_screen.skip.key, motif.vs_screen.done.key, motif.vs_screen.cancel.key = {}, {}, {}
	Z.vk, Z.vsOn, Z.vsOut = Z.F, true, nil
	if not Z.dots then Z.dots = {t0 = Z.F - 25, done = true} end
	local r = vs0(true, {false, false}, arg)
	Z.vsOn = nil
	Z.only('hud')
	return r
end
hook.add('start.f_selectVersus', 'zenith', function()
	if not Z.vsOn then return end
	esc(false)
	Z.F = Z.F + 1
	local e = Z.F - Z.vk
	if e == 24 then Z.say('prep') end
	if e == 1 then sfx('vs'); Z.song('battle') end
	local ready = not loading()
	Z.vbar = min(ready and 1 or .92, (Z.vbar and e > 1 and Z.vbar or 0) + (ready and .03 or 1 / 170))
	Z.versus(G.l1, G.l2, e, Z.vbar)
	if ready and e > 150 and not Z.vsOut and not Z.dots then
		Z.vsOut = true
		Z.busy = false
		Z.dotsTo(function() motif.vs_screen.time = 0 end)
	end
	Z.transition()
end)
function Z.fightSong(now)
	if Z.force then return Z.song(Z.force) end
	if Z.set.fmusic == 0 then return Z.song('battle') end
	if Z.set.fmusic == 2 and G.theme then return Z.song(G.theme) end
	if now then playBgm({source = 'stagedef.bgm', interrupt = true}) end
	Z.track = 'stage'
end
local game0 = start.f_game
function start.f_game(common)
	Z.inFight = true
	Z.hudReset()
	Z.fightSong()
	local r = game0(common)
	Z.inFight = false
	Z.dots, Z.wipe, Z.busy = nil, nil, false
	if start.characterchange then start.characterchange = false; start.exit = true end
	if start.exit then Z.next = Z.next or 'menu'; return r end
	if G.xc then return Z.missionEnd(r, gw()) end
	local w = gw()
	if w == -1 or G.train then start.exit = true; Z.next = 'menu'; return r end
	if G.surv and w == 1 then return r end
	-- the result screen
	local st = getGameStats()
	local ms = st and (st.matches or st.Matches)
	st = ms and ms[#ms]
	local wn = st and (st.wins or st.Wins) or {}
	local a, b = wn[1] or (w == 1 and 1 or 0), wn[2] or (w == 2 and 1 or 0)
	if G.surv then a, b = matchNo() - 1, 1 end
	local pvp = G.two or G.watch
	local flip = pvp and w == 2
	local last = w == 1 and ((G.cup and Z.cup.r == 2) or (main.makeRoster and start.t_roster[matchNo() + 1] == nil))
	local who = {unpack(flip and G.l2 or G.l1)}
	local act = G.act and G.act[flip and 2 or 1] or 1
	if act > 1 and who[act] then who[1], who[act] = who[act], who[1] end
	local btn
	if G.cup then btn = w ~= 1 and {'TRY AGAIN', 'SAVE AND EXIT'} or last and {'BACK TO MENU'} or {'NEXT ROUND', 'SAVE AND EXIT'}
	elseif main.makeRoster then btn = w ~= 1 and {'TRY AGAIN', 'CHANGE FIGHTERS', 'MAIN MENU'} or last and {'BACK TO MENU'} or {'NEXT FIGHT', 'CHANGE FIGHTERS', 'MAIN MENU'}
	else btn = {'REMATCH', 'CHANGE FIGHTERS', 'MAIN MENU'} end
	Z.res = {head = (w ~= 1 and w ~= 2) and 3 or last and 1 or (w == 2 and not pvp) and 2 or 0, who = who, foe = (flip and G.l1 or G.l2)[1], s1 = flip and b or a, s2 = flip and a or b, dmg = floor(G.dmg[flip and 2 or 1]), best = G.best[flip and 2 or 1], time = floor(G.time / 60), btn = btn}
	local h = Z.res.head
	Z.res.call = h == 3 and 'over' or h == 2 and (G.surv and 'over' or 'lose') or G.dmg[flip and 1 or 2] < 1 and 'perfect' or (h == 1 or pvp) and 'winner' or 'win'
	if G.cup and w == 1 then
		if last then Z.cup.done = true; table.insert(Z.hall, Z.cup.me); Z.save() else Z.cupNext() end
	end
	Z.cur, Z.track, Z.t0 = 'black', nil, Z.F
	Z.go('win', ({winner = 'WINNER', win = 'YOU WIN', lose = 'YOU LOSE', over = 'GAME OVER', perfect = 'FLAWLESS VICTORY'})[Z.res.call], Z.mi % #M + 1)
	Z.run()
	local p = Z.res.pick
	if p == 'REMATCH' or p == 'TRY AGAIN' then
		if G.surv then Z.next = 'again'; start.exit = true else Z.rematch = true end
	elseif p ~= 'NEXT FIGHT' then
		start.exit = true
		Z.next = p == 'CHANGE FIGHTERS' and 'select' or p == 'NEXT ROUND' and 'cup' or 'menu'
	end
	return r
end

----------------------------------------------------------------- pause: the engine calls these three
function menu.f_init()
	esc(false)
	main.pauseMenuActive = true
	Z.pi, Z.pm, Z.foc, Z.pauseEnd, Z.busy, Z.out = 0, 0, false, nil, false, nil
	Z.dots, Z.wipe = nil, nil
	sfx('pause')
	Z.show('pause')
end
function menu.f_run()
	Z.frame(true)
	Z.juke()
	if Z.pauseEnd then main.pauseMenuActive = false; Z.cur = 'black' end
	return main.pauseMenuActive
end
function menu.f_reset()
	main.pauseMenuActive = false
	menu.itemname = ''
end

----------------------------------------------------------------- the fight display
function Z.hudReset()
	G.lag, G.pw, G.best, G.dmg, G.lf, G.act, G.combo, G.time, G.rib, G.up, G.busyT = {{}, {}}, {}, {0, 0}, {0, 0}, {{}, {}}, {1, 1}, {{}, {}}, 0, nil, 0, 0
	Z.clock = nil
	G.soul, G.sb, G.hurt, G.sup, G.spw = {{}, {}}, nil, {{}, {}}, {}, {}
	G.up = Z.set.cine == 1 and 1 or 0
	G.n_sup, G.n_sd, G.n_evo, G.n_tag, G.goal, G.crowd = 0, 0, 0, 0, nil, nil
	G.esc, G.escAt, G.escN = {}, {}, {0, 0}
	G.film, G.fb, G.fxAt, G.open, G.fm, G.slow, G.cs, G.cn = nil, 0, nil, nil, nil, 0, 0, 0
end
local function ribbon(i) G.rib = {i, Z.F}; if i == 0 then sfx('evo') elseif i == 2 then sfx('tag') elseif i == 3 then sfx('sup') end end
local function read(s) -- everything about one side
	local l, team = s == 1 and G.l1 or G.l2, s == 1 and G.team or G.team2
	local r = {m = {}, a = 1, team = team}
	local function one(pn, k, i)
		if not player(pn) then return end
		local q = {k = k, i = i, pn = pn, life = clamp(life() / max(1, lifeMax()), 0, 1), hp = max(0, life()), pow = power(), pmax = max(1000, powerMax()), alive = alive(), form = map('_zenith_evo'), esc = map('_zenith_esc'), mt = moveType(), out = standby(), st = stateNo(), combo = comboCount(), got = receivedDamage(), won = roundsWon(), first = firstAttack(), x = screenPosX(), y = screenPosY(), cust = inCustomState(), atk = moveType() == 'A', hurt = moveType() == 'H', ks = {inputTime('x'), inputTime('y'), inputTime('z')}}
		r.m[#r.m + 1] = q
		return q
	end
	if team == 2 then
		player(s)
		local c = clamp(memberNo(), 1, #l)
		one(s, l[c], c)
		for i = c + 1, #l do r.m[#r.m + 1] = {k = l[i], i = i, life = 1, pow = 0, pmax = 1000, out = true} end
	else for i, k in ipairs(l) do one(2 * (i - 1) + s, k, i) end end
	for i, q in ipairs(r.m) do if q.pn and not q.out and q.alive then r.a = i; break end end
	r.on = r.m[r.a]
	return r
end
local function wbar(name, s, x0, w, f, dy, dx) -- shows part of a bar, outer edge first
	dx = dx or 0
	if f <= 0 then return end
	local l = s == 1 and x0 or 1280 - x0 - w * f
	D(name, dx, dy, {w = {l + dx, -200, l + w * f + dx, 720}})
end
local function sideHud(s, d, dy)
	local p, X = s - 1, s == 1 and function(x) return x end or function(x) return 1280 - x end
	local q, col, A, f = d.on, s == 1 and RED or BLUE, s == 1 and 1 or -1, FT[d.on.k + 1]
	local function bx(x, y, w, h, c, a, k) B(s == 1 and x or 1280 - x - w, y + dy, w, h, c, a, s == 1 and k or -(k or 0)) end
	local function tx(t, x, y, z, c, a) T(t, X(x), y + dy, z, c, a or A) end
	-- bars
	local lag = G.lag[s][q.i] or q.life
	if lag < q.life then lag = q.life elseif d.foe.combo == 0 then lag = max(q.life, lag - .012) end
	G.lag[s][q.i] = lag
	local nm, sr = f.name:upper(), f.series:upper():sub(1, 24)
	local q0 = min(1, 296 / (TW(nm, 27) + TW(sr, 13)))
	local ns, ss = 27 * q0, 13 * q0
	local nw, sw = max(110, TW(nm, ns) + 34), TW(sr, ss) + 30
	local x2 = 184 + nw
	local hurt = q.life < (G.lf[s][q.i] or q.life)
	if hurt then G.ouch = G.ouch or {}; G.ouch[s] = Z.F end
	local o = G.ouch and G.ouch[s] and Z.F - G.ouch[s] < 24
	local jx = o and ((Z.F % 4 < 2) and 3 or -3) or 0
	face(q.k, (s == 1 and 28 or 1156) + jx, -1 + dy, 96, s == 2, o and Z.F % 8 < 4 and 'white' or not q.alive and 'd42' or nil)
	D('x_frame' .. p, 0, dy)
	wbar('x_red' .. p, s, 170, 448, lag, dy)
	if not (q.life <= .2 and Z.F % 30 < 12) then wbar('x_gold' .. p, s, 170, 448, q.life, dy) end
	local pc = q.pow / q.pmax * 4
	local mx = pc >= 4
	for i = 0, 3 do
		local dx = (s == 1 and 1 or -1) * i * 74
		D('x_segbg' .. p, dx, dy)
		local v = clamp(pc - i, 0, 1)
		if v > 0 then
			local x = 178 + i * 74
			local wd = v >= 1 and 76 or 4 + 68 * v
			local lft = s == 1 and x or 1280 - x - wd
			D((mx and 'x_segmx' or 'x_seg') .. p, dx, dy, {w = {lft, -200, lft + wd, 720}})
		end
	end
	D('x_lv' .. p, 0, dy)
	tx(mx and 'MAX' or 'LV', 488, 51, 9, GREY); tx(floor(q.pow / 1000), 512, 59, 19, mx and {255, 226, 31} or s == 2 and {143, 155, 255} or {255, 61, 99})
	-- names
	bx(184, 67, nw - 8, 27, {13, 11, 16}, .91, .296); bx(x2 - 26, 92.5, 18, 4, col)
	bx(x2 - 2, 76, sw, 18, {13, 11, 16}, .91, .333); bx(x2 - 2, 92.5, sw, 4, s == 1 and {59, 155, 232} or RED)
	tx(nm, 198, 90, ns); tx(sr, x2 + 14, 89, ss)
	tx(s == 1 and (G.watch and 'CPU' or 'P1') or G.train and 'NPC' or G.two and 'P2' or 'CPU', s == 1 and 122 or 118, 90, 13)
	tx(s == 1 and 'HP ' .. q.hp or q.hp .. ' HP', 185, 12, 12); tx('20%', 272, 11, 10, GOLD)
	-- rounds won
	for i = 1, G.wins do local x = 566 - (i - 1) * 20; bx(x - 1.5, 66.5, 15, 11, W, .5, .3); bx(x, 68, 12, 8, i <= q.won and GOLD or {29, 26, 36}, 1, .3) end
	-- team mates
	local t = {}
	for i, m in ipairs(d.m) do if i ~= d.a then t[#t + 1] = m end end
	if #t == 1 then
		local m = t[1]
		D('x_mate' .. p, 0, dy)
		face(m.k, s == 1 and 24 or 1184, 105 + dy, 72, s == 2, m.life <= 0 and 'd42' or nil)
		wbar('x_mgold' .. p, s, 111, 280, m.life, dy); wbar('x_men' .. p, s, 110, 174, min(1, m.pow / m.pmax), dy)
		tx(FT[m.k + 1].name:upper(), 124, 168, 20)
		if m.pow >= m.pmax then tx('MAX', 290, 144, 11, {255, 226, 31}) end
	else
		for i, m in ipairs(t) do
			local x = 12 + (i - 1) * 98
			bx(x, 103, 78, 65, W, 1, .22); bx(x + 2.6, 105, 73, 61, {13, 11, 16}, .92, .22)
			face(m.k, s == 1 and x + 14 or 1280 - x - 76, 106 + dy, 62, s == 2, m.life <= 0 and 'd42' or nil)
			bx(x, 173, 78, 6, {38, 7, 15}); bx(x, 173, 78 * m.life, 6, GOLD)
			local n = FT[m.k + 1].name:upper()
			tx(n, x + 2, 193, min(11, 11 * 88 / TW(n, 11)))
		end
	end
end
local HTOP = {122, 192, 206}
local function combo(s, d, foe)
	local c = G.combo[s]
	local n = 0
	for _, m in ipairs(d.m) do if m.combo and m.combo > n then n = m.combo end end
	if n > 0 then
		if n > (c.n or 0) or c.done then c.n = n; c.hit = Z.F; if c.done or not c.t0 then c.t0 = Z.F end; c.done = false end
		c.last = Z.F
		local g = 0
		for _, m in ipairs(foe.m) do if m.got and m.got > g then g = m.got end end
		c.dmg = max(c.done == nil and 0 or c.dmg or 0, g)
		if n < (c.n or 0) then c.n = n; c.dmg = g end
		G.best[s] = max(G.best[s], n)
	elseif c.n and not c.done and Z.F - c.last > 60 then c.done = true; c.n = nil; c.dmg = 0; c.t0 = nil end
	if d.on.first and not G.first then G.first = {s, Z.F} end
	local top = HTOP[min(3, #d.m)] - 122
	local fx = G.first and G.first[1] == s and Z.F - G.first[2] < 100
	if not c.n and not fx then return end
	local w = 0
	local str = tostring(c.n or '')
	for i = 1, #str do w = w + ART_W('x_n' .. str:sub(i, i)) end
	local dx = (s == 1 and 0 or 1280 - 52 - max(230, w + 140)) - 60 * (1 - ease((Z.F - (c.t0 or G.first[2])) / 10)) * (s == 1 and 1 or -1)
	if c.n then
		local z = Z.F - c.hit
		local k = z < 7 and 1 + .28 * math.sin(math.pi * z / 7) or 1
		local x = 26
		for i = 1, #str do local g = 'x_n' .. str:sub(i, i); local a = Z.art[g]; D(g, x - a[3] + dx, top - 8, {s = k}); x = x + ART_W(g) end
		D(c.n > 1 and 'x_hits' or 'x_hit', w + dx, top)
		if Z.set.rate == 1 then D('x_hn' .. min(5, c.n < 3 and 0 or floor((c.n - 1) / 3)), w + dx, top) end
		D('x_dmg', dx, top + 76); T(floor(c.dmg or 0), 74 + dx, 233 + top, 15)
	end
	if fx then D('x_first', dx, top + (c.n and 118 or 0)) end
end
function ART_W(n) local a = Z.art[n]; return a[5] / a[7] - 11 end
local function marker(s, d)
	local q = d.on
	if not q.x then return end
	local x = q.x / screenWidth() * 1280
	local y = q.y / screenHeight() * 720 - (FT[q.k + 1].tall or 300) - 46
	if x < 20 or x > 1260 then return end
	y = clamp(y, 214, 600)
	D('x_mk' .. s, x - (s == 1 and 420 or 850), y - (s == 1 and 368.667 or 334.667))
	T(s == 1 and (G.watch and 'CPU' or 'P1') or G.train and 'NPC' or G.two and 'P2' or 'CPU', x, y + 19, 15, W, 0)
end
local soulDraw
-- SOUL BREAK, rules of Shonen Clash: only a real hit (seen in the last 18 frames) that breaks a layer (a third of the bar) and
-- does not finish the fighter. A super, or up to 54 frames after one, makes it SOUL DESTROY. The number is how many layers that hit broke.
local function lerp(t, x)
	if x <= t[1] then return t[2] end
	for i = 3, #t, 2 do if x < t[i] then return t[i - 1] + (t[i + 1] - t[i - 1]) * (x - t[i - 2]) / (t[i] - t[i - 2]) end end
	return t[#t]
end
local LX = {.026, -900, .034, -587, .051, -403, .068, -277, .085, -181, .102, -110, .118, -60, .134, -5, .153, 14, .171, 31, .189, 36, .234, 36, .27, 40, .47, 45}
local ST = {.285, 337, .304, 337, .319, 364, .334, 360, .352, 353, .369, 348, .385, 341, .402, 341, .468, 339}
local SB = {.285, 385, .304, 385, .319, 382, .334, 375, .352, 370, .369, 363, .385, 357, .402, 382, .468, 383}
local NS = {.0275, 1, .0435, 1.09, .0605, 1.3, .0775, 1.64, .0935, 2.33, .1105, 3.1, .1275, 3.94, .1435, 4.56}
-- CINEMATICS (Shonen Clash): grey flash, white flash and shockwave come from close.zss; the film bars only frame the opening zoom, because many fighters write words over the whole screen during a super. what: 1 super, 2 EVO, 3 last hit
local function cineFx(q, what)
	if Z.set.cine ~= 1 or not q.pn or Z.F - (G.fxAt or -99) < 30 or not player(q.pn) then return end
	mapSet('_zenith_cool', Z.cool or 0); mapSet('_zenith_fx', what)
	G.fxAt = Z.F
end
-- first round: the camera goes to fighter 1, then to fighter 2 (1.5 s at most), before ROUND 1 ends
local function opening(a, b, rs)
	local o = G.open
	if rs ~= 1 or Z.set.cine ~= 1 or roundNo() ~= 1 then
		if o and o[1] < 3 then o[1] = 3; for _, d in ipairs({a, b}) do if player(d.on.pn) then mapSet('_zenith_open', 0) end end end
		return
	end
	local st = introState()
	if not o then
		if st >= 2 and player(a.on.pn) then G.open = {1, Z.F}; mapSet('_zenith_open', 1) end
	elseif o[1] == 1 and Z.F - o[2] >= (st > 2 and 34 or 60) then
		if player(a.on.pn) then mapSet('_zenith_open', 0) end
		if player(b.on.pn) then mapSet('_zenith_open', 1) end
		o[1], o[2] = 2, Z.F
	elseif o[1] == 2 and Z.F - o[2] >= 90 then
		if player(b.on.pn) then mapSet('_zenith_open', 0) end
		o[1] = 3
	end
	if G.open and G.open[1] < 3 then G.film = Z.F + 2 end
end
-- the bars slide in and out in a quarter of a second, 89 of 720 high
local function film()
	local on = Z.set.cine == 1 and Z.F <= (G.film or -1)
	G.fb = clamp((G.fb or 0) + (on and 1 or -1) / 15, 0, 1)
	if G.fb > 0 then local h = 89 * ease(G.fb); B(0, 0, 1280, h, {0, 0, 0}); B(0, 720 - h, 1280, h, {0, 0, 0}) end
end
-- AUTO COOLING: level 0 to 3 from the frame rate (one second at a time, limits of Shonen Clash) and from how hot Android says the phone is.
-- 1: shorter trails, one ring. 2: also nothing in front of the fighters, no rings, next stage one quality lower. 3: no trails.
function Z.coolSet(n)
	Z.cool = n
	if coolDown then Z.hot = coolDown(n) end
end
local function cooling(a, rs)
	if Z.set.cool ~= 1 then if (Z.cool or 0) > 0 then Z.coolSet(0); if player(a.on.pn) then mapSet('_zenith_cool', 0) end end return end
	if rs ~= 2 or G.time < 120 or pauseTime() > 0 then G.cs, G.cn = 0, 0 return end
	G.cs, G.cn = (G.cs or 0) + getGameFPS(), (G.cn or 0) + 1
	if G.cn < 60 then return end
	local v, n = G.cs / G.cn, G.slow or 0
	G.cs, G.cn = 0, 0
	if n == 0 then n = v < 54 and 1 or 0
	elseif n == 1 then n = v >= 58 and 0 or v < 46 and 2 or 1
	elseif n == 2 then n = v >= 52 and 1 or v < 38 and 3 or 2
	elseif v >= 44 then n = 2 end
	G.slow = n
	Z.coolSet(max(n, (Z.hot or 0) >= 4 and 2 or (Z.hot or 0) >= 3 and 1 or 0))
	if player(a.on.pn) then mapSet('_zenith_cool', Z.cool) end
end
-- dodge and energy burst (escape.zss): the last digit of the map says which. The energy they cost must not look like a super.
local function escCheck(s, d)
	local q = d.on
	if not q.pn then return end
	local was = G.esc[q.pn]
	G.esc[q.pn] = q.esc
	if not was or q.esc == was or q.esc == 0 then return end
	local k = q.esc % 10 == 2 and 2 or 1
	G.spw[s], G.pw[s], G.sup[s] = nil, nil, nil
	G.escAt[s] = {k, Z.F}
	if s == 1 then G.escN[k] = G.escN[k] + 1 end
	sfx(k == 2 and 'burst' or 'dodge')
end
local ESCW = {'DODGE', 'BURST'}
local function escDraw(s, d, foe)
	local a, q = G.escAt[s], d.on
	local top = ({168, 238, 252})[min(3, #d.m)]
	if a and Z.F - a[2] < 60 then
		local e = Z.F - a[2]
		local w = TW(ESCW[a[1]], 46) + 64
		local x = -w * (1 - ease(e / 9)) - (e > 48 and w * ((e - 48) / 12) ^ 2 or 0)
		local l = s == 1 and x or 1280 - w - x
		B(l, top, w, 56, INK, .94, s == 1 and .2 or -.2); B(l, top + 56, w, 6, a[1] == 2 and GOLD or BLUE, 1, s == 1 and .2 or -.2)
		T(ESCW[a[1]], s == 1 and l + 22 or l + w - 22, top + 45, 46, W, s == 1 and 1 or -1)
	elseif s == 1 and not G.watch and q.mt == 'H' and not q.cust and q.alive and foe.on.combo >= 3 and q.pow >= 1000 then
		-- being hit with energy to spare: say which button gets out
		local l = q.pow >= 2000 and {{'RB', 'DODGE'}, {'BLOCK + RB', 'BURST'}} or {{'RB', 'DODGE'}}
		for i, v in ipairs(l) do
			local y, kw = top + (i - 1) * 34, TW(v[1], 17) + 18
			B(24, y, kw, 27, W, .95); T(v[1], 33, y + 20, 17, INK)
			T(v[2], 34 + kw + 2, y + 23, 20, INK); T(v[2], 34 + kw, y + 21, 20, W)
		end
	end
end
local function superCheck(s, d, foe)
	local q, p = d.on, G.spw[s]
	if p and p[1] == q.i and p[2] - q.pow >= 900 then
		G.sup[s] = Z.F + 54
		if s == 1 then G.n_sup = G.n_sup + 1 end
		-- the camera goes close on the fighter who starts it (close.zss)
		if Z.set.close == 1 and player(d.on.pn) then mapSet('_zenith_close', 1) end
		cineFx(q, 1)
	elseif Z.F <= (G.sup[s] or -1) and (q.atk and q.st >= 700 or foe.on.cust) then G.sup[s] = Z.F + 54 end
	G.spw[s] = {q.i, q.pow}
end
local function soulCheck(s, d)
	for _, m in ipairs(d.m) do
		if m.pn then
			local lost = m.life <= 1 / 3 and 2 or m.life <= 2 / 3 and 1 or 0
			local was = G.soul[s][m.i]
			if m.hurt or m.cust then G.hurt[s][m.i] = Z.F end
			if was and lost > was and m.life > 0 and Z.F - (G.hurt[s][m.i] or -99) <= 18 then
				if G.sb then
					if G.sb.s == s and G.sb.i == m.i and Z.F - G.sb[1] <= 24 then G.sb[2] = min(2, G.sb[2] + lost - was) end
				elseif m.alive and not G.train and Z.set.soul == 1 then
					local sup = Z.F <= (G.sup[3 - s] or -1)
					G.sb = {Z.F, lost - was, s = s, i = m.i, sup = sup}
					G.rib = nil
					if s == 2 and sup then G.n_sd = G.n_sd + 1 end
					sfx(sup and 'soul2' or 'soul')
					if player(m.pn) then mapSet('_zenith_soul', sup and 2 or 1) end
				end
			end
			G.soul[s][m.i] = max(was or 0, lost)
		end
	end
end
function soulDraw()
	local g = G.sb
	if not g then return end
	local t = (Z.F - g[1]) / 60
	if t >= 2 then G.sb = nil return end
	local o, cx = t - 1.7465, 3840
	if t >= .41 and o < .1535 then cx = 964.5 + 106 * math.exp(-(t - .451) / .315) + 27 * math.exp(-(t - .451) / .0135) end
	local w = min(1300, cx + (g[2] == 1 and 45 or -35))
	if t >= .285 then -- two bars slam in, then close
		local k = 1 - math.exp(-(t - .285) / .018)
		local a = 156.3 * k * (1 - clamp((t - .44) / .16, 0, 1) ^ 1.35)
		local b = 720 * (.095 + .155 * k) * (1 - clamp((t - .44) / .23, 0, 1) ^ 1.5)
		if a > .3 then B(0, 251 - a, w, a, RED) end
		if b > .3 then B(0, 471.3, w, b, RED) end
	end
	if t >= .026 and t < .478 then
		local x = lerp(LX, t)
		if t >= .285 then local l, y = x + 640 - (t < .392 and 26 or 9), lerp(ST, t); B(l, y, w - l, lerp(SB, t) - y, RED) end
		D(g.sup and 'x_sd' or 'x_sb', x - 45)
	end
	if cx < 3840 then D('x_sn' .. g[2], cx - 964.5, 0, {s = o > .0275 and lerp(NS, o) or 1}) end
end
local function hud()
	if not G.lag then return end
	local rs = roundState()
	if Z.lastRound ~= roundNo() or rs < 2 and G.first then G.first = nil end
	if Z.lastRound ~= roundNo() then Z.lastRound = roundNo(); G.lag = {{}, {}}; G.lf = {{}, {}}; G.combo = {{}, {}}; G.pw = {}; G.soul, G.sb, G.hurt, G.sup, G.spw = {{}, {}}, nil, {{}, {}}, {}, {} end
	local a, b = read(1), read(2)
	if not a.on or not b.on then return end
	a.foe, b.foe = b.on, a.on
	if rs == 2 then G.time = G.time + 1 end
	-- slide the display away while a cinematic is playing
	local cine = (b.on.cust and a.on.atk) or (a.on.cust and b.on.atk) or pauseTime() > 0 and not G.sb and not (G.bu and Z.F - G.bu < 100)
	G.busyT = cine and G.busyT + 1 or 0
	-- the bars also stay away until the opening zoom is over
	local op = Z.set.cine == 1 and roundNo() == 1 and rs < 2 and not (G.open and G.open[1] == 3)
	local hide = isAsserted('nobardisplay') or G.busyT > 40 or op
	G.up = clamp(G.up + (hide and .12 or -.12), 0, 1)
	local dy = -230 * G.up * G.up
	opening(a, b, rs); cooling(a, rs); film()
	soulDraw()
	if G.up < 1 then
		D('x_shade', 0, dy)
		sideHud(1, a, dy); if G.xc and G.xc.crowd then Z.crowdHud(b, dy) else sideHud(2, b, dy) end
		D('x_timer', 0, dy)
		local t = timeRemaining()
		Z.clock = G.nolimit and 0 or clamp(math.ceil(t / 60), 0, 999)
		T(G.nolimit and '--' or Z.clock, 640, 54 + dy, 35, (not G.nolimit and Z.clock < 10) and {255, 95, 134} or W, 0)
		T(G.train and 'TR' or 'R' .. roundNo(), 640, 75 + dy, 11, INK, 0)
		local mw = max(110, TW(G.title, 14) + 34) / 2
		B(640 - mw - 3, 98 + dy, mw * 2 - 1, 19, {13, 11, 16}, 1, .47); B(640 - mw + 6, 97 + dy, mw * 2 - 20, 3, RED); B(640 - mw - 3, 115.5 + dy, mw + 3, 3, BLUE); B(640 + mw - 9, 97 + dy, 11, 7, GOLD, 1, .4)
		T(G.title, 640, 113 + dy, 14, W, 0)
		if Z.set.fps == 1 then B(610, 122 + dy, 60, 22, {11, 10, 16}, .85); T(floor(getGameFPS() + .5) .. ' FPS', 640, 138 + dy, 13, {125, 240, 176}, 0) end
		if G.up == 0 then
			combo(1, a, b); combo(2, b, a)
			if rs == 2 then escDraw(1, a, b); escDraw(2, b, a) end
			if Z.set.marks == 1 and rs == 2 then marker(1, a); if not (G.xc and G.xc.crowd) then marker(2, b) end end
		end
	end
	-- what just happened
	-- K.O. sound under the announcer; a super that finished it has its own
	if rs > 2 and G.rs0 == 2 and not G.train then
		if a.on.hp <= 0 or b.on.hp <= 0 then
			sfx((Z.F <= (G.sup[1] or -1) or Z.F <= (G.sup[2] or -1)) and 'kosup' or 'ko')
			-- BEAT UP!: the fight stops for 1.6 s, then the announcer says K.O. (KO.time in fight.def). Not for a double K.O.
			local l = a.on.hp <= 0 and a or b
			if not (a.on.hp <= 0 and b.on.hp <= 0) and player(l.on.pn) then mapSet('_zenith_ko', 1); sfx('beat'); G.bu = Z.F; G.sb, G.rib = nil, nil; G.fxAt = nil; cineFx(l.on, 3) end
		end
	end
	G.rs0 = rs
	if rs == 2 then
		escCheck(1, a); superCheck(1, a, b); soulCheck(1, a)
		if not (G.xc and G.xc.crowd) then escCheck(2, b); superCheck(2, b, a); soulCheck(2, b) end
	end
	for s, d in ipairs({a, b}) do
		for _, m in ipairs(d.m) do
			local v = G.lf[s][m.i]
			if v and m.hp and v > m.life then G.dmg[3 - s] = G.dmg[3 - s] + (v - m.life) * (m.life > 0 and m.hp / m.life or 1000) end
			G.lf[s][m.i] = m.life
		end
		local q = d.on
		if rs == 2 then
			if G.act[s] ~= q.i and d.team == 3 and s == 1 then ribbon(2); G.n_tag = G.n_tag + 1 end
			local pw = G.pw[s]
			if pw and pw[1] == q.i and pw[2] - q.pow >= 2000 and Z.set.cutin == 1 and not G.train then ribbon(3) end
			-- the bar just filled and a form is left: the button lights up, so say it with a sound
			local full = q.pow >= q.pmax
			if s == 1 and FT[q.k + 1].noevo == 0 and q.form == 1 and full and pw and pw[1] == q.i and pw[2] < q.pmax then sfx('full') end
			if s == 1 and full then G.fullAt = Z.F end
			if s == 1 and FT[q.k + 1].noevo == 0 and Z.F - (G.fullAt or -99) < 20 and q.st >= 700 and q.st ~= G.st and q.ks[1] > 0 and q.ks[2] > 0 and q.ks[3] > 0 then ribbon(0); G.n_evo = G.n_evo + 1; cineFx(q, 2) end
			-- the computer's form change shows only when its last form is used
			if s == 2 and G.fm == q.i and G.form == 1 and q.form == 0 and q.alive then cineFx(q, 2) end
			if s == 2 then G.fm, G.form = q.i, q.form end
		end
		if s == 1 then G.st = q.st end
		G.act[s] = q.i
		G.pw[s] = {q.i, q.pow}
	end
	if G.xc then Z.missionRun(a, b, rs, dy) end
	if G.rib then
		local p = (Z.F - G.rib[2]) / 90
		if p >= 1 then G.rib = nil else
			local x = p < .16 and -460 * (1 - ease(p / .16)) or p > .78 and -480 * ((p - .78) / .22) ^ 1.6 or 0
			D('x_rib' .. G.rib[1], x, 0)
		end
	end
end
hook.add('loop', 'zenith', function()
	if not Z.inFight or main.pauseMenuActive then return end
	Z.F = Z.F + 1
	Z.pad(G.n > 1 and G.team == 3 and 2 or 0)
	Z.juke()
	local back = playerNo()
	if Z.strict then hud() else
		local ok, e = pcall(hud)
		if not ok and not Z.told then Z.told = true; printConsole('zenith hud: ' .. tostring(e)) end
	end
	player(back)
	Z.transition()
end)
