-- Asteroid | main (3-panel glass UI)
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

-- HUD (упрощённо, но перетаскиваемый)
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

local ScreenGui = Instance.new("ScreenGui", game:GetService("CoreGui"))
ScreenGui.Name = "Asteroid_HUD"

local wm = Instance.new("TextLabel", ScreenGui)
wm.Size = UDim2.new(0, 220, 0, 28)
wm.Position = UDim2.new(0, 12, 0, 12)
wm.BackgroundColor3 = Color3.fromRGB(15,15,18)
wm.BackgroundTransparency = 0.25
wm.TextColor3 = Color3.fromRGB(230,235,240)
wm.Font = Enum.Font.GothamBold
wm.TextSize = 13
wm.Text = "Asteroid | BloxStrike"
local uc = Instance.new("UICorner", wm); uc.CornerRadius = UDim.new(0,6)

local info = Instance.new("TextLabel", ScreenGui)
info.Size = UDim2.new(0, 220, 0, 62)
info.Position = UDim2.new(0, 12, 0, 44)
info.BackgroundColor3 = Color3.fromRGB(15,15,18)
info.BackgroundTransparency = 0.25
info.TextColor3 = Color3.fromRGB(230,235,240)
info.Font = Enum.Font.Code
info.TextSize = 12
info.TextXAlignment = Enum.TextXAlignment.Left
local uc2 = Instance.new("UICorner", info); uc2.CornerRadius = UDim.new(0,6)

local frames, last, fps = 0, tick(), 0
RunService.RenderStepped:Connect(function()
    frames += 1
    if tick() - last >= 1 then fps = frames; frames = 0; last = tick() end
    local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local coords = hrp and string.format("X: %.1f Y: %.1f Z: %.1f", hrp.Position.X, hrp.Position.Y, hrp.Position.Z) or "N/A"
    info.Text = string.format("FPS: %d\n%s\nPing: %.0f ms", fps, coords, LocalPlayer:GetNetworkPing()*1000)
end)

-- Загрузка вкладок
local function loadTab(name, obj)
    pcall(function()
        local src = game:HttpGet(base .. "tabs/" .. name .. ".luau")
        local fn = loadstring(src)
        if fn then fn(obj) end
    end)
end

loadTab("rage", Tabs.Rage)
loadTab("legit", Tabs.Legit)
loadTab("player", Tabs.Player)
loadTab("esp", Tabs.ESP)
loadTab("skin", Tabs.Skin)
loadTab("settings", Tabs.Settings)

-- Settings: размер GUI
Tabs.Settings:Section("GUI Size")
Tabs.Settings:Button({ Name = "Medium (1080x680)", Callback = function() Window:SetSize(1080, 680) end })
Tabs.Settings:Button({ Name = "Compact (900x600)", Callback = function() Window:SetSize(900, 600) end })

Window:SelectFirst()
