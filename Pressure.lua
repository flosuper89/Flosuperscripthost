-- [[ Scriptor Gem - Pressure Premium Script V6 ]] --

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")

-- Dossier et stockage pour Xeno
local FOLDER_NAME = "ScriptorGem_Data"
pcall(function()
    if makefolder then makefolder(FOLDER_NAME) end
end)

-- Configuration initiale
local Flags = {
    Fly = false, Noclip = false, Speedhack = false,
    RusherESP = false, DupeESP = false, KeyCardDetector = false,
    ItemDetector = false, NextDoorPath = false, Fullbright = false
}

local Binds = {
    Fly = "Aucune", Noclip = "Aucune", Speedhack = "Aucune",
    RusherESP = "Aucune", DupeESP = "Aucune", KeyCardDetector = "Aucune",
    ItemDetector = "Aucune", NextDoorPath = "Aucune", Fullbright = "Aucune"
}

local Variables = {
    FlySpeed = 60,
    WalkSpeedValue = 50,
    CachedNextDoor = nil,
    OriginalLighting = {
        Ambient = Lighting.Ambient,
        OutdoorAmbient = Lighting.OutdoorAmbient,
        Brightness = Lighting.Brightness
    }
}

-- [[ INTERFACE GRAPHIQUE (UI) ]] --
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ScriptorGem_Pressure_V6"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 550, 0, 350)
MainFrame.Position = UDim2.new(0.3, 0, 0.2, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

-- Bouton de Fermeture Globale "X"
local CloseButton = Instance.new("TextButton")
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -35, 0, 5)
CloseButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
CloseButton.Text = "X"
CloseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseButton.Font = Enum.Font.SourceSansBold
CloseButton.TextSize = 18
CloseButton.Parent = MainFrame
Instance.new("UICorner", CloseButton).CornerRadius = UDim.new(0, 6)

-- Barre Latérale
local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 130, 1, 0)
Sidebar.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainFrame
Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 10)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Text = "Scriptor Gem"
Title.TextColor3 = Color3.fromRGB(0, 255, 150)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 20
Title.BackgroundTransparency = 1
Title.Parent = Sidebar

local PageContainer = Instance.new("Frame")
PageContainer.Position = UDim2.new(0, 140, 0, 40)
PageContainer.Size = UDim2.new(1, -150, 1, -50)
PageContainer.BackgroundTransparency = 1
PageContainer.Parent = MainFrame

local Pages = {}
local Toggles = {} 
local KeybindButtons = {}
local Categories = {"Main", "ESP", "Misc", "KeyBinds"}

for i, cat in ipairs(Categories) do
    local TabButton = Instance.new("TextButton")
    TabButton.Size = UDim2.new(0.9, 0, 0, 35)
    TabButton.Position = UDim2.new(0.05, 0, 0, 40 + (i-1) * 40)
    TabButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TabButton.BackgroundTransparency = 0.95
    TabButton.Text = cat
    TabButton.TextColor3 = Color3.fromRGB(200, 200, 200)
    TabButton.Font = Enum.Font.SourceSans
    TabButton.TextSize = 16
    TabButton.Parent = Sidebar
    Instance.new("UICorner", TabButton).CornerRadius = UDim.new(0, 6)

    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, 0, 1, 0)
    Page.BackgroundTransparency = 1
    Page.Visible = (i == 1)
    Page.CanvasSize = UDim2.new(0, 0, 1.5, 0)
    Page.ScrollBarThickness = 4
    Page.Parent = PageContainer
    Pages[cat] = Page

    TabButton.MouseButton1Click:Connect(function()
        for _, p in pairs(Pages) do p.Visible = false end
        Page.Visible = true
    end)
end

-- Création des Toggles corrigée (Zéro activation fantôme)
local function CreateToggle(category, text, flagName, callback)
    local page = Pages[category]
    local layout = page:FindFirstChild("UIListLayout") or Instance.new("UIListLayout", page)
    layout.Padding = UDim.new(0, 8)
    
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0.95, 0, 0, 40)
    Frame.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    Frame.Parent = page
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 6)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.7, 0, 1, 0)
    Label.Position = UDim2.new(0.03, 0, 0, 0)
    Label.Text = text
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.SourceSans
    Label.TextSize = 16
    Label.BackgroundTransparency = 1
    Label.Parent = Frame

    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(0, 70, 0, 26)
    Button.Position = UDim2.new(0.78, 0, 0.17, 0)
    Button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    Button.Text = "OFF"
    Button.TextColor3 = Color3.fromRGB(255, 255, 255)
    Button.Font = Enum.Font.SourceSansBold
    Button.TextSize = 14
    Button.Parent = Frame
    Instance.new("UICorner", Button).CornerRadius = UDim.new(0, 4)

    local function updateVisuals()
        if Flags[flagName] then
            Button.Text = "ON"
            Button.BackgroundColor3 = Color3.fromRGB(50, 200, 50)
        else
            Button.Text = "OFF"
            Button.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
        end
    end

    local function setExecution(state)
        Flags[flagName] = state
        updateVisuals()
        pcall(callback, state)
    end

    Button.MouseButton1Click:Connect(function()
        setExecution(not Flags[flagName])
    end)

    Toggles[flagName] = setExecution
    return setExecution
end

-- Création des emplacements Keybinds
local function CreateKeyBindSlot(text, flagName, toggleFunc)
    local page = Pages["KeyBinds"]
    local layout = page:FindFirstChild("UIListLayout") or Instance.new("UIListLayout", page)
    
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0.95, 0, 0, 40)
    Frame.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
    Frame.Parent = page
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 6)

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(0.6, 0, 1, 0)
    Label.Position = UDim2.new(0.03, 0, 0, 0)
    Label.Text = "Bind " .. text
    Label.TextColor3 = Color3.fromRGB(255, 255, 255)
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Font = Enum.Font.SourceSans
    Label.TextSize = 16
    Label.BackgroundTransparency = 1
    Label.Parent = Frame

    local BindButton = Instance.new("TextButton")
    BindButton.Size = UDim2.new(0, 90, 0, 26)
    BindButton.Position = UDim2.new(0.73, 0, 0.17, 0)
    BindButton.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    BindButton.Text = "Aucune"
    BindButton.TextColor3 = Color3.fromRGB(0, 255, 150)
    BindButton.Font = Enum.Font.SourceSans
    BindButton.TextSize = 14
    BindButton.Parent = Frame
    Instance.new("UICorner", BindButton).CornerRadius = UDim.new(0, 4)

    local listening = false
    BindButton.MouseButton1Click:Connect(function()
        listening = true
        BindButton.Text = "..."
    end)

    UserInputService.InputBegan:Connect(function(input, processed)
        if processed then return end
        if listening and input.UserInputType == Enum.UserInputType.Keyboard then
            Binds[flagName] = input.KeyCode.Name
            BindButton.Text = input.KeyCode.Name
            listening = false
        elseif input.UserInputType == Enum.UserInputType.Keyboard and Binds[flagName] == input.KeyCode.Name then
            toggleFunc(not Flags[flagName])
        end
    end)

    KeybindButtons[flagName] = BindButton
end

-- [[ INTERFACE DES BOOKMARKS ]] --
local BookmarkFrame = Instance.new("Frame")
BookmarkFrame.Size = UDim2.new(0, 250, 0, 300)
BookmarkFrame.Position = UDim2.new(0.5, -125, 0.5, -150)
BookmarkFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
BookmarkFrame.BorderSizePixel = 0
BookmarkFrame.Active = true
BookmarkFrame.Draggable = true
BookmarkFrame.Visible = false
BookmarkFrame.Parent = ScreenGui
Instance.new("UICorner", BookmarkFrame).CornerRadius = UDim.new(0, 8)

local BM_Close = Instance.new("TextButton")
BM_Close.Size = UDim2.new(0, 25, 0, 25)
BM_Close.Position = UDim2.new(1, -28, 0, 3)
BM_Close.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
BM_Close.Text = "X"
BM_Close.TextColor3 = Color3.fromRGB(255, 255, 255)
BM_Close.Font = Enum.Font.SourceSansBold
BM_Close.TextSize = 14
BM_Close.Parent = BookmarkFrame
Instance.new("UICorner", BM_Close).CornerRadius = UDim.new(0, 4)

BM_Close.MouseButton1Click:Connect(function() BookmarkFrame.Visible = false end)

local BM_Title = Instance.new("TextLabel")
BM_Title.Size = UDim2.new(1, -30, 0, 30)
BM_Title.Text = "Gestion des Bookmarks"
BM_Title.TextColor3 = Color3.fromRGB(255, 255, 255)
BM_Title.Font = Enum.Font.SourceSansBold
BM_Title.TextSize = 14
BM_Title.BackgroundTransparency = 1
BM_Title.Parent = BookmarkFrame

local BM_Input = Instance.new("TextBox")
BM_Input.Size = UDim2.new(0.9, 0, 0, 30)
BM_Input.Position = UDim2.new(0.05, 0, 0, 35)
BM_Input.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
BM_Input.PlaceholderText = "Nom du Bookmark..."
BM_Input.Text = ""
BM_Input.TextColor3 = Color3.fromRGB(255, 255, 255)
BM_Input.Font = Enum.Font.SourceSans
BM_Input.TextSize = 14
BM_Input.Parent = BookmarkFrame
Instance.new("UICorner", BM_Input).CornerRadius = UDim.new(0, 4)

local BM_AddBtn = Instance.new("TextButton")
BM_AddBtn.Size = UDim2.new(0.9, 0, 0, 30)
BM_AddBtn.Position = UDim2.new(0.05, 0, 0, 70)
BM_AddBtn.BackgroundColor3 = Color3.fromRGB(0, 180, 100)
BM_AddBtn.Text = "Add Bookmark (Save)"
BM_AddBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
BM_AddBtn.Font = Enum.Font.SourceSansBold
BM_AddBtn.TextSize = 14
BM_AddBtn.Parent = BookmarkFrame
Instance.new("UICorner", BM_AddBtn).CornerRadius = UDim.new(0, 4)

local BM_Scroll = Instance.new("ScrollingFrame")
BM_Scroll.Size = UDim2.new(0.9, 0, 0, 180)
BM_Scroll.Position = UDim2.new(0.05, 0, 0, 110)
BM_Scroll.BackgroundTransparency = 1
BM_Scroll.CanvasSize = UDim2.new(0, 0, 3, 0)
BM_Scroll.ScrollBarThickness = 4
BM_Scroll.Parent = BookmarkFrame
local BM_Layout = Instance.new("UIListLayout", BM_Scroll)
BM_Layout.Padding = UDim.new(0, 5)

-- Logique des Fichiers (writefile / readfile)
local function RefreshBookmarks()
    for _, child in pairs(BM_Scroll:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    if not listfiles then return end
    
    pcall(function()
        local files = listfiles(FOLDER_NAME)
        for _, file in pairs(files) do
            local fileName = file:match("([^/\\]+)$"):gsub("%.json$", "")
            
            local Row = Instance.new("Frame")
            Row.Size = UDim2.new(1, 0, 0, 30)
            Row.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
            Row.Parent = BM_Scroll
            Instance.new("UICorner", Row).CornerRadius = UDim.new(0, 4)

            local NameLbl = Instance.new("TextLabel")
            NameLbl.Size = UDim2.new(0.6, 0, 1, 0)
            NameLbl.Position = UDim2.new(0.05, 0, 0, 0)
            NameLbl.Text = fileName
            NameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
            NameLbl.TextXAlignment = Enum.TextXAlignment.Left
            NameLbl.BackgroundTransparency = 1
            NameLbl.Parent = Row

            local LoadBtn = Instance.new("TextButton")
            LoadBtn.Size = UDim2.new(0, 60, 0, 22)
            LoadBtn.Position = UDim2.new(0.65, 0, 0.12, 0)
            LoadBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 200)
            LoadBtn.Text = "Load"
            LoadBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
            LoadBtn.Font = Enum.Font.SourceSansBold
            LoadBtn.Parent = Row
            Instance.new("UICorner", LoadBtn).CornerRadius = UDim.new(0, 4)

            LoadBtn.MouseButton1Click:Connect(function()
                pcall(function()
                    local data = HttpService:JSONDecode(readfile(file))
                    for fName, state in pairs(data.Flags) do
                        if Toggles[fName] then Toggles[fName](state) end
                    end
                    for fName, bName in pairs(data.Binds) do
                        Binds[fName] = bName
                        if KeybindButtons[fName] then KeybindButtons[fName].Text = bName end
                    end
                end)
            end)
        end
    end)
end

BM_AddBtn.MouseButton1Click:Connect(function()
    local name = BM_Input.Text:gsub("%s+", "")
    if name ~= "" and writefile then
        local data = { Flags = Flags, Binds = Binds }
        writefile(FOLDER_NAME .. "/" .. name .. ".json", HttpService:JSONEncode(data))
        BM_Input.Text = ""
        RefreshBookmarks()
    end
end)

-- [[ LOGIQUE DES TRATEMENTS (ANTI-LAG & ANTI-CRASH) ]] --

-- 1. Fly
local function HandleFly(state)
    local character = LocalPlayer.Character
    if not character then return end
    local hrp = character:FindFirstChild("HumanoidRootPart")
    local humanoid = character:FindFirstChild("Humanoid")
    local camera = Workspace.CurrentCamera

    if not state then
        if hrp then
            local bv = hrp:FindFirstChild("FlyBV")
            local bg = hrp:FindFirstChild("FlyBG")
            if bv then bv:Destroy() end
            if bg then bg:Destroy() end
        end
        if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.GettingUp) end
        return
    end

    if hrp and humanoid then
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Name = "FlyBV"
        bodyVelocity.maxForce = Vector3.new(1e9, 1e9, 1e9)
        bodyVelocity.velocity = Vector3.new(0, 0, 0)
        bodyVelocity.Parent = hrp

        local bodyGyro = Instance.new("BodyGyro")
        bodyGyro.Name = "FlyBG"
        bodyGyro.maxTorque = Vector3.new(1e9, 1e9, 1e9)
        bodyGyro.Parent = hrp

        humanoid:ChangeState(Enum.HumanoidStateType.Physics)

        task.spawn(function()
            while Flags.Fly and character and hrp and hrp.Parent and bodyVelocity.Parent do
                RunService.RenderStepped:Wait()
                local direction = Vector3.new(0, 0, 0)

                if UserInputService:IsKeyDown(Enum.KeyCode.W) or UserInputService:IsKeyDown(Enum.KeyCode.Z) then direction = direction + camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then direction = direction - camera.CFrame.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) or UserInputService:IsKeyDown(Enum.KeyCode.Q) then direction = direction - camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then direction = direction + camera.CFrame.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then direction = direction + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then direction = direction - Vector3.new(0, 1, 0) end

                bodyVelocity.velocity = direction.Magnitude > 0 and (direction.Unit * Variables.FlySpeed) or Vector3.new(0, 0, 0)
                bodyGyro.cframe = camera.CFrame
            end
        end)
    end
end

-- 2. Noclip
RunService.Stepped:Connect(function()
    if Flags.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetChildren()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

-- 3. Speedhack
RunService.RenderStepped:Connect(function()
    if Flags.Speedhack and LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.WalkSpeed = Variables.WalkSpeedValue end
    end
end)

-- [[ ESP & HIGHLIGHT GENERATOR ]] --
local function ApplyHighlight(instance, color, flagKey)
    if not instance or not instance.Parent or instance:FindFirstChildOfClass("Highlight") then return end
    local hl = Instance.new("Highlight")
    hl.FillColor = color
    hl.OutlineColor = Color3.fromRGB(255, 255, 255)
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.Adornee = instance
    hl.Parent = instance

    task.spawn(function()
        while instance and instance.Parent and Flags[flagKey] do task.wait(1) end
        hl:Destroy()
    end)
end

local function SecureScanObjects()
    if not (Flags.RusherESP or Flags.DupeESP or Flags.KeyCardDetector or Flags.ItemDetector) then return end
    local objects = Workspace:GetDescendants()
    for i = 1, #objects do
        if i % 40 == 0 then task.wait() end -- Étalement CPU anti-freeze
        local descendant = objects[i]
        if descendant and descendant.Parent then
            local name = descendant.Name
            if Flags.RusherESP and (name == "Angler" or name == "Pinkie" or name == "Pandemonium") then
                ApplyHighlight(descendant, Color3.fromRGB(255, 0, 0), "RusherESP")
            elseif Flags.KeyCardDetector and name == "NormalKeyCard" then
                ApplyHighlight(descendant, Color3.fromRGB(0, 200, 255), "KeyCardDetector")
            elseif Flags.ItemDetector and (descendant:IsA("Tool") or name:lower():find("battery") or name:lower():find("flashlight")) then
                ApplyHighlight(descendant, Color3.fromRGB(255, 255, 0), "ItemDetector")
            elseif Flags.DupeESP and name:lower():find("door") and descendant:GetAttribute("IsFake") == true then 
                ApplyHighlight(descendant, Color3.fromRGB(255, 100, 0), "DupeESP")
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(3)
        pcall(SecureScanObjects)
    end
end)

-- [[ FIL DIRECTEUR (NEXT DOOR PATH) ]] --
local PathLine = Instance.new("LineHandleAdornment")
PathLine.Length = 0
PathLine.Thickness = 3
PathLine.Color3 = Color3.fromRGB(255, 0, 0)
PathLine.AlwaysOnTop = true
PathLine.Parent = CoreGui

task.spawn(function()
    while true do
        task.wait(1)
        if Flags.NextDoorPath then
            local foundDoor = nil
            pcall(function()
                for _, room in pairs(Workspace:GetChildren()) do
                    local entrances = room:FindFirstChild("Entrances")
                    local normalDoor = entrances and entrances:FindFirstChild("NormalDoor")
                    if normalDoor and not normalDoor:GetAttribute("Opened") then
                        foundDoor = normalDoor
                        break
                    end
                end
            end)
            Variables.CachedNextDoor = foundDoor
        else
            Variables.CachedNextDoor = nil
        end
    end
end)

RunService.RenderStepped:Connect(function()
    if Flags.NextDoorPath and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and Variables.CachedNextDoor and Variables.CachedNextDoor.Parent then
        local targetDoor = Variables.CachedNextDoor
        local pPart = targetDoor:IsA("Model") and targetDoor.PrimaryPart or targetDoor:FindFirstChildOfClass("BasePart")
        if pPart and pPart.Parent then
            PathLine.Adornee = LocalPlayer.Character.HumanoidRootPart
            PathLine.Target = pPart
            PathLine.Visible = true
            return
        end
    end
    PathLine.Visible = false
end)

-- Fullbright
local function ResetLighting()
    Lighting.Ambient = Variables.OriginalLighting.Ambient
    Lighting.OutdoorAmbient = Variables.OriginalLighting.OutdoorAmbient
    Lighting.Brightness = Variables.OriginalLighting.Brightness
end

RunService.RenderStepped:Connect(function()
    if Flags.Fullbright then
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 3
    end
end)

-- [[ INITIALISATION DES BOUTONS ]] --

local toggleFly = CreateToggle("Main", "Activer le Vol (Fly)", "Fly", function(state) HandleFly(state) end)
local toggleNoclip = CreateToggle("Main", "Passe-Muraille (Noclip)", "Noclip", function() end)
local toggleSpeed = CreateToggle("Main", "Super Vitesse (Speed)", "Speedhack", function() end)

local toggleRusher = CreateToggle("ESP", "Détecteur Monstres (Rusher)", "RusherESP", function(s) if s then pcall(SecureScanObjects) end end)
local toggleDupe = CreateToggle("ESP", "Fausse Portes (Dupe)", "DupeESP", function(s) if s then pcall(SecureScanObjects) end end)

local toggleKey = CreateToggle("Misc", "Trouver Keycards", "KeyCardDetector", function(s) if s then pcall(SecureScanObjects) end end)
local toggleItem = CreateToggle("Misc", "Trouver Objets/Items", "ItemDetector", function(s) if s then pcall(SecureScanObjects) end end)
local togglePath = CreateToggle("Misc", "Ligne Prochaine Porte", "NextDoorPath", function() end)
local toggleBright = CreateToggle("Misc", "Plein Phare (Fullbright)", "Fullbright", function(state) if not state then ResetLighting() end end)

-- Bouton Spécifique Bookmarks dans Misc
local pageMisc = Pages["Misc"]
local BM_MenuBtn = Instance.new("TextButton")
BM_MenuBtn.Size = UDim2.new(0.95, 0, 0, 40)
BM_MenuBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
BM_MenuBtn.Text = "Bookmarks Menu"
BM_MenuBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
BM_MenuBtn.Font = Enum.Font.SourceSansBold
BM_MenuBtn.TextSize = 16
BM_MenuBtn.Parent = pageMisc
Instance.new("UICorner", BM_MenuBtn).CornerRadius = UDim.new(0, 6)

BM_MenuBtn.MouseButton1Click:Connect(function()
    BookmarkFrame.Visible = not BookmarkFrame.Visible
    if BookmarkFrame.Visible then RefreshBookmarks() end
end)

-- Setup des Keybinds
CreateKeyBindSlot("Fly", "Fly", toggleFly)
CreateKeyBindSlot("Noclip", "Noclip", toggleNoclip)
CreateKeyBindSlot("Speed", "Speedhack", toggleSpeed)
CreateKeyBindSlot("Rusher", "RusherESP", toggleRusher)
CreateKeyBindSlot("Dupe", "DupeESP", toggleDupe)
CreateKeyBindSlot("KeyCard", "KeyCardDetector", toggleKey)
CreateKeyBindSlot("Item", "ItemDetector", toggleItem)
CreateKeyBindSlot("Path", "NextDoorPath", togglePath)
CreateKeyBindSlot("Fullbright", "Fullbright", toggleBright)

-- Fermeture totale (Bouton X)
CloseButton.MouseButton1Click:Connect(function()
    for flagName, toggleFunc in pairs(Toggles) do toggleFunc(false) end
    ResetLighting()
    PathLine:Destroy()
    ScreenGui:Destroy()
end)

LocalPlayer.CharacterAdded:Connect(function()
    if Flags.Fly then toggleFly(false) end
    ResetLighting()
end)
