-- Esperar a que el juego cargue
if not game:IsLoaded() then
    game.Loaded:Wait()
end

-- Servicios
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local PlayerGui = player:WaitForChild("PlayerGui")

-- ===== Variables globales =====
if _G.FloorToggleActive == nil then _G.FloorToggleActive = false end
if _G.FloorGUIConnection == nil then _G.FloorGUIConnection = nil end
if _G.FloorPart == nil then _G.FloorPart = nil end
if _G.FloorHRP == nil then _G.FloorHRP = nil end
if _G.FloorGUI == nil then _G.FloorGUI = nil end

-- ===== Funciones =====
local function createFloor()
    if not _G.FloorPart then
        local part = Instance.new("Part")
        part.Size = Vector3.new(6,1,6)
        part.Anchored = true
        part.CanCollide = true
        part.Transparency = 0.5
        part.Color = Color3.fromRGB(100,100,255)
        part.Parent = Workspace
        _G.FloorPart = part
    end
end

local function removeFloor()
    if _G.FloorPart then
        _G.FloorPart:Destroy()
        _G.FloorPart = nil
    end
end

local function createGUI()
    if _G.FloorGUI then return end

    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "FloorButtonGUI"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = PlayerGui

    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0,150,0,50)
    button.Position = UDim2.new(0.5, -75, 0.5, -25)
    button.Text = "Desactivar Piso"
    button.BackgroundColor3 = Color3.fromRGB(0,170,255)
    button.TextColor3 = Color3.fromRGB(255,255,255)
    button.TextScaled = true
    button.Active = true
    button.Draggable = true
    button.Parent = screenGui

    button.MouseButton1Click:Connect(function()
        _G.FloorToggleActive = not _G.FloorToggleActive
        if _G.FloorToggleActive then
            createFloor()
            button.Text = "Desactivar Piso"
        else
            removeFloor()
            button.Text = "Activar Piso"
        end
    end)

    _G.FloorGUI = screenGui
end

local function destroyGUI()
    if _G.FloorGUI then
        _G.FloorGUI:Destroy()
        _G.FloorGUI = nil
    end
end

-- ===== TOGGLE GLOBAL POR EJECUCIÓN =====
-- Ejecutar el script de nuevo desactiva TODO
if _G.FloorToggleActive or _G.FloorGUI then
    _G.FloorToggleActive = false
    removeFloor()
    destroyGUI()
    print("❌ Piso desactivado y GUI destruida")
    return
end

-- ===== SI ESTABA DESACTIVADO → ACTIVAR =====
_G.FloorToggleActive = true
createGUI()
print("✅ Piso activado")

-- ===== Actualizar posición del piso =====
if not _G.FloorGUIConnection then
    _G.FloorGUIConnection = RunService.RenderStepped:Connect(function()
        if _G.FloorToggleActive and _G.FloorPart and _G.FloorHRP then
            _G.FloorPart.Position = Vector3.new(_G.FloorHRP.Position.X, _G.FloorHRP.Position.Y - 3, _G.FloorHRP.Position.Z)
        end
    end)
end

-- ===== Conectar CharacterAdded =====
local function onCharacterAdded(char)
    _G.FloorHRP = char:WaitForChild("HumanoidRootPart")
    if _G.FloorToggleActive then
        createFloor()
    else
        removeFloor()
    end
end

if player.Character then
    onCharacterAdded(player.Character)
end
player.CharacterAdded:Connect(onCharacterAdded)
