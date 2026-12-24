local Menu = {}
Menu.__index = Menu

function Menu.new()
	local self = setmetatable({}, Menu)

	self.cursorImage = love.graphics.newImage("sprites/you.png")
	self.cursorImage:setFilter("nearest", "nearest")

	self.cursorSX = 3
	self.cursorSY = 3

	self.quitCount = 0

	self.font = love.graphics.newFont("fonts/tiny5.ttf", 32)

	self.screen = "main"
	self.selected = 1

	self.mouseSelected = nil
	self.draggingSlider = nil

	self.quitCount = 0

	self.menus = {
		main = {
			goBack = function()
				-- do nothing!
			end,
			{
				text = "Begin",
				x = 100,
				y = 400,
				w = 150,
				h = 100,
				rW = 150,
				rH = 100,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					menuVisible = false
					gameRunning = true
					gameStarted = true
					settingsVisible = false
					IntroPlaying = true
					IntroFrame = 1

					self:setScreen("pause")
					--updateDiscordPresence()
				end,
			},
			{
				text = "Settings",
				x = 300,
				y = 400,
				w = 150,
				h = 100,
				rW = 150,
				rH = 100,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					self:setScreen("settings")
					menuVisible = true
					settingsVisible = true
				end,
			},
			{
				text = "Original StayPut",
				x = 500,
				y = 400,
				w = 150,
				h = 100,
				rW = 150,
				rH = 100,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					self:setScreen("oldstayputs")
					menuVisible = true
				end,
			},
			{
				text = "Quit",
				x = 700,
				y = 400,
				w = 150,
				h = 100,
				rW = 150,
				rH = 100,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					if gameStarted then
						if quitCount >= 3 then
							love.event.quit()
						else
							quitCount = quitCount + 1
						end
					else
						love.event.quit()
					end
				end,
			},
		},
		pause = {
			goBack = function ()
				menuVisible = false
				gameRunning = true
			end,
			{
				text = "Resume",
				x = 100,
				y = 400,
				w = 150,
				h = 100,
				rW = 150,
				rH = 100,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					menuVisible = false
					gameRunning = true
					gameStarted = true
					settingsVisible = false

					--updateDiscordPresence()
				end,
			},
			{
				text = "Settings",
				x = 300,
				y = 400,
				w = 150,
				h = 100,
				rW = 150,
				rH = 100,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					self:setScreen("settings")
					menuVisible = true
					settingsVisible = true
				end,
			},
			{
				getText = function()
					if gameStarted then
						return "Quit ".."("..quitCount.."/4)"
					else
						return "Quit"
					end
				end,
				x = 500,
				y = 400,
				w = 150,
				h = 100,
				rW = 150,
				rH = 100,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					if gameStarted then
						if quitCount >= 3 then
							love.event.quit()
						else
							quitCount = quitCount + 1
						end
					else
						love.event.quit()
					end
				end,
			},
		},
		settings = {
			goBack = function()
				if gameStarted then
					menu:setScreen("pause")
				else
					menu:setScreen("main")
				end
			end,
			{
				text = "Back",
				x = 383,
				y = 85,
				w = 300,
				h = 70,
				rW = 300,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					self.menus.settings.goBack()
				end,
			},
			{
				getText = function()
					return "Fullscreen"
				end,
				x = 383,
				y = 175,
				w = 300,
				h = 70,
				rW = 300,
				rH = 70,

				hovered = false,
				toggleable = true,
				toggle = function()
					if Fullscreen then
						return true
					else
						return false
					end
				end,
				action = function()
					Fullscreen = not Fullscreen
					love.window.setFullscreen(Fullscreen)
					equipSound:clone():play()
				end,
			},
			{
				text = "Keybinds",
				x = 383,
				y = 265,
				w = 300,
				h = 70,
				rW = 300,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					self:setScreen("keybinds")
					menuVisible = true
				end,
			},
			{
				text = "Audio Settings",
				x = 383,
				y = 355,
				w = 300,
				h = 70,
				rW = 300,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					self:setScreen("audiosettings")
					menuVisible = true
				end,
			},
			{
				getText = function()
					return "FPS Counter"
				end,
				x = 383,
				y = 445,
				w = 300,
				h = 70,
				rW = 300,
				rH = 70,

				hovered = false,
				toggleable = true,
				toggle = function()
					if FPSCountToggle then
						return true
					else
						return false
					end
				end,
				action = function()
					FPSCountToggle = not FPSCountToggle
					equipSound:clone():play()
				end,
			},
		},
		keybinds = {
			goBack = function()
				if keyEditing.keybind_WIP_timer <= 0 then self:setScreen("settings") end
			end,
			{
				getText = function ()
					local keytimer = keyEditing.keybind_WIP_timer or 0
					local keystring = ""
					if keytimer > 0 then keystring = ("Changing Key.."..math.ceil(keytimer)) else keystring = "Back" end
					return keystring
				end,
				x = 50,
				y = 50,
				w = 300,
				h = 60,
				rW = 300,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					self.menus.keybinds.goBack()
				end,
			},
			{
				getText = function()
					return "Jump: " .. Keybinds["Jump"]
				end,
				x = 700,
				y = 200,
				w = 220,
				h = 70,
				rW = 220,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					keyEditing.keybind_WIP_timer = 5
					keyEditing.keybind_toBeEdited = "Jump"
				end,
			},
			{
				getText = function()
					return "Up: " .. Keybinds["Up"]
				end,
				x = 180,
				y = 200,
				w = 220,
				h = 70,
				rW = 220,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					keyEditing.keybind_WIP_timer = 5
					keyEditing.keybind_toBeEdited = "Up"
				end,
			},
			{
				getText = function()
					return "Left: " .. Keybinds["Left"]
				end,
				x = 50,
				y = 290,
				w = 220,
				h = 70,
				rW = 220,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					keyEditing.keybind_WIP_timer = 5
					keyEditing.keybind_toBeEdited = "Left"
				end,
			},
			{
				getText = function()
					return "Down: " .. Keybinds["Down"]
				end,
				x = 180,
				y = 380,
				w = 220,
				h = 70,
				rW = 220,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					keyEditing.keybind_WIP_timer = 5
					keyEditing.keybind_toBeEdited = "Down"
				end,
			},
			{
				getText = function()
					return "Right: " .. Keybinds["Right"]
				end,
				x = 310,
				y = 290,
				w = 220,
				h = 70,
				rW = 220,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					keyEditing.keybind_WIP_timer = 5
					keyEditing.keybind_toBeEdited = "Right"
				end,
			},
			{
				getText = function()
					return "Dash: " .. Keybinds["Dash"]
				end,
				x = 700,
				y = 380,
				w = 220,
				h = 70,
				rW = 220,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					keyEditing.keybind_WIP_timer = 5
					keyEditing.keybind_toBeEdited = "Dash"
				end,
			},
		},
		audiosettings = {
			goBack = function()
				self:setScreen("settings")
			end,
			{
				text = "Back",
				x = 383,
				y = 220,
				w = 300,
				h = 70,
				rW = 300,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					self.menus.audiosettings.goBack()
				end,
			},
			{
				getText = function()
					return "Master Volume: " .. math.floor(MasterVolume * 100) .. "%"
				end,
				x = 360.5,
				y = 310,
				w = 345,
				h = 80,
				rW = 300,
				rH = 70,

				hovered = false,
				toggleable = false,
				slider = true,
			},
		},
		oldstayputs = {
			goBack = function()
				self:setScreen("main")
			end,
			{
				text = "Back",
				x = 123,
				y = 220,
				w = 400,
				h = 70,
				rW = 400,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					self.menus.oldstayputs.goBack()
				end,
			},
			{
				text = "CodeTorch",
				x = 543,
				y = 220,
				w = 400,
				h = 70,
				rW = 400,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					love.system.openURL("https://codetorch.net/en/projects/117367")
				end,
			},
			{
				text = "Standalone / Custom Site",
				x = 123,
				y = 310,
				w = 400,
				h = 70,
				rW = 400,
				rH = 70,

				hovered = false,
				toggleable = false,
				toggle = false,
				action = function()
					love.system.openURL("https://stayput.my.canva.site/")
				end,
			},
		},
	}

	return self
end

function Menu:setScreen(screen)
	self.selected = 1
	self.screen = screen
end

function Menu:getSelectedButton()
	local curScreen = self.screen
	local curSelect = self.selected
	return self.menus[curScreen][curSelect]
end

function Menu:selectNext()
	self.selected = self.selected + 1
end

function Menu:selectLast()
	self.selected = self.selected - 1
end

function Menu:setSliderValueFromMouse(button, mx)
	local trackX = button.x + 24
	local trackWidth = button.w - 48
	MasterVolume = math.max(0, math.min(1, (mx - trackX) / trackWidth))
end

function Menu:update(dt)
	local mx,my = getVirtualMousePosition(love.mouse.getPosition())
	if self.draggingSlider and love.mouse.isDown(1) then
		self:setSliderValueFromMouse(self.draggingSlider, mx)
	end

	for _, button in ipairs(self.menus[self.screen]) do
		local withinBounds = mx > button.x and mx < button.x+button.w and my > button.y and my < button.y+button.h
		if withinBounds then
			button.hovered = true
		else
			button.hovered = false
		end
	end

	for _, button in ipairs(self.menus[self.screen]) do
		if button.slider then
			button.rW = button.w
			button.rH = button.h
		elseif button.hovered then
			button.rW = button.rW + (((button.w+20)-button.rW)/8)
			button.rH = button.rH + (((button.h+20)-button.rH)/8)
		else
			button.rW = button.rW + (((button.w) - button.rW)/8)
			button.rH = button.rH + (((button.h) - button.rH)/8)
		end
	end
end

function Menu:mousepressed(px,py,b)
	if menuVisible then
		local mx, my = getVirtualMousePosition(px,py)
		for _, button in ipairs(self.menus[self.screen]) do
			local withinBounds = mx > button.x and mx < button.x + button.w and my > button.y and my < button.y + button.h
			if withinBounds then
				if button.slider then
					if b == 1 then
						self.draggingSlider = button
						self.mouseSelected = nil
						self:setSliderValueFromMouse(button, mx)
					end
				else
					self.mouseSelected = button
				end
			end
		end
	end
end

function Menu:mousereleased(px,py,b)
	if b == 1 then
		self.draggingSlider = nil
	end

	if self.mouseSelected then
		local mx, my = getVirtualMousePosition(px,py)
		local sButton = self.mouseSelected
		local withinBounds = mx > sButton.x and mx < sButton.x + sButton.w and my > sButton.y and my < sButton.y + sButton.h
		if withinBounds then
			self.mouseSelected.action()
		end
		self.mouseSelected = nil
	end
end

function Menu:draw()
	local vertices = {
		{0,0,0,0,0,0,0,0},
		{1,0,1,0,0,0,0,0},
		{1,1,1,1,0,0,0,1},
		{0,1,0,1,0,0,0,1},
	}
	local gradient = love.graphics.newMesh(vertices,"fan")
	love.graphics.setColor(1,1,1,1)
	love.graphics.draw(gradient,0,0,0,1066,600)

	for _, button in ipairs(self.menus[self.screen]) do
		local x,y,w,h = button.x,button.y,button.w,button.h
		local rW,rH = button.rW,button.rH
		local diffw,diffh = rW - w, rH - h

		local renderText = button.text
		if button.getText then
			renderText = button:getText() or button.text
		end

		love.graphics.setFont(self.font)

		local bx,by = x-diffw/2,y-diffh/2

		love.graphics.setColor(0, 0, 0, 0.5)
		love.graphics.rectangle("fill", bx,by,rW,rH)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.rectangle("line", bx, by, rW, rH)

		local sx,sy = 1+(rW-w)/100,1+(rH-h)/100
		local textX = x - w * (sx-1)/2
		local textY = y+12 - h * (sy-1)/2
		love.graphics.printf(renderText, textX, textY, w, "center",0, sx,sy)

		if button.slider then
			local trackX = bx + 24
			local trackWidth = rW - 48
			local trackY = by + rH - 13
			local knobX = trackX + MasterVolume * trackWidth

			love.graphics.setLineWidth(4)
			love.graphics.setColor(0.35, 0.35, 0.35, 1)
			love.graphics.line(trackX, trackY, trackX + trackWidth, trackY)
			love.graphics.setColor(1, 1, 1, 1)
			love.graphics.line(trackX, trackY, knobX, trackY)
			love.graphics.circle("fill", knobX, trackY, 7)
			love.graphics.setLineWidth(1)
		elseif button.toggleable then
			local toggled = button.toggle
			if type(toggled) == "function" then
				toggled = toggled()
			end

			local indicatorSize = 16
			if toggled then
				love.graphics.setColor(0, 1, 0, 1)
			else
				love.graphics.setColor(1, 0, 0, 1)
			end
			love.graphics.rectangle("fill", bx + rW + 8, by + (rH - indicatorSize) / 2, indicatorSize, indicatorSize)
			love.graphics.setColor(1, 1, 1, 1)
		end
	end
end

return Menu