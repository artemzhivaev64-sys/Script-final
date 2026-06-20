local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local gui = player:WaitForChild("PlayerGui")

-- Автоматическое удаление старых версий GUI, чтобы не было конфликтов
for _, v in pairs(gui:GetChildren()) do 
	if v.Name == "InteractiveGui" then v:Destroy() end 
end

-- Создаем основу GUI
local screenGui = Instance.new("ScreenGui", gui)
screenGui.Name = "InteractiveGui"
screenGui.ResetOnSpawn = false

-- ГЛАВНОЕ ОКНО-КОНТЕЙНЕР
local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 320, 0, 220)
mainFrame.Position = UDim2.new(0.5, -160, 0.5, -110)
mainFrame.BackgroundTransparency = 1

-- ШАПКА ОКНА (Перетаскивание происходит при зажатии этой панели)
local topBar = Instance.new("Frame", mainFrame)
topBar.Name = "TopBar"
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
topBar.BorderSizePixel = 0

local topCorner = Instance.new("UICorner", topBar)
topCorner.CornerRadius = UDim.new(0, 8)

local title = Instance.new("TextLabel", topBar)
title.Size = UDim2.new(1, -50, 1, 0)
title.Position = UDim2.new(0, 10, 0, 0)
title.Text = "МОЁ МЕНЮ 👹"
title.TextColor3 = Color3.new(1, 1, 1)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.GothamBold
title.TextSize = 14
title.BackgroundTransparency = 1

-- ТЕЛО ОКНА (Основная часть, которая скрывается при сворачивании)
local contentFrame = Instance.new("Frame", mainFrame)
contentFrame.Name = "ContentFrame"
contentFrame.Size = UDim2.new(1, 0, 1, -40)
contentFrame.Position = UDim2.new(0, 0, 0, 40)
contentFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
contentFrame.BorderSizePixel = 0

local contentCorner = Instance.new("UICorner", contentFrame)
contentCorner.CornerRadius = UDim.new(0, 8)

-- КНОПКА КРИКА МОНСТРА
local screamBtn = Instance.new("TextButton", contentFrame)
screamBtn.Name = "ScreamButton"
screamBtn.Size = UDim2.new(0, 200, 0, 45)
screamBtn.Position = UDim2.new(0.5, -100, 0.5, -22)
screamBtn.Text = "ИЗДАТЬ КРИК! 🔊"
screamBtn.TextColor3 = Color3.new(1, 1, 1)
screamBtn.BackgroundColor3 = Color3.fromRGB(150, 0, 200)
screamBtn.Font = Enum.Font.GothamBold
screamBtn.TextSize = 14

local btnCorner = Instance.new("UICorner", screamBtn)
btnCorner.CornerRadius = UDim.new(0, 6)

-- КНОПКА СВОРАЧИВАНИЯ
local minBtn = Instance.new("TextButton", topBar)
minBtn.Name = "MinButton"
minBtn.Size = UDim2.new(0, 30, 0, 30)
minBtn.Position = UDim2.new(1, -35, 0, 5)
minBtn.Text = "−"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 16

local minCorner = Instance.new("UICorner", minBtn)
minCorner.CornerRadius = UDim.new(0, 6)

-- ==========================================
-- ЛОГИКА ПЕРЕМЕЩЕНИЯ (DRAG)
-- ==========================================
local dragging, dragStart, startPos

topBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- ==========================================
-- ЛОГИКА СВОРАЧИВАНИЯ
-- ==========================================
local isMinimized = false

minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		contentFrame.Visible = false
		minBtn.Text = "+"
	else
		contentFrame.Visible = true
		minBtn.Text = "−"
	end
end)

-- ==========================================
-- ИСПРАВЛЕННАЯ ЛОГИКА ЗВУКА КРИКА
-- ==========================================
screamBtn.MouseButton1Click:Connect(function()
	local char = player.Character
	if char and char:FindFirstChild("Head") then
		local sound = Instance.new("Sound")
		-- Используем системный ассет Roblox, доступный везде без блокировок
		sound.SoundId = "rbxasset://sounds/clickfast.wav" 
		
		-- Если хочешь использовать именно ID из библиотеки, ставим рабочий публичный ID:
		sound.SoundId = "rbxassetid://9043346124" -- Новый проверенный Horror Scream
		
		sound.Volume = 3
		sound.Parent = char.Head
		
		-- Принудительное ожидание загрузки аудиофайла игрой
		if not sound.IsLoaded then
			sound.Loaded:Wait()
		end
		
		sound:Play()
		
		-- Полное удаление объекта звука из памяти после завершения воспроизведения
		sound.Ended:Connect(function() 
			sound:Destroy() 
		end)
	end
end)
