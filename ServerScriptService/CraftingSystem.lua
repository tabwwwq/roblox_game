-- CraftingSystem.lua
-- Система крафту у грі Cherry Arena
-- Обробляє створення предметів через RemoteEvent CraftWeapon

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Рецепти крафту
-- Формат: [назва] = { матеріали = { [матеріал] = кількість }, goldCost = вартість }
local CRAFT_RECIPES = {
	FireSword = {
		materials = {
			Iron = 5,
			FireCrystal = 2,
		},
		goldCost = 100,
		description = "Вогняний меч з високим уроном",
		damage = 75,
	},
	IceBow = {
		materials = {
			Wood = 8,
			IceShard = 3,
		},
		goldCost = 150,
		description = "Крижаний лук, що уповільнює ворогів",
		damage = 60,
	},
	ThunderAxe = {
		materials = {
			Iron = 10,
			ThunderCore = 1,
		},
		goldCost = 300,
		description = "Громова сокира надзвичайної сили",
		damage = 100,
	},
}

-- Отримуємо або створюємо RemoteEvents
local function getOrCreate(parent, className, name)
	local existing = parent:FindFirstChild(name)
	if existing then return existing end
	local obj = Instance.new(className)
	obj.Name = name
	obj.Parent = parent
	return obj
end

local remoteEvents = getOrCreate(ReplicatedStorage, "Folder", "RemoteEvents")
local craftWeaponEvent = getOrCreate(remoteEvents, "RemoteEvent", "CraftWeapon")
local craftNotification = getOrCreate(remoteEvents, "RemoteEvent", "CraftNotification")

-- Перевіряє, чи є у гравця всі матеріали для рецепту
local function hasRequiredMaterials(player, recipe)
	local materialsFolder = player:FindFirstChild("Materials")
	if not materialsFolder then return false end

	-- Перевірка матеріалів
	for materialName, requiredAmount in pairs(recipe.materials) do
		local materialValue = materialsFolder:FindFirstChild(materialName)
		if not materialValue or materialValue.Value < requiredAmount then
			return false, materialName, requiredAmount, (materialValue and materialValue.Value or 0)
		end
	end

	-- Перевірка золота
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then return false end
	local goldValue = leaderstats:FindFirstChild("Gold")
	if not goldValue or goldValue.Value < recipe.goldCost then
		return false, "Gold", recipe.goldCost, (goldValue and goldValue.Value or 0)
	end

	return true
end

-- Знімає матеріали та золото після крафту
local function consumeMaterials(player, recipe)
	local materialsFolder = player:FindFirstChild("Materials")
	local leaderstats = player:FindFirstChild("leaderstats")
	if not materialsFolder or not leaderstats then return end

	-- Знімаємо матеріали
	for materialName, amount in pairs(recipe.materials) do
		local materialValue = materialsFolder:FindFirstChild(materialName)
		if materialValue then
			materialValue.Value -= amount
		end
	end

	-- Знімаємо золото
	local goldValue = leaderstats:FindFirstChild("Gold")
	if goldValue then
		goldValue.Value -= recipe.goldCost
	end
end

-- Функція крафту предмету
local function onCraftWeapon(player, weaponName)
	-- Перевірка: чи існує рецепт
	local recipe = CRAFT_RECIPES[weaponName]
	if not recipe then
		warn("[Craft] Гравець " .. player.Name .. " намагається скрафтити невідому зброю: " .. tostring(weaponName))
		craftNotification:FireClient(player, "Невідомий рецепт: " .. tostring(weaponName))
		return
	end

	-- Перевірка матеріалів
	local canCraft, missingMat, required, has = hasRequiredMaterials(player, recipe)
	if not canCraft then
		local message = "Недостатньо ресурсів для " .. weaponName
		if missingMat then
			message = message .. "! " .. missingMat .. ": є " .. (has or 0) .. ", потрібно " .. (required or 0)
		end
		print("[Craft] " .. player.Name .. ": " .. message)
		craftNotification:FireClient(player, message)
		return
	end

	-- Знімаємо матеріали
	consumeMaterials(player, recipe)

	-- Видаємо зброю
	local weaponsFolder = ReplicatedStorage:FindFirstChild("Weapons")
	local weaponTemplate = weaponsFolder and weaponsFolder:FindFirstChild(weaponName)

	if weaponTemplate then
		local weapon = weaponTemplate:Clone()
		weapon.Parent = player.Backpack
	else
		-- Якщо шаблон не знайдено — створюємо базовий Tool
		warn("[Craft] Шаблон зброї '" .. weaponName .. "' не знайдено. Створюємо базовий Tool.")
		local tool = Instance.new("Tool")
		tool.Name = weaponName
		tool.ToolTip = recipe.description or weaponName
		if recipe.damage then tool:SetAttribute("Damage", recipe.damage) end
		tool.Parent = player.Backpack
	end

	print("[Craft] " .. player.Name .. " скрафтив " .. weaponName)
	craftNotification:FireClient(player, "Успішно скрафчено: " .. weaponName .. "!")
end

-- Підключаємо обробник події
craftWeaponEvent.OnServerEvent:Connect(onCraftWeapon)

local recipeCount = 0
for _ in pairs(CRAFT_RECIPES) do recipeCount += 1 end
print("[Cherry Arena] CraftingSystem запущено. Рецептів: " .. recipeCount)
