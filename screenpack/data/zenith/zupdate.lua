-- ZENITH CLASH: UPDATE THE GAME and the change log.
-- The app (Updater.java) does the work. This screen leaves a word in save/update_req.txt and reads save/update_state.txt
local Z = ZENITH
local D, B, T, TW, sfx, C = Z.D, Z.B, Z.T, Z.TW, Z.sfx, Z.C
local clamp, ease, DR, KEYS, ENTER, dots = Z.clamp, Z.ease, Z.DR, Z.KEYS, Z.ENTER, Z.dotsTo
local floor, min, max = math.floor, math.min, math.max
local W, RED, BLUE, GOLD, GREY, INK = C.W, C.RED, C.BLUE, C.GOLD, C.GREY, C.INK
local LINE, DIM, TEAL, CARD = {45, 41, 52}, {109, 102, 118}, {31, 199, 154}, {22, 20, 27}
Z.VER = '1.1'
local IDLE, CHECK, SAME, FOUND, LOAD, DONE, FAIL, APK = 0, 1, 2, 3, 4, 5, 6, 7
local U = {phase = IDLE, done = 0, total = 0, parts = 0, version = '', now = '', message = '', y = 0, line = 0}
Z.up = U

local function read(p) local f = io.open(p, 'rb'); if not f then return end; local s = f:read('*a'); f:close(); return s end
local function put(p, s) os.remove(p); local f = io.open(p, 'wb'); if f then f:write(s); f:close(); return true end end
local function state()
	local s = read('save/update_state.txt')
	if not s or not s:find('\nend', 1, true) then return end
	for k, v in s:gmatch('(%a+) ([^\n]*)\n') do if U[k] ~= nil then U[k] = tonumber(v) and k ~= 'version' and tonumber(v) or v end end
end
local function ask(w)
	-- the old answer goes first, so only the app's own new answer counts
	if w == 'check' or w == 'get' then put('save/update_state.txt', 'phase ' .. (w == 'check' and CHECK or LOAD) .. '\ndone 0\ntotal ' .. U.total .. '\nparts ' .. U.parts .. '\nversion ' .. U.version .. '\nnow \nmessage \nend\n'); U.phase = w == 'check' and CHECK or LOAD; U.done = 0; U.now = '' end
	U.asked = Z.F; U.answer = false
	put('save/update_req.txt', w)
end
Z.upAsk = ask

-- the change log: the newest one from the page, else the one that came with the game
local function log()
	local s = read('save/update.txt')
	if not s or not s:find('\n## ', 1, true) then s = '\n' .. (read('data/zenith/changes.txt') or '') end
	local l, y = {}, 0
	local word = {['+'] = {'NEW', TEAL}, ['*'] = {'BETTER', BLUE}, ['-'] = {'FIXED', GOLD}}
	for t in s:gsub('\r', ''):gmatch('[^\n]+') do
		local v, d, n = t:match('^## (.-) | (.-) | (.+)$')
		if v then y = y + (y > 0 and 22 or 0); l[#l + 1] = {'v', y, v, d, n}; y = y + 74
		elseif #l > 0 and word[t:sub(1, 1)] then
			-- long lines are broken where they reach the edge
			local row, rows = '', {}
			for w in t:sub(3):gmatch('%S+') do local q = row == '' and w or row .. ' ' .. w; if TW(q, 15.5) > 690 then rows[#rows + 1] = row; row = w else row = q end end
			rows[#rows + 1] = row
			l[#l + 1] = {'t', y, word[t:sub(1, 1)], rows}; y = y + 14 + #rows * 20
		end
	end
	U.log, U.h = l, y
end
ENTER.update = function() log(); U.y, U.want = 0, 0; state(); if U.phase ~= LOAD and U.phase ~= DONE and U.phase ~= APK then ask('check') end end

-- one quiet look at the page each time the game starts. The menu then says if something is new
function Z.upMenu()
	if not U.once then U.once = true; ask('check') end
	if Z.F % 60 == 0 then state() end
	if U.phase == FOUND then
		local on = Z.MO()[1] == 'UPDATE'
		if not on then B(956, 78, 250, 30, RED, 1, .2); T('NEW VERSION ' .. (U.version ~= Z.VER and U.version or ''), 1081, 99, 15, W, 0) end
	end
end

local function mb(n) n = n / 1048576; return n >= 1000 and string.format('%.1f GB', n / 1024) or n >= 1 and string.format('%d MB', math.ceil(n)) or '1 MB' end
local BTN = {[IDLE] = 'CHECK NOW', [CHECK] = 'LOOKING...', [SAME] = 'CHECK AGAIN', [FOUND] = 'DOWNLOAD', [LOAD] = 'STOP', [DONE] = 'RESTART THE GAME', [FAIL] = 'TRY AGAIN', [APK] = 'INSTALL'}
local HEAD = {[IDLE] = 'READY', [CHECK] = 'LOOKING FOR UPDATES', [SAME] = 'UP TO DATE', [FOUND] = 'NEW VERSION', [LOAD] = 'DOWNLOADING', [DONE] = 'ALL SET', [FAIL] = 'NO LUCK', [APK] = 'READY TO INSTALL'}
local function note()
	if U.phase == FOUND then return U.parts .. (U.parts == 1 and ' part' or ' parts') .. ' of the game changed. Download ' .. mb(U.total) .. '. Wi-Fi is best.' end
	if U.phase == LOAD then return U.now ~= '' and 'Now: ' .. U.now:gsub('_', ' ') or 'Starting...' end
	if U.phase == SAME then return 'You have the newest version of everything.' end
	if U.phase == DONE then return 'The new files are in place. They load when the game starts again.' end
	if U.phase == APK then return 'Android will ask you before it installs the new app.' end
	if U.phase == FAIL then return U.message ~= '' and U.message or 'Something went wrong. Try again.' end
	if U.phase == CHECK then return 'Asking the page of the game on GitHub.' end
	return 'See if there is something new.'
end
DR.update = function()
	if Z.F % 12 == 0 then state() end
	if U.phase == CHECK and U.asked and Z.F - U.asked > 60 * 50 then U.phase, U.message = FAIL, 'No answer. Updates work in the phone app only.' end
	local e = Z.F - Z.t0
	B(0, 0, 1280, 720, {10, 7, 12})
	for q = 0, 8 do B(-60 + q * 48 - e % 48, 0, 16, 720, {18, 14, 22}, 1, .45) end
	B(0, 0, 28, 720, RED)
	T('UPDATE', 60, 92, 74, RED); T('UPDATE', 55, 88, 74); T('THE GAME', 58, 126, 26, RED)
	B(58, 138, 190, 6, RED, 1, .2); B(256, 137, 24, 7, BLUE, 1, .2)
	-- versions
	local new = U.version ~= '' and U.version ~= Z.VER and U.phase ~= SAME
	B(58, 170, 176, 96, CARD); B(58, 170, 4, 96, GREY); T('ON THIS PHONE', 76, 194, 11, GREY); T(Z.VER, 74, 248, 46)
	B(242, 170, 176, 96, CARD); B(242, 170, 4, 96, new and TEAL or LINE); T('ON THE PAGE', 260, 194, 11, GREY); T(U.version ~= '' and U.version or '- -', 258, 248, 46, new and TEAL or U.version ~= '' and W or DIM)
	-- what is going on
	local col = U.phase == FAIL and GOLD or (U.phase == SAME or U.phase == DONE or U.phase == APK) and TEAL or RED
	B(58, 286, 360, 176, CARD); B(58, 286, 360, 4, col)
	T(HEAD[U.phase], 76, 326, min(26, 26 * 324 / TW(HEAD[U.phase], 26)))
	local x, y, row = 76, 354, ''
	local nt = note()
	for w in nt:gmatch('%S+') do local q = row == '' and w or row .. ' ' .. w; if TW(q, 15) > 318 then T(row, x, y, 15, GREY, 1, 1, nil, true); y = y + 21; row = w else row = q end end
	T(row, x, y, 15, GREY, 1, 1, nil, true)
	if U.phase == LOAD or U.phase == DONE or U.phase == APK then
		local p = U.phase == LOAD and (U.total > 0 and clamp(U.done / U.total, 0, 1) or 0) or 1
		U.p = (U.p or 0) + (p - (U.p or 0)) * .12
		B(76, 420, 324, 12, LINE, 1, .2); B(76, 420, max(4, 324 * U.p), 12, col, 1, .2)
		T(floor(p * 100) .. '%', 76, 452, 16); if U.phase == LOAD then T(mb(U.done) .. ' / ' .. mb(U.total), 400, 452, 14, GREY, -1) end
	elseif U.phase == CHECK then for q = 0, 2 do B(76 + ((e * 5 + q * 108) % 324), 420, 40, 12, RED, .9, .2) end end
	-- the button
	local dead = U.phase == CHECK
	if not dead then B(54, 480, 368, 60, BLUE, 1, .15) end
	B(58, 484, 360, 52, dead and LINE or RED, 1, .15)
	T('A', 88, 518, 20, dead and GREY or W); T(BTN[U.phase], 122, 518, 22, dead and GREY or W)
	T('github.com/rodri2482/zenith-clash', 60, 572, 13.5, W, 1, 1, nil, true)
	T('The whole game and the screenpack are free there.', 60, 594, 12.5, DIM, 1, 1, nil, true); T('Your records and settings stay as they are.', 60, 614, 12.5, DIM, 1, 1, nil, true)
	-- change log
	local win = {470, 118, 1250, 660}
	T('CHANGE LOG', 474, 92, 30); B(474, 106, 760, 2, LINE); B(474, 106, 90, 2, RED)
	U.y = U.y + ((U.want or 0) - U.y) * .25
	for i, l in ipairs(U.log or {}) do
		local y = 128 + l[2] - U.y
		if y > 40 and y < 670 then
			if l[1] == 'v' then
				local first = l[3] == Z.VER
				B(474, y, 760, 58, CARD, 1, 0, win); B(474, y, 6, 58, first and RED or DIM, 1, 0, win)
				T(l[3], 496, y + 42, 38, first and RED or W, 1, 1, win); local w = TW(l[3], 38)
				T(l[5], 516 + w, y + 28, min(18, 18 * (690 - w) / TW(l[5], 18)), W, 1, 1, win); T(l[4]:upper() .. (first and '   -   YOU ARE HERE' or ''), 516 + w, y + 47, 11, GREY, 1, 1, win)
			else
				local h = 6 + #l[4] * 20
				B(474, y, 62, 20, l[3][2], 1, .15, win); T(l[3][1], 505, y + 14.5, 10.5, l[3][2] == GOLD and INK or W, 0, 1, win)
				for q, s in ipairs(l[4]) do T(s, 552, y + 15 + (q - 1) * 20, 15.5, {222, 218, 230}, 1, 1, win, true) end
			end
		end
	end
	local see = 532
	if (U.h or 0) > see then local bh = see * see / U.h; B(1246, 122, 3, see, LINE); B(1246, 122 + (see - bh) * U.y / (U.h - see), 3, bh, RED) end
	Z.hintsAt({{'UP DOWN', 'READ'}, {'A', BTN[U.phase]}, {'B', 'BACK'}})
end
KEYS.update = function(k)
	if k.back then sfx('back'); if U.phase == LOAD then U.back = true end; dots('menu')
	elseif k.U or k.D then local w = clamp((U.want or 0) + k.v * 90, 0, max(0, (U.h or 0) - 532)); if w ~= U.want then sfx('move') end; U.want = w
	elseif k.ok then
		if U.phase == CHECK then sfx('low') return end
		sfx('ok')
		if U.phase == FOUND then ask('get'); U.p = 0
		elseif U.phase == LOAD then ask('stop')
		elseif U.phase == DONE then ask('restart')
		elseif U.phase == APK then ask('install')
		else ask('check') end
	end
end
