-- Загрузка Orion Library
local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/jensonhirst/Orion/main/source')))()

-- Создание окна
local Window = OrionLib:MakeWindow({
    Name = "Auto WUN",
    HidePremium = false,
    SaveConfig = true,
    ConfigFolder = "OrionTest"
})

-- Вкладка Bot
local Bot = Window:MakeTab({
    Name = "Bot",
    Icon = "rbxassetid://4483345998",
    PremiumOnly = false
})

-- ===== Точки маршрута =====
local points = {
    Vector3.new(-1456.56, -160.97, -914.10),
    Vector3.new(-1479.17, -134.56, -781.87),
    Vector3.new(-1480.01, -73.54, -578.26),
    Vector3.new(-1482.43, -63.38, -515.17)
}

-- ===== Переменные состояния =====
local player = game.Players.LocalPlayer
local TweenService = game:GetService("TweenService")

local running = false
local waitTime = 1.0          -- задержка между точками (шаг 0.1)
local tweenDuration = 1.0     -- длительность перемещения
local lastPause = 3.0         -- пауза после последней точки (шаг 0.5)
local botCoroutine = nil
local statusLabel = nil       -- будет создан позже

-- ===== Функция случайной задержки =====
local function waitWithVariance(baseDelay, variancePercent)
    variancePercent = variancePercent or 0.3
    local variance = baseDelay * variancePercent
    local actualDelay = math.max(0.05, baseDelay + (math.random() * variance * 2 - variance))
    task.wait(actualDelay)
end

-- ===== Обновление статуса =====
local function updateStatus(text)
    if statusLabel then
        statusLabel:Set(text)
    end
end

-- ===== Получение RootPart =====
local function getRootPart()
    local character = player.Character
    if not character then return nil end
    return character:FindFirstChild("HumanoidRootPart")
end

-- ===== Плавное перемещение =====
local function moveToPoint(position)
    local root = getRootPart()
    if not root then return end
    local tweenInfo = TweenInfo.new(
        tweenDuration,
        Enum.EasingStyle.Linear,
        Enum.EasingDirection.Out
    )
    local goal = { CFrame = CFrame.new(position) }
    local tween = TweenService:Create(root, tweenInfo, goal)
    tween:Play()
    tween.Completed:Wait()
end

-- ===== Остановка бота =====
local function stopBot()
    running = false
    if botCoroutine then
        coroutine.close(botCoroutine)
        botCoroutine = nil
    end
    updateStatus("Остановлен")
end

-- ===== Запуск бота =====
local function startBot()
    if running then return end
    running = true
    updateStatus("Запущен")

    botCoroutine = coroutine.create(function()
        while running do
            for i = 1, #points do
                if not running then break end
                updateStatus("Иду к точке " .. i .. "/" .. #points)
                moveToPoint(points[i])
                if not running then break end
                if i == #points then
                    updateStatus("Пауза после последней (" .. string.format("%.1f", lastPause) .. "c)")
                    waitWithVariance(lastPause, 0.2)
                else
                    updateStatus("Ожидание " .. string.format("%.1f", waitTime) .. "c")
                    waitWithVariance(waitTime, 0.3)
                end
            end
            if running then
                updateStatus("Начинаю новый круг")
                waitWithVariance(0.5, 0.2)
            end
        end
        updateStatus("Остановлен")
    end)
    coroutine.resume(botCoroutine)
end

-- ===== Элементы интерфейса =====

-- 1. Toggle включения/выключения бота
Bot:AddToggle({
    Name = "Bot",
    Default = false,
    Callback = function(Value)
        if Value then
            startBot()
        else
            stopBot()
        end
    end
})

-- 2. Слайдер "Wait Bot" (шаг 0.1)
Bot:AddSlider({
    Name = "Wait Bot",
    Min = 0,
    Max = 3,
    Default = 1,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 0.1,
    ValueName = "сек",
    Callback = function(Value)
        waitTime = Value
    end
})

-- 3. Слайдер "Tween Speed" (шаг 0.1)
Bot:AddSlider({
    Name = "Tween Speed",
    Min = 0.1,
    Max = 3,
    Default = 1,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 0.1,
    ValueName = "сек",
    Callback = function(Value)
        tweenDuration = Value
    end
})

-- 4. Слайдер "Last Pause" (шаг 0.5)
Bot:AddSlider({
    Name = "Last Pause",
    Min = 0,
    Max = 10,
    Default = 3,
    Color = Color3.fromRGB(255, 255, 255),
    Increment = 0.5,
    ValueName = "сек",
    Callback = function(Value)
        lastPause = Value
    end
})

-- 5. Метка статуса (обновляемая)
statusLabel = Bot:AddLabel("Status: Остановлен")
-- обновим при старте
updateStatus("Остановлен")

-- Инициализация Orion
OrionLib:Init()
