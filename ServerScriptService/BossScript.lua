-- BossScript.lua
-- Скрипт боса у грі Cherry Arena
-- Бос має 3 фази, атакує найближчого гравця кожні 3 секунди
-- При смерті нагороджує всіх гравців золотом та досвідом

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Налаштування боса
local BOSS_MAX_HP = 1000
local BOSS_PHASE2_HP = 500    -- 50% HP — фаза 2
local BOSS_PHASE3_HP = 250    -- 25% HP — фаза 3

local BOSS_SPEED_PHASE1 = 16  -- звичайна швидкість
local BOSS_SPEED_PHASE2 = 24  -- підвищена швидкість у фазі 2
local BOSS_SPEED_PHASE3 = 35  -- максимальна швидкість у фазі 3

local BOSS_DAMAGE_PHASE1 = 25
local BOSS_DAMAGE_PHASE2 = 40
local BOSS_DAMAGE_PHASE3 = 60

local ATTACK_INTERVAL = 3     -- секунд між атаками
local ATTACK_RANGE = 8        -- відстань атаки боса
local DEATH_GOLD_REWARD = 500 -- золото за вбивство боса
local DEATH_EXP_REWARD = 1000 -- досвід за вбивство боса

-- Поточна фаза боса
local currentPhase = 1

-- Знаходить модель боса у Workspace
local bossModel = workspace:FindFirstChild("Boss")

if not bossModel then
	warn("[Boss] Модель боса 'Boss' не знайдено у Workspace! " ..
		"Будь ласка, додайте модель боса з Humanoid та HumanoidRootPart.")
	-- Чекаємо появи боса
	workspace.ChildAdded:Connect(function(child)
		if child.Name == "Boss" then
			bossModel = child
			print("[Boss] Модель боса знайдено!")
		end
	end)
end

-- Нагороджує всіх гравців при смерті боса
local function rewardAllPlayers()
	print("[Boss] Бос переможений! Нагороджуємо всіх гравців...")
	for _, player in ipairs(Players:GetPlayers()) do
		local leaderstats = player:FindFirstChild("leaderstats")
		if leaderstats then
			local gold = leaderstats:FindFirstChild("Gold")
			local exp = leaderstats:FindFirstChild("EXP")
			local level = leaderstats:FindFirstChild("Level")

			if gold then
				gold.Value += DEATH_GOLD_REWARD
			end
			if exp then
				exp.Value += DEATH_EXP_REWARD
				-- Перевірка підвищення рівня
				if level then
					while exp.Value >= level.Value * 100 do
						exp.Value -= level.Value * 100
						level.Value += 1
						print("[Boss] " .. player.Name .. " підвищив рівень до " .. level.Value)
					end
				end
			end

			print("[Boss] " .. player.Name .. " отримав " .. DEATH_GOLD_REWARD ..
				"G та " .. DEATH_EXP_REWARD .. " EXP")
		end
	end

	-- Оголошення про смерть боса
	local remoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")
	if remoteEvents then
		local bossDefeated = remoteEvents:FindFirstChild("BossDefeated")
		if bossDefeated then
			bossDefeated:FireAllClients("Бос переможений! Всі гравці отримали нагороду!")
		end
	end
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

-- Оновлює фазу боса залежно від поточного HP
local function updateBossPhase(humanoid)
	local hp = humanoid.Health
	local newPhase = 1

	if hp <= BOSS_PHASE3_HP then
		newPhase = 3
	elseif hp <= BOSS_PHASE2_HP then
		newPhase = 2
	end

	if newPhase ~= currentPhase then
		currentPhase = newPhase
		print("[Boss] Бос переходить до фази " .. currentPhase .. "!")

		-- Змінюємо швидкість та характеристики
		if currentPhase == 2 then
			humanoid.WalkSpeed = BOSS_SPEED_PHASE2
			print("[Boss] Фаза 2: швидкість збільшена до " .. BOSS_SPEED_PHASE2)
		elseif currentPhase == 3 then
			humanoid.WalkSpeed = BOSS_SPEED_PHASE3
			print("[Boss] Фаза 3: швидкість збільшена до " .. BOSS_SPEED_PHASE3)
		end

		-- Повідомлення гравцям про нову фазу
		local remoteEvents = ReplicatedStorage:FindFirstChild("RemoteEvents")
		if remoteEvents then
			local phaseChange = remoteEvents:FindFirstChild("BossPhaseChange")
			if phaseChange then
				phaseChange:FireAllClients(currentPhase)
			end
		end
	end
end

-- Основний цикл боса
local function startBossAI(boss)
	local humanoid = boss:FindFirstChildOfClass("Humanoid")
	local rootPart = boss:FindFirstChild("HumanoidRootPart")

	if not humanoid or not rootPart then
		warn("[Boss] Відсутній Humanoid або HumanoidRootPart у моделі боса!")
		return
	end

	-- Налаштовуємо бос
	humanoid.MaxHealth = BOSS_MAX_HP
	humanoid.Health = BOSS_MAX_HP
	humanoid.WalkSpeed = BOSS_SPEED_PHASE1
	currentPhase = 1

	print("[Boss] AI боса запущено. HP: " .. BOSS_MAX_HP)

	-- Обробник смерті боса
	humanoid.Died:Connect(function()
		rewardAllPlayers()
		print("[Boss] Бос знищений. Повторний спавн через 60 секунд...")
		task.wait(60)
		-- Скидаємо здоров'я для повторного бою (якщо модель ще існує)
		if boss.Parent then
			humanoid.Health = BOSS_MAX_HP
			currentPhase = 1
			humanoid.WalkSpeed = BOSS_SPEED_PHASE1
			print("[Boss] Бос відродився!")
		end
	end)

	-- Основний цикл атаки
	task.spawn(function()
		local lastAttackTime = 0

		while boss.Parent and humanoid.Health > 0 do
			-- Оновлюємо фазу
			updateBossPhase(humanoid)

			-- Знаходимо найближчого гравця
			local nearestPlayer, distance = getNearestPlayer(rootPart.Position)

			if nearestPlayer then
				local targetCharacter = nearestPlayer.Character
				local targetRoot = targetCharacter and targetCharacter:FindFirstChild("HumanoidRootPart")

				if targetRoot then
					-- Рухаємось до гравця
					humanoid:MoveTo(targetRoot.Position)

					-- Атакуємо, якщо достатньо близько
					local now = tick()
					if distance <= ATTACK_RANGE and now - lastAttackTime >= ATTACK_INTERVAL then
						lastAttackTime = now

						-- Урон залежить від фази
						local phaseDamage = {
							[1] = BOSS_DAMAGE_PHASE1,
							[2] = BOSS_DAMAGE_PHASE2,
							[3] = BOSS_DAMAGE_PHASE3,
						}
						local damage = phaseDamage[currentPhase] or BOSS_DAMAGE_PHASE1

						local targetHumanoid = targetCharacter:FindFirstChildOfClass("Humanoid")
						if targetHumanoid then
							targetHumanoid:TakeDamage(damage)
							print("[Boss] Атака на " .. nearestPlayer.Name .. "! Урон: " .. damage)
						end
					end
				end
			end

			task.wait(0.2)
		end
	end)
end

-- Запускаємо AI, коли бос з'являється у грі
if bossModel then
	startBossAI(bossModel)
else
	-- Чекаємо появи боса
	local connection
	connection = workspace.ChildAdded:Connect(function(child)
		if child.Name == "Boss" then
			bossModel = child
			connection:Disconnect()
			-- Невелика затримка, щоб модель повністю завантажилась
			task.wait(0.5)
			startBossAI(bossModel)
		end
	end)
end

print("[Cherry Arena] BossScript готовий.")
