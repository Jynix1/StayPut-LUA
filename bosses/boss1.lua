local boss = {}
boss.__index = boss

function boss:new(x, y) -----------------------------------------------------------------------------------------------------------------------
	local instance = setmetatable({}, boss)

	instance.name = "boss1"

	instance.hp = 1000

	instance.size = 25
	instance.currentbehavior = "follow"
	instance.newBody = love.physics.newBody(world, x, y, "dynamic")
	instance.shape = love.physics.newCircleShape(instance.size)
	instance.fixture = love.physics.newFixture(instance.newBody, instance.shape, 1.75)
	instance.newBody:setGravityScale(1.2)
	instance.newBody:setLinearDamping(1.5)
	instance.fixture:setRestitution(0.25)

	instance.texture = love.graphics.newImage("sprites/mint/mint4.png")
	instance.hurttexture = love.graphics.newImage("sprites/hurttexture.png")

	local canvas = love.graphics.newCanvas(500, 500)
	canvas:renderTo(function()
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.setColor(1, 0, 0, 1)
		love.graphics.setLineWidth(50)
		love.graphics.circle("line", 250, 250, 200)
		love.graphics.setColor(1, 1, 1, 1)
	end)
	instance.ringParticle = love.graphics.newParticleSystem(canvas, 100)
	instance.ringParticle:setParticleLifetime(0.5, 0.75)
	instance.ringParticle:setSizes(50 / 500, 100 / 500)
	instance.ringParticle:setColors(1, 0, 0, 0.5, 1, 0, 0, 0)
	instance.ringParticle:setEmissionRate(3)

	local canvas = love.graphics.newCanvas(500, 500)
	canvas:renderTo(function()
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.setColor(1, 0, 0, 1)
		love.graphics.setLineWidth(50)
		love.graphics.circle("line", 250, 250, 200)
		love.graphics.setColor(1, 1, 1, 1)
	end)
	instance.inwardRingParticle = love.graphics.newParticleSystem(canvas, 100)
	instance.inwardRingParticle:setParticleLifetime(0.2)
	instance.inwardRingParticle:setSizes(175 / 500, 50 / 500)
	instance.inwardRingParticle:setColors(1, 0, 0, 0, 1, 0, 0, 1)
	instance.inwardRingParticle:setEmissionRate(0)

	local canvas = love.graphics.newCanvas(500, 500)
	canvas:renderTo(function()
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.setLineWidth(25)
		love.graphics.circle("line", 250, 250, 200)
		love.graphics.setColor(1, 1, 1, 1)
	end)
	instance.whiteRingParticle = love.graphics.newParticleSystem(canvas, 100)
	instance.whiteRingParticle:setParticleLifetime(0.4, 0.6)
	instance.whiteRingParticle:setSizes(50 / 500, 800 / 500)
	instance.whiteRingParticle:setColors(1, 1, 1, 0.75, 1, 1, 1, 0)
	instance.whiteRingParticle:setEmissionRate(0)

	local canvas = love.graphics.newCanvas(16, 16)
	canvas:renderTo(function()
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.setColor(1, 1, 1, 1)
		love.graphics.circle("fill", 8, 8, 4)
		love.graphics.setColor(1, 1, 1, 1)
	end)
	instance.damageTrailParticle = love.graphics.newParticleSystem(canvas, 120)
	instance.damageTrailParticle:setParticleLifetime(0.5)
	instance.damageTrailParticle:setSizes(0.45, 0.08)
	instance.damageTrailParticle:setColors(1, 0.25, 0.2, 0.9, 1, 0.05, 0.05, 0)
	instance.damageTrailParticle:setSpeed(50, 130)
	instance.damageTrailParticle:setSpread(math.pi / 5)
	instance.damageTrailParticle:setEmissionRate(0)

	local canvas = love.graphics.newCanvas(500, 500)
	canvas:renderTo(function()
		love.graphics.clear(0, 0, 0, 0)
		love.graphics.setColor(1, 0, 0, 1)
		love.graphics.setLineWidth(50)
		love.graphics.circle("fill", 250, 250, 200)
		love.graphics.setColor(1, 1, 1, 1)
	end)
	instance.redShockParticle = love.graphics.newParticleSystem(canvas, 100)
	instance.redShockParticle:setParticleLifetime(0.4)
	instance.redShockParticle:setSizes(50 / 500, 300 / 500)
	instance.redShockParticle:setColors(1, 0, 0, 0.5, 1, 0, 0, 0)
	instance.redShockParticle:setEmissionRate(0)

	instance.jumpCooldown = 0

	instance.dashActive = nil
	instance.dashMaxCooldown = 2
	instance.dashCooldown = 1
	instance.dashMaxWindup = 0.5
	instance.dashWindup = 0
	instance.dashDamageTimer = 0

	instance.dashRandomIntervalmin, instance.dashRandomIntervalmax = 4.0, 11.0
	instance.dashRandomTimer = 0
	instance.dashSelectedInterval = 10
	instance.dashLastWindup = 0

	instance.dashsfx = love.audio.newSource("sounds/sfx/dash.mp3", "static")
	instance.dashsfx:setPitch(0.6)
	instance.dashsfx:setVolume(0.35)

	instance.warnsfx = love.audio.newSource("sounds/sfx/bos_clone/warn.mp3", "static")
	instance.warnsfx:setPitch(0.85)
	instance.warnsfx:setVolume(0.4)

	instance.stopsfx = love.audio.newSource("sounds/sfx/bos_clone/stop.mp3", "static")
	instance.stopsfx:setVolume(0.4)

	instance.recoversfx = love.audio.newSource("sounds/sfx/bos_clone/recover.mp3", "static")
	instance.recoversfx:setVolume(0.3)

	instance.unstuckThreshold = 1
	instance.unstuckTimer = 0

	instance.waitForForce = 0
	instance.extraForce = 0

    instance.followforTime = 20
    instance.chargeforTime = 0
	--

	instance.outOfBounds = 0

	instance.dashfunc = function(force, angle, windup, winduptime, damageTime)
		local cx, cy = instance.newBody:getPosition()
		local spdx, spdy = instance.newBody:getLinearVelocity()
		local spd = math.sqrt(spdx * spdx + spdy * spdy)
		local px, py = player.body:getPosition()
		local dt = love.timer.getDelta()
		local dash = instance.dashActive

		instance.dashMaxWindup = winduptime

		if angle == "player" then
			angle = math.atan2(py - cy, px - cx)
		end

		if windup then
			if instance.dashWindup < instance.dashMaxWindup then
				instance.dashWindup = instance.dashWindup + dt
				instance.fixture:setDensity(5)
				if instance.outOfBounds >= 1 then
					if cx < 533 then
						instance.newBody:setLinearVelocity(-325, -10)
						angle = math.rad(-75)
						instance.newBody:setAngularVelocity(50)
					else
						instance.newBody:setLinearVelocity(325, -10)
						angle = math.rad(-115)
						instance.newBody:setAngularVelocity(-50)
					end
				else
					instance.newBody:setLinearVelocity(0, 0)
				end
			else
				instance.fixture:setDensity(1.5)
				if instance.outOfBounds >= 1 then
					if cx < 533 then
						angle = math.rad(-75)
					else
						angle = math.rad(-115)
					end
				end
			end
		end

		local dx, dy = math.cos(angle), math.sin(angle)
		local Avx, Avy = dx * force, dy * force

		if (not windup) or instance.dashWindup >= instance.dashMaxWindup then
			instance.newBody:applyLinearImpulse(Avx, Avy)
			instance.outOfBounds = 0
			instance.dashWindup = 0
			instance.dashDamageTimer = damageTime
			instance.dashLastWindup = winduptime
			instance.fixture:setDensity(1.5)

			if windup then
				instance.recoversfx:clone():play()
			else
				instance.dashsfx:clone():play()
			end

			return true -- dashed!
		end

		return false -- didnt :(
	end

	instance.trydash = function(force, angle, windup, winduptime, damageTime)
		if instance.dashActive then
			return false
		end

		instance.dashActive = {
			force = force,
			angle = angle,
			windup = windup,
			winduptime = winduptime,
			damageTime = damageTime,
		}
		return true
	end

	instance.jumpfunc = function(force)
		instance.newBody:applyLinearImpulse(0, -force)
	end

	instance.bounds = {
		["top"] = 0,
		["left"] = 190,
		["right"] = 878,
	}

	instance.behaviors = {
		["follow"] = function()
			local px, py = player.body:getPosition()
			local cx, cy = instance.newBody:getPosition()
			local vx, vy = instance.newBody:getLinearVelocity()
			local targetY = cy + 35
			local spd = (900 + instance.extraForce) * 1.265
			local jp = 735
			local dt = love.timer.getDelta()

			local canjump = false
			for i = 1, 5 do
				local newX = cx + (i - 1) * 10

				world:rayCast(newX, cy, newX, targetY, function(fixture, x, y, xn, yn, fraction)
					if fixture == floorFixture then
						canjump = true
						return 0
					end

					return 1
				end)
			end

			world:rayCast(px - 20, py + 20, px + 20, py + 20, function(fixture, fx, fy, xn, yn, fraction)
				local fData = fixture:getUserData()
				if
					fData
					and not fixture:isSensor()
					and fData.obj ~= "tripmine"
					and fixture ~= player.fixture
					and canjump
					and instance.jumpCooldown <= 0
				then
					instance.jumpfunc(jp)

					canjump = false
					instance.jumpCooldown = 1
					return 0
				end
				return 1
			end)

			if py + 50 < cy and canjump and instance.jumpCooldown <= 0 then
				instance.jumpfunc(jp)

				canjump = false
				instance.jumpCooldown = 1
			end

			if px > instance.bounds["left"] and px < instance.bounds["right"] then
				if px > cx then
					instance.newBody:applyLinearImpulse(spd * dt, 0)
					if vx < 0 then
						instance.newBody:applyLinearImpulse(spd / 5 * dt, 0)
						instance.newBody:applyAngularImpulse(spd / 12)
					end
				elseif px < cx then
					instance.newBody:applyLinearImpulse(-(spd * dt), 0)
					if vx > 0 then
						instance.newBody:applyLinearImpulse(-(spd / 5 * dt), 0)
						instance.newBody:applyAngularImpulse(-spd / 12)
					end
				end
			end

			if cx < instance.bounds["left"] + 30 or cx > instance.bounds["right"] - 30 then
				if cx < instance.bounds["left"] + 30 then
					instance.newBody:applyLinearImpulse((spd * dt) * 1.25, 0)
				end
				if cx > instance.bounds["right"] - 30 then
					instance.newBody:applyLinearImpulse(-(spd * dt) * 1.25, 0)
				end
				instance.outOfBounds = instance.outOfBounds + dt
			end

			if instance.outOfBounds > 1 then
				if instance.trydash(695, 0, true, 0.6, 0.75) then
					instance.stopsfx:clone():play()
				end
			end

			if cy < py and cx < px + 35 and cx > px - 35 then
				if instance.unstuckTimer > instance.unstuckThreshold then
					if cx <= 533 then
						instance.trydash(450, math.rad(45), false, 0, 0.2)
					else
						instance.trydash(450, math.rad(130), false, 0, 0.2)
					end
					instance.unstuckTimer = 0
				end
				instance.unstuckTimer = instance.unstuckTimer + dt
			end

			if not instance.dashActive then
				instance.dashRandomTimer = instance.dashRandomTimer + dt
			end

			if instance.dashRandomTimer > instance.dashSelectedInterval then
				local angle = math.atan2(py - cy, px - cx)

				if instance.dashWindup <= 0 then
					instance.stopsfx:clone():play()
				end

				if instance.trydash(1600, "player", true, 1, 1) then
					instance.warnsfx:clone():play()
					instance.dashRandomTimer = 0
					instance.dashSelectedInterval =
						love.math.random(instance.dashRandomIntervalmin, instance.dashRandomIntervalmax)
				end
			end
		end,
		["charge"] = function()
			local px, py = player.body:getPosition()
			local cx, cy = instance.newBody:getPosition()
			local vx, vy = instance.newBody:getLinearVelocity()
			local playerRadius = 25
			local yDiff = -45
			local spd = (700) * 1.265
			local targetY = cy + 35
			local jp = 715
			local dt = love.timer.getDelta()

			instance.redShockParticle:setPosition(cx, cy)
			instance.redShockParticle:setEmissionRate(15)

			instance.trydash(0, 0, 0, 0, 0.5)

			local canjump = false
			for i = 1, 5 do
				local newX = cx + (i - 1) * 10

				world:rayCast(newX, cy, newX, targetY, function(fixture, x, y, xn, yn, fraction)
					if fixture == floorFixture then
						canjump = true
						return 0
					end

					return 1
				end)
			end

			if px > cx then
				instance.newBody:applyAngularImpulse(30000 * dt)
				instance.newBody:applyLinearImpulse(spd * dt, 0)
			else
				instance.newBody:applyAngularImpulse(-30000 * dt)
				instance.newBody:applyLinearImpulse(-spd * dt, 0)
			end

			if py + 50 < cy and canjump and instance.jumpCooldown <= 0 then
				instance.jumpfunc(jp)

				canjump = false
				instance.jumpCooldown = 1
			end

			if px > instance.bounds["left"] and px < instance.bounds["right"] then
				if px > cx then
					instance.newBody:applyLinearImpulse(spd * dt, 0)
					if vx < 0 then
						instance.newBody:applyLinearImpulse(spd / 5 * dt, 0)
						instance.newBody:applyAngularImpulse(spd / 12)
					end
				elseif px < cx then
					instance.newBody:applyLinearImpulse(-(spd * dt), 0)
					if vx > 0 then
						instance.newBody:applyLinearImpulse(-(spd / 5 * dt), 0)
						instance.newBody:applyAngularImpulse(-spd / 12)
					end
				end
			end

			if cx > px - playerRadius and cx < px + playerRadius and cy < py + playerRadius + yDiff and cy > py - playerRadius + yDiff then
				if cx > px then
					instance.newBody:applyLinearImpulse(20000 * dt, 5000 * dt)
				else
					instance.newBody:applyLinearImpulse(-20000 * dt, 5000 * dt)
				end
			end
		end,
	}
	return instance
end

function boss:update(dt) -------------------------------------------------------------------------------------------------------------------------
	local x, y = self.newBody:getPosition()
	if y > 1500 then
		self.newBody:setPosition(x, -200)
		self.newBody:setLinearVelocity(0, 0)
		self.newBody:setAngularVelocity(0)
		y = -200
	end
	local px, py = player.body:getPosition()
	local distToPlayer = math.sqrt((px - x) ^ 2 + (py - y) ^ 2)
	self.ringParticle:setPosition(x, y)
	self.ringParticle:update(dt)
	self.inwardRingParticle:setPosition(x, y)
	self.inwardRingParticle:update(dt)
	self.whiteRingParticle:setPosition(x, y)
	self.whiteRingParticle:update(dt)
	self.redShockParticle:setPosition(x, y)
	if self.currentbehavior ~= "charge" then
		self.redShockParticle:setEmissionRate(0)
	end
	self.redShockParticle:update(dt)

	if self.jumpCooldown and self.jumpCooldown > 0 then
		self.jumpCooldown = self.jumpCooldown - dt
	end

	local vx, vy = self.newBody:getLinearVelocity()
	local spd = math.sqrt(vx * vx + vy * vy)
	self.damageTrailParticle:setPosition(x, y)
	if self.dashDamageTimer > 0 then
		if spd > 0 then
			self.damageTrailParticle:setDirection(math.atan2(vy, vx) + math.pi)
		end
		self.damageTrailParticle:setEmissionRate(50)
	else
		self.damageTrailParticle:setEmissionRate(0)
	end
	self.damageTrailParticle:update(dt)

	if self.dashDamageTimer > 0 then
		local dx = px - x
		local dy = py - y
		local dist = math.sqrt(dx * dx + dy * dy)

		if dist <= 54 then
			local windtime = self.dashLastWindup or 0
			player:takeBarDamage(math.floor((spd * 0.025) + (windtime * 50)))
			if self.currentbehavior ~= "charge" then self.whiteRingParticle:emit(1) end

			self.dashDamageTimer = 0
		end

		self.dashDamageTimer = self.dashDamageTimer - dt
	end

	self.behaviors[self.currentbehavior]()

	if self.currentbehavior == "charge" then
		self.chargeforTime = self.chargeforTime - dt
	end

	if self.currentbehavior == "follow" then
		self.followforTime = self.followforTime - dt
	end

	if self.followforTime <= 0 and self.currentbehavior == "follow" then
		self.chargeforTime = 7
		self.currentbehavior = "charge"
		-- lazy bandaid for single attack, replace in the future to be random other attacking behaviors
	end

	if self.chargeforTime <= 0 and self.currentbehavior == "charge" then
		self.followforTime = 25
		self.currentbehavior = "follow"
		-- back to normal
	end

	if spd < 200 and distToPlayer < 100 then
		if self.waitForForce > 1.5 then
			self.extraForce = self.extraForce + dt * 185
		else
			self.waitForForce = self.waitForForce + dt
		end
	else
		self.extraForce = math.max(0, self.extraForce - dt * 100)
		self.waitForForce = math.max(0, self.waitForForce - dt / 2)
	end

	self.ringParticle:setEmissionRate(4 + self.extraForce / 1000)

	local dash = self.dashActive
	if dash and dash.windup then
		self.inwardRingParticle:setEmissionRate(10)
		self.ringParticle:setEmissionRate(0)
	else
		self.inwardRingParticle:setEmissionRate(0)
		self.ringParticle:setEmissionRate(4 + self.extraForce / 1000)
	end

	if dash and self.dashfunc(dash.force, dash.angle, dash.windup, dash.winduptime, dash.damageTime) then
		self.dashActive = nil
	end
end

function boss:draw() ------------------------------------------------------------------------------------------------------------------------------
	local x, y = self.newBody:getPosition()
	local r = self.newBody:getAngle()
	local dix, diy = self.texture:getDimensions()
	local tw, th = self.size / dix * 2, self.size / diy * 2
	local dix2, diy2 = self.hurttexture:getDimensions()
	local tw2, th2 = 50 / dix2 * 2, 50 / diy2 * 2

	love.graphics.draw(self.ringParticle)
	love.graphics.draw(self.inwardRingParticle)
	love.graphics.draw(self.whiteRingParticle)
	love.graphics.draw(self.damageTrailParticle)
	love.graphics.draw(self.redShockParticle)

	love.graphics.setColor(1, 0, 0, 1)
	love.graphics.draw(self.texture, x, y, r, tw, th, dix / 2, diy / 2)

	if self.dashDamageTimer > 0 then
		love.graphics.push("all")
		love.graphics.setColor(1, 0.25, 0.25, 0.4)

		love.graphics.draw(self.hurttexture, x, y, 0 + love.timer.getTime() * 10, tw2, th2, dix2 / 2, diy2 / 2)

		love.graphics.pop()
	end
	love.graphics.setColor(1, 1, 1, 1)
end

function boss:takeDamage(amount) ----------------------------------------------------------------------------------------------------------------------
	self.hp = self.hp - amount
	if self.hp <= 0 then
		self:die()
	end
end

return boss
