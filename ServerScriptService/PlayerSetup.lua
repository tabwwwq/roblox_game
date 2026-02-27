-- PlayerSetup.lua
-- Налаштування гравця при вході в гру
-- Створює leaderstats: рівень, золото, досвід, вбивства

local Players = game:GetService("Players")

-- Функція ініціалізації гравця
local function onPlayerAdded(player)
	-- Створюємо папку leaderstats (відображається на таблиці лідерів)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	-- Рівень гравця (починається з 1)
	local level = Instance.new("IntValue")
	level.Name = "Level"
	level.Value = 1
	level.Parent = leaderstats

	-- Золото гравця (починається зі 100)
	local gold = Instance.new("IntValue")
	gold.Name = "Gold"
	gold.Value = 100
	gold.Parent = leaderstats

	-- Досвід гравця (починається з 0)
	local exp = Instance.new("IntValue")
	exp.Name = "EXP"
	exp.Value = 0
	exp.Parent = leaderstats

	-- Кількість вбивств (починається з 0)
	local kills = Instance.new("IntValue")
	kills.Name = "Kills"
	kills.Value = 0
	kills.Parent = leaderstats

	-- Папка для матеріалів крафту (інвентар матеріалів)
	local materials = Instance.new("Folder")
	materials.Name = "Materials"
	materials.Parent = player

	-- Базові матеріали
	local function addMaterial(name, amount)
		local mat = Instance.new("IntValue")
		mat.Name = name
		mat.Value = amount
		mat.Parent = materials
	end

	addMaterial("Iron", 0)
	addMaterial("Wood", 0)
	addMaterial("FireCrystal", 0)
	addMaterial("IceShard", 0)
	addMaterial("ThunderCore", 0)

	print("[Cherry Arena] Гравець " .. player.Name .. " приєднався. Leaderstats створено.")
end

-- Підключаємо функцію до події приєднання гравця
Players.PlayerAdded:Connect(onPlayerAdded)

-- Обробка гравців, що вже знаходяться в грі (на випадок перезапуску скрипту)
for _, player in ipairs(Players:GetPlayers()) do
	onPlayerAdded(player)
end
