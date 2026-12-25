local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/xHeptc/Kavo-UI-Library/main/source.lua"))()
local Window = Library.CreateLib("Doors Xeno Hub - Outdoors Patch - by flosuper89", "DarkTheme")

-- --- TABS ---
local Main = Window:NewTab("Main")
local Visuals = Window:NewTab("Visuel")
local Outdoors = Window:NewTab("Outdoors") -- Nouvel onglet
local Exploit = Window:NewTab("Exploits")
local Danger = Window:NewTab("Danger")
local Debug = Window:NewTab("Debug")

local Section = Main:NewSection("Détection & Automatisme")
local VisSection = Visuals:NewSection("ESP & Highlights")
local OutSection = Outdoors:NewSection("Objets Extérieurs") -- Nouvelle catégorie
local ExSection = Exploit:NewSection("Actions Spéciales")
local DangerSection = Danger:NewSection("Cheats Risqués")
local DbSection = Debug:NewSection("Analyse")

-- ==========================================
--               ONGLET MAIN
-- ==========================================

Section:NewToggle("Entity ESP", "Alerte Rush, Ambush, Blitz (BackdoorRush)", function(state)
    _G.EntityDetect = state
    task.spawn(function()
        while _G.EntityDetect do
            local entityNames = {"RushMoving", "AmbushMoving", "A60", "A120", "BackdoorRush"}
            for _, name in pairs(entityNames) do
                local ent = workspace:FindFirstChild(name, true)
                if ent then
                    game:GetService("StarterGui"):SetCore("SendNotification", {
                        Title = "⚠️ ALERTE ENTITÉ",
                        Text = name .. " est en approche !",
                        Duration = 5
                    })
                    for _, v in pairs(workspace:GetDescendants()) do
                        if v.Name == "Wardrobe" and v:FindFirstChild("Main") then
                            if not v:FindFirstChild("Highlight") then
                                local hl = Instance.new("Highlight", v)
                                hl.FillColor = Color3.fromRGB(255, 0, 0)
                                task.delay(5, function() if hl then hl:Destroy() end end)
                            end
                        end
                    end
                end
            end
            task.wait(0.3)
        end
    end)
end)

Section:NewToggle("AutoScreech", "Regarde Screech automatiquement", function(state)
    _G.AutoScreech = state
    task.spawn(function()
        while _G.AutoScreech do
            local camera = workspace.CurrentCamera
            local screech = camera:FindFirstChild("Screech") or workspace:FindFirstChild("Screech")
            if screech then
                local target = screech:FindFirstChild("BoxHandleAdornment") or screech:FindFirstChild("Root")
                if target then
                    camera.CFrame = CFrame.new(camera.CFrame.Position, target.WorldPosition or target.Position)
                end
            end
            task.wait()
        end
    end)
end)

-- ==========================================
--              ONGLET VISUELS
-- ==========================================

VisSection:NewToggle("Fullbright Permanent", "Force la lumière (Boucle 1s)", function(state)
    _G.FullBrightLoop = state
    task.spawn(function()
        while _G.FullBrightLoop do
            game:GetService("Lighting").Brightness = 2
            game:GetService("Lighting").Ambient = Color3.fromRGB(255, 255, 255)
            game:GetService("Lighting").OutdoorAmbient = Color3.fromRGB(255, 255, 255)
            game:GetService("Lighting").GlobalShadows = false
            task.wait(1)
        end
    end)
end)

VisSection:NewToggle("Figure ESP", "Affiche FigureRig (Chemin précis)", function(state)
    _G.FigureESP = state
    task.spawn(function()
        while _G.FigureESP do
            local rooms = workspace:FindFirstChild("CurrentRooms")
            if rooms then
                for _, room in pairs(rooms:GetChildren()) do
                    local figure = room:FindFirstChild("FigureRig")
                    if figure then
                        if not figure:FindFirstChild("Highlight") then
                            local hl = Instance.new("Highlight", figure)
                            hl.FillColor = Color3.fromRGB(255, 100, 0)
                            hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                        end
                    end
                end
            end
            task.wait(1)
        end
    end)
end)

VisSection:NewToggle("Antijoke", "Fausses portes en rouge", function(state)
    _G.AntiJoke = state
    task.spawn(function()
        while _G.AntiJoke do
            for _, room in pairs(workspace.CurrentRooms:GetChildren()) do
                for _, v in pairs(room:GetDescendants()) do
                    if (v.Name == "DoorFake" or v.Parent.Name == "DupeRoom") then
                        if not v:FindFirstChild("Highlight") then
                            local hl = Instance.new("Highlight", v)
                            hl.FillColor = Color3.fromRGB(255, 0, 0)
                        end
                    end
                end
            end
            task.wait(2)
        end
    end)
end)

VisSection:NewButton("Key Finder", "Highlight Clé (15s)", function()
    for _, v in pairs(workspace:GetDescendants()) do
        if v.Name == "KeyObtain" or v.Name == "LockerKey" then
            local hl = Instance.new("Highlight", v)
            hl.FillColor = Color3.fromRGB(255, 255, 0)
            task.delay(15, function() if hl then hl:Destroy() end end)
        end
    end
end)

VisSection:NewButton("Fuse ESP", "Highlight Fusibles (30s)", function()
    for _, v in pairs(workspace:GetDescendants()) do
        if v.Name == "fuseObtain" then
            local hl = Instance.new("Highlight", v)
            hl.FillColor = Color3.fromRGB(0, 255, 255)
            task.delay(30, function() if hl then hl:Destroy() end end)
        end
    end
end)

-- ==========================================
--              ONGLET OUTDOORS
-- ==========================================

OutSection:NewToggle("Petal ESP", "Affiche LotusPetalPickup & LotusHolder", function(state)
    _G.PetalESP = state
    task.spawn(function()
        while _G.PetalESP do
            for _, v in pairs(workspace:GetDescendants()) do
                if v.Name == "LotusPetalPickup" or v.Name == "LotusHolder" then
                    if not v:FindFirstChild("Highlight") then
                        local hl = Instance.new("Highlight", v)
                        hl.FillColor = Color3.fromRGB(255, 100, 255) -- Rose
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    end
                end
            end
            task.wait(2)
        end
    end)
end)

OutSection:NewToggle("Mandrake ESP", "Affiche les Mandrakes", function(state)
    _G.MandrakeESP = state
    task.spawn(function()
        while _G.MandrakeESP do
            for _, v in pairs(workspace:GetDescendants()) do
                if v.Name == "Mandrakes" then
                    if not v:FindFirstChild("Highlight") then
                        local hl = Instance.new("Highlight", v)
                        hl.FillColor = Color3.fromRGB(0, 255, 0) -- Vert
                        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                    end
                end
            end
            task.wait(2)
        end
    end)
end)

-- ==========================================
--              ONGLET EXPLOITS
-- ==========================================

ExSection:NewButton("Create Glitch Fragment", "TP Vide x6 (18s intervalle)", function()
    local char = game.Players.LocalPlayer.Character
    local root = char.HumanoidRootPart
    for i = 1, 6 do
        root.CFrame = root.CFrame * CFrame.new(0, -1000, 0)
        task.wait(18)
    end
    local rooms = workspace.CurrentRooms:GetChildren()
    local latestDoor = rooms[#rooms]:FindFirstChild("Door")
    if latestDoor then
        root.CFrame = latestDoor.ClientInteraction.CFrame
        task.wait(0.5)
        fireclickdetector(latestDoor.ClientInteraction.ClickDetector)
    end
end)

-- ==========================================
--               ONGLET DANGER
-- ==========================================

DangerSection:NewSlider("Speedhack", "Vitesse (0 à 50x)", 50, 0, function(s)
    local char = game.Players.LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = 16 * s
    end
end)

local AdminPanelCreated = false
local AdminFrame = nil

DangerSection:NewToggle("FakeAdminPanel", "GUI Admin (Requêtes Serveur)", function(state)
    if state then
        if not AdminPanelCreated then
            AdminPanelCreated = true
            local screenGui = Instance.new("ScreenGui", game.CoreGui)
            AdminFrame = Instance.new("Frame", screenGui)
            AdminFrame.Size = UDim2.new(0, 200, 0, 200)
            AdminFrame.Position = UDim2.new(0.5, -100, 0.5, -100)
            AdminFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
            AdminFrame.Active = true
            AdminFrame.Draggable = true
            
            local t = Instance.new("TextLabel", AdminFrame)
            t.Text = "DOORS ADMIN"
            t.Size = UDim2.new(1, 0, 0, 30)
            t.BackgroundColor3 = Color3.fromRGB(150, 0, 0)
            t.TextColor3 = Color3.new(1,1,1)

            local b1 = Instance.new("TextButton", AdminFrame)
            b1.Text = "Kick All"
            b1.Size = UDim2.new(0.8, 0, 0, 30)
            b1.Position = UDim2.new(0.1, 0, 0.25, 0)
            b1.MouseButton1Click:Connect(function()
                game:GetService("ReplicatedStorage").EntityInfo.RemoteEvent:FireServer("Kick", "All")
            end)

            local b2 = Instance.new("TextButton", AdminFrame)
            b2.Text = "Server Lag"
            b2.Size = UDim2.new(0.8, 0, 0, 30)
            b2.Position = UDim2.new(0.1, 0, 0.5, 0)
            b2.MouseButton1Click:Connect(function()
                while task.wait() do game:GetService("ReplicatedStorage").EntityInfo.RemoteEvent:FireServer() end
            end)
        else
            AdminFrame.Visible = true
        end
    else
        if AdminFrame then AdminFrame.Visible = false end
    end
end)

-- ==========================================
--              ONGLET DEBUG
-- ==========================================

DbSection:NewButton("Scan Workspace (F9)", "Affiche tout", function()
    print("--- SCAN ---")
    for _, v in pairs(workspace:GetChildren()) do print(v.Name) end
end)
