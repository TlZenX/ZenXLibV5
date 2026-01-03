-- 🌊 Library Luau - Ultimate Automation Script
-- Optimized & Shortened Version

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualInput = game:GetService("VirtualInput")
local RepStorage = game:GetService("ReplicatedStorage")
local WS = game:GetService("Workspace")
local plr = Players.LocalPlayer

-- UI Library (Simple Custom)
local Library = {}
function Library:CreateWindow(name)
    local UI = {Tabs = {}}
    local Main = Instance.new("ScreenGui")
    Main.Name = "NightXZenUi"
    Main.Parent = game.CoreGui
    
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(0, 500, 0, 400)
    Frame.Position = UDim2.new(0.5, -250, 0.5, -200)
    Frame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    Frame.Parent = Main
    
    -- Tabs
    local TabButtons = Instance.new("Frame", Frame)
    TabButtons.Size = UDim2.new(1, 0, 0, 30)
    
    function UI:CreateTab(title)
        local Tab = {Elements = {}}
        local TabFrame = Instance.new("ScrollingFrame", Frame)
        TabFrame.Size = UDim2.new(1, -10, 1, -40)
        TabFrame.Position = UDim2.new(0, 5, 0, 35)
        TabFrame.Visible = false
        
        function Tab:Toggle(name, callback)
            local Toggle = {Value = false}
            local Button = Instance.new("TextButton", TabFrame)
            Button.Text = name
            Button.Size = UDim2.new(1, -10, 0, 25)
            Button.Position = UDim2.new(0, 5, 0, #Tab.Elements * 30)
            Button.MouseButton1Click:Connect(function()
                Toggle.Value = not Toggle.Value
                Button.BackgroundColor3 = Toggle.Value and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(170, 0, 0)
                pcall(callback, Toggle.Value)
            end)
            table.insert(Tab.Elements, Toggle)
            return Toggle
        end
        
        function Tab:Dropdown(name, options, callback)
            local Drop = {Value = options[1]}
            local Button = Instance.new("TextButton", TabFrame)
            Button.Text = name..": "..Drop.Value
            Button.Size = UDim2.new(1, -10, 0, 25)
            Button.Position = UDim2.new(0, 5, 0, #Tab.Elements * 30)
            
            local OptionsFrame = Instance.new("Frame", Button)
            OptionsFrame.Size = UDim2.new(1, 0, 0, 0)
            OptionsFrame.Position = UDim2.new(0, 0, 1, 0)
            OptionsFrame.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
            OptionsFrame.Visible = false
            
            for i, opt in pairs(options) do
                local OptBtn = Instance.new("TextButton", OptionsFrame)
                OptBtn.Text = opt
                OptBtn.Size = UDim2.new(1, 0, 0, 25)
                OptBtn.Position = UDim2.new(0, 0, 0, (i-1)*25)
                OptBtn.MouseButton1Click:Connect(function()
                    Drop.Value = opt
                    Button.Text = name..": "..opt
                    OptionsFrame.Visible = false
                    pcall(callback, opt)
                end)
            end
            
            Button.MouseButton1Click:Connect(function()
                OptionsFrame.Visible = not OptionsFrame.Visible
                OptionsFrame.Size = UDim2.new(1, 0, 0, #options * 25)
            end)
            
            table.insert(Tab.Elements, Drop)
            return Drop
        end
        
        function Tab:Slider(name, min, max, callback)
            local Slider = {Value = min}
            local Frame = Instance.new("Frame", TabFrame)
            Frame.Size = UDim2.new(1, -10, 0, 25)
            Frame.Position = UDim2.new(0, 5, 0, #Tab.Elements * 30)
            
            local Text = Instance.new("TextLabel", Frame)
            Text.Text = name..": "..min
            Text.Size = UDim2.new(1, 0, 1, 0)
            
            local Value = Instance.new("TextBox", Frame)
            Value.Size = UDim2.new(0, 50, 1, 0)
            Value.Position = UDim2.new(1, -50, 0, 0)
            Value.Text = tostring(min)
            
            local Bar = Instance.new("Frame", Frame)
            Bar.Size = UDim2.new(0, 200, 0, 5)
            Bar.Position = UDim2.new(0, 150, 0.5, -2.5)
            Bar.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
            
            local Fill = Instance.new("Frame", Bar)
            Fill.Size = UDim2.new(0, 100, 1, 0)
            Fill.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
            
            Value.FocusLost:Connect(function()
                local num = tonumber(Value.Text) or min
                if num > max then num = max end
                if num < min then num = min end
                Slider.Value = num
                Value.Text = tostring(num)
                Fill.Size = UDim2.new((num-min)/(max-min), 0, 1, 0)
                Text.Text = name..": "..num
                pcall(callback, num)
            end)
            
            table.insert(Tab.Elements, Slider)
            return Slider
        end
        
        function Tab:Button(name, callback)
            local Button = Instance.new("TextButton", TabFrame)
            Button.Text = name
            Button.Size = UDim2.new(1, -10, 0, 25)
            Button.Position = UDim2.new(0, 5, 0, #Tab.Elements * 30)
            Button.MouseButton1Click:Connect(function() pcall(callback) end)
            table.insert(Tab.Elements, Button)
        end
        
        table.insert(UI.Tabs, Tab)
        return Tab
    end
    
    return UI
end

-- Main Script Functions
local function GetClosestNPC()
    local closest, dist = nil, math.huge
    for _, npc in pairs(WS.NPCs:GetChildren()) do
        if npc:FindFirstChild("HumanoidRootPart") then
            local d = (plr.Character.HumanoidRootPart.Position - npc.HumanoidRootPart.Position).Magnitude
            if d < dist then closest, dist = npc, d end
        end
    end
    return closest
end

local function TweenTo(position)
    local char = plr.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        local tween = TweenService:Create(char.HumanoidRootPart, TweenInfo.new(0.5), {CFrame = CFrame.new(position)})
        tween:Play()
    end
end

local function AttackNPC(npc)
    if npc and npc:FindFirstChild("HumanoidRootPart") then
        TweenTo(npc.HumanoidRootPart.Position)
        wait(0.2)
        -- Attack logic here
    end
end

-- Create UI
local Window = Library:CreateWindow("Library Luau 🏝️")

-- 🏠 MAIN TAB
local Main = Window:CreateTab("🏠 Main")
Main:Toggle("Auto Farm", function(v) while v do AttackNPC(GetClosestNPC()) wait() end end)
Main:Toggle("Auto Farm Nearest", function(v) while v do local npc = GetClosestNPC() if npc then AttackNPC(npc) end wait() end end)
Main:Toggle("Fast Mode", function(v) _G.FastMode = v end)
Main:Button("Rejoin Server", function() game:GetService("TeleportService"):TeleportToPlaceInstance(game.PlaceId, game.JobId) end)

-- 🌾 FARM TAB
local Farm = Window:CreateTab("🌾 Farm")
Farm:Toggle("Bring Mobs", function(v) while v do for _, npc in pairs(WS.NPCs:GetChildren()) do if npc:FindFirstChild("HumanoidRootPart") then TweenTo(npc.HumanoidRootPart.Position) end end wait() end end)
Farm:Toggle("Kill Aura", function(v) while v do for _, npc in pairs(WS.NPCs:GetChildren()) do AttackNPC(npc) end wait(0.1) end end)
Farm:Toggle("Auto Farm Chest", function(v) while v do for _, chest in pairs(WS:GetChildren()) do if chest.Name:find("Chest") then TweenTo(chest.Position) end end wait() end end)

-- ⚔️ COMBAT TAB
local Combat = Window:CreateTab("⚔️ Combat")
Combat:Dropdown("Weapon", {"Sword", "Gun", "Melee"}, function(v) _G.Weapon = v end)
Combat:Toggle("Auto Attack", function(v) _G.AutoAttack = v end)
Combat:Slider("Attack Speed", 0.1, 5, function(v) _G.AttackSpeed = v end)
Combat:Toggle("Skill Spam", function(v) while v do for _, key in pairs({"Z","X","C","V","F"}) do VirtualInput:SendKeyEvent(true, key, false, nil) end wait() end end)

-- 🍏 FRUIT TAB
local Fruit = Window:CreateTab("🍏 Fruit")
Fruit:Toggle("Auto Use Fruit Skills", function(v) _G.UseFruit = v end)
Fruit:Toggle("Auto Transform", function(v) _G.AutoTransform = v end)
Fruit:Toggle("Fruit Sniper", function(v) while v do -- Check fruit shop and buy end wait() end end)

-- 👁️ VISUAL TAB
local Visual = Window:CreateTab("👁️ Visual")
Visual:Toggle("NPC ESP", function(v) _G.NPCESP = v end)
Visual:Toggle("Boss ESP", function(v) _G.BossESP = v end)
Visual:Toggle("Chest ESP", function(v) _G.ChestESP = v end)

-- 🗺️ TELEPORT TAB
local Teleport = Window:CreateTab("🗺️ Teleport")
Teleport:Dropdown("Islands", {"Starter Island", "Desert", "Winter"}, function(v) TweenTo(Vector3.new(0,100,0)) end) -- Add actual positions
Teleport:Toggle("Safe Teleport", function(v) _G.SafeTP = v end)

-- 🛒 SHOP TAB
local Shop = Window:CreateTab("🛒 Shop")
Shop:Toggle("Auto Buy Swords", function(v) while v do -- Check sword shop end wait(5) end end)
Shop:Toggle("Auto Buy Haki", function(v) _G.BuyHaki = v end)

-- 📊 STATUS TAB
local Status = Window:CreateTab("📊 Status")
Status:Button("Reset Stats", function() -- Reset stats logic end)
Status:Toggle("Auto Stats", function(v) _G.AutoStats = v end)
Status:Dropdown("Priority", {"Melee","Defense","Sword"}, function(v) _G.StatPriority = v end)

-- ⚙️ SETTINGS TAB
local Settings = Window:CreateTab("⚙️ Settings")
Settings:Slider("Tween Speed", 50, 500, function(v) _G.TweenSpeed = v end)
Settings:Toggle("FPS Booster", function(v) if v then settings().Rendering.QualityLevel = 1 end end)
Settings:Toggle("Anti AFK", function(v) while v do VirtualUser:Button2Down(Vector2.new(0,0), WS.CurrentCamera.CFrame) wait(1) VirtualUser:Button2Up(Vector2.new(0,0), WS.CurrentCamera.CFrame) wait(1) end end)

-- 🧩 MISC TAB
local Misc = Window:CreateTab("🧩 Misc")
Misc:Toggle("Fly", function(v) _G.Flying = v local bv = Instance.new("BodyVelocity", plr.Character.HumanoidRootPart) while v do bv.Velocity = Vector3.new(0,50,0) wait() end bv:Destroy() end)
Misc:Slider("Speed Hack", 16, 200, function(v) plr.Character.Humanoid.WalkSpeed = v end)
Misc:Toggle("No Clip", function(v) _G.NoClip = v while v do for _, part in pairs(plr.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = false end end wait() end end)

-- ESP Drawing
RunService.Heartbeat:Connect(function()
    if _G.NPCESP then
        for _, npc in pairs(WS.NPCs:GetChildren()) do
            -- Draw ESP boxes
        end
    end
end)

print("✅ Library Luau Loaded | Compact Version")
