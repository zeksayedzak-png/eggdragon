--[[
    🐝 EGG AUTO-FARM & SPEED UI (MOBILE OPTIMIZED)
    ✅ البحث التلقائي عن Eggs في المسار المحدد
    ✅ ميزة البحث عن أي بيضة متوفرة (ActiveNodes)
    ✅ شريط سرعة (0-100)
    ✅ واجهة صغيرة وسلسة للهواتف
]]--

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer

-- متغيرات التحكم
local eggFarmEnabled = false
local playerSpeed = 16
local targetEggPath = workspace.Interactions.Nodes.Eggs.ActiveNodes

-- ==================== دالة السحب (Draggable) ====================
local function makeDraggable(frame)
    local dragging, dragInput, dragStart, startPos
    frame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)
    frame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end)
end

-- ==================== بناء الواجهة (GUI) ====================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "EggHubMobile"
screenGui.ResetOnSpawn = false
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 180, 0, 200) -- حجم أصغر قليلاً
mainFrame.Position = UDim2.new(0.5, -90, 0.3, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = mainFrame

local title = Instance.new("TextLabel")
title.Text = "🥚 EGG HUB"
title.Size = UDim2.new(1, 0, 0, 35)
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = mainFrame

-- زر الـ Auto Egg
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0.85, 0, 0, 35)
toggleBtn.Position = UDim2.new(0.075, 0, 0.2, 0)
toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
toggleBtn.Text = "AUTO EGG: OFF"
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Font = Enum.Font.GothamBold
toggleBtn.TextSize = 12
toggleBtn.Parent = mainFrame

local btnCorner = Instance.new("UICorner")
btnCorner.CornerRadius = UDim.new(0, 8)
btnCorner.Parent = toggleBtn

-- زر البحث عن أي بيضة متوفرة
local findAnyBtn = Instance.new("TextButton")
findAnyBtn.Size = UDim2.new(0.85, 0, 0, 35)
findAnyBtn.Position = UDim2.new(0.075, 0, 0.4, 0)
findAnyBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
findAnyBtn.Text = "FIND ANY EGG"
findAnyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
findAnyBtn.Font = Enum.Font.GothamBold
findAnyBtn.TextSize = 11
findAnyBtn.Parent = mainFrame

local btnCorner2 = Instance.new("UICorner")
btnCorner2.CornerRadius = UDim.new(0, 8)
btnCorner2.Parent = findAnyBtn

-- نظام السرعة (Slider)
local speedTitle = Instance.new("TextLabel")
speedTitle.Text = "Speed: 16"
speedTitle.Size = UDim2.new(1, 0, 0, 20)
speedTitle.Position = UDim2.new(0, 0, 0.65, 0)
speedTitle.TextColor3 = Color3.fromRGB(200, 200, 200)
speedTitle.BackgroundTransparency = 1
speedTitle.Font = Enum.Font.Gotham
speedTitle.TextSize = 12
speedTitle.Parent = mainFrame

local sliderBack = Instance.new("Frame")
sliderBack.Size = UDim2.new(0.8, 0, 0, 4)
sliderBack.Position = UDim2.new(0.1, 0, 0.85, 0)
sliderBack.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
sliderBack.Parent = mainFrame

local sliderBtn = Instance.new("TextButton")
sliderBtn.Size = UDim2.new(0, 14, 0, 14)
sliderBtn.Position = UDim2.new(0.16, -7, 0.5, -7)
sliderBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
sliderBtn.Text = ""
sliderBtn.Parent = sliderBack

local sliderCorner = Instance.new("UICorner")
sliderCorner.CornerRadius = UDim.new(1, 0)
sliderCorner.Parent = sliderBtn

makeDraggable(mainFrame)

-- ==================== الوظائف (Functions) ====================

-- دالة البحث عن بيضة
local function getTargetEgg()
    -- البحث عن البيضة المحددة أولاً
    local specificEgg = targetEggPath:FindFirstChild("Lobby") and targetEggPath.Lobby:FindFirstChild("EggModel") and targetEggPath.Lobby.EggModel:FindFirstChild("Egg")
    if specificEgg then return specificEgg end
    
    -- إذا لم يجدها، يبحث عن أول بيضة تظهر في المسار بالكامل
    for _, v in pairs(targetEggPath:GetDescendants()) do
        if v.Name == "Egg" and v:IsA("BasePart") then
            return v
        end
    end
    return nil
end

-- تفعيل الـ Auto Farm
toggleBtn.MouseButton1Click:Connect(function()
    eggFarmEnabled = not eggFarmEnabled
    if eggFarmEnabled then
        toggleBtn.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        toggleBtn.Text = "AUTO EGG: ON"
    else
        toggleBtn.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        toggleBtn.Text = "AUTO EGG: OFF"
    end
end)

-- زر البحث الفوري
findAnyBtn.MouseButton1Click:Connect(function()
    local target = getTargetEgg()
    if target then
        player.Character.HumanoidRootPart.CFrame = target.CFrame * CFrame.new(0, 5, 0)
    else
        findAnyBtn.Text = "NO EGG FOUND!"
        task.wait(1)
        findAnyBtn.Text = "FIND ANY EGG"
    end
end)

-- منطق السرعة
local isSliding = false
local function updateSpeed(input)
    local rect = sliderBack.AbsolutePosition
    local width = sliderBack.AbsoluteSize.X
    local x = math.clamp(input.Position.X - rect.X, 0, width)
    local percentage = x / width
    sliderBtn.Position = UDim2.new(percentage, -7, 0.5, -7)
    playerSpeed = math.floor(percentage * 100)
    speedTitle.Text = "Speed: " .. playerSpeed
    if player.Character and player.Character:FindFirstChild("Humanoid") then
        player.Character.Humanoid.WalkSpeed = playerSpeed
    end
end

sliderBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isSliding = true
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isSliding = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isSliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        updateSpeed(input)
    end
end)

-- حلقة الانتقال التلقائي
task.spawn(function()
    while true do
        if eggFarmEnabled then
            pcall(function()
                local egg = getTargetEgg()
                if egg and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                    -- السقوط فوق البيضة بـ 5 ستد
                    player.Character.HumanoidRootPart.CFrame = egg.CFrame * CFrame.new(0, 5, 0)
                end
            end)
        end
        task.wait(0.5) -- تحديث كل نصف ثانية لتجنب الـ Kick
    end
end)

-- الحفاظ على السرعة
player.CharacterAdded:Connect(function(char)
    local hum = char:WaitForChild("Humanoid")
    task.wait(1)
    hum.WalkSpeed = playerSpeed
end)

print("✅ Egg Script Loaded! Optimized for Delta/Mobile.")
