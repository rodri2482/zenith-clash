-- ZENITH CLASH: HOW TO PLAY, opened from the battle menu. Every move of the fighter in play: buttons, energy, damage, hits, a tip, and the fighter doing it.
-- howto.lua is measured in the real engine (prototype/source/howto.py); moveAnim (engine, pad.go) lends the animations of the fighter who is loaded
local Z = ZENITH
local D, B, BO, T, TW, P, face, sfx, C, FT = Z.D, Z.B, Z.BO, Z.T, Z.TW, Z.P, Z.face, Z.sfx, Z.C, Z.FT
local wrap, clamp, ease, DR, KEYS, ENTER = Z.wrap, Z.clamp, Z.ease, Z.DR, Z.KEYS, Z.ENTER
local floor, min, max = math.floor, math.min, math.max
local W, RED, BLUE, GOLD, GREY, INK = C.W, C.RED, C.BLUE, C.GOLD, C.GREY, C.INK
local PANEL, LINE, DIM, TEAL = {22, 20, 27}, {45, 41, 52}, {109, 102, 118}, {31, 199, 154}
local HOW = {}
do local f = loadFile and loadFile('data/zenith/howto.lua') or loadfile('data/zenith/howto.lua'); if f then local ok, t = pcall(f); if ok and type(t) == 'table' then HOW = t end end end
local SEC = {C = 'START HERE', S = 'SPECIALS AND SUPERS', A = 'BASIC ATTACKS', E = 'AFTER EVO', U = 'WORKS FOR EVERYONE'}
-- the same for every fighter
local ALL = {
	{'U', 'Block', {'BLOCK'}, 0, 0, 0, 'Hold it. Blocked hits do little or no damage.', {}},
	{'U', 'Dodge behind the rival', {'RB'}, 1000, 0, 0, 'Only while you are being hit. You appear behind the attacker.', {}},
	{'U', 'Energy burst', {'BLOCK', 'RB'}, 2000, 0, 0, 'Only while you are being hit. It throws the rival away from you.', {}},
	{'U', 'Run or step back', {'FORWARD FORWARD'}, 0, 0, 0, 'Tap a direction twice. Forward to run in, back to get away.', {}},
	{'U', 'Fill your energy', {'HIT'}, 0, 0, 0, 'Landing hits and taking them both fill the energy bar under your life.', {}}}
local TAG = {'U', 'Swap fighter', {'TAG'}, 0, 0, 0, 'Your partner jumps in. The one who rests is safe.', {}}

local H = {i = 1, who = 1, l = {}, y = 0, t = 0}
Z.how = H
local function build()
	local g = Z.fg
	local k = g.l1[H.who]
	local l = {}
	local n = 0
	for _, m in ipairs(HOW[FT[k + 1].id] or {}) do l[#l + 1] = m end
	for _, m in ipairs(ALL) do l[#l + 1] = m end
	if g.n > 1 and g.team == 3 then l[#l + 1] = TAG end
	-- where each row sits, section titles included
	local y, s = 0, nil
	H.pos, H.heads = {}, {}
	for i, m in ipairs(l) do
		if m[1] ~= s then s = m[1]; H.heads[#H.heads + 1] = {y, SEC[s] or s}; y = y + 34 end
		H.pos[i] = y; y = y + 44
	end
	H.k, H.l, H.h, H.i, H.y, H.t, H.an = k, l, y, 1, 0, Z.F, {}
	H.pn = H.who * 2 - 1 -- the engine counts side 1 as 1, 3, 5
end
local ARROW = {DOWN = 'DOWN', FORWARD = 'FWD', BACK = 'BACK', JUMP = 'JUMP', ['DOWN-FORWARD'] = 'DN-FWD', ['DOWN-BACK'] = 'DN-BACK', ['UP-FORWARD'] = 'UP-FWD', ['UP-BACK'] = 'UP-BACK'}
local function caps(m) local t = {}; for i, v in ipairs(m[3]) do t[i] = ARROW[v] or v end return t end
-- the first moves, for the panel of the battle menu
function Z.howFirst(k, n) local t = {}; for _, m in ipairs(HOW[FT[k + 1].id] or {}) do if #t < n then t[#t + 1] = {caps(m), m[2]} end end return t end
function Z.howTo() H.who = wrap(Z.pm or 0, #Z.fg.l1) + 1; Z.show('howto') end
ENTER.howto = function() build() end

local function keycaps(l, x, y, s, right) -- button caps; right: x is the right edge. gives back the width
	local w = 0
	for i, t in ipairs(l) do w = w + TW(t, s) + s * 1.1 + (i > 1 and s * 1.1 or 0) end
	if right then x = x - w end
	for i, t in ipairs(l) do
		if i > 1 then T('+', x + s * .24, y + s * 1.18, s * 1.1, GREY); x = x + s * 1.1 end
		local q = TW(t, s) + s * 1.1
		B(x, y + s * .2, q, s * 1.7, {169, 164, 180}); B(x, y, q, s * 1.65, W); T(t, x + s * .55, y + s * 1.2, s, INK)
		x = x + q
	end
	return w
end

-- the fighter doing the move. The measured animations follow each other, then a short rest
local BOX = {664, 118, 1236, 452}
local function stage(m)
	local x0, y0, x1, y1 = unpack(BOX)
	B(x0, y0, x1 - x0, y1 - y0, {15, 14, 19}); B(x0, y0, x1 - x0, 4, RED)
	for q = 0, 13 do B(x0 + q * 41, y1 - 62 - q * 2, 41, 62 + q * 2, RED, .16) end
	B(x0, y1 - 40, x1 - x0, 2, LINE)
	local sq, tot = m[8] or {}, 0
	for _, a in ipairs(sq) do tot = tot + a[2] end
	local e = Z.F - H.t
	local drawn
	if moveAnim and H.pn then
		local t, no, at = e % (tot + 50), 0, nil
		if t < tot then for _, a in ipairs(sq) do if t < a[2] then no, at = a[1], t; break end; t = t - a[2] end end
		local key = no .. (at and 'm' or 'i')
		if H.last ~= key or at == 0 then H.last = key; local a, len, sc = moveAnim(H.pn, no); H.an = a and {a, sc} or nil end
		local a = H.an
		if a and a[1] then
			local z = 2.7 * a[2]
			animSetLocalcoord(a[1], 1280, 720)
			animSetWindow(a[1], x0 + 2, y0 + 4, x1 - 2, y1 - 2)
			animSetScale(a[1], z, z); animSetFacing(a[1], 1)
			animSetPos(a[1], x0 + (x1 - x0) * .42, y1 - 40)
			animDraw(a[1]); animUpdate(a[1])
			drawn = true
		end
	end
	if not drawn then P('how', H.k, (x0 + x1) / 2, y1 - 40, 250, {top = 5, pose = tot > 0, loop = true, key = H.t, w = BOX}) end
end
local function pips(n, x, y) -- energy: one block for each 1000
	if n <= 0 then return T('FREE', x, y + 13, 16, TEAL) end
	local f = n / 1000
	for q = 1, math.ceil(f) do B(x + (q - 1) * 30, y, 26, 14, LINE, 1, .2); B(x + (q - 1) * 30, y, 26 * min(1, f - q + 1), 14, GOLD, 1, .2) end
	if f > 0 and f < 1 then T('HALF A BAR', x + 36, y + 13, 14, GREY) elseif f == 1 then T('1 BAR', x + 36, y + 13, 14, GREY) else T((f % 1 == 0 and floor(f) or string.format('%.1f', f)) .. ' BARS', x + math.ceil(f) * 30 + 8, y + 13, 14, GREY) end
end
DR.howto = function()
	local g, f = Z.fg, FT[H.k + 1]
	B(0, 0, 1280, 720, {10, 7, 12}, .97)
	T('HOW TO PLAY', 44, 34, 14, RED)
	local nm = f.name:upper()
	local s = min(50, 50 * 430 / TW(nm, 50))
	T(nm, 46, 82, s, RED); T(nm, 42, 79, s)
	B(44, 94, 170, 6, RED, 1, .2); B(222, 93, 22, 7, BLUE, 1, .2)
	-- the team
	if #g.l1 > 1 then
		local x = 664
		for i, k in ipairs(g.l1) do
			local n = FT[k + 1].name:upper(); local w = TW(n, 15) + 34
			B(x, 66, w, 32, i == H.who and RED or PANEL, 1, .176); T(n, x + 19, 87, 15, i == H.who and W or GREY); x = x + w + 4
		end
		T('LEFT RIGHT', x + 12, 87, 12, DIM)
	else T(f.series:upper(), 664, 87, 15, GREY) end
	-- the list
	local win = {40, 110, 640, 640}
	local want = clamp(H.pos[H.i] - 210, 0, max(0, H.h - 526))
	H.y = H.y + (want - H.y) * .25
	for _, h in ipairs(H.heads) do
		local y = 114 + h[1] - H.y
		if y > 80 and y < 640 then T(h[2], 46, y + 22, 13, RED, 1, 1, win); B(46 + TW(h[2], 13) + 14, y + 17, 640 - 60 - TW(h[2], 13), 1, LINE, 1, 0, win) end
	end
	for i, m in ipairs(H.l) do
		local y = 114 + H.pos[i] - H.y
		if y > 66 and y < 640 then
			local on = i == H.i
			if on then B(40, y - 1, 594, 42, BLUE, 1, .12, win) end
			B(44, y + 2, 586, 36, on and RED or PANEL, 1, .12, win)
			if y > 104 and y < 604 then
				local w = keycaps(caps(m), 616, y + 8, 12.5, true)
				local z = min(18, 18 * (530 - w) / TW(m[2], 18))
				T(m[2], 62, y + 27, z, on and W or {205, 201, 212})
			end
		end
	end
	if H.h > 526 then local bh = 526 * 526 / H.h; B(648, 114, 3, 526, LINE); B(648, 114 + (526 - bh) * H.y / (H.h - 526), 3, bh, RED) end
	-- the chosen move
	local m = H.l[H.i]
	local k = ease((Z.F - H.t) / 10)
	stage(m)
	local x = 664
	T(m[2]:upper(), x + 14 * (1 - k), 492, min(32, 32 * 560 / TW(m[2]:upper(), 32)))
	keycaps(caps(m), x, 504, 19)
	if m[9] then local t = 'OR  ' .. m[9]; T(t, 1236, 526, 15, GREY, -1) end
	B(x, 548, 572, 1, LINE)
	T('ENERGY', x, 566, 11, GREY); pips(m[4], x, 572)
	if m[5] > 0 then
		T('DAMAGE', x + 250, 566, 11, GREY); B(x + 250, 575, 130, 9, LINE); B(x + 250, 575, 130 * min(1, m[5] / 500), 9, m[5] >= 350 and GOLD or RED); T(m[5], x + 390, 586, 18)
		T('HITS', x + 480, 566, 11, GREY); T(m[6], x + 480, 588, 20)
	end
	if m[7] ~= '' then
		B(x, 600, 572, 40, {16, 15, 20}); B(x, 600, 5, 40, RED)
		local z = min(15.5, 15.5 * 540 / TW(m[7], 15.5, true))
		T(m[7], x + 18, 625, z, W, 1, 1, nil, true)
	end
	T(string.format('%02d', H.i) .. ' / ' .. #H.l, 46, 676, 14, DIM)
	T('Damage was measured on a standing rival with full life.', 130, 676, 12.5, DIM, 1, 1, nil, true)
	D('h_guide')
end
KEYS.howto = function(k)
	if k.back then sfx('back'); Z.show('pause'); return end
	if k.U or k.D then H.i = wrap(H.i - 1 + k.v, #H.l) + 1; H.t, H.last = Z.F, nil; sfx('move')
	elseif k.v ~= 0 and #Z.fg.l1 > 1 then H.who = wrap(H.who - 1 + k.v, #Z.fg.l1) + 1; build(); sfx('slide')
	elseif k.ok then H.t, H.last = Z.F, nil; sfx('ok') end
end
