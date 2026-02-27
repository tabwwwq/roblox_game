-- LobbyPortals.lua
-- Система порталів у лобі Cherry Arena
-- Кожен портал має атрибут MaxPlayers (2, 4 або 6)
-- При достатній кількості гравців — телепортує всіх до зони Level1

local Players = game:GetService("Players")
local TeleportService = game:GetService("TeleportService")

-- Налаштування
local PORTAL_FOLDER_NAME = "LobbyPortals"   -- папка з порталами у Workspace
local LEVEL1_SPAWN_NAME = "Level1Spawn"     -- папка з точками спавну в Level1
local PORTAL_COOLDOWN = 2                   -- секунд між перевірками

-- Списки гравців для кожного порталу
-- Формат: { [portalName] = { players = {}, maxPlayers = N } }
local lobbyQueues = {}

-- Отримуємо папку з порталами
local portalsFolder = workspace:FindFirstChild(PORTAL_FOLDER_NAME)
if not portalsFolder then
	warn("[Portals] Папку '" .. PORTAL_FOLDER_NAME .. "' не знайдено у Workspace! " ..
		"Будь ласка, створіть папку з порталами.")
	-- Продовжуємо і чекаємо появи папки
end

-- Отримуємо точки спавну Level1
local function getLevel1SpawnPoints()
	local spawnFolder = workspace:FindFirstChild("Level1")
	local spawnPoints = {}

	if spawnFolder then
		local spawnsContainer = spawnFolder:FindFirstChild(LEVEL1_SPAWN_NAME)
		if spawnsContainer then
			for _, spawn in ipairs(spawnsContainer:GetChildren()) do
				if spawn:IsA("BasePart") then
					table.insert(spawnPoints, spawn.CFrame)
				end
			end
		end
	end

	-- Якщо точок немає — використовуємо центр зони
	if #spawnPoints == 0 then
		for i = 1, 6 do
			table.insert(spawnPoints, CFrame.new(i * 5, 5, 0))
		end
	end

	return spawnPoints
end

-- Телепортує групу гравців до Level1
local function teleportToLevel1(playerGroup, portalName)
	local spawnPoints = getLevel1SpawnPoints()
	print("[Portals] Телепортуємо " .. #playerGroup .. " гравців до Level1 через портал " .. portalName)

	for i, player in ipairs(playerGroup) do
		local character = player.Character
		if character then
			local rootPart = character:FindFirstChild("HumanoidRootPart")
			if rootPart then
				local spawnCFrame = spawnPoints[((i - 1) % #spawnPoints) + 1]
				-- Зміщення, щоб гравці не телепортувались в одну точку
				local offset = CFrame.new((i - 1) * 3, 0, 0)
				rootPart.CFrame = spawnCFrame * offset
			end
		end
	end

	-- Очищаємо чергу після телепортації
	if lobbyQueues[portalName] then
		lobbyQueues[portalName].players = {}
	end
end

-- Обробляє дотик до порталу
local function onPortalTouched(portal, hit)
	-- Отримуємо ім'я гравця з персонажа
	local character = hit.Parent
	local player = Players:GetPlayerFromCharacter(character)
	if not player then return end

	-- Отримуємо максимальну кількість гравців з атрибуту
	local maxPlayers = portal:GetAttribute("MaxPlayers") or 2
	local portalName = portal.Name

	-- Ініціалізуємо чергу для порталу, якщо її немає
	if not lobbyQueues[portalName] then
		lobbyQueues[portalName] = {
			players = {},
			maxPlayers = maxPlayers,
			lastTouchTime = {},
		}
	end

	local queue = lobbyQueues[portalName]

	-- Перевірка кулдауну для гравця (щоб не спрацьовувало кілька разів підряд)
	local now = tick()
	if queue.lastTouchTime[player.UserId] and
		now - queue.lastTouchTime[player.UserId] < PORTAL_COOLDOWN then
		return
	end
	queue.lastTouchTime[player.UserId] = now

	-- Перевіряємо, чи гравець вже в черзі
	for _, p in ipairs(queue.players) do
		if p == player then return end
	end

	-- Додаємо гравця до черги
	table.insert(queue.players, player)
	print("[Portals] " .. player.Name .. " увійшов у чергу порталу " .. portalName ..
		" (" .. #queue.players .. "/" .. maxPlayers .. ")")

	-- Повідомляємо гравця про очікування
	local waitCount = maxPlayers - #queue.players
	if waitCount > 0 then
		print("[Portals] Очікується ще " .. waitCount .. " гравців для запуску...")
	end

	-- Перевіряємо, чи набралась потрібна кількість гравців
	if #queue.players >= maxPlayers then
		print("[Portals] Достатня кількість гравців! Запускаємо телепортацію...")
		local playersToTeleport = {}
		for _, p in ipairs(queue.players) do
			table.insert(playersToTeleport, p)
		end
		teleportToLevel1(playersToTeleport, portalName)
	end
end

-- Видаляємо гравця з усіх черг при виході
Players.PlayerRemoving:Connect(function(player)
	for _, queue in pairs(lobbyQueues) do
		for i, p in ipairs(queue.players) do
			if p == player then
				table.remove(queue.players, i)
				break
			end
		end
		queue.lastTouchTime[player.UserId] = nil
	end
end)

-- Підключаємо портали
local function setupPortal(portal)
	if not portal:IsA("BasePart") and not portal:IsA("Model") then return end

	-- Для Model — знаходимо основну частину
	local touchPart = portal
	if portal:IsA("Model") then
		touchPart = portal.PrimaryPart or portal:FindFirstChildOfClass("BasePart")
	end
	if not touchPart then return end

	-- Встановлюємо MaxPlayers за замовчуванням, якщо не задано
	if not portal:GetAttribute("MaxPlayers") then
		portal:SetAttribute("MaxPlayers", 2)
	end

	touchPart.Touched:Connect(function(hit)
		onPortalTouched(portal, hit)
	end)

	print("[Portals] Портал '" .. portal.Name .. "' налаштовано (MaxPlayers: " ..
		portal:GetAttribute("MaxPlayers") .. ")")
end

-- Налаштовуємо існуючі портали
local function setupAllPortals()
	local folder = workspace:FindFirstChild(PORTAL_FOLDER_NAME)
	if not folder then return end

	for _, portal in ipairs(folder:GetChildren()) do
		setupPortal(portal)
	end

	-- Підключаємо нові портали при їх появі
	folder.ChildAdded:Connect(setupPortal)
end

setupAllPortals()

-- Чекаємо появи папки з порталами, якщо її ще немає
if not portalsFolder then
	workspace.ChildAdded:Connect(function(child)
		if child.Name == PORTAL_FOLDER_NAME then
			setupAllPortals()
		end
	end)
end

print("[Cherry Arena] LobbyPortals запущено.")
