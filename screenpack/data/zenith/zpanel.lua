-- ZENITH CLASH: settings, guide, pause and result screens
local Z = ZENITH
local D, B, BO, T, TW, P, face, crumb, sfx, go, C, FT = Z.D, Z.B, Z.BO, Z.T, Z.TW, Z.P, Z.face, Z.crumb, Z.sfx, Z.go, Z.C, Z.FT
local wrap, clamp, ease, DR, KEYS, ENTER, M = Z.wrap, Z.clamp, Z.ease, Z.DR, Z.KEYS, Z.ENTER, Z.M
local floor, min, max, abs = math.floor, math.min, math.max, math.abs
local W, RED, BLUE, GOLD, GREY, INK = C.W, C.RED, C.BLUE, C.GOLD, C.GREY, C.INK
local PINK, LINE = {255, 95, 134}, {45, 41, 52}

----------------------------------------------------------------- settings values
local function opt(q) return gameOption(q) end
local function nearest(t, v) local b, d = 1, 1e9; for i, x in ipairs(t) do if abs(x - v) < d then b, d = i, abs(x - v) end end return b end
local DIF, TIM = {2, 5, 7, 8}, {60, 99, -1}
local function own(k) return function() return Z.set[k] + 1 end, function(i) Z.set[k] = i - 1 end end
local function mk(name, vals, desc, get, set, bar) return {name = name, vals = vals, desc = desc, get = get, set = set, bar = bar} end
local O = {
	music = mk('Music', nil, 'How loud the music is.', function() return floor(opt('Sound.BGMVolume') / 10 + .5) end, function(v) modifyGameOption('Sound.BGMVolume', v * 10); updateVolume() end, true),
	fx = mk('Sound effects', nil, 'Menu sounds, hits and supers.', function() return floor(opt('Sound.WavVolume') / 10 + .5) end, function(v) modifyGameOption('Sound.WavVolume', v * 10); updateVolume() end, true),
	fm = mk('Fight music', {'Zenith', 'Stage', 'Mix'}, 'Zenith: the fight track. Stage: each stage its own. Mix: stage music and anime themes.', own('fmusic')),
	dif = mk('Difficulty', {'Easy', 'Normal', 'Hard', 'Very hard'}, 'How well the computer plays.', function() return nearest(DIF, opt('Options.Difficulty')) end, function(i) modifyGameOption('Options.Difficulty', DIF[i]) end),
	time = mk('Round time', {'60', '99', 'No limit'}, 'Seconds on the clock each round.', function() local t = opt('Options.Time'); return t < 0 and 3 or t < 80 and 1 or 2 end, function(i) modifyGameOption('Options.Time', TIM[i]) end),
	wins = mk('Rounds to win', {'1', '2', '3'}, 'Win this many rounds to take the match.', function() return clamp(opt('Options.Match.Wins'), 1, 3) end, function(i) modifyGameOption('Options.Match.Wins', i); modifyGameOption('Options.Simul.Match.Wins', i); modifyGameOption('Options.Tag.Match.Wins', i) end),
	cut = mk('Super ribbon', {'Off', 'On'}, 'The ZENITH BREAK ribbon when a big super starts.', own('cutin')),
	soul = mk('Soul break', {'Off', 'On'}, 'SOUL BREAK when a hit breaks a third of the life bar.', own('soul')),
	mark = mk('Name markers', {'Off', 'On'}, 'P1 and CPU tags above the fighters.', own('marks')),
	rate = mk('Hit ratings', {'Off', 'On'}, 'NICE, GREAT and the rest beside the hit count.', own('rate')),
	close = mk('Close-ups', {'Off', 'On'}, 'The camera moves in on a fighter who starts a big super.', own('close')),
	stq = mk('Stage quality', {'Low', 'Medium', 'High'}, 'Low: still pictures, coolest phone. Medium: nothing in front of the fighters. High: all of it.', own('stq')),
	cine = mk('Cinematics', {'Off', 'On'}, 'Opening zoom with film bars, shockwave and flash on supers, EVO and the last hit.', own('cine')),
	cool = mk('Auto cooling', {'Off', 'On'}, 'Fewer effects while the game is slow or the phone is hot.', own('cool')),
	fps = mk('Show frame rate', {'Off', 'On'}, 'A small counter under the timer.', own('fps'))}
local CF = {{'PROFILE', nil, 'Your name plate and picture.'}, {'GAME', {'dif', 'time', 'wins'}}, {'VIDEO', {'stq', 'cool', 'cine', 'close', 'cut', 'soul', 'mark', 'rate', 'fps'}}, {'AUDIO', {'music', 'fx', 'fm'}}, {'CONTROLS', nil, 'Where every button is and what it does.'}, {'ROSTER'}, {'MUSIC'}, {'RESTORE DEFAULTS'}}
Z.cfi, Z.ri, Z.foc, Z.trk, Z.pmd = 1, 0, false, 0, 0
local changed
local function setO(o, d)
	if o.bar then o.set(clamp(o.get() + d, 0, 10)) else o.set(wrap(o.get() - 1 + d, #o.vals) + 1) end
	changed = true
	sfx('ok')
end
local function store() if changed then changed = nil; pcall(saveGameOption, getCommandLineValue('-config')); Z.save() end end

----------------------------------------------------------------- shared pieces
local function seg(v, x, y, on) -- ten rising bars
	for i = 0, 9 do local h = 7 + i * 1.4; B(x + i * 12, y + 19.6 - h, 9, h, i < v and (on and W or RED) or (on and {141, 11, 49} or {74, 68, 82}), 1, .176) end
end
local function row(x, y, w, h, on)
	if on then B(x - 4, y - 4, w + 8, h + 8, BLUE); B(x, y, w, h, RED) else B(x, y + h - 1, w, 1, LINE) end
end
local function plate(h, d, x, y, w) -- text box: white name tab, then the words
	local tw = TW(h, 16)
	B(x - 6, y + 25, 640, 49, RED)
	B(x - 6, y - 1, tw + 30, 29, W, 1, .21)
	T(h, x + 6, y + 20, 16, INK)
	local line, yy = '', TW(d, 15) > w and y + 45 or y + 54
	for word in d:gmatch('%S+') do
		if TW(line .. ' ' .. word, 15) > w then T(line, x + 16, yy, 15, W, 1, 1, nil, true); line = word; yy = yy + 19 else line = line == '' and word or line .. ' ' .. word end
	end
	T(line, x + 16, yy, 15, W, 1, 1, nil, true)
end
local PMD = {'REPEAT', 'IN ORDER', 'SHUFFLE'}
local function lib(on, ox, oy)
	local cur = Z.track
	for i, t in ipairs(Z.TR) do
		local x, y, sel = 421.6 + ox, 134 + i * 70 + oy, on and i - 1 == Z.trk
		if sel then B(x - 3, y - 3, 546, 68, BLUE) end
		B(x, y, 540, 62, sel and W or {23, 21, 27}); B(x, y, 5, 62, sel and RED or {58, 53, 65})
		local c, g = sel and INK or W, sel and {85, 80, 92} or GREY
		T('0' .. i, x + 19, y + 29, 22, PINK)
		local tx = x + 59
		if t[1] == cur then for j = 0, 2 do local h = 5 + 10 * abs(math.sin(Z.F * (.16 + j * .05) + j)); B(tx + j * 6, y + 28 - h, 4, h, RED) end; tx = tx + 27 end
		T(t[2], tx, y + 27, 17, c); T(t[3] .. ' BPM', x + 402, y + 26, 13, g); T(t[4], x + 482, y + 26, 13, g); T(t[5], x + 59, y + 49, 12, g)
	end
	T('AFTER A TRACK', 421.6 + ox, 509 + oy, 13, GREY)
	local x = 552.6 + ox
	for i, t in ipairs(PMD) do local w = TW(t, 13) + 28; local s = i - 1 == Z.pmd; B(x, 490 + oy, w, 29, s and RED or {42, 38, 49}); T(t, x + 14, 509 + oy, 13, s and W or {139, 134, 148}); x = x + w + 4 end
	D('f_np' .. Z.trk, ox, oy)
	local w = {985.6 + ox, 208 + oy, 1219.6 + ox, 384 + oy}
	D('f_disc', ox, oy, {w = w, r = Z.TR[Z.trk + 1][1] == cur and (Z.F * 3.33) % 360 or 0, px = 1171.6 + ox, py = 296 + oy})
	T('VOLUME', 999.6 + ox, 551 + oy, 12); seg(O.music.get(), 1069 + ox, 532 + oy)
end
-- jukebox: a track plays three times round, then the next one
function Z.juke()
	if Z.force and Z.pmd > 0 and Z.F - Z.trackAt > 21.2 * 3 * 60 then
		local i = 0
		for q, t in ipairs(Z.TR) do if t[1] == Z.force then i = q - 1 end end
		Z.trk = Z.pmd == 1 and (i + 1) % 4 or (i + math.random(1, 3)) % 4
		Z.force = Z.TR[Z.trk + 1][1]
		Z.song(Z.force)
	end
end
local function playTrk()
	local id = Z.TR[Z.trk + 1][1]
	sfx('ok')
	if Z.force == id then Z.force = nil; if Z.inFight then Z.fightSong(true) else Z.song('menu') end else Z.force = id; Z.song(id) end
end
local function libKeys(k)
	if k.U or k.D then Z.trk = wrap(Z.trk + k.v, 4); sfx('move') elseif k.ok then playTrk() elseif k.v ~= 0 then Z.pmd = wrap(Z.pmd + k.v, 3); sfx('ok') end
end

----------------------------------------------------------------- settings screen
DR.config = function()
	local i, foc = Z.cfi, Z.foc
	local c = CF[i + 1]
	D('bg_dark'); D('f_head'); D('f_panel')
	for j = 0, 7 do if j ~= i then D('f_i' .. j) end end
	D('f_i' .. i .. (foc and 'at' or 'on'))
	face(Z.set.prof, 43, 138, 54)
	crumb({Z.backTo == 'pause' and 'PAUSE' or 'MAIN MENU', 'SETTINGS', c[1]}, 404, 92)
	local desc = c[3] or ''
	if not foc and i ~= 4 then D('f_land' .. i)
	elseif c[2] then
		D('f_h' .. i)
		for r, id in ipairs(c[2]) do
			local h = #c[2] > 7 and 41 or #c[2] > 6 and 53 or 56
			local o, y, on = O[id], 182 + (r - 1) * h, r - 1 == Z.ri
			row(421.6, y, 800, h, on)
			if h < 50 then y = y - 8 end
			T(o.name, 437.6, y + 34, 18)
			local v = o.get()
			if o.bar then
				local s = v * 10 .. '%'
				T(s, 1205, y + 35, 18, W, -1)
				seg(v, 1205 - TW(s, 18) - 16 - 119, y + 18, on)
			else
				local x = 1205.6
				for q = #o.vals, 1, -1 do
					local w = TW(o.vals[q], 14) + 24
					x = x - w
					local s = q == v
					B(x, y + 14, w, 28, on and (s and W or {141, 11, 49}) or (s and RED or {42, 38, 49})); T(o.vals[q], x + 12, y + 33, 14, on and (s and RED or {255, 179, 198}) or (s and W or {139, 134, 148}))
					x = x - 3
				end
			end
		end
		desc = O[c[2][Z.ri + 1]].desc
	elseif i == 0 then
		D('f_h0'); D('f_dia')
		for y = 218, 456, 7 do local h = 120 - abs(y + 3.5 - 338); if h > 2 then face(Z.set.prof, 445.6, 240.8, 208, false, nil, {549.6 - h, y, 549.6 + h, y + 7}) end end
		T('PLAYER 1', 549.6, 511, 26, W, 0); T(FT[Z.set.prof + 1].name:upper(), 549.6, 531, 13, PINK, 0)
		local st = clamp(floor(Z.ri / 8) * 65 - 90, 0, math.ceil(#FT / 8) * 65 - 335)
		for q = 0, #FT - 1 do
			local x, y = 703.6 + q % 8 * 65, 204 + floor(q / 8) * 65 - st
			if y > 142 and y < 534 then
				local win, on = {690, 204, 1240, 534}, q == Z.ri
				B(x, y, 60, 60, on and W or {58, 53, 65}, 1, 0, win); B(x + 2, y + 2, 56, 56, on and RED or {29, 26, 34}, 1, 0, win)
				face(q, x + 2, y + 2, 56, false, nil, win)
			end
		end
		desc = 'Choose the face on your name plate.'
	elseif i == 4 then D('f_h4'); D('f_pad')
	elseif i == 5 then
		D('f_h5')
		local st, win = clamp(Z.ri * 42 - 140, 0, max(0, #Z.SER * 42 - 352)), {398, 198, 1244, 550}
		for q, s in ipairs(Z.SER) do
			local y, on = 156 + q * 42 - st, q - 1 == Z.ri
			if y > 156 and y < 550 then
				if on then B(421.6, y, 800, 42, BLUE, 1, 0, win); B(424.6, y + 3, 794, 36, W, 1, 0, win) else B(421.6, y + 41, 800, 1, LINE, 1, 0, win) end
				T(string.format('%02d', q), 435.6, y + 26, 16, PINK, 1, 1, win); T(s:upper(), 477.6, y + 26, min(16, 16 * 316 / TW(s:upper(), 16)), on and INK or W, 1, 1, win); T(Z.SERN[s].n, 803.6, y + 26, 16, on and RED or GOLD, 1, 1, win)
				local x, n = 845.6, 0
				for k, f in ipairs(FT) do if f.series == s then face(k - 1, x + n * 36, y + 3, 36, false, nil, win); n = n + 1 end end
			end
		end
		local l = {}
		for _, f in ipairs(FT) do if f.series == Z.SER[Z.ri + 1] then l[#l + 1] = f.name end end
		desc = table.concat(l, ', ') .. '.'
	elseif i == 6 then D('f_h6'); lib(true, 0, 0); desc = 'A plays or stops a track. Left and right choose what comes next.' end
	if foc or i == 4 then plate(c[1], desc, 426, 566, 600) end
	D('h_config')
end
KEYS.config = function(k)
	local i = Z.cfi
	local c = CF[i + 1]
	if not Z.foc then
		if k.U or k.D then Z.cfi = wrap(i + k.v, 8); sfx('slide')
		elseif k.back or k.L then
			sfx('back'); store()
			if Z.backTo == 'pause' then Z.show('pause') elseif Z.backTo == 'wiki' then Z.dotsTo('wiki') else Z.home() end
		elseif k.ok or k.R then
			if i == 4 then sfx('low')
			elseif i == 5 and not Z.inFight then sfx('ok'); Z.rt = 1; Z.backTo = 'menu'; Z.dotsTo('roster')
			elseif i == 7 then
				O.music.set(7); O.fx.set(8); O.dif.set(2); O.time.set(2); O.wins.set(2)
				Z.set.prof, Z.set.cutin, Z.set.marks, Z.set.rate, Z.set.fps, Z.set.fmusic, Z.set.soul, Z.set.close, Z.set.stq, Z.set.cine, Z.set.cool = 57, 1, 1, 1, 0, 2, 1, 1, 2, 1, 1
				changed = true; store(); sfx('ready'); Z.note = {'DEFAULTS RESTORED', Z.F}
			else Z.foc = true; Z.ri = i == 0 and Z.set.prof or 0; sfx('ok') end
		end
		return
	end
	if k.back then sfx('back'); Z.foc = false; Z.ri = 0; store(); return end
	if c[2] then
		if k.U or k.D then Z.ri = wrap(Z.ri + k.v, #c[2]); sfx('move') elseif k.L then setO(O[c[2][Z.ri + 1]], -1) elseif k.R or k.ok then setO(O[c[2][Z.ri + 1]], 1) end
	elseif i == 0 then
		if k.ok then Z.set.prof = Z.ri; Z.save(); sfx('ok') elseif k.v ~= 0 then Z.ri = wrap(Z.ri + ((k.U or k.D) and k.v * 8 or k.v), #FT); sfx('move') end
	elseif i == 5 then if k.v ~= 0 then Z.ri = wrap(Z.ri + k.v, #Z.SER); sfx('move') end
	elseif i == 6 then libKeys(k) end
end

----------------------------------------------------------------- guide
local GF = {[1] = 5, [2] = 36, [3] = 7, [4] = 57, [5] = 6, [6] = 4}
Z.gi = 0
DR.guide = function()
	local i = Z.gi
	D('bg_dark'); D('u_head'); D('u_list' .. i)
	D('u_txt' .. i)
	if i == 0 then
		Z.group('cfg'); D('f_pad', 28, 40)
	else D('u_keys' .. i); P("gf", GF[i], i == 6 and 750 or 840, 600, 300, {top = 5.5, pose = true, loop = true, pop = 1}) end
	if i == 6 then -- the two ways out of a combo share this page
		T('WHILE BEING HIT', 918, 366, 15, PINK)
		for r, v in ipairs({{{'RB'}, 'DODGE BEHIND', '1 BAR'}, {{'BLOCK', 'RB'}, 'ENERGY BURST', '2 BARS'}}) do
			local y, x = 296 + r * 92, 918
			for q, n in ipairs(v[1]) do
				if q > 1 then T('+', x + 5, y + 24, 20); x = x + 24 end
				local w = TW(n, 17) + 22
				B(x, y + 3, w, 32, {169, 164, 180}); B(x, y, w, 31, W); T(n, x + 11, y + 22, 17, INK); x = x + w
			end
			T(v[2], 918, y + 60, 20); T(v[3], 918 + TW(v[2], 20) + 12, y + 60, 15, GOLD)
		end
	end
	crumb({Z.fromWiki and 'WIKI' or 'MAIN MENU', 'GUIDE', ({'CONTROLS', 'ATTACKS', 'SPECIALS', 'BIG SUPERS', 'ULTIMATE', 'EVO', 'TAG AND BLOCK'})[i + 1]}, 1246, 20, true)
	D('h_guide')
end
KEYS.guide = function(k)
	if k.v ~= 0 then Z.gi = wrap(Z.gi + k.v, 7); sfx('slide') elseif k.back then sfx('back'); if Z.fromWiki then Z.dotsTo('wiki') else Z.home() end end
end

----------------------------------------------------------------- pause
local function moves(f)
	local t = {{{'ULT'}, 'Ultimate'}, {{'LT'}, 'Big super'}, {{'LB'}, 'Special'}, {{'DOWN', 'LT'}, 'Extra super'}, {{'DOWN', 'LB'}, 'Extra special'}, {{'FORWARD', 'LT'}, 'Extra move'}, {{'BACK', 'LT'}, 'Extra move'}}
	if f.noevo == 0 then t[#t + 1] = {{'EVO'}, 'Transform or power up'} end
	t[#t + 1] = {{'RB'}, 'Dodge behind, while hit (1 bar)'}
	t[#t + 1] = {{'BLOCK', 'RB'}, 'Energy burst, while hit (2 bars)'}
	if Z.fg and Z.fg.n > 1 and Z.fg.team == 3 then t[#t + 1] = {{'TAG'}, 'Swap fighter'} end
	return t
end
Z.pi, Z.pm = 0, 0
ENTER.pause = function() Z.pt = Z.F end
DR.pause = function()
	local g, i = Z.fg, Z.pi
	B(0, 0, 1280, 720, {10, 5, 10}, .95)
	D('p_head'); D('p_mt')
	T(g.title .. '  -  ' .. (g.nolimit and 'NO LIMIT' or (Z.clock or 0) .. ' SECONDS LEFT'), 50, 136, 11, GREY)
	local a, b = FT[g.l1[1] + 1].name:upper(), FT[g.l2[1] + 1].name:upper()
	local s = min(17, 17 * 250 / TW(a .. ' VS ' .. b, 17))
	T(a, 47, 162, s); T(' VS ', 47 + TW(a, s), 162, s, RED); T(b, 47 + TW(a .. ' VS ', s), 162, s)
	for j = 0, 7 do if j ~= i then D('p_i' .. j) end end
	D('p_i' .. i .. (Z.foc and 'at' or 'on'))
	D('p_panel')
	if i == 1 then
		local k = g.l1[Z.pm % #g.l1 + 1]
		local f, x = FT[k + 1], 391
		for q, v in ipairs(g.l1) do local n = FT[v + 1].name:upper(); local w = TW(n, 15) + 32; local on = q - 1 == Z.pm % #g.l1; B(x, 136, w, 31, on and RED or {29, 26, 34}, 1, .176); T(n, x + 18, 157, 15, on and W or GREY); x = x + w + 4 end
		local mv = Z.howFirst(k, 9)
		if #mv == 0 then mv = moves(f) end
		local rh = min(40, 382 / #mv)
		for r, m in ipairs(mv) do
			local y = 175 + (r - 1) * rh + (rh - 40) / 2
			row(393.6, y, 510, 20 + rh / 2, false)
			T(m[2], 409.6, y + 26, 18)
			local kx = 887
			for q = #m[1], 1, -1 do
				local w = TW(m[1][q], 12.2) + 17
				kx = kx - w
				B(kx, y + 10, w, 23, {169, 164, 180}); B(kx, y + 7.6, w, 22.5, W); T(m[1][q], kx + 8.5, y + 23.5, 12.2, INK)
				if q > 1 then kx = kx - 17; T('+', kx + 4, y + 26, 17) end
			end
		end
		for q = 0, 30 do local x = 914 + q * 10; local h = 210 + (30 - q) * 2.2; B(x, 136, 10, h, W); B(x, 136 + h, 10, 4, INK); B(x, 140 + h, 10, 406 - h, RED) end
		P('pfs', k, 1073, 590, 350, {w = {914, 90, 1236, 640}, top = 6.4, pose = true, loop = true, pop = 1, key = Z.pm})
	elseif i == 2 then Z.group('cfg'); D('f_pad', -8, -4)
	elseif i == 3 then Z.group('cfg'); lib(Z.foc, -28, -58)
	else D('p_big' .. i) end
	Z.desc('p_desc' .. i, Z.F - Z.pt)
	crumb({g.mode, g.title, 'PAUSE'}, 374, 92)
	D('h_pause')
end
local function leave(s) Z.next = s; start.exit = true; Z.pauseEnd = true; endMatch() end
KEYS.pause = function(k)
	local i = Z.pi
	if Z.foc then
		if k.back then sfx('back'); Z.foc = false; return end
		if i == 3 then libKeys(k) elseif i == 1 and k.v ~= 0 then Z.pm = wrap(Z.pm + k.v, #Z.fg.l1); sfx('slide') end
		return
	end
	if k.back then sfx('resume'); Z.pauseEnd = true
	elseif k.U or k.D then Z.pi = wrap(i + k.v, 8); Z.pt = Z.F; sfx('slide')
	elseif k.ok or k.R then
		if k.R and (i == 0 or i > 4) then return end
		if i == 0 then sfx('resume'); Z.pauseEnd = true
		elseif i == 2 then sfx('low')
		else
			sfx('ok')
			if i == 1 then return Z.howTo() end
			if i == 3 then Z.foc = true
			elseif i == 4 then Z.backTo = 'pause'; Z.cfi = 2; Z.foc = false; Z.ri = 0; go('config', 'SETTINGS', 9)
			elseif i == 5 then resetRound(); Z.pauseEnd = true
			elseif i == 6 then leave(Z.fg.cup and 'cup' or 'select')
			else leave('menu') end
		end
	end
end

----------------------------------------------------------------- result
local WB = {REMATCH = 0, ['CHANGE FIGHTERS'] = 1, ['MAIN MENU'] = 2, ['NEXT ROUND'] = 3, ['SAVE AND EXIT'] = 4, ['BACK TO MENU'] = 5, ['NEXT FIGHT'] = 6, ['TRY AGAIN'] = 7}
ENTER.win = function() Z.wt = Z.F; Z.wi = 1; local h = Z.res.head; sfx(h == 1 and 'cup' or h == 2 and 'low' or 'win'); Z.after(26, function() if Z.cur == 'win' then Z.say(Z.res.call) end end) end
DR.win = function()
	local r = Z.res
	local e, l = Z.F - Z.wt, r.who
	D('bg_dark'); D('w_bg')
	if r.head == 0 or r.head == 3 then D('w_big') end
	local sad = r.head == 2
	if l[2] then P('wb2', l[2], 1150, 650, 400, {top = 7, fx = 'd50'}) end
	if l[3] then P('wb3', l[3], 700, 650, 400, {top = 7, fx = 'd50'}) end
	P('wbig', l[1], #l > 1 and 930 or 910, 690, 560, {top = 10, pop = 1, pose = not sad, key = Z.wt})
	if r.head == 1 then Z.group('cup'); D('c_trophy', 132, -12) end
	D('w_t' .. ({winner = 0, win = 1, lose = 2, over = 3, perfect = 4})[r.call or 'winner'], -60 * (1 - ease(e / 14)))
	D('w_score')
	T(r.s1, 413, 170, 42, W, 0); T(r.s2, 479, 170, 42, W, 0); B(443, 136, 3, 34, RED)
	local n = FT[l[1] + 1].name:upper()
	local s = min(92, 92 * 600 / TW(n, 92))
	T(n, 50 - 60 * (1 - ease(e / 18)), 290, s, INK); T(n, 44 - 60 * (1 - ease(e / 18)), 284, s)
	T('VS', 48, 326, 20, GREY); T(FT[r.foe + 1].name:upper(), 80, 326, 20)
	D('w_stat')
	if r.stamp then
		local w, x = TW(r.stamp, 34) + 60, -700 * (1 - ease((e - 20) / 16))
		B(28 + x, 520, w, 50, r.good and GOLD or RED, 1, .2); T(r.stamp, 56 + x, 557, 34, r.good and INK or W)
		if r.note then T(r.note, 40 + x, 594, 17, GOLD) end
	end
	T(r.dmg, 63, 642, 28); T(r.best, 180, 642, 28); T(r.time .. 's', 330, 642, 28)
	for i, b in ipairs(r.btn) do D('w_b' .. WB[b] .. (i == Z.wi and 'on' or ''), 0, (i - 1) * 70) end
	D('h_win')
end
KEYS.win = function(k)
	local r = Z.res
	if k.v ~= 0 then Z.wi = wrap(Z.wi - 1 + k.v, #r.btn) + 1; sfx('move')
	elseif k.ok or k.back then
		sfx(k.back and 'back' or 'ok')
		r.pick = r.btn[k.back and #r.btn or Z.wi]
		Z.busy = true
		Z.after(8, function() Z.busy = false; Z.dotsTo(function() Z.out = 'win'; Z.cur = 'black' end) end)
	end
end
