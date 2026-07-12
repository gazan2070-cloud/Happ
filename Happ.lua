-- // MURDER MYSTERY 2 - ULTIMATE SCRIPT v3.0 //
-- // РИСОВАНИЕ ДЛЯ ТЕЛЕФОНА С ХОЛСТОМ //

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local camera = Workspace.CurrentCamera

-- // НАСТРОЙКИ //
local Settings = {
    Invisible = false,
    Speed = 16,
    ESP = false,
    NoClip = false,
    GodMode = false,
    Drawing = false,
    BrushSize = 3,
    BrushColor = Color3.fromRGB(255, 0, 0),
    CanvasDrawing = {},
    PlacingMode = false
}

local currentSpeed = 16
local invisConnection = nil
local espConnections = {}
local godModeConnection = nil
local drawingGui = nil
local canvasPixels = {}
local paintingFolder = nil

-- Палитра цветов
local colorPalette = {
    {name = "Красный", color = Color3.fromRGB(255, 0, 0)},
    {name = "Оранжевый", color = Color3.fromRGB(255, 128, 0)},
    {name = "Желтый", color = Color3.fromRGB(255, 255, 0)},
    {name = "Лайм", color = Color3.fromRGB(128, 255, 0)},
    {name = "Зеленый", color = Color3.fromRGB(0, 255, 0)},
    {name = "Бирюзовый", color = Color3.fromRGB(0, 255, 128)},
    {name = "Голубой", color = Color3.fromRGB(0, 255, 255)},
    {name = "Синий", color = Color3.fromRGB(0, 128, 255)},
    {name = "Темно-синий", color = Color3.fromRGB(0, 0, 255)},
    {name = "Фиолетовый", color = Color3.fromRGB(128, 0, 255)},
    {name = "Розовый", color = Color3.fromRGB(255, 0, 255)},
    {name = "Белый", color = Color3.fromRGB(255, 255, 255)},
    {name = "Серый", color = Color3.fromRGB(128, 128, 128)},
    {name = "Черный", color = Color3.fromRGB(0, 0, 0)},
    {name = "Коричневый", color = Color3.fromRGB(139, 69, 19)},
    {name = "Золотой", color = Color3.fromRGB(255, 215, 0)}
}

-- // ФУНКЦИЯ НЕВИДИМОСТИ //
local function ToggleInvisibility(state)
    local char = player.Character
    if not char then return end
    
    if state then
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then
                part.Transparency = 1
            end
            if part:IsA("Accessory") then
                part.Handle.Transparency = 1
            end
            if part:IsA("Decal") or part:IsA("Texture") then
                part.Transparency = 1
            end
        end
        
        local function hideTool(tool)
            if tool:IsA("Tool") then
                for _, part in ipairs(tool:GetDescendants()) do
                    if part:IsA("BasePart") or part:IsA("MeshPart") then
                        part.Transparency = 1
                    end
                end
            end
        end
        
        for _, child in ipairs(char:GetChildren()) do
            hideTool(child)
        end
        
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                hideTool(tool)
            end
        end
        
        local head = char:FindFirstChild("Head")
        if head then
            for _, gui in ipairs(head:GetChildren()) do
                if gui:IsA("SurfaceGui") or gui:IsA("BillboardGui") then
                    gui.Enabled = false
                end
            end
        end
    else
        for _, part in ipairs(char:GetDescendants()) do
            if part:IsA("BasePart") or part:IsA("MeshPart") then
                part.Transparency = 0
            end
            if part:IsA("Accessory") then
                part.Handle.Transparency = 0
            end
            if part:IsA("Decal") or part:IsA("Texture") then
                part.Transparency = 0
            end
        end
        
        local function showTool(tool)
            if tool:IsA("Tool") then
                for _, part in ipairs(tool:GetDescendants()) do
                    if part:IsA("BasePart") or part:IsA("MeshPart") then
                        part.Transparency = 0
                    end
                end
            end
        end
        
        for _, child in ipairs(char:GetChildren()) do
            showTool(child)
        end
        
        local backpack = player:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                showTool(tool)
            end
        end
        
        local head = char:FindFirstChild("Head")
        if head then
            for _, gui in ipairs(head:GetChildren()) do
                if gui:IsA("SurfaceGui") or gui:IsA("BillboardGui") then
                    gui.Enabled = true
                end
            end
        end
    end
end

-- // ФУНКЦИЯ ESP //
local function ToggleESP(state)
    for _, conn in ipairs(espConnections) do
        conn:Disconnect()
    end
    espConnections = {}
    
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= player and plr.Character then
            local oldHighlight = plr.Character:FindFirstChild("ESP_Highlight")
            if oldHighlight then oldHighlight:Destroy() end
        end
    end
    
    if not state then return end
    
    local function getPlayerRole(plr)
        local char = plr.Character
        if not char then return "innocent" end
        
        for _, child in ipairs(char:GetChildren()) do
            if child:IsA("Tool") then
                local toolName = child.Name:lower()
                if toolName:find("gun") or toolName:find("пистолет") or toolName:find("револьвер") then
                    return "sheriff"
                elseif toolName:find("knife") or toolName:find("нож") or toolName:find("кинжал") then
                    return "murderer"
                end
            end
        end
        
        local backpack = plr:FindFirstChild("Backpack")
        if backpack then
            for _, tool in ipairs(backpack:GetChildren()) do
                local toolName = tool.Name:lower()
                if toolName:find("gun") or toolName:find("пистолет") or toolName:find("револьвер") then
                    return "sheriff"
                elseif toolName:find("knife") or toolName:find("нож") or toolName:find("кинжал") then
                    return "murderer"
                end
            end
        end
        
        return "innocent"
    end
    
    local function createESP(targetPlayer)
        if targetPlayer == player then return end
        
        local function applyESP()
            local char = targetPlayer.Character
            if not char then return end
            
            local oldHighlight = char:FindFirstChild("ESP_Highlight")
            if oldHighlight then oldHighlight:Destroy() end
            
            local role = getPlayerRole(targetPlayer)
            
            local highlight = Instance.new("Highlight")
            highlight.Name = "ESP_Highlight"
            highlight.FillTransparency = 0.4
            highlight.OutlineTransparency = 0.2
            highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
            highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
            
            if role == "sheriff" then
                highlight.FillColor = Color3.fromRGB(0, 100, 255)
            elseif role == "murderer" then
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
            else
                highlight.FillColor = Color3.fromRGB(0, 255, 0)
            end
            
            highlight.Parent = char
        end
        
        applyESP()
        
        local conn1 = targetPlayer.CharacterAdded:Connect(function(newChar)
            wait(0.3)
            if Settings.ESP then applyESP() end
        end)
        table.insert(espConnections, conn1)
        
        local conn2 = targetPlayer.Backpack.ChildAdded:Connect(function()
            wait(0.1)
            if Settings.ESP then applyESP() end
        end)
        table.insert(espConnections, conn2)
    end
    
    for _, plr in ipairs(Players:GetPlayers()) do
        createESP(plr)
    end
    
    local conn = Players.PlayerAdded:Connect(function(plr)
        wait(0.5)
        if Settings.ESP then createESP(plr) end
    end)
    table.insert(espConnections, conn)
end

-- // ФУНКЦИЯ СКОРОСТИ //
local function UpdateSpeed()
    local char = player.Character
    if not char then return end
    local humanoid = char:FindFirstChild("Humanoid")
    if humanoid then humanoid.WalkSpeed = currentSpeed end
end

-- // ФУНКЦИЯ БЕССМЕРТИЯ //
local function ToggleGodMode(state)
    if godModeConnection then
        godModeConnection:Disconnect()
        godModeConnection = nil
    end
    
    if not state then return end
    
    godModeConnection = RunService.Heartbeat:Connect(function()
        local char = player.Character
        if not char then return end
        local humanoid = char:FindFirstChild("Humanoid")
        if humanoid then humanoid.Health = humanoid.MaxHealth end
    end)
end

-- // ФУНКЦИЯ РАЗМЕЩЕНИЯ РИСУНКА НА СТЕНЕ //
local function placeDrawingOnSurface(position, normal)
    if not paintingFolder or not paintingFolder.Parent then
        paintingFolder = Instance.new("Folder")
        paintingFolder.Name = "Graffiti_" .. player.Name
        paintingFolder.Parent = Workspace
    end
    
    -- Очищаем холст
    for _, pixel in ipairs(canvasPixels) do
        if pixel and pixel.Parent then
            pixel:Destroy()
        end
    end
    canvasPixels = {}
    
    -- Создаем рисунок из деталей на стене
    local canvasData = Settings.CanvasDrawing
    
    if #canvasData == 0 then return end
    
    -- Находим размеры рисунка
    local minX, maxX = 100, 0
    local minY, maxY = 100, 0
    
    for _, pixel in ipairs(canvasData) do
        if pixel.x < minX then minX = pixel.x end
        if pixel.x > maxX then maxX = pixel.x end
        if pixel.y < minY then minY = pixel.y end
        if pixel.y > maxY then maxY = pixel.y end
    end
    
    local canvasWidth = maxX - minX + 1
    local canvasHeight = maxY - minY + 1
    
    -- Масштаб (размер одного пикселя в студии)
    local pixelSize = 0.15
    
    -- Создаем базовую плоскость
    local baseCFrame = CFrame.new(position, position + normal)
    
    -- Правый и верхний векторы для плоскости
    local rightVector = baseCFrame.RightVector
    local upVector = baseCFrame.UpVector
    
    -- Центрируем рисунок
    local startPos = position - (rightVector * (canvasWidth * pixelSize / 2)) - (upVector * (canvasHeight * pixelSize / 2))
    
    for _, pixelData in ipairs(canvasData) do
        local px = (pixelData.x - minX) * pixelSize
        local py = (pixelData.y - minY) * pixelSize
        
        local pixelPart = Instance.new("Part")
        pixelPart.Name = "CanvasPixel"
        pixelPart.Size = Vector3.new(pixelSize, pixelSize, 0.02)
        pixelPart.Shape = Enum.PartType.Box
        pixelPart.Anchored = true
        pixelPart.CanCollide = false
        pixelPart.Color = pixelData.color
        pixelPart.Material = Enum.Material.SmoothPlastic
        pixelPart.Transparency = 0.1
        
        -- Позиция на стене
        local pixelPos = startPos + (rightVector * px) + (upVector * py)
        pixelPart.CFrame = CFrame.new(pixelPos, pixelPos + normal) * CFrame.new(0, 0, -0.01)
        
        pixelPart.Parent = paintingFolder
        table.insert(canvasPixels, pixelPart)
    end
    
    -- Очищаем данные холста после размещения
    Settings.CanvasDrawing = {}
end

-- // МЕНЮ РИСОВАНИЯ ДЛЯ ТЕЛЕФОНА //
local function CreateDrawingMenu()
    if drawingGui then
        drawingGui:Destroy()
        drawingGui = nil
        Settings.Drawing = false
        Settings.PlacingMode = false
        return
    end
    
    Settings.Drawing = true
    Settings.CanvasDrawing = {}
    
    drawingGui = Instance.new("ScreenGui")
    drawingGui.Name = "DrawingMenu"
    drawingGui.ResetOnSpawn = false
    drawingGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    drawingGui.Parent = player.PlayerGui
    
    -- Фон
    local bg = Instance.new("Frame")
    bg.Size = UDim2.new(1, 0, 1, 0)
    bg.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    bg.BackgroundTransparency = 0.4
    bg.ZIndex = 99
    bg.Parent = drawingGui
    
    -- Главная панель
    local panel = Instance.new("Frame")
    panel.Size = UDim2.new(0, 320, 0, 350)
    panel.Position = UDim2.new(0.5, -160, 0.5, -175)
    panel.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    panel.BorderSizePixel = 0
    panel.ZIndex = 100
    panel.Parent = drawingGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = panel
    
    -- Заголовок
    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 35)
    header.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
    header.BorderSizePixel = 0
    header.ZIndex = 101
    header.Parent = panel
    
    local headerCorner = Instance.new("UICorner")
    headerCorner.CornerRadius = UDim.new(0, 10)
    headerCorner.Parent = header
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, -80, 1, 0)
    title.Position = UDim2.new(0, 10, 0, 0)
    title.BackgroundTransparency = 1
    title.Text = "🎨 РИСОВАНИЕ"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.TextSize = 15
    title.Font = Enum.Font.GothamBold
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.ZIndex = 102
    title.Parent = header
    
    -- Кнопка закрыть
    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.new(0, 60, 0, 28)
    closeBtn.Position = UDim2.new(1, -65, 0, 4)
    closeBtn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    closeBtn.BorderSizePixel = 0
    closeBtn.Text = "ЗАКРЫТЬ"
    closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    closeBtn.TextSize = 10
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.ZIndex = 102
    closeBtn.Parent = header
    
    local closeCorner = Instance.new("UICorner")
    closeCorner.CornerRadius = UDim.new(0, 6)
    closeCorner.Parent = closeBtn
    
    closeBtn.MouseButton1Click:Connect(function()
        Settings.Drawing = false
        Settings.PlacingMode = false
        if drawingGui then
            drawingGui:Destroy()
            drawingGui = nil
        end
    end)
    
    -- Контент
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -15, 1, -45)
    content.Position = UDim2.new(0, 8, 0, 40)
    content.BackgroundTransparency = 1
    content.ZIndex = 101
    content.Parent = panel
    
    -- ХОЛСТ ДЛЯ РИСОВАНИЯ
    local canvasFrame = Instance.new("Frame")
    canvasFrame.Size = UDim2.new(1, 0, 0, 150)
    canvasFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    canvasFrame.BorderSizePixel = 1
    canvasFrame.BorderColor3 = Color3.fromRGB(100, 100, 100)
    canvasFrame.ZIndex = 102
    canvasFrame.Parent = content
    
    local canvasCorner = Instance.new("UICorner")
    canvasCorner.CornerRadius = UDim.new(0, 4)
    canvasCorner.Parent = canvasFrame
    
    -- Текст на холсте
    local canvasHint = Instance.new("TextLabel")
    canvasHint.Size = UDim2.new(1, 0, 1, 0)
    canvasHint.BackgroundTransparency = 1
    canvasHint.Text = "РИСУЙ ЗДЕСЬ ПАЛЬЦЕМ ✍️"
    canvasHint.TextColor3 = Color3.fromRGB(180, 180, 180)
    canvasHint.TextSize = 13
    canvasHint.Font = Enum.Font.GothamBold
    canvasHint.ZIndex = 103
    canvasHint.Parent = canvasFrame
    
    -- Сетка пикселей на холсте
    local pixelsContainer = Instance.new("Frame")
    pixelsContainer.Size = UDim2.new(1, 0, 1, 0)
    pixelsContainer.BackgroundTransparency = 1
    pixelsContainer.ZIndex = 104
    pixelsContainer.ClipsDescendants = true
    pixelsContainer.Parent = canvasFrame
    
    -- Отрисовка на холсте
    local isCanvasDrawing = false
    
    local function drawOnCanvas(input)
        if not isCanvasDrawing then return end
        
        local canvasPos = canvasFrame.AbsolutePosition
        local canvasSize = canvasFrame.AbsoluteSize
        
        local relX = math.clamp((input.Position.X - canvasPos.X) / canvasSize.X, 0, 1)
        local relY = math.clamp((input.Position.Y - canvasPos.Y) / canvasSize.Y, 0, 1)
        
        -- Конвертируем в сетку пикселей (40x20 примерная сетка)
        local gridX = math.floor(relX * 40)
        local gridY = math.floor(relY * 20)
        
        -- Проверяем, не рисовали ли уже этот пиксель
        local pixelKey = gridX .. "_" .. gridY
        local alreadyDrawn = false
        for _, p in ipairs(Settings.CanvasDrawing) do
            if p.x == gridX and p.y == gridY then
                alreadyDrawn = true
                break
            end
        end
        
        if not alreadyDrawn then
            table.insert(Settings.CanvasDrawing, {x = gridX, y = gridY, color = Settings.BrushColor})
            
            -- Визуальный пиксель на холсте
            local pixel = Instance.new("Frame")
            pixel.Size = UDim2.new(1/40, 0, 1/20, 0)
            pixel.Position = UDim2.new(gridX/40, 0, gridY/20, 0)
            pixel.BackgroundColor3 = Settings.BrushColor
            pixel.BorderSizePixel = 0
            pixel.ZIndex = 105
            pixel.Parent = pixelsContainer
        end
    end
    
    canvasFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            isCanvasDrawing = true
            canvasHint.Visible = false
            drawOnCanvas(input)
        end
    end)
    
    canvasFrame.InputEnded:Connect(function(input)
        isCanvasDrawing = false
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if isCanvasDrawing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            drawOnCanvas(input)
        end
    end)
    
    -- Цвета
    local colorLabel = Instance.new("TextLabel")
    colorLabel.Size = UDim2.new(1, 0, 0, 18)
    colorLabel.Position = UDim2.new(0, 0, 0, 158)
    colorLabel.BackgroundTransparency = 1
    colorLabel.Text = "🎯 ЦВЕТ:"
    colorLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
    colorLabel.TextSize = 10
    colorLabel.Font = Enum.Font.GothamBold
    colorLabel.TextXAlignment = Enum.TextXAlignment.Left
    colorLabel.ZIndex = 102
    colorLabel.Parent = content
    
    local colorGrid = Instance.new("Frame")
    colorGrid.Size = UDim2.new(1, 0, 0, 55)
    colorGrid.Position = UDim2.new(0, 0, 0, 177)
    colorGrid.BackgroundTransparency = 1
    colorGrid.ZIndex = 102
    colorGrid.Parent = content
    
    local grid = Instance.new("UIGridLayout")
    grid.CellSize = UDim2.new(0, 28, 0, 25)
    grid.CellPadding = UDim2.new(0, 2, 0, 2)
    grid.FillDirection = Enum.FillDirection.Horizontal
    grid.Parent = colorGrid
    
    for _, colorData in ipairs(colorPalette) do
        local colorBtn = Instance.new("TextButton")
        colorBtn.Size = UDim2.new(0, 28, 0, 25)
        colorBtn.BackgroundColor3 = colorData.color
        colorBtn.BorderSizePixel = 0
        colorBtn.Text = ""
        colorBtn.ZIndex = 103
        
        local c = Instance.new("UICorner")
        c.CornerRadius = UDim.new(0, 4)
        c.Parent = colorBtn
        
        local stroke = Instance.new("UIStroke")
        stroke.Thickness = 0
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Parent = colorBtn
        
        if Settings.BrushColor == colorData.color then
            stroke.Thickness = 2
        end
        
        colorBtn.MouseButton1Click:Connect(function()
            Settings.BrushColor = colorData.color
            for _, child in ipairs(colorGrid:GetChildren()) do
                if child:IsA("TextButton") and child:FindFirstChild("UIStroke") then
                    child.UIStroke.Thickness = 0
                end
            end
            stroke.Thickness = 2
        end)
        
        colorBtn.Parent = colorGrid
    end
    
    -- Кнопки действий
    local clearBtn = Instance.new("TextButton")
    clearBtn.Size = UDim2.new(0, 140, 0, 30)
    clearBtn.Position = UDim2.new(0, 0, 0, 238)
    clearBtn.BackgroundColor3 = Color3.fromRGB(255, 150, 0)
    clearBtn.BorderSizePixel = 0
    clearBtn.Text = "🗑️ ОЧИСТИТЬ ХОЛСТ"
    clearBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    clearBtn.TextSize = 11
    clearBtn.Font = Enum.Font.GothamBold
    clearBtn.ZIndex = 102
    clearBtn.Parent = content
    
    local clearCorner = Instance.new("UICorner")
    clearCorner.CornerRadius = UDim.new(0, 6)
    clearCorner.Parent = clearBtn
    
    clearBtn.MouseButton1Click:Connect(function()
        Settings.CanvasDrawing = {}
        for _, child in ipairs(pixelsContainer:GetChildren()) do
            if child:IsA("Frame") then
                child:Destroy()
            end
        end
        canvasHint.Visible = true
    end)
    
    -- Кнопка разместить на стене
    local placeBtn = Instance.new("TextButton")
    placeBtn.Size = UDim2.new(0, 140, 0, 30)
    placeBtn.Position = UDim2.new(1, -140, 0, 238)
    placeBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 100)
    placeBtn.BorderSizePixel = 0
    placeBtn.Text = "✅ РАЗМЕСТИТЬ"
    placeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    placeBtn.TextSize = 11
    placeBtn.Font = Enum.Font.GothamBold
    placeBtn.ZIndex = 102
    placeBtn.Parent = content
    
    local placeCorner = Instance.new("UICorner")
    placeCorner.CornerRadius = UDim.new(0, 6)
    placeCorner.Parent = placeBtn
    
    placeBtn.MouseButton1Click:Connect(function()
        if #Settings.CanvasDrawing == 0 then return end
        
        Settings.PlacingMode = true
        
        -- Скрываем меню временно
        drawingGui.Enabled = false
        
        -- Подсказка
        local hint = Instance.new("TextLabel")
        hint.Name = "PlaceHint"
        hint.Size = UDim2.new(0, 250, 0, 40)
        hint.Position = UDim2.new(0.5, -125, 0.8, 0)
        hint.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        hint.BackgroundTransparency = 0.3
        hint.BorderSizePixel = 0
        hint.Text = "👆 НАЖМИ НА СТЕНУ ЧТОБЫ РАЗМЕСТИТЬ"
        hint.TextColor3 = Color3.fromRGB(255, 255, 255)
        hint.TextSize = 12
        hint.Font = Enum.Font.GothamBold
        hint.ZIndex = 200
        hint.Parent = drawingGui
        
        local hintCorner = Instance.new("UICorner")
        hintCorner.CornerRadius = UDim.new(0, 8)
        hintCorner.Parent = hint
    end)
    
    -- Подсказка
    local hint = Instance.new("TextLabel")
    hint.Size = UDim2.new(1, 0, 0, 20)
    hint.Position = UDim2.new(0, 0, 0, 275)
    hint.BackgroundTransparency = 1
    hint.Text = "💡 Рисуй пальцем на холсте, потом нажми РАЗМЕСТИТЬ"
    hint.TextColor3 = Color3.fromRGB(140, 140, 140)
    hint.TextSize = 9
    hint.Font = Enum.Font.Gotham
    hint.ZIndex = 102
    hint.Parent = content
end

-- // ГЛАВНОЕ МЕНЮ //
local function CreateMenu()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "UltimateMenu"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = player.PlayerGui
    
    local toggleBtn = Instance.new("TextButton")
    toggleBtn.Size = UDim2.new(0, 55, 0, 55)
    toggleBtn.Position = UDim2.new(0, 15, 0.5, -100)
    toggleBtn.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    toggleBtn.BackgroundTransparency = 0.15
    toggleBtn.BorderSizePixel = 0
    toggleBtn.Text = "⚡"
    toggleBtn.TextColor3 = Color3.fromRGB(255, 215, 0)
    toggleBtn.TextScaled = true
    toggleBtn.Font = Enum.Font.GothamBold
    toggleBtn.ZIndex = 10
    toggleBtn.Parent = screenGui
    
    local mainPanel = Instance.new("Frame")
    mainPanel.Size = UDim2.new(0, 220, 0, 400)
    mainPanel.Position = UDim2.new(0, -230, 0.5, -200)
    mainPanel.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    mainPanel.BackgroundTransparency = 0.08
    mainPanel.BorderSizePixel = 0
    mainPanel.ZIndex = 9
    mainPanel.Parent = screenGui
    
    local titleFrame = Instance.new("Frame")
    titleFrame.Size = UDim2.new(1, 0, 0, 50)
    titleFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
    titleFrame.BackgroundTransparency = 0.2
    titleFrame.BorderSizePixel = 0
    titleFrame.ZIndex = 9
    titleFrame.Parent = mainPanel
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 1, 0)
    title.BackgroundTransparency = 1
    title.Text = "⚡ ULTIMATE ⚡"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.TextScaled = true
    title.Font = Enum.Font.GothamBlack
    title.ZIndex = 10
    title.Parent = titleFrame
    
    local scrollingFrame = Instance.new("ScrollingFrame")
    scrollingFrame.Size = UDim2.new(1, 0, 1, -55)
    scrollingFrame.Position = UDim2.new(0, 0, 0, 55)
    scrollingFrame.BackgroundTransparency = 1
    scrollingFrame.BorderSizePixel = 0
    scrollingFrame.ScrollBarThickness = 2
    scrollingFrame.ScrollBarImageColor3 = Color3.fromRGB(255, 215, 0)
    scrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 450)
    scrollingFrame.ZIndex = 9
    scrollingFrame.Parent = mainPanel
    
    local function createButton(icon, name, yPos, parent)
        local btnFrame = Instance.new("Frame")
        btnFrame.Size = UDim2.new(0.85, 0, 0, 40)
        btnFrame.Position = UDim2.new(0.075, 0, 0, yPos)
        btnFrame.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
        btnFrame.BackgroundTransparency = 0.3
        btnFrame.BorderSizePixel = 0
        btnFrame.ZIndex = 9
        btnFrame.Parent = parent
        
        local iconLabel = Instance.new("TextLabel")
        iconLabel.Size = UDim2.new(0, 32, 1, 0)
        iconLabel.BackgroundTransparency = 1
        iconLabel.Text = icon
        iconLabel.TextSize = 18
        iconLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        iconLabel.Font = Enum.Font.GothamBold
        iconLabel.ZIndex = 10
        iconLabel.Parent = btnFrame
        
        local nameLabel = Instance.new("TextLabel")
        nameLabel.Size = UDim2.new(1, -38, 1, 0)
        nameLabel.Position = UDim2.new(0, 38, 0, 0)
        nameLabel.BackgroundTransparency = 1
        nameLabel.Text = name
        nameLabel.TextSize = 13
        nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        nameLabel.Font = Enum.Font.GothamSemibold
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        nameLabel.ZIndex = 10
        nameLabel.Parent = btnFrame
        
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, 0, 1, 0)
        button.BackgroundTransparency = 1
        button.Text = ""
        button.ZIndex = 11
        button.Parent = btnFrame
        
        button.MouseEnter:Connect(function()
            TweenService:Create(btnFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
        end)
        button.MouseLeave:Connect(function()
            TweenService:Create(btnFrame, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
        end)
        
        return button, nameLabel
    end
    
    local yPos = 10
    
    -- Невидимость
    local invisBtn, invisLabel = createButton("👻", "НЕВИДИМОСТЬ [ВЫКЛ]", yPos, scrollingFrame)
    invisBtn.MouseButton1Click:Connect(function()
        Settings.Invisible = not Settings.Invisible
        ToggleInvisibility(Settings.Invisible)
        
        if Settings.Invisible then
            invisLabel.Text = "НЕВИДИМОСТЬ [ВКЛ]"
            if invisConnection then invisConnection:Disconnect() end
            invisConnection = RunService.Heartbeat:Connect(function()
                if Settings.Invisible and player.Character then
                    ToggleInvisibility(true)
                end
            end)
        else
            invisLabel.Text = "НЕВИДИМОСТЬ [ВЫКЛ]"
            if invisConnection then
                invisConnection:Disconnect()
                invisConnection = nil
            end
        end
    end)
    yPos = yPos + 50
    
    -- ESP
    local espBtn, espLabel = createButton("👁️", "ESP [ВЫКЛ]", yPos, scrollingFrame)
    espBtn.MouseButton1Click:Connect(function()
        Settings.ESP = not Settings.ESP
