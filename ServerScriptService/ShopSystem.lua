-- ShopSystem.lua
-- Система магазину у грі Cherry Arena
-- Обробляє купівлю зброї та предметів через RemoteEvent BuyItem

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- Каталог товарів магазину
-- Формат: [назва] = { price, damage/defense/heal, type, description }
local SHOP_ITEMS = {
	Sword = {
		price = 50,
		damage = 25,
		itemType = "Weapon",
		description = "Звичайний меч. Добре підходить для початківців."
	},
	Bow = {
		price = 80,
		damage = 40,
		itemType = "Weapon",
		description = "Лук для атаки на відстані."
	},
	Shield = {
		price = 60,
		defense = 20,
		itemType = "Armor",
		description = "Щит для захисту від ворогів."
	},
	HealthPotion = {
		price = 30,
		heal = 50,
		itemType = "Consumable",
		description = "Відновлює 50 одиниць здоров'я."
	},
	FireSword = {
		price = 200,
		damage = 75,
		itemType = "Weapon",
		description = "Вогняний меч. Завдає додаткових вогняних пошкоджень."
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
local buyItemEvent = getOrCreate(remoteEvents, "RemoteEvent", "BuyItem")

-- Функція купівлі предмету
local function onBuyItem(player, itemName)
	-- Перевірка: чи існує такий товар
	local item = SHOP_ITEMS[itemName]
	if not item then
		warn("[Shop] Гравець " .. player.Name .. " намагається купити неіснуючий товар: " .. tostring(itemName))
		return
	end

	-- Перевірка leaderstats
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then
		warn("[Shop] Відсутні leaderstats у гравця " .. player.Name)
		return
	end

	local goldValue = leaderstats:FindFirstChild("Gold")
	if not goldValue then
		warn("[Shop] Відсутнє Gold у гравця " .. player.Name)
		return
	end

	-- Перевірка достатності золота
	if goldValue.Value < item.price then
		print("[Shop] " .. player.Name .. " не має достатньо золота для купівлі " .. itemName ..
			" (потрібно: " .. item.price .. ", є: " .. goldValue.Value .. ")")
		-- Надсилаємо повідомлення гравцю
		local notification = getOrCreate(remoteEvents, "RemoteEvent", "ShopNotification")
		notification:FireClient(player, "Недостатньо золота! Потрібно: " .. item.price .. "G")
		return
	end

	-- Знімаємо золото
	goldValue.Value -= item.price

	-- Якщо це зброя або спорядження — шукаємо в ReplicatedStorage і даємо гравцю
	if item.itemType == "Weapon" or item.itemType == "Armor" then
		local weaponsFolder = ReplicatedStorage:FindFirstChild("Weapons")
		local weaponTemplate = weaponsFolder and weaponsFolder:FindFirstChild(itemName)

		if weaponTemplate then
			local weapon = weaponTemplate:Clone()
			weapon.Parent = player.Backpack
			print("[Shop] " .. player.Name .. " купив " .. itemName .. " за " .. item.price .. "G")
		else
			-- Якщо шаблон не знайдено — створюємо базовий інструмент
			warn("[Shop] Шаблон зброї '" .. itemName .. "' не знайдено в ReplicatedStorage/Weapons. " ..
				"Будь ласка, додайте модель.")
			-- Даємо базовий Tool як замінник
			local tool = Instance.new("Tool")
			tool.Name = itemName
			tool.ToolTip = item.description or itemName
			-- Додаємо атрибути предмету
			if item.damage then tool:SetAttribute("Damage", item.damage) end
			if item.defense then tool:SetAttribute("Defense", item.defense) end
			tool.Parent = player.Backpack
		end

	elseif item.itemType == "Consumable" then
		-- Зілля здоров'я — застосовуємо одразу
		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then
				humanoid.Health = math.min(humanoid.Health + (item.heal or 0), humanoid.MaxHealth)
				print("[Shop] " .. player.Name .. " використав " .. itemName ..
					" і відновив " .. (item.heal or 0) .. " HP")
			end
		end
	end

	-- Повідомлення про успішну покупку
	local notification = getOrCreate(remoteEvents, "RemoteEvent", "ShopNotification")
	notification:FireClient(player, "Куплено: " .. itemName .. " за " .. item.price .. "G")
end

-- Підключаємо обробник події
buyItemEvent.OnServerEvent:Connect(onBuyItem)

-- Публікуємо каталог для клієнтів
local itemsValue = getOrCreate(ReplicatedStorage, "StringValue", "ShopCatalog")
local catalogData = {}
for name, data in pairs(SHOP_ITEMS) do
	table.insert(catalogData, name .. ":" .. data.price)
end
itemsValue.Value = table.concat(catalogData, ",")

print("[Cherry Arena] ShopSystem запущено. Товарів у магазині: " .. #catalogData)
