-- StayPut 2. A passion project made to learn Lua and LÖVE2D.
-- Originating from a game made in TurboWarp/Scratch. This is a remake of the original game in Lua using the LÖVE2D framework.

-- Dependencies and version
if os.getenv("LOVE2D_TOOLS") then
	pcall(require, "_love2d_tools_bridge")
end
print(love.getVersion())
print(love.graphics.getRendererInfo())
print("\n")

GAME_VER = "v0.1.8"

local updNotifTime = 0

objects = {}
bosses = {}

-- getting helpers -----------------------------------

local Menu = require("menu")
local discordRPC = require("lib/discordRPC")

local Player = require("baller")
local object = require("objects")

local https = require("https")
local json = require("lib/json")

local Musichandler = require("/helpers/musichandler")
local drawButtons = require("/helpers/drawbuttons")
local gameoverHelper = require("/helpers/gameoverhelper")
local otherrenders = require("/helpers/otherrenders")
local roundlogic = require("/helpers/roundlogic")
------ drawButtons.lua
local drawChoiceButtons = drawButtons.drawChoiceButtons
local drawUpgradeChoiceButtons = drawButtons.drawUpgradeChoiceButtons
-- gameoverhelper.lua
local drawGAMEOVER = gameoverHelper.drawGAMEOVER
-- otherrenders.lua
local drawPlayerUI = otherrenders.drawPlayerUI
local drawIndicator = otherrenders.drawIndicator
local drawFloor = otherrenders.drawFloor
-- roundlogic.lua
local roundUpdate = roundlogic.roundUpdate
-- ^ applying helper functions ^ ---------------------

local lastEnemy = nil

local discordrefreshTimer = 0


-- Runtime state
local gameoverOptions = {
	[1] = "RESTART EXPERIMENT",
	[2] = "STOP PROGRAM",
	[3] = "VIEW INFORMATION"
}
local gameoverSelected = 0
local gameoverTimeAt = nil
greenFlashAlpha = 0

quitCount = 0
local quitCountTimer = 3

local function removenum(id)
	return id:gsub("%d", "")
end

local function tableContains(table, val)
	for _, value in ipairs(table) do
		if value == val then
			return true
		end
	end
	return false
end

local clickimg = love.graphics.newImage("sprites/skullparti.png")
local clickParticleSystem = love.graphics.newParticleSystem(clickimg)
clickParticleSystem:setSpinVariation(1)
clickParticleSystem:setParticleLifetime(1.75)
clickParticleSystem:setEmissionArea("normal",0,0)
clickParticleSystem:setSpread(0) -- direction should be set manually when emitting these
clickParticleSystem:setSpeed(125)
clickParticleSystem:setColors(1,1,1,0,1,1,1,0.5,1,1,1,0)
clickParticleSystem:setSizes(0.06)
clickParticleSystem:setLinearAcceleration(0,300)

keyEditing = {
	keybind_WIP_timer = 0,
	keybind_toBeEdited = "",
	editingMasterVolume = false
}

-- Click effects
local clickfx = love.graphics.newCanvas(240,200)
clickfx:renderTo(function ()
	love.graphics.rectangle("fill",0,0,240,200)
end)
local clickfxSquareSystem = love.graphics.newParticleSystem(clickfx)
clickfxSquareSystem:setSizes(1,0)
clickfxSquareSystem:setParticleLifetime(0.3)
clickfxSquareSystem:setSpeed(0)
clickfxSquareSystem:setColors(1,0,0,1,1,0,0,0)

-- +==========================================================================+
-- | GAME DATA AND OPTIONS                                                    |
-- +==========================================================================+
RoundData = {

	ongoing = true,

	level = 0,
	time = 1,
	starttime = 20,

	difficultyTBO = 3,
	spawnTimer = 3,

	enemyPicker = false,
	upgradePicker = false,
	enemiesActive = {},
	upgradesActive = {},
}

AchievementData = {
	surviveTime = 0,
	damageTaken = 0,
	chipDamageTaken = 0,
}

-- Enemy and upgrade options
EnemyOptions = {
	{
		id = "square",
		title = "Box",
		desc = "A heavy box. Appears in random sizes, Falls to get in your way.",
		cd = -RoundData.difficultyTBO / 3,
		lvl = 0
	},
	{ 
		id = "follower",
		title = "Follower",
		desc = "Follows and pushes the player.",
		cd = 0,
		lvl = 0
	},
	{
		id = "bomb",
		title = "Bomb",
		desc = "Weak object, explodes with projectiles in all directions.",
		cd = RoundData.difficultyTBO * 0.15,
		lvl = 0
	},
	{
		id = "zip",
		title = "Zip",
		desc = "A quick and strong object that dashes toward the player multiple times.",
		cd = RoundData.difficultyTBO * 0.35,
		lvl = 5
	},
	{
		id = "tripwire",
		title = "Stopwire",
		desc = "A weak and light object that watches your movement, sit still for a moment to avoid getting hurt.",
		cd = -RoundData.difficultyTBO / 3,
		lvl = 5
	},
	{
		id = "musicbox",
		title = "Music Box",
		desc = "A familiar object that slows down the player as they come near.",
		cd = RoundData.difficultyTBO * 0.1,
		lvl = 5
	},
	{
		id = "tripmine",
		title = "Tripmine",
		desc = "Touching this small and light object will deal 75 chip damage. The corners are safe.",
		cd = 0,
		lvl = 0
	},
	{
		id = "cannon",
		title = "Cannon",
		desc = "A floating weapon that fires strong projectiles at the player.",
		cd = RoundData.difficultyTBO * 0.5,
		lvl = 5
	},
	{
		id = "popper",
		title = "Popper",
		desc = "Releases dangerous mid-ranged confetti toward the player.",
		cd = RoundData.difficultyTBO * 0.5,
		lvl = 5,
	}
}

UpgradeOptions = {
	{
		id = "DoubleJump",
		title = "Double Jump",
		desc = "Grants an extra jump.",
	},
	{
		id = "DoubleJump2",
		title = "Double Jump",
		desc = "Grants an extra jump.",
	},
	{
		id = "DensityUp",
		title = "Density Up",
		desc = "+0.5x Density\n\nMakes you heavier, making you more resilliant to knockback.",
	},
	{
		id = "DensityUp2",
		title = "Density Up",
		desc = "+0.5x Density\n\nMakes you heavier, making you more resilliant to knockback.",
	},
	{
		id = "DashCDDown",
		title = "Dash CD Down",
		desc = "-0.55s Dash Cooldown\n\nReduces the cooldown of your dash.",
	},
	{
		id = "DashCDDown2",
		title = "Dash CD Down",
		desc = "-0.55s Dash Cooldown\n\nReduces the cooldown of your dash.",
	}
}
-- starter enemies possibly
OffensiveEnemies = {
	{ id = "follower" },
	{ id = "bomb" },
	{ id = "tripmine" },
}

-- choice UI state and selection
ChoiceButtons = {
	{ x = 115, y = 100, width = 240, height = 200, id = "", title = "", desc = "" },
	{ x = 413, y = 100, width = 240, height = 200, id = "", title = "", desc = "" },
	{ x = 711, y = 100, width = 240, height = 200, id = "", title = "", desc = "" },
}

UpgradeChoiceButtons = {
	{ x = 115, y = 100, width = 240, height = 200, id = "", title = "", desc = "" },
	{ x = 413, y = 100, width = 240, height = 200, id = "", title = "", desc = "" },
	{ x = 711, y = 100, width = 240, height = 200, id = "", title = "", desc = "" },
}

local function refreshChoiceButtons()
	local pool = {}
	for i, option in ipairs(EnemyOptions) do
		local invalid = false

		for _, activeId in ipairs(RoundData.enemiesActive) do
			if option.id == activeId then
				invalid = true
			end
		end
		if option.lvl > RoundData.level then
			invalid = true
		end

		if not invalid then
			table.insert(pool, option)
		end
	end

	if #pool == 0 then
		RoundData.enemyPicker = false
		RoundData.ongoing = true
		return
	end

	for i = 1, 3 do
		if #pool > 0 then
			local randomIndex = love.math.random(1, #pool)
			local chosenEnemy = table.remove(pool, randomIndex)

			ChoiceButtons[i].id = chosenEnemy.id
			ChoiceButtons[i].title = chosenEnemy.title
			ChoiceButtons[i].desc = chosenEnemy.desc
		else
			ChoiceButtons[i].id = nil
			ChoiceButtons[i].title = "No Option"
			ChoiceButtons[i].desc = "All out of obstacle choices."
		end
	end
end

local function refreshUpgradeChoiceButtons()
	local pool = {}

	for i, option in ipairs(UpgradeOptions) do
		local alreadyingame = false

		for _, activeId in ipairs(RoundData.upgradesActive) do
			if option.id == activeId then
				alreadyingame = true
			end
		end

		if not alreadyingame then
			table.insert(pool, option)
		end
	end

	if #pool == 0 then
		RoundData.upgradePicker = false
		RoundData.ongoing = true
	end

	for i = 1, 3 do
		if #pool > 0 then
			local randomIndex = love.math.random(1, #pool)
			local chosenUpgrade = table.remove(pool, randomIndex)
			local backupi = i
			for i = #pool, 1, -1 do
			    local item = pool[i]
				local id = removenum(chosenUpgrade.id)
			    if item.id:match(id) then
			        table.remove(pool, i)
			    end
			end
			i = backupi
			UpgradeChoiceButtons[i].id = chosenUpgrade.id
			UpgradeChoiceButtons[i].title = chosenUpgrade.title
			UpgradeChoiceButtons[i].desc = chosenUpgrade.desc
		else
			UpgradeChoiceButtons[i].id = nil
			UpgradeChoiceButtons[i].title = "No Option"
			UpgradeChoiceButtons[i].desc = "All out of upgrade choices."
		end
	end
end

local spawnHold = {} --                                         -----------------------  Dev utility to spawn stuff
local spawnHoldDelay = 0.75 --
local spawnHoldRepeatInterval = 0.01 --
local spawnKeyConfig = { --
	["1"] = "square",
	["2"] = "follower",
	["3"] = "bomb",
	["4"] = "tripwire",
	["5"] = "zip",
	["6"] = "musicbox",
	["7"] = "tripmine",
	["8"] = "cannon",
	["9"] = "popper",
}

-- Discord presence

local discordAppId = os.getenv("DISCORD_APP_ID") or "1522718970082365480"
local discordEnabled = false
local discordPresenceStart = nil

local function setDiscordPresence(details, state)
	if not discordEnabled then
		return
	end

	discordRPC.updatePresence({
		details = details,
		state = state,
		startTimestamp = discordPresenceStart or os.time(),
		instance = 0,
	})
end

local function updateDiscordPresence()
	if not discordEnabled then
		return
	end
	if menuVisible then
		setDiscordPresence("In the menu")
	elseif gameRunning then
		setDiscordPresence("Playing StayPut, " .. player.hp .. " Hits left, on level " .. RoundData.level)
	else
		setDiscordPresence("Paused", "Taking a break")
	end
end

-- +==========================================================================+
-- | LÖVE INITIALIZATION                                                      |
-- +==========================================================================+
function love.load()
	love.graphics.setDefaultFilter("linear", "linear")

	love.physics.setMeter(64)
	world = love.physics.newWorld(0, 15 * 64, true)
	
	function beginContact(a,b)
	for _, boss in ipairs(bosses) do
		if a == boss.fixture or b == boss.fixture then
			if boss.name == "boss1" then
				if boss.currentbehavior == "charge" and (a == floorFixture or b == floorFixture) then
					local cx,cy = boss.newBody:getPosition()

					local bounds = {
						["top"] = 0,
						["left"] = 190,
						["right"] = 878,
					}	

					if cx > bounds["left"] and cx < bounds["right"] then
						boss.jumpfunc(250)
					else
						boss.newBody:setLinearVelocity(0,-1000)
					end
				end
			end
		end
	end
	end

	function endContact(a,b)

	end

	world:setCallbacks(beginContact, endContact)

	Keybinds = {
		["Jump"] = "space",
		["Up"] = "w",
		["Left"] = "a",
		["Right"] = "d",
		["Down"] = "s",
		["Dash"] = "lshift",
	}

	local floorWidth = 700
	local floorHeight = 400

	local floorTopY = 490
	local floorCenterY = floorTopY + (floorHeight / 2)

	Camera = require("lib/camera")
	Flux = require("lib/flux")
	cam = Camera(533, 300)
	camZoom = 1
	camZoom2 = 1

	FPSCountToggle = false
	FPSCount = love.timer.getFPS()

	floorBody = love.physics.newBody(world, 533, floorCenterY, "static")
	floorShape = love.physics.newRectangleShape(floorWidth, floorHeight)
	floorFixture = love.physics.newFixture(floorBody, floorShape)
	floorFixture:setFriction(1)

	GAMEOVER = false
	gameoverInfoShown = false

	errorSound = love.audio.newSource("sounds/sfx/error.mp3", "static")
	movemenuSound = love.audio.newSource("sounds/sfx/move.mp3", "static")
	movemenuSound:setVolume(0.4)
	IntroSound = love.audio.newSource("sounds/sfx/move.mp3", "static")
	IntroSound2 = love.audio.newSource("sounds/sfx/select.mp3", "static")
	selectSound = love.audio.newSource("sounds/sfx/select.mp3", "static")
	selectSound:setVolume(0.8)
	equipSound = love.audio.newSource("sounds/sfx/equip.mp3", "static")
	sfx_crit = love.audio.newSource("sounds/sfx/crit.mp3", "static")
	selectbadSound = love.audio.newSource("sounds/sfx/selectbad.mp3","static")
	selectbadSound:setVolume(0.75)

	barRecoverSound = love.audio.newSource("sounds/sfx/barheal.mp3", "static")
	barRecoverSound:setPitch(1.3)
	barRecoverSound:setVolume(0.65)

	hpImg = love.graphics.newImage("sprites/mint/hp.png")

	gameStopTimer = 0

	menuVisible = true
	gameRunning = false
	gameStarted = false
	settingsVisible = false
	IntroPlaying = false
	IntroFrame = 1
	IntroFrameDelay = 0.5
	IntroPlayedBefore = false
	Fullscreen = false
	MasterVolume = 1

	IntroFrames = {
		love.graphics.newImage("sprites/mspawn/mspawn1.png"),
		love.graphics.newImage("sprites/mspawn/mspawn2.png"),
		love.graphics.newImage("sprites/mspawn/mspawn3.png"),
		love.graphics.newImage("sprites/mspawn/mspawn4.png"),
		love.graphics.newImage("sprites/mspawn/mspawn4.png"),
	}

	indicator = love.graphics.newImage("sprites/mint/indicator.png")
	indicatorU = love.graphics.newImage("sprites/mint/indicatorUP.png")
	indicatorD = love.graphics.newImage("sprites/mint/indicatorDOWN.png")

	player = Player.new(world, 533, 200)

	discordPresenceStart = os.time()
	if discordRPC.available and discordAppId and discordAppId ~= "" then
		discordRPC.initialize(discordAppId, true, nil)
		discordEnabled = true
	else
		print("Discord Rich Presence unavailable:", discordRPC.status)
	end
	updateDiscordPresence()
	
	love.graphics.setDefaultFilter("nearest", "nearest")
	settingsFont = love.graphics.newFont("fonts/tiny5.ttf", 35)
	timerFont = love.graphics.newFont("fonts/tiny5.ttf", 48)
	tobyfont = love.graphics.newFont("fonts/toby.otf", 32)
	toby2font = love.graphics.newFont("fonts/toby.otf", 16)
	smalltobyfont = love.graphics.newFont("fonts/toby.otf", 24)
	consolefont = love.graphics.newFont("fonts/console.ttf",24)

	print("discordRPC.available =", discordRPC.available)
	print("discordRPC.status =", discordRPC.status)

	gameWidth = 1066
	gameHeight = 600

	canvas = love.graphics.newCanvas(160, 90)
	canvas:setFilter("linear", "linear")

	menu = Menu.new()

	randomStartingCard()

	local versioncheck = love.thread.newThread("helpers/versioncheck.lua")
	versioncheck:start(GAME_VER)
	UpdateStatus = nil

	--gameCanvas = love.graphics.newCanvas(gameWidth, gameHeight)
	--gameCanvas:setFilter("nearest", "nearest")
end

-- Background effects
local backgroundElements = {}
local function createBgElement(type,x,y,dx,dy,lifetime)
	
	local e = {
		type = type,
		x = x or 0,
		y = y or 0,
		dx = dx or 0,
		dy = dy or 0,
		lifetime = lifetime,
	}
	table.insert(backgroundElements,e)
end

local function drawBG(screenWidth, screenHeight)
	local t = love.timer.getTime()
	
	canvas:renderTo(function()
		if RoundData.level == 0 or not RoundData.ongoing then
			love.graphics.clear(0, 0, 0)

			love.graphics.setColor(0.2, 0.2, 0.2, 0.5)
			
			local amount = 4
			local h = 90 / amount
			local xvar = 0
			for i = 1, amount do
				local y = (i - 1) * h
				love.graphics.rectangle("line", 20 + xvar / i, y, h, h)
			end
		else
			love.graphics.clear(0.04, 0.02, 0.08)

			if RoundData.level < 10 then
				love.graphics.setColor(0.247, 0.129, 0.129, 0.5)
			else
				love.graphics.setColor(0.408, 0, 0.459, 0.5)
			end

			local amount = 2
			local h = 90 / amount
			local xvar = math.cos(t * 2) * 5
			for i = 1, amount do
				local y = (i - 1) * h
				love.graphics.rectangle("line", 20 + xvar / i, y, h, h)
			end

			for _, element in ipairs(backgroundElements) do
				if element.type == "dot" then
					love.graphics.setBlendMode("alpha")
					love.graphics.setColor(1, 0, 0, 0.010)
					love.graphics.circle("fill",element.x,element.y,12)
					love.graphics.setBlendMode("alpha")
				end
				if element.type == "dot2" then
					love.graphics.setBlendMode("alpha")
					love.graphics.setColor(0.882, 0, 1, 0.01)
					love.graphics.circle("fill",element.x,element.y,6)
					love.graphics.setColor(1, 0, 0, 0.010)
					love.graphics.circle("fill",element.x,element.y,12)
					love.graphics.setBlendMode("alpha")
				end
			end
		end
	end)

	local halfW = screenWidth / 2
	local halfH = screenHeight / 2

	love.graphics.setColor(1, 1, 1, 1)
	love.graphics.draw(canvas, 0, 0, 0, halfW / 160, halfH / 90)
	love.graphics.draw(canvas, screenWidth, 0, 0, -halfW / 160, halfH / 90)
	love.graphics.draw(canvas, 0, screenHeight, 0, halfW / 160, -halfH / 90)
	love.graphics.draw(canvas, screenWidth, screenHeight, 0, -halfW / 160, -halfH / 90)
end

local particleSpawnTimer = 0.1
local bgParticleTime = 0

local function updateBG(dt)
	bgParticleTime = bgParticleTime + dt
    local phase = bgParticleTime % (15 * math.pi)

	for i = #backgroundElements, 1, -1 do
		local element = backgroundElements[i]

		if element.lifetime > 0 then
			element.lifetime = element.lifetime - dt
		end
		if element.lifetime <= 0 then
			table.remove(backgroundElements,i)
		else

			element.x = element.x + element.dx*dt
			element.y = element.y + element.dy*dt

		end
	end

	if particleSpawnTimer <= 0 then
	for i = 1, 4 do
		local dir,spread
		local typetomake = ""
		
		if RoundData.level < 10 then
			dir,spread = math.rad(225),math.rad(math.cosh(phase)*115)
			typetomake = "dot"
		elseif RoundData.level < 20 then
			dir,spread = math.rad(225),math.rad(math.cos(phase)*115)
			typetomake = "dot2"
		else
			dir,spread = math.rad(225),math.rad(math.tan(phase)*115)
			typetomake = "dot"
		end

		local angle = dir + (i - 2.5) * (spread / 4)
		local dx = math.cos(angle) * (40)
		local dy = math.sin(angle) * (40)
		createBgElement(typetomake,160,90,dx,dy,8)
		particleSpawnTimer = 0.001
	end
	else
		particleSpawnTimer = particleSpawnTimer - dt
	end
end

-- +==========================================================================+
-- | MAIN UPDATE LOOP                                                         |
-- +==========================================================================+
function love.update(dt) --                                                                   ----  v v v  | main game loop |  v v v  ----
	dt = math.min(dt,1/30)

	keyEditing.keybind_WIP_timer = math.max(0, keyEditing.keybind_WIP_timer - dt)
	gameStopTimer = math.max(0, gameStopTimer - dt)
	if gameStopTimer > 0 then
		Musichandler.pause()
		return
	end
	drawButtons.updateEntrance(ChoiceButtons, dt)
	drawButtons.updateEntrance(UpgradeChoiceButtons, dt)

	if discordEnabled then
		discordRPC.runCallbacks()
		passivediscordupdate(dt)
	end
	FPSCount = love.timer.getFPS()

	menu.quitCount = quitCount

	greenFlashAlpha = math.max(0, greenFlashAlpha - (0.4 * dt))

	if quitCount > 0 then
		quitCountTimer = quitCountTimer - dt
	end
	if quitCountTimer <= 0 then
		quitCountTimer = 3
		quitCount = 0
	end

	if gameRunning then
		updateBG(dt)
		clickParticleSystem:update(dt)
		clickfxSquareSystem:update(dt)
		otherrenders.update(dt)
	end

	love.audio.setVolume(MasterVolume)

	for key, objType in pairs(spawnKeyConfig) do --------------------------------------------  place holder dev key
		if love.keyboard.isDown(key) then
			local data = spawnHold[key]
			if not data then
				spawnHold[key] = {
					timer = 0,
					repeatTimer = 0,
					type = objType,
				}
				local newObject = object:new(533, 0, objType)
				table.insert(objects, newObject)
			else
				data.timer = data.timer + dt
				data.repeatTimer = data.repeatTimer - dt
				if data.timer >= spawnHoldDelay and data.repeatTimer <= 0 then
					local newObject = object:new(533, 0, objType)
					table.insert(objects, newObject)
					data.repeatTimer = spawnHoldRepeatInterval
				end
			end
		else
			spawnHold[key] = nil
		end
	end

	local threadReturns = love.thread.getChannel("result"):pop()

	if (UpdateStatus == nil or UpdateStatus == "") and threadReturns ~= nil then
		UpdateStatus = threadReturns
	end

	if UpdateStatus ~= "" and UpdateStatus ~= nil then
		updNotifTime = updNotifTime + dt
	end

	Musichandler.update(dt)
	
	if gameRunning then
		if not IntroPlaying or IntroPlayedBefore then
			IntroPlaying = false

			for i = #objects, 1, -1 do -- update objects
				local obj = objects[i]
				obj:update(dt)
				if obj.lifetime <= 0 and (not obj.timeafterdead or obj.timeafterdead <= 0) then
					table.remove(objects, i)
				end
			end

			for i = #projectiles, 1, -1 do -- update projectiles
				local proj = projectiles[i]
				proj:update(dt)
				if proj.lifetime <= 0 then
					if proj.body then
						proj.body:destroy()
					end
					table.remove(projectiles, i)
				end
			end

			updateCamera()
			Flux.update(dt)

			local moveForce = 600
			for _, obj in ipairs(objects) do
				if obj.obj == "musicbox" and obj.newBody then
					local px, py = player.body:getPosition()
					local bx, by = obj.newBody:getPosition()

					local dx = px - bx
					local dy = py - by
					local dist = math.sqrt(dx * dx + dy * dy)

					if dist <= obj.range then
						moveForce = math.max(0, moveForce - obj.slowAmount)
						break
					end
				end
			end

			for i = #bosses, 1, -1 do
				local bos = bosses[i]
				bos:update(dt)
			end

			if GAMEOVER then
				RoundData.enemyPicker = false
				RoundData.upgradePicker = false
				RoundData.ongoing = true
				Musichandler:reset()
				clearAllObjects()
				if gameoverTimeAt == nil then
					gameoverTimeAt = love.timer.getTime()
					sfx_crit:clone():play()
				end
			end

			if not GAMEOVER then -- update all
				world:update(dt)
				player:update(dt)
				player:control(
					Keybinds["Jump"],
					Keybinds["Down"],
					Keybinds["Left"],
					Keybinds["Right"],
					Keybinds["Dash"],
					moveForce
				)
				player:OffStageRespawn()
			end

			roundUpdate(dt,object)

			if RoundData.time <= 0 then -- round end
				updateDiscordPresence()

				local result = roundlogic.onRoundEnd()

				if result == "upgrade" then
					refreshUpgradeChoiceButtons()
					drawButtons.startEntrance(UpgradeChoiceButtons)
				elseif result == "enemy" then
					refreshChoiceButtons()
					drawButtons.startEntrance(ChoiceButtons)
				end
			end
		else -- if intro hasnt been played before then
			IntroFrameDelay = IntroFrameDelay - dt
			if IntroFrameDelay <= 0 then
				IntroFrame = IntroFrame + 1
				IntroSound:setPitch(2)
				IntroSound:play()

				IntroFrameDelay = 0.35

				if IntroFrame > 5 then
					IntroPlaying = false
					IntroPlayedBefore = true
					IntroFrameDelay = 0.05

					IntroSound2:setPitch(2)
					IntroSound2:play()
				end
			end
		end -- intro check end
	end
	menu:update(dt)
end

-- LÖVE shutdown callback
function love.quit()
	if discordEnabled then
		discordRPC.clearPresence()
		discordRPC.shutdown()
	end
	return false
end

-- Main draw callback
function love.draw() --                                                                                        ----  v v v  | all drawing |  v v v  ----
	-------------

	love.graphics.clear(0, 0, 0)

	local windowWidth = love.graphics.getWidth()
	local windowHeight = love.graphics.getHeight()
	local scale = math.min(windowWidth / gameWidth, windowHeight / gameHeight)
	local offsetX = (windowWidth - (gameWidth * scale)) / 2
	local offsetY = (windowHeight - (gameHeight * scale)) / 2

	if gameStarted and not GAMEOVER then
		drawBG(windowWidth, windowHeight)
	end

	love.graphics.push()
	love.graphics.translate(math.floor(offsetX), math.floor(offsetY))
	love.graphics.scale(scale, scale)


	if gameStarted and not GAMEOVER then
		drawGame()
	end

	if GAMEOVER and gameoverTimeAt then
		drawGAMEOVER(gameoverTimeAt,gameoverOptions,gameoverSelected)
	end

	if gameStarted and not GAMEOVER then
		local ww = gameWidth
		local wh = gameHeight
		love.graphics.setFont(timerFont)
		love.graphics.setColor(1, 1, 1, 1)
		if not RoundData.enemyPicker then
			love.graphics.printf(string.format("%.1f", RoundData.time), 0, 40, ww, "center")
		end
		love.graphics.setFont(smalltobyfont)
		love.graphics.printf(RoundData.level, 0, 10, ww, "center")
	end

	if RoundData.enemyPicker and gameStarted and not IntroPlaying and not GAMEOVER then -------------------- drawing choice buttons
		drawChoiceButtons()
	end

	if RoundData.upgradePicker and gameStarted and not IntroPlaying and not GAMEOVER then -------------------- drawing upgrade choice buttons
		drawUpgradeChoiceButtons()
	end

	if not GAMEOVER and gameStarted then
		drawPlayerUI()
	end

	if gameStarted and not GAMEOVER and RoundData.level > 1 and greenFlashAlpha > 0 then
		love.graphics.setBlendMode("multiply","premultiplied")
		love.graphics.setColor(1-(greenFlashAlpha*2),1,1-(greenFlashAlpha*1.8),1)
		love.graphics.rectangle("fill",0,0,gameWidth,gameHeight)
		love.graphics.setBlendMode("alpha","alphamultiply")
		love.graphics.setColor(0,1,0,greenFlashAlpha/5)
		love.graphics.rectangle("fill",0,0,gameWidth,gameHeight)
	end

	if menuVisible then --------------- drawing menu
		menu:draw()
	end

	if UpdateStatus ~= "" and UpdateStatus ~= nil then
		drawUpdNotification(updNotifTime)
	end

	if FPSCountToggle then
		love.graphics.setFont(smalltobyfont)
		love.graphics.setColor(1, 1, 1, 0.5)
		love.graphics.print(FPSCount, 10, 565)
	end

	-------------------
	love.graphics.pop()
	love.graphics.setColor(1, 1, 1, 1)
end

function drawGame()
	cam:attach(0, 0, gameWidth, gameHeight, true)
	
	drawFloor()
	
	for _, obj in ipairs(objects) do -- drawing objects
		obj:draw()
	end

	for _, proj in ipairs(projectiles) do -- drawing projectiles
		proj:draw()
	end

	for _, boss in ipairs(bosses) do
		boss:draw()
	end

	love.graphics.setColor(1,1,1,1)
	love.graphics.draw(clickfxSquareSystem)
	love.graphics.draw(clickParticleSystem)

	player:draw() -- drawing the one player

	cam:detach() --------------

	drawIndicator()
end

-- +==========================================================================+
-- | INPUT CALLBACKS                                                          |
-- +==========================================================================+
-- Handles keyboard input for menus and developer controls.
function love.keypressed(key)

	local keyActions = {
		{
			key = "f1",
			desc = "Print enemiesActive",
			action = function()
				for i, item in pairs(RoundData.enemiesActive) do
					print(i, item)
				end
			end,
		},
		{
			key = "f4",
			desc = "Clear console",
			action = function()
				print(string.rep("\n", 100))
			end,
		},
		{
			key = "0",
			desc = "player hp = 0",
			action = function()
				player.hp = 0
			end,
		},
		{
			key = "backspace",
			desc = "round time = 0",
			requiresNormalInput = true,
			action = function()
				RoundData.time = 0
			end,
		},
		{
			key = "f11",
			desc = "Toggle fullscreen",
			requiresNormalInput = true,
			action = function()
				Fullscreen = not Fullscreen
				love.window.setFullscreen(Fullscreen)
				equipSound:clone():play()
			end,
		},
	}

	local normalInput = keyEditing.keybind_WIP_timer <= 0 and not keyEditing.editingMasterVolume
	for _, keyAction in ipairs(keyActions) do
		if key == keyAction.key and (not keyAction.requiresNormalInput or normalInput) then
			keyAction.action()
		end
	end

	local currentscreen = menu.screen
	if normalInput then
		if key == "escape" and not IntroPlaying and not GAMEOVER then
			if menuVisible then
				menu.menus[menu.screen]:goBack()
			else
				menuVisible = true
				gameRunning = false
			end
			updateDiscordPresence()
			return
		end

		--if menuVisible then
		--	if key == "up" or key == "w" then
		--		movemenuSound:clone():play()
		--		menu:selectNext()
		--		return
		--	elseif key == "down" or key == "s" then
		--		movemenuSound:clone():play()
		--		menu:selectLast()
		--		return
		--	end
		--end

		if menuVisible and (key == "return" or key == "z") then -- lovely code

		end

		local elapsed
		if gameoverTimeAt == nil then
			elapsed = 0
		else
			elapsed = (love.timer.getTime() - gameoverTimeAt)
		end

		if GAMEOVER and (key == Keybinds["Up"] or key == "up") and elapsed > 3 then
			if gameoverSelected == 0 then
				gameoverSelected = 1
			end
			gameoverSelected = gameoverSelected -1
			if gameoverSelected < 1 then gameoverSelected = #gameoverOptions end
		end

		if GAMEOVER and (key == "s" or key == "down") and elapsed > 3 then
			if gameoverSelected == 0 then
				gameoverSelected = 1
			end
			gameoverSelected = gameoverSelected +1
			if gameoverSelected > #gameoverOptions then gameoverSelected = 1 end
		end

		if GAMEOVER and (key == "z" or key == "return") then
			if gameoverSelected == 1 then
				resetGame()
			end

			if gameoverSelected == 2 then
				love.event.quit()
			end

			if gameoverSelected == 3 then
				gameoverInfoShown = true
				selectSound:clone():play()
			end
		end

	else
		if keyEditing.keybind_WIP_timer > 0 then
			if key == "escape" then
				errorSound:clone():play()
				keyEditing.keybind_WIP_timer = 0
			else
				equipSound:clone():play()
				Keybinds[keyEditing.keybind_toBeEdited] = key
				keyEditing.keybind_WIP_timer = 0
			end
		end
		if keyEditing.editingMasterVolume then
			if key == Keybinds["Up"] or key == "up" then
				movemenuSound:clone():play()
				MasterVolume = math.max(0,math.min(1,MasterVolume + (0.05)))
			elseif key == "down" or key == "s" then
				movemenuSound:clone():play()
				MasterVolume = math.max(0,math.min(1,MasterVolume - (0.05)))
			end
			if key == "z" or key == "return" then
				equipSound:clone():play()
				editingMasterVolume = false
				return
			end
		end
	end
end

-- Mouse input and coordinate conversion cuz the game runs on canvas
function love.mousepressed(mx, my, button)
	local newx, newy = getVirtualMousePosition(mx, my)
	if RoundData.enemyPicker and button == 1 and not GAMEOVER then
		for i, btn in ipairs(ChoiceButtons) do
			local btnY = drawButtons.getButtonY(btn)
			if newx >= btn.x and newx <= btn.x + btn.width and newy >= btnY and newy <= btnY + btn.height and gameRunning then
				if btn.id ~= nil then
					table.insert(RoundData.enemiesActive, btn.id)
					RoundData.enemyPicker = false
					RoundData.ongoing = true
					clickParticleSystem:setPosition(newx,newy)
					local pCount = 8
					for ii = 0, pCount-1 do
						clickParticleSystem:setDirection(2*math.pi * ii / pCount)
						clickParticleSystem:emit(1)
					end
					clickfxSquareSystem:setPosition(btn.x+btn.width/2,btn.y+btn.height/2)
					clickfxSquareSystem:emit(1)
					selectbadSound:clone():play()
					break
				end
			end
		end
	end

	if RoundData.upgradePicker and button == 1 and not GAMEOVER then
		for i, btn in ipairs(UpgradeChoiceButtons) do
			local btnY = drawButtons.getButtonY(btn)
			if newx >= btn.x and newx <= btn.x + btn.width and newy >= btnY and newy <= btnY + btn.height and gameRunning then
				if btn.id ~= nil then
					table.insert(RoundData.upgradesActive, btn.id)
					RoundData.upgradePicker = false
					RoundData.ongoing = true
					break
				end
			end
		end
	end

	menu:mousepressed(mx,my,button)
end

function love.mousereleased(mx,my,button)
	menu:mousereleased(mx,my,button)
end

-- Discord presence refresh
function passivediscordupdate(dt)
	discordrefreshTimer = discordrefreshTimer - dt
	if discordrefreshTimer <= 0 then
		discordrefreshTimer = 7
		updateDiscordPresence()
	end
end

function getVirtualMousePosition(mx, my)
	local windowWidth = love.graphics.getWidth()
	local windowHeight = love.graphics.getHeight()
	local scale = math.min(windowWidth / gameWidth, windowHeight / gameHeight)
	local offsetX = (windowWidth - (gameWidth * scale)) / 2
	local offsetY = (windowHeight - (gameHeight * scale)) / 2

	local vx = (mx - offsetX) / scale
	local vy = (my - offsetY) / scale
	return vx, vy
end

-- +==========================================================================+
-- | GAME STATE MANAGEMENT                                                    |
-- +==========================================================================+
function clearAllObjects()
	for i = #objects, 1, -1 do
		local obj = objects[i]

		if obj.obj == "musicbox" and obj.sound then
			obj.sound:stop()
		end
		if obj.newBody and not obj.newBody:isDestroyed() then
			obj.newBody:destroy()
			obj.newBody = nil
			obj.lifetime = 0
		end
		table.remove(objects, i)
	end
end

function resetGame()
	if player then
		player:GG()
		player = nil
	end

	clearAllObjects()
	projectiles = {}

	RoundData = {
		ongoing = true,
		level = 0,
		time = 1,
		starttime = 20,
		difficultyTBO = 3,
		spawnTimer = 3,
		enemyPicker = false,
		upgradePicker = false,
		enemiesActive = {},
		upgradesActive = {},
	}

	menuVisible = false
	gameRunning = true
	gameStarted = true
	settingsVisible = false
	IntroPlaying = true
	IntroFrame = 1
	GAMEOVER = false
	gameoverInfoShown = false
	IntroPlayedBefore = false
	gameoverTimeAt = nil
	gameoverSelected = 0

	randomStartingCard()

	player = Player.new(world, 533, 200)
end

function randomStartingCard()
	local rand = love.math.random(1, #OffensiveEnemies)
	local tbi = OffensiveEnemies[rand].id
	if not tableContains(OffensiveEnemies, tbi) then
		table.insert(RoundData.enemiesActive, tbi)
	end
end

function updateCamera()
	local amountOfObjects = #objects
	camZoom = 1 - (math.min(amountOfObjects, 30) * 0.01)
	camZoom2 = camZoom2 + ((camZoom - camZoom2) / 24)
	cam:zoomTo(camZoom2 * (Dev and Dev.cameraZoomMultiplier or 1))
end

-- World and game-over rendering
	-- moved to new file; see otherrenders.lua
--

-- Choice rendering
--[[
function drawChoiceButtons()
	moved to new file; see drawButtons.lua
end
]]
--[[
function drawUpgradeChoiceButtons()
	moved to new file; see drawButtons.lua
end
]]

--[[ function checkVersion()
	moved to new file; see versioncheck.lua
end]]

-- Update notification
function drawUpdNotification(timeAlive)
	local time = love.timer.getTime()
	local c = math.cos(time*10)/2
	local x, y = 45,55

	local texttoshow = ""
	if UpdateStatus == "" or UpdateStatus == nil then return end
	if UpdateStatus == "outdated" then
		love.graphics.setColor(1,1,0.5+c,1-(timeAlive/10))
		texttoshow = "Game version mismatch! Could be outdated. Download the latest release on the Repo."
	elseif UpdateStatus == "uptodate" then
		love.graphics.setColor(0.5+c,1,0.5+c,1-(timeAlive/10))
		texttoshow = "Validated game version with GitHub. Up to date!"
	else
		love.graphics.setColor(1,0.5+c,0.5+c,1-(timeAlive/10))
		texttoshow = UpdateStatus
	end

	love.graphics.setFont(tobyfont)

	love.graphics.print(texttoshow, x,y,0,0.55,0.55)
	love.graphics.setColor(1, 1, 1, 1)
end

function love.errhand(error)
	print("Uncaught error:", error)
	love.graphics.reset()
	local fallbackFont = love.graphics.getFont()

	local width, height, flags = love.window.getMode()

	local function draw()
		love.graphics.clear(0, 0, 0, 1)
		love.graphics.setFont(tobyfont or fallbackFont)

		love.graphics.print("---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------", 0, 0+height/16)
		love.graphics.printf("uh oh :(", 0, height / 8,width,"center")
		love.graphics.setFont(toby2font or fallbackFont)
		love.graphics.printf(error, 0, 0 + height / 2,width,"center")
		love.graphics.setFont(tobyfont or fallbackFont)
		love.graphics.print("---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------", 0, height-height/16)

		love.graphics.present()
	end

	return function()
		love.event.pump()

		for name, a, b, c in love.event.poll() do
			if name == "quit" then
				return 1
			elseif name == "keypressed" then
				if a == "escape" then
					return 1
				elseif a == "c" then
					love.system.setClipboardText(error)
				end
			end
		end

		draw()
	end
end

Dev = require("dev")