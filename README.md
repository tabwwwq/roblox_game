# 🍒 Cherry Arena — Roblox Game

## Опис гри

**Cherry Arena** — це багатокористувацька RPG/екшн гра у Roblox. Гравці проходять рівні, вбивають мобів та босів, покращують та крафтять зброю. Гра підтримує мультиплеєр для 2, 4 або 6 гравців через систему порталів.

### Основні особливості
- 🗡️ **Система бою** — мечі, луки, сокири та вогняна/крижана/громова зброя
- 🛒 **Магазин** — купуйте зброю та спорядження за золото
- ⚒️ **Крафт** — створюйте потужну зброю з матеріалів
- 👹 **Боси** — трифазні боси з наростаючою складністю
- 🚀 **Портали** — телепортація команд до бойових зон
- 🏆 **Таблиця лідерів** — рівень, золото, досвід, кількість вбивств

---

## Структура файлів

```
ServerScriptService/
├── PlayerSetup.lua       — Ініціалізація гравця (leaderstats, матеріали)
├── MobSpawner.lua        — Спавн та AI мобів
├── ShopSystem.lua        — Система магазину
├── CraftingSystem.lua    — Система крафту зброї
├── BossScript.lua        — Логіка боса (3 фази)
└── LobbyPortals.lua      — Портали для мультиплеєру

ReplicatedStorage/
├── RemoteEvents/
│   ├── BuyItem           — Купівля товарів у магазині
│   ├── CraftWeapon       — Крафт зброї
│   ├── ShopNotification  — Сповіщення магазину (клієнт)
│   ├── CraftNotification — Сповіщення крафту (клієнт)
│   ├── BossDefeated      — Подія перемоги над босом
│   └── BossPhaseChange   — Зміна фази боса
├── Weapons/              — Моделі зброї (Tool objects)
│   ├── Sword
│   ├── Bow
│   ├── Shield
│   ├── HealthPotion
│   ├── FireSword
│   ├── IceBow
│   └── ThunderAxe
└── MobTemplate           — Модель моба (Model з Humanoid)

Workspace/
├── Level1/               — Бойова зона
│   ├── MobSpawn          — Точки спавну мобів (Part)
│   └── Level1Spawn/      — Точки спавну гравців
├── LobbyPortals/         — Папка з порталами
│   ├── Portal_2          — Портал для 2 гравців (Attribute: MaxPlayers = 2)
│   ├── Portal_4          — Портал для 4 гравців (Attribute: MaxPlayers = 4)
│   └── Portal_6          — Портал для 6 гравців (Attribute: MaxPlayers = 6)
└── Boss                  — Модель боса (Model з Humanoid)
```

---

## Налаштування у Roblox Studio

### Покроковий чеклист

#### 1. Підготовка проекту
- [ ] Відкрийте Roblox Studio і створіть новий Place або відкрийте існуючий
- [ ] У `Explorer` знайдіть `ServerScriptService`

#### 2. Додавання скриптів
- [ ] Скопіюйте всі `.lua` файли з папки `ServerScriptService/` до відповідної папки у Roblox Studio
- [ ] Для кожного файлу: ПКМ на `ServerScriptService` → `Insert Object` → `Script` → вставте код

#### 3. Налаштування ReplicatedStorage
- [ ] Створіть папку `RemoteEvents` у `ReplicatedStorage`
- [ ] Скрипти автоматично створять потрібні RemoteEvents при запуску
- [ ] Створіть папку `Weapons` у `ReplicatedStorage`
- [ ] Додайте моделі зброї (Tool objects): `Sword`, `Bow`, `Shield`, `HealthPotion`, `FireSword`, `IceBow`, `ThunderAxe`
- [ ] Додайте `MobTemplate` — модель моба (Model з Humanoid, HumanoidRootPart та анімацією)

#### 4. Налаштування Workspace
- [ ] Створіть папку `Level1` у `Workspace`
- [ ] Додайте Parts з іменем `MobSpawn` всередині `Level1` (точки спавну мобів)
- [ ] Створіть папку `Level1Spawn` всередині `Level1` і додайте Parts — точки телепортації гравців
- [ ] Створіть папку `LobbyPortals` у `Workspace`
- [ ] Додайте 3 Portal-об'єкти (Part або Model): `Portal_2`, `Portal_4`, `Portal_6`
- [ ] Для кожного порталу встановіть атрибут `MaxPlayers` (2, 4 або 6): ПКМ на об'єкт → `Add Attribute` → `MaxPlayers` (тип: number)
- [ ] Додайте модель боса `Boss` до `Workspace` (Model з Humanoid та HumanoidRootPart)

#### 5. Тестування
- [ ] Натисніть `Play` у Roblox Studio (одиночний режим)
- [ ] Перевірте Output на наявність повідомлень "[Cherry Arena]"
- [ ] Перевірте таблицю лідерів (у правому верхньому куті) — мають з'явитись Level, Gold, EXP, Kills
- [ ] Натисніть `Team Test` → `2 Players` для перевірки мультиплеєру

---

## Ігрові системи

### 🎮 PlayerSetup
Автоматично створює для кожного гравця:
- `leaderstats`: Level (1), Gold (100), EXP (0), Kills (0)
- `Materials`: Iron, Wood, FireCrystal, IceShard, ThunderCore

### 👹 MobSpawner
- Спавнить 5 мобів кожні 10 секунд у зоні Level1
- AI: рухається до найближчого гравця у межах 30 стадів
- При вбивстві: +1 Kill, +25 EXP, +10 Gold гравцю-вбивці

### 🛒 ShopSystem
| Товар | Ціна | Характеристика |
|-------|------|----------------|
| Sword | 50G | Damage: 25 |
| Bow | 80G | Damage: 40 |
| Shield | 60G | Defense: 20 |
| HealthPotion | 30G | Heal: 50 |
| FireSword | 200G | Damage: 75 |

### ⚒️ CraftingSystem
| Зброя | Матеріали | Золото |
|-------|-----------|--------|
| FireSword | Iron×5, FireCrystal×2 | 100G |
| IceBow | Wood×8, IceShard×3 | 150G |
| ThunderAxe | Iron×10, ThunderCore×1 | 300G |

### 👑 BossScript
| Фаза | HP | Швидкість | Урон |
|------|----|-----------|------|
| Фаза 1 | 1000–501 | 16 | 25 |
| Фаза 2 | 500–251 | 24 | 40 |
| Фаза 3 | 250–0 | 35 | 60 |

При смерті: всі гравці отримують **500 Gold** та **1000 EXP**

### 🚀 LobbyPortals
- 3 портали: для 2, 4 та 6 гравців
- При торканні: гравець додається до черги
- При заповненні: всі телепортуються до Level1

---

## Поради та нотатки

> **Важливо:** Всі скрипти використовують `task.wait()` замість застарілого `wait()` відповідно до сучасних стандартів Roblox.

- Щоб отримувати матеріали для крафту — додайте функцію дропу матеріалів при вбивстві мобів у `MobSpawner.lua`
- Для HUD інтерфейсу — додайте `LocalScript` до `StarterGui` з відображенням leaderstats
- Для збереження прогресу — використовуйте `DataStoreService` (додати до `PlayerSetup.lua`)
- Щоб додати більше типів мобів — створіть кілька шаблонів у `ReplicatedStorage` та змініть `MobSpawner.lua`
- Для красивих порталів — додайте анімовані Part з `CanCollide = false` та `Transparency = 0.5`

---

*Cherry Arena — зроблено з ❤️ для Roblox Studio*
