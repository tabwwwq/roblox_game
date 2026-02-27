-- MobSpawner.lua
-- Система спавну мобів у грі Cherry Arena
-- Клонує шаблон моба з ReplicatedStorage і спавнить у зоні Level1
-- Простий AI: якщо гравець у межах 30 стадів — рухається до нього

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Налаштування спавну
local MOB_COUNT = 5           -- кількість мобів за один спавн
local SPAWN_INTERVAL = 10     -- секунд між спавнами
local DETECT_RADIUS = 30      -- відстань виявлення гравця (стади)
local MOB_WALK_SPEED = 12     -- швидкість руху моба
local MOB_HP = 100            -- здоров'я моба
local MOB_DAMAGE = 10         -- урон моба при атаці
local ATTACK_RANGE = 5        -- відстань атаки
local ATTACK_COOLDOWN = 1.5   -- пауза між атаками (секунди)

-- Зона спавну (папка Level1 у Workspace)
local level1Zone = workspace:FindFirstChild("Level1")
local spawnPoints = {}

-- Збираємо точки спавну з зони
if level1Zone then
	for _, obj in ipairs(level1Zone:GetChildren()) do
		if obj.Name == "MobSpawn" then
			table.insert(spawnPoints, obj)
		end
	end
end

-- Якщо немає точок спавну — використовуємо центр зони або (0,5,0)
local function getRandomSpawnPosition()
	if #spawnPoints > 0 then
		local point = spawnPoints[math.random(1, #spawnPoints)]
		return point.Position + Vector3.new(math.random(-5, 5), 0, math.random(-5, 5))
	elseif level1Zone then
		-- Обчислюємо приблизний центр зони через GetBoundingBox (для Model) або fallback
		local center = Vector3.new(0, 5, 0)
		if level1Zone:IsA("Model") and level1Zone.PrimaryPart then
			center = level1Zone.PrimaryPart.Position
		end
		return center + Vector3.new(math.random(-20, 20), 0, math.random(-20, 20))
	end
	return Vector3.new(math.random(-30, 30), 5, math.random(-30, 30))
end

-- Знаходить найближчого гравця до позиції
local function getNearestPlayer(position)
	local nearestPlayer = nil
	local minDistance = math.huge

	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		if character then
			local rootPart = character:FindFirstChild("HumanoidRootPart")
			if rootPart then
				local distance = (rootPart.Position - position).Magnitude
				if distance < minDistance then
					minDistance = distance
					nearestPlayer = player
				end
			end
		end
	end

	return nearestPlayer, minDistance
end

-- Нагороджує всіх гравців при вбивстві моба
local function rewardPlayers(killer)
	if killer and killer.Character then
		local leaderstats = killer:FindFirstChild("leaderstats")
		if leaderstats then
			local kills = leaderstats:FindFirstChild("Kills")
			local exp = leaderstats:FindFirstChild("EXP")
			local gold = leaderstats:FindFirstChild("Gold")
			local level = leaderstats:FindFirstChild("Level")

			if kills then kills.Value += 1 end
			if exp then
				exp.Value += 25
				-- Перевірка підвищення рівня (кожні 100 EXP)
				if level and exp.Value >= level.Value * 100 then
					exp.Value = exp.Value - level.Value * 100
					level.Value += 1
					print("[Cherry Arena] " .. killer.Name .. " підвищив рівень до " .. level.Value)
				end
			end
			if gold then gold.Value += 10 end
		end
	end
end

-- Запускає AI моба
local function startMobAI(mobModel)
	local humanoid = mobModel:FindFirstChildOfClass("Humanoid")
	local rootPart = mobModel:FindFirstChild("HumanoidRootPart")

	if not humanoid or not rootPart then return end

	humanoid.WalkSpeed = MOB_WALK_SPEED

	-- Відстеження останнього атакованого гравця
	local lastAttackTime = 0

	-- Основний цикл AI
	task.spawn(function()
		while mobModel.Parent and humanoid.Health > 0 do
			local nearestPlayer, distance = getNearestPlayer(rootPart.Position)

			if nearestPlayer and distance <= DETECT_RADIUS then
				local targetCharacter = nearestPlayer.Character
				local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")

				if targetRoot then
					-- Рухаємось до гравця
					humanoid:MoveTo(targetRoot.Position)

					-- Атакуємо, якщо достатньо близько
					if distance <= ATTACK_RANGE then
						local now = tick()
						if now - lastAttackTime >= ATTACK_COOLDOWN then
							lastAttackTime = now
							local targetHumanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
							if targetHumanoid then
								targetHumanoid:TakeDamage(MOB_DAMAGE)
							end
						end
					end
				end
			else
				-- Блукає випадково, якщо немає гравців поруч
				local randomOffset = Vector3.new(math.random(-10, 10), 0, math.random(-10, 10))
				humanoid:MoveTo(rootPart.Position + randomOffset)
				task.wait(3)
			end

			task.wait(0.2)
		end
	end)

	-- Обробка смерті моба
	humanoid.Died:Connect(function()
		-- Знаходимо вбивцю через Creator тег
		local creatorTag = humanoid:FindFirstChild("creator")
		local killer = creatorTag and creatorTag.Value
		rewardPlayers(killer)

		print("[Cherry Arena] Моб знищено!")
		task.wait(2)
		if mobModel.Parent then
			mobModel:Destroy()
		end
	end)
end

-- Спавнить одного моба
local function spawnMob()
	-- Шукаємо шаблон моба в ReplicatedStorage
	local mobTemplate = ReplicatedStorage:FindFirstChild("MobTemplate")
	if not mobTemplate then
		-- Створюємо базовий шаблон, якщо його немає
		warn("[Cherry Arena] MobTemplate не знайдено в ReplicatedStorage! Будь ласка, додайте модель моба.")
		return nil
	end

	local mob = mobTemplate:Clone()
	local spawnPos = getRandomSpawnPosition()
	mob:SetPrimaryPartCFrame(CFrame.new(spawnPos))
	mob.Parent = workspace

	-- Налаштовуємо здоров'я
	local humanoid = mob:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.MaxHealth = MOB_HP
		humanoid.Health = MOB_HP
	end

	startMobAI(mob)
	return mob
end

-- Головний цикл спавну
task.spawn(function()
	while true do
		print("[Cherry Arena] Спавн мобів...")
		for i = 1, MOB_COUNT do
			spawnMob()
			task.wait(0.5) -- невелика затримка між спавном кожного моба
		end
		task.wait(SPAWN_INTERVAL)
	end
end)

print("[Cherry Arena] MobSpawner запущено. Мобів за спавн: " .. MOB_COUNT)
