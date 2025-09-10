-- the most jank ass implementation of minesweeper you'll ever see

local WIDTH, HEIGHT, NUM = 8, 8, 10

local ZOOM = 2

local UPDATE_WINDOW_SIZE = 0

math.randomseed(os.time())

local field, shown, surround, flag = {}, {}, {}, {}
for r = 1, HEIGHT do
	field[r] = {}
	shown[r] = {}
	surround[r] = {}
	flag[r] = {}
end

for i = 1, NUM do
	--field[math.random(1, HEIGHT)][math.random(1, WIDTH)] = 0

	local r, c = 1, 1
	repeat
		r, c = math.random(1, HEIGHT), math.random(1, WIDTH)
	until not field[r][c]
	field[r][c] = 0
end

local flagcount = 0
local cx, cy = 1, 1

local FIRST_TILE = true
local LOST = false
local WIN = false


local RESET = true

love.graphics.setDefaultFilter("nearest", "nearest", 1)

local img = {
	up = love.graphics.newImage("graphics/up.png"),
	down = love.graphics.newImage("graphics/down.png"),
	down_a = love.graphics.newImage("graphics/pressed.png"),
	bomb = love.graphics.newImage("graphics/bomb.png"),
	side = love.graphics.newImage("graphics/side.png"),
	corner_bl = love.graphics.newImage("graphics/corner_bl.png"),
	corner_br = love.graphics.newImage("graphics/corner_br.png"),
	corner_tl = love.graphics.newImage("graphics/corner_tl.png"),
	corner_tr = love.graphics.newImage("graphics/corner_tr.png"),
	top = love.graphics.newImage("graphics/top.png"),
	flag = love.graphics.newImage("graphics/flag.png"),
	win = love.graphics.newImage("graphics/face_win.png"),
	lose = love.graphics.newImage("graphics/face_lose.png"),
	press = love.graphics.newImage("graphics/face_surprise.png"),
	face = love.graphics.newImage("graphics/face_happy.png"),
}

local timerstart = love.timer.getTime()
local currentime = 0

function love.load()
	--love.window.setIcon(img.bomb)
end

function love.update()

	if UPDATE_WINDOW_SIZE then
		love.window.setMode(ZOOM*(WIDTH*16 + 16), ZOOM*(HEIGHT*16 + 32))
		UPDATE_WINDOW_SIZE = nil
	end
	if RESET then

		LOST = false
		WIN = false

		field, shown, surround, flag = {}, {}, {}, {}
		for r = 1, HEIGHT do
			field[r] = {}
			shown[r] = {}
			surround[r] = {}
			flag[r] = {}
		end

		for i = 1, NUM do
			--field[math.random(1, HEIGHT)][math.random(1, WIDTH)] = 0

			local r, c = 1, 1
			repeat
				r, c = math.random(1, HEIGHT), math.random(1, WIDTH)
			until not field[r][c]
			field[r][c] = 0
		end

		timerstart = love.timer.getTime()
		currentime = 0

		FIRST_TILE = true

		RESET = false
	end

	mx, my = love.mouse.getPosition()
	local released = nil
	mpr = mouse_pressed
	mdp = md
	md = love.mouse.isDown(1) and 1 or love.mouse.isDown(2) and 2 or nil
	if mdp and md then
		mouse_pressed = md
	else
		mouse_pressed = nil
	end

	if mpr and not md then
		released = true
	else
		released = false
	end

	cx, cy = math.ceil((mx-8*ZOOM)/(16*ZOOM)), math.ceil((my-24*ZOOM)/(16*ZOOM))


	if (not LOST and not WIN) and cx>0 and cx<=WIDTH and cy>0 and cy<=HEIGHT then
		if mdp==1 and not md then
			shown[cy][cx] = 0

			if FIRST_TILE then
				--[[for i = math.max(1, cy-1), math.min(HEIGHT, cy+1) do
					for o = math.max(1, cx-1), math.min(WIDTH, cx+1) do
						if field[i][o] then
							field[i][o] = nil
							local r, c = 1, 1
							repeat
								r, c = math.random(1, HEIGHT), math.random(1, WIDTH)
							until not field[r][c]
							field[r][c] = 0
						end
					end
				end]]

				if field[cy][cx] then
					field[cy][cx] = nil
					local r, c = 1, 1
					repeat
						r, c = math.random(1, HEIGHT), math.random(1, WIDTH)
					until not field[r][c]
					field[r][c] = 0
				end
			end

			if field[cy][cx] then
				LOST = true
			end
			FIRST_TILE = false
		end

		if mdp==2 and not mouse_pressed then
			flag[cy][cx] = not flag[cy][cx]
		end

	end

	WIN = 0
	for r = 1, HEIGHT do
		for c = 1, WIDTH do
			if surround[r][c] == 0 and shown[r][c] then
				for i = math.max(1, r-1), math.min(HEIGHT, r+1) do
					for o = math.max(1, c-1), math.min(WIDTH, c+1) do
						shown[i][o] = 0
					end
				end
			end

			WIN = WIN and (shown[r][c] or field[r][c])
		end
	end

end

function love.draw()
	love.graphics.push()
	love.graphics.scale(ZOOM)

	love.graphics.clear(0, 0, 0)
	love.graphics.setColor(1, 1, 1)

	love.graphics.draw(img.side, 0, 24, 0, 1, HEIGHT)
	love.graphics.draw(img.side, WIDTH*16+8, 24, 0, 1, HEIGHT)
	love.graphics.draw(img.side, WIDTH*16+8, HEIGHT*16+24, math.pi / 2, 1, WIDTH)
	--love.graphics.draw(img.top, WIDTH*32+16, 32, math.pi / 2, 2, 2*WIDTH)

	love.graphics.draw(img.corner_tl, 0, 0)
	love.graphics.draw(img.corner_tr, WIDTH*16+8, 0)
	love.graphics.draw(img.top, 8, 0, 0, 2*WIDTH, 1)
	love.graphics.draw(img.corner_bl, 0, HEIGHT*16+24)
	love.graphics.draw(img.corner_br, WIDTH*16+8, HEIGHT*16+24)

	flagcount = 0
	for r = 1, HEIGHT do
		for c = 1, WIDTH do
			local spr = "up"
			local count = 0
			if shown[r][c] then
				spr = "down"
				--local count = 0
				for i = math.max(1,r-1), math.min(HEIGHT, r+1) do
					for o = math.max(1,c-1), math.min(WIDTH, c+1) do
						count = field[i][o] and count+1 or count
					end
				end
				surround[r][c] = count

			else
				spr = "up"
				if field[r][c] then
					--spr = "bomb"
				end
				if flag[r][c] then
					spr = "flag"
					flagcount = flagcount + 1
				end
			end


			love.graphics.setColor(1, 1, 1)
			if cx==c and cy==r then
				--love.graphics.setColor(.7, .7, .7)

				if mouse_pressed then
					spr = "down_a"
					love.graphics.setColor(1, 1, 1)
				end
			else
			end

			love.graphics.draw(img[spr], (c-1)*16 + 8, (r-1)*16 + 24)
			if shown[r][c] then
				if count == 1 then love.graphics.setColor(0, 0, 1)
				elseif count == 2 then love.graphics.setColor(0, .5, 0)
				elseif count == 3 then love.graphics.setColor(1, 0, 0)
				elseif count == 4 then love.graphics.setColor(0, 0, .5)
				elseif count == 5 then love.graphics.setColor(.5, 0, 0)
				elseif count == 6 then love.graphics.setColor(0, .5, .5)
				elseif count == 7 then love.graphics.setColor(0, 0, 0)
				elseif count == 8 then love.graphics.setColor(.5, .5, .5)
				end
				love.graphics.print(count==0 and "" or count, (c-1)*16 + 12, (r-1)*16 + 25)
			end
		end
	end

	if LOST then
		love.graphics.setColor(1, 1, 1)
		for r = 1, HEIGHT do
			for c = 1, WIDTH do
				if field[r][c] then
					love.graphics.draw(img.bomb, (c-1)*16 + 8, (r-1)*16 + 24)
				end
			end
		end
	end

	if not LOST and not WIN then
		currentime = math.floor(love.timer.getTime() - timerstart)
	end

	love.graphics.setColor(1, 1, 1)

	local face = WIN and "win" or LOST and "lose" or (mouse_pressed==1 and cy>0) and "press" or (mouse_pressed==1 and mx<(WIDTH*8+16)*ZOOM and mx>WIDTH*8*ZOOM and my<21*ZOOM and my>5*ZOOM) and "down_a" or "face"
	love.graphics.draw(img[face], WIDTH*8, 5)


	love.graphics.setColor(0, 0, 0)
	love.graphics.rectangle("fill", 8, 5, 24, 16)
	love.graphics.rectangle("fill", WIDTH*16 - 16, 5, 24, 16)
	love.graphics.setColor(1, 0, 0)
	love.graphics.print(NUM-flagcount, 8, 5)
	love.graphics.print(currentime, WIDTH*16 - 16, 5)


	if mdp==1 and md==nil and mx<(WIDTH*8+16)*ZOOM and mx>WIDTH*8*ZOOM and my<21*ZOOM and my>5*ZOOM then
		RESET = 0
	end

	love.graphics.pop()
end

function love.keypressed(key)
	if key=="-" then
		ZOOM = math.max(1, ZOOM-1)
	elseif key=="=" then
		ZOOM = ZOOM+1
	end

	RESET = string.find("wasdio", key, 1, 0)
	UPDATE_WINDOW_SIZE = string.find("wasdio-=", key, 1, 0)

	WIDTH = math.max(1, WIDTH+(key=="d" and 1 or key=="a" and -1 or 0))
	HEIGHT = math.max(1, HEIGHT+(key=="w" and 1 or key=="s" and -1 or 0))
	NUM = math.max(0, NUM+(key=="i" and 1 or key=="o" and -1 or 0))
end
