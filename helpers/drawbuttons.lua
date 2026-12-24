local drawButtons = {}

local entranceDuration = 0.55
local entranceDistance = 180

function drawButtons.startEntrance(buttons)
	for _, btn in ipairs(buttons) do
		btn.entranceProgress = 0
	end
end

function drawButtons.updateEntrance(buttons, dt)
	for _, btn in ipairs(buttons) do
		if btn.entranceProgress then
			btn.entranceProgress = math.min(1, btn.entranceProgress + dt / entranceDuration)
		end
	end
end

function drawButtons.getButtonY(btn)
	local progress = btn.entranceProgress or 1
	local remaining = 1 - progress
	return btn.y + math.sin(love.timer.getTime()) * 10 - entranceDistance * remaining * remaining * remaining
end

function drawButtons.drawChoiceButtons()
	for i, btn in ipairs(ChoiceButtons) do
		local progress = btn.entranceProgress or 1
		local designY = drawButtons.getButtonY(btn)
		local btnY = designY + 50
		local mx, my = getVirtualMousePosition(love.mouse.getPosition())

		if
			mx < btn.x + btn.width
			and mx > btn.x
			and my < designY + btn.height
			and my > designY
			and btn.title ~= "No Option"
			and gameRunning
		then
			love.graphics.setColor(1, 0, 0, 0.15 * progress)
		else
			love.graphics.setColor(0, 0, 0, 0.5 * progress)
		end

		love.graphics.rectangle("fill", btn.x, designY, btn.width, btn.height)

		love.graphics.setColor(1, 0, 0, progress)
		love.graphics.setLineWidth(2)
		love.graphics.rectangle("line", btn.x, designY, btn.width, btn.height)
		love.graphics.line(btn.x, btnY, btn.x + btn.width, btnY)

		love.graphics.setFont(tobyfont)
		love.graphics.setColor(1, 1, 1, progress)
		love.graphics.printf(btn.title, btn.x, designY + 5, btn.width, "center")

		love.graphics.setFont(toby2font)
		love.graphics.setColor(1, 1, 1, progress)
		love.graphics.printf(btn.desc, btn.x + 10, designY + 60, btn.width - 20, "left")
	end
end

function drawButtons.drawUpgradeChoiceButtons()
	for i, btn in ipairs(UpgradeChoiceButtons) do
		local progress = btn.entranceProgress or 1
		local designY = drawButtons.getButtonY(btn)
		local btnY = designY + 50
		local mx, my = getVirtualMousePosition(love.mouse.getPosition())

		if
			mx < btn.x + btn.width
			and mx > btn.x
			and my < designY + btn.height
			and my > designY
			and btn.title ~= "No Option"
			and gameRunning
		then
			love.graphics.setColor(0, 0.8, 1, 0.15 * progress)
		else
			love.graphics.setColor(0, 0, 0, 0.5 * progress)
		end

		love.graphics.rectangle("fill", btn.x, designY, btn.width, btn.height)

		love.graphics.setColor(0, 0.8, 1, progress)
		love.graphics.setLineWidth(2)
		love.graphics.rectangle("line", btn.x, designY, btn.width, btn.height)
		love.graphics.line(btn.x, btnY, btn.x + btn.width, btnY)

		love.graphics.setFont(tobyfont)
		love.graphics.setColor(1, 1, 1, progress)
		love.graphics.printf(btn.title, btn.x, designY + 5, btn.width, "center")

		love.graphics.setFont(toby2font)
		love.graphics.setColor(1, 1, 1, progress)
		love.graphics.printf(btn.desc, btn.x + 10, designY + 60, btn.width - 20, "left")
	end
end

return drawButtons