-- =============================================
--           GIGI HUB - Escape Tsunami
--         Created by Gigi | Fully Functional
-- =============================================

-- ============ SERVICIOS ============
local RunService    = game:GetService('RunService')
local TweenService  = game:GetService('TweenService')
local Players       = game:GetService('Players')
local UserInputService = game:GetService('UserInputService')

local player = Players.LocalPlayer

-- ============ ESTADO DEL HUB ============
local godmodeEnabled   = false
local speedEnabled     = false
local godmodeLoop      = nil
local forceField       = nil
local originalSpeed    = nil
local SPEED_VALUE      = 80   -- velocidad cuando speed está ON
local PRIMARY_COLOR    = Color3.fromRGB(180, 0, 255)   -- lila neón
local SECONDARY_COLOR  = Color3.fromRGB(210, 80, 255)

-- ============ HELPERS ============
local function getCharacter()
    return player.Character or player.CharacterAdded:Wait()
end

local function getHumanoid()
    local char = player.Character
    if not char then return nil end
    return char:FindFirstChildOfClass('Humanoid')
end

-- ============ GODMODE LOGIC ============
-- El tsunami mata al jugador tocándole. El juego usa Humanoid.Health = 0.
-- Para evitarlo desde el cliente:
--   1. Ponemos MaxHealth e Health a math.huge (inmune a daño estándar)
--   2. Conectamos HealthChanged: si baja de un umbral, la restauramos de inmediato
--   3. Añadimos ForceField invisible (protege de Touched-kill parts en muchos juegos)
--   4. Loop de seguridad cada frame por si el juego fuerza la salud

local healthConn = nil

local function enableGodmode()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass('Humanoid')
    if not hum then return end

    -- Salud infinita
    hum.MaxHealth = math.huge
    hum.Health    = math.huge

    -- ForceField invisible (bloquea daño de partes con script de daño por contacto)
    if not char:FindFirstChildOfClass('ForceField') then
        forceField = Instance.new('ForceField')
        forceField.Visible = false
        forceField.Parent  = char
    end

    -- Watcher: si la salud baja la restauramos al instante
    if healthConn then healthConn:Disconnect() end
    healthConn = hum.HealthChanged:Connect(function(newHealth)
        if godmodeEnabled and newHealth < math.huge then
            hum.MaxHealth = math.huge
            hum.Health    = math.huge
        end
    end)

    -- Loop de seguridad en cada frame
    if godmodeLoop then godmodeLoop:Disconnect() end
    godmodeLoop = RunService.Heartbeat:Connect(function()
        if not godmodeEnabled then return end
        local h = getHumanoid()
        if h then
            if h.MaxHealth ~= math.huge then h.MaxHealth = math.huge end
            if h.Health    ~= math.huge then h.Health    = math.huge end
        end
    end)
end

local function disableGodmode()
    -- Desconectamos loops
    if godmodeLoop  then godmodeLoop:Disconnect();  godmodeLoop  = nil end
    if healthConn   then healthConn:Disconnect();   healthConn   = nil end

    -- Quitamos ForceField
    local char = player.Character
    if char then
        local ff = char:FindFirstChildOfClass('ForceField')
        if ff then ff:Destroy() end
        local hum = char:FindFirstChildOfClass('Humanoid')
        if hum then
            hum.MaxHealth = 100
            hum.Health    = 100
        end
    end
    forceField = nil
end

-- Re-aplicar godmode si el personaje respawnea mientras está activo
player.CharacterAdded:Connect(function(char)
    char:WaitForChild('Humanoid', 5)
    if godmodeEnabled then
        task.wait(0.2) -- pequeña espera para que el char cargue
        enableGodmode()
    end
    if speedEnabled then
        task.wait(0.2)
        local hum = char:FindFirstChildOfClass('Humanoid')
        if hum then hum.WalkSpeed = SPEED_VALUE end
    end
end)

-- ============ SPEED LOGIC ============
local function enableSpeed()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass('Humanoid')
    if not hum then return end
    originalSpeed = hum.WalkSpeed
    hum.WalkSpeed = SPEED_VALUE
end

local function disableSpeed()
    local char = player.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass('Humanoid')
    if not hum then return end
    hum.WalkSpeed = originalSpeed or 16
end

-- ============ GUI ============
-- Destruir instancias anteriores si existen (evita duplicados al re-ejecutar)
if game.CoreGui:FindFirstChild('GigiHub') then
    game.CoreGui:FindFirstChild('GigiHub'):Destroy()
end

local ScreenGui = Instance.new('ScreenGui', game.CoreGui)
ScreenGui.Name          = 'GigiHub'
ScreenGui.ResetOnSpawn  = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- ---- Marco exterior (borde degradado) ----
local outerFrame = Instance.new('Frame', ScreenGui)
outerFrame.Size            = UDim2.new(0, 210, 0, 200)
outerFrame.Position        = UDim2.new(0.5, -105, 0.5, -100)
outerFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
outerFrame.BorderSizePixel  = 0
outerFrame.ClipsDescendants = true
outerFrame.Active           = true  -- permite dragging

local outerCorner = Instance.new('UICorner', outerFrame)
outerCorner.CornerRadius = UDim.new(0, 12)

-- Gradiente del borde
local gradient = Instance.new('UIGradient', outerFrame)
gradient.Color    = ColorSequence.new({
    ColorSequenceKeypoint.new(0,   PRIMARY_COLOR),
    ColorSequenceKeypoint.new(0.5, SECONDARY_COLOR),
    ColorSequenceKeypoint.new(1,   PRIMARY_COLOR),
})
gradient.Rotation = 45

-- ---- Marco interior (fondo oscuro) ----
local innerFrame = Instance.new('Frame', outerFrame)
innerFrame.Size             = UDim2.new(1, -4, 1, -4)
innerFrame.Position         = UDim2.new(0, 2, 0, 2)
innerFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 18)
innerFrame.BorderSizePixel  = 0
innerFrame.ZIndex           = 2

local innerCorner = Instance.new('UICorner', innerFrame)
innerCorner.CornerRadius = UDim.new(0, 10)

-- ---- Header ----
local header = Instance.new('Frame', innerFrame)
header.Size             = UDim2.new(1, 0, 0, 50)
header.BackgroundTransparency = 1
header.ZIndex           = 3

local titleLabel = Instance.new('TextLabel', header)
titleLabel.Size             = UDim2.new(1, 0, 0, 28)
titleLabel.Position         = UDim2.new(0, 0, 0, 6)
titleLabel.BackgroundTransparency = 1
titleLabel.Text             = 'GIGI HUB'
titleLabel.Font             = Enum.Font.GothamBold
titleLabel.TextSize         = 17
titleLabel.TextColor3       = Color3.new(1, 1, 1)
titleLabel.ZIndex           = 3

local subtitleLabel = Instance.new('TextLabel', header)
subtitleLabel.Size             = UDim2.new(1, 0, 0, 14)
subtitleLabel.Position         = UDim2.new(0, 0, 0, 32)
subtitleLabel.BackgroundTransparency = 1
subtitleLabel.Text             = 'Created by Gigi'
subtitleLabel.Font             = Enum.Font.GothamMedium
subtitleLabel.TextSize         = 10
subtitleLabel.TextColor3       = PRIMARY_COLOR
subtitleLabel.ZIndex           = 3

-- Separador decorativo
local separator = Instance.new('Frame', innerFrame)
separator.Size              = UDim2.new(0.85, 0, 0, 1)
separator.Position          = UDim2.new(0.075, 0, 0, 52)
separator.BackgroundColor3  = PRIMARY_COLOR
separator.BorderSizePixel   = 0
separator.ZIndex            = 3

-- ============ FUNCIÓN CREAR BOTÓN ============
local function createButton(parent, yPos, text)
    local btn = Instance.new('TextButton', parent)
    btn.Size              = UDim2.new(0.85, 0, 0, 38)
    btn.Position          = UDim2.new(0.075, 0, 0, yPos)
    btn.BackgroundColor3  = Color3.fromRGB(35, 35, 35)
    btn.Text              = text
    btn.Font              = Enum.Font.GothamBold
    btn.TextColor3        = Color3.new(1, 1, 1)
    btn.TextSize          = 13
    btn.AutoButtonColor   = false
    btn.ZIndex            = 4

    local corner = Instance.new('UICorner', btn)
    corner.CornerRadius = UDim.new(0, 8)

    local stroke = Instance.new('UIStroke', btn)
    stroke.Color          = PRIMARY_COLOR
    stroke.Thickness      = 1.5
    stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

    -- Hover effect
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(55, 55, 55)
        }):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.2), {
            BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        }):Play()
    end)

    return btn, stroke
end

-- ============ BOTÓN GODMODE ============
local godBtn, godStroke = createButton(innerFrame, 62, '🛡️  GODMODE: OFF')

godBtn.MouseButton1Click:Connect(function()
    -- Animación de click
    TweenService:Create(godBtn, TweenInfo.new(0.08), {Size = UDim2.new(0.78, 0, 0, 34)}):Play()
    task.wait(0.08)
    TweenService:Create(godBtn, TweenInfo.new(0.08), {Size = UDim2.new(0.85, 0, 0, 38)}):Play()

    godmodeEnabled = not godmodeEnabled

    if godmodeEnabled then
        enableGodmode()
        godBtn.Text          = '🛡️  GODMODE: ON'
        godBtn.TextColor3    = Color3.fromRGB(120, 255, 120)
        godStroke.Color      = Color3.fromRGB(80, 255, 80)
        TweenService:Create(godBtn, TweenInfo.new(0.3), {
            BackgroundColor3 = Color3.fromRGB(20, 50, 20)
        }):Play()
    else
        disableGodmode()
        godBtn.Text          = '🛡️  GODMODE: OFF'
        godBtn.TextColor3    = Color3.new(1, 1, 1)
        godStroke.Color      = PRIMARY_COLOR
        TweenService:Create(godBtn, TweenInfo.new(0.3), {
            BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        }):Play()
    end
end)

-- ============ BOTÓN SPEED ============
local speedBtn, speedStroke = createButton(innerFrame, 108, '⚡  SPEED BOOST: OFF')

speedBtn.MouseButton1Click:Connect(function()
    -- Animación de click
    TweenService:Create(speedBtn, TweenInfo.new(0.08), {Size = UDim2.new(0.78, 0, 0, 34)}):Play()
    task.wait(0.08)
    TweenService:Create(speedBtn, TweenInfo.new(0.08), {Size = UDim2.new(0.85, 0, 0, 38)}):Play()

    speedEnabled = not speedEnabled

    if speedEnabled then
        enableSpeed()
        speedBtn.Text       = '⚡  SPEED BOOST: ON'
        speedBtn.TextColor3 = Color3.fromRGB(255, 230, 50)
        speedStroke.Color   = Color3.fromRGB(255, 200, 0)
        TweenService:Create(speedBtn, TweenInfo.new(0.3), {
            BackgroundColor3 = Color3.fromRGB(50, 45, 5)
        }):Play()
    else
        disableSpeed()
        speedBtn.Text       = '⚡  SPEED BOOST: OFF'
        speedBtn.TextColor3 = Color3.new(1, 1, 1)
        speedStroke.Color   = PRIMARY_COLOR
        TweenService:Create(speedBtn, TweenInfo.new(0.3), {
            BackgroundColor3 = Color3.fromRGB(35, 35, 35)
        }):Play()
    end
end)

-- ============ BOTÓN CLOSE ============
local closeBtn = Instance.new('TextButton', innerFrame)
closeBtn.Size             = UDim2.new(0.85, 0, 0, 28)
closeBtn.Position         = UDim2.new(0.075, 0, 0, 158)
closeBtn.BackgroundColor3 = Color3.fromRGB(80, 15, 15)
closeBtn.Text             = 'CERRAR HUB'
closeBtn.Font             = Enum.Font.GothamMedium
closeBtn.TextColor3       = Color3.fromRGB(255, 100, 100)
closeBtn.TextSize         = 11
closeBtn.AutoButtonColor  = false
closeBtn.ZIndex           = 4

local closeCorner = Instance.new('UICorner', closeBtn)
closeCorner.CornerRadius = UDim.new(0, 6)

closeBtn.MouseButton1Click:Connect(function()
    -- Si se cierra, apagar todo limpiamente
    if godmodeEnabled then
        godmodeEnabled = false
        disableGodmode()
    end
    if speedEnabled then
        speedEnabled = false
        disableSpeed()
    end
    ScreenGui:Destroy()
end)

-- ============ ANIMACIÓN GRADIENTE (loop correcto) ============
task.spawn(function()
    while ScreenGui.Parent do
        for i = 1, 360 do
            if not ScreenGui.Parent then break end
            gradient.Rotation = i
            RunService.RenderStepped:Wait()
        end
    end
end)

-- ============ DRAGGING (mover la GUI) ============
local dragging    = false
local dragInput   = nil
local dragStart   = nil
local startPos    = nil

outerFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging  = true
        dragStart = input.Position
        startPos  = outerFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

outerFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        outerFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

-- ============ LISTO ============
print('[GigiHub] Script cargado correctamente. Godmode y Speed listos.')
