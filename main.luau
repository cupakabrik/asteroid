-- Asteroid | Main
local base = "https://raw.githubusercontent.com/cupakabrik/asteroid/main/"

local Gui = loadstring(game:HttpGet(base .. "ui/gui.luau"))()
local Window = Gui.newWindow({ Name = "Asteroid" })

local Tabs = {
    Rage = Window:Tab("Rage"),
    Legit = Window:Tab("Legit"),
    Player = Window:Tab("Player"),
    ESP = Window:Tab("ESP"),
    Skin = Window:Tab("Skin"),
    HUD = Window:Tab("HUD"),
    Settings = Window:Tab("Settings"),
}

-- ===== HUD =====
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

local state = {
    watermark = true,
    fps = true,
    coords = true,
    ping = true,
    playerList = true
}

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "Asteroid_HUD"
ScreenGui.Parent = game:GetService("CoreGui")
ScreenGui.ResetOnSpawn = false

local wm = Instance.new("TextLabel", ScreenGui)
wm.Size = UDim2.new(0, 230, 0, 30)
wm.Position = UDim2.new(0, 10, 0, 10)
wm.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
wm.BackgroundTransparency = 0.2
wm.TextColor3 = Color3.fromRGB(235, 235, 240)
wm.Font = Enum.Font.GothamBold
wm.TextSize = 13
wm.Text = "Asteroid | BloxStrike"
local c = Instance.new("UICorner", wm); c.CornerRadius = UDim.new(0, 6)

local info = Instance.new("TextLabel", ScreenGui)
info.Size = UDim2.new(0, 230, 0, 65)
info.Position = UDim2.new(0, 10, 0, 45)
info.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
info.BackgroundTransparency = 0.2
info.TextColor3 = Color3.fromRGB(235, 235, 240)
info.Font = Enum.Font.Code
info.TextSize = 12
info.TextXAlignment = Enum.TextXAlignment.Left
local c2 = Instance.new("UICorner", info); c2.CornerRadius = UDim.new(0, 6)

local plist = Instance.new("TextLabel", ScreenGui)
plist.Size = UDim2.new(0, 230, 0, 200)
plist.Position = UDim2.new(0, 10, 0, 115)
plist.BackgroundColor3 = Color3.fromRGB(15, 15, 18)
plist.BackgroundTransparency = 0.25
plist.TextColor3 = Color3.fromRGB(235, 235, 240)
plist.Font = Enum.Font.Code
plist.TextSize = 12
plist.TextXAlignment = Enum.TextXAlignment.Left
plist.Text = "Players:"
local c3 = Instance.new("UICorner", plist); c3.CornerRadius = UDim.new(0, 6)

local frames, last, fps = 0, tick(), 0
RunService.RenderStepped:Connect(function()
    frames += 1
    if tick() - last >= 1 then
        fps = frames
        frames = 0
        last = tick()
    end

    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    local coords = hrp and string.format("X: %.1f Y: %.1f Z: %.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "N/A"

    local lines = {}
    if state.fps then table.insert(lines, "FPS: " .. fps) end
    if state.coords then table.insert(lines, coords) end
    if state.ping then table.insert(lines, string.format("Ping: %.0f ms", LocalPlayer:GetNetworkPing() * 1000)) end
    info.Text = table.concat(lines, "\n")
end)

task.spawn(function()
    while true do
        if state.playerList then
            local names = {}
            for _, p in ipairs(Players:GetPlayers()) do
                if p ~= LocalPlayer then table.insert(names, p.Name) end
            end
            plist.Text = string.format("Players (%d):\n%s", #names, table.concat(names, "\n"))
        end
        task.wait(1)
    end
end)

Tabs.HUD:Section("Watermark")
Tabs.HUD:Toggle({
    Name = "Show Watermark",
    CurrentValue = true,
    Callback = function(v)
        state.watermark = v
        wm.Visible = v
    end
})

Tabs.HUD:Section("Info")
Tabs.HUD:Toggle({ Name = "Show FPS", CurrentValue = true, Callback = function(v) state.fps = v end })
Tabs.HUD:Toggle({ Name = "Show Coordinates", CurrentValue = true, Callback = function(v) state.coords = v end })
Tabs.HUD:Toggle({ Name = "Show Ping", CurrentValue = true, Callback = function(v) state.ping = v end })

Tabs.HUD:Section("Player List")
Tabs.HUD:Toggle({
    Name = "Show Players",
    CurrentValue = true,
    Callback = function(v)
        state.playerList = v
        plist.Visible = v
    end
})

-- ===== Загрузка модулей вкладок =====
local function loadTab(name, obj)
    local ok, err = pcall(function()
        local src = game:HttpGet(base .. "tabs/" .. name .. ".luau")
        local fn = loadstring(src)
        if fn then fn(obj) end
    end)
    if not ok then
        warn("[Asteroid] " .. name .. ": " .. tostring(err))
    end
end

loadTab("rage", Tabs.Rage)
loadTab("legit", Tabs.Legit)
loadTab("player", Tabs.Player)
loadTab("esp", Tabs.ESP)
loadTab("skin", Tabs.Skin)
loadTab("settings", Tabs.Settings)

-- Загрузка античита (если есть)
pcall(function()
    local src = game:HttpGet(base .. "utils/anticheat.luau")
    local fn = loadstring(src)
    if fn then fn(LocalPlayer) end
end)

-- Открыть первую вкладку
Window:SelectFirst()
