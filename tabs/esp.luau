--asteroid
-- Asteroid ESP / Chams tab
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer

local state = {
    esp = false,
    chams = false,
    chamsColor = Color3.fromRGB(90, 40, 220),
}

local boxFolder = Instance.new("Folder", game:GetService("CoreGui"))
boxFolder.Name = "Asteroid_ESP"

local function clearESP()
    for _, v in ipairs(boxFolder:GetChildren()) do v:Destroy() end
end

local function createBox(plr)
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head")
    if not hrp or not head then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = plr.Name .. "_BB"
    billboard.Parent = boxFolder
    billboard.Adornee = hrp
    billboard.Size = UDim2.new(0, 60, 0, 80)
    billboard.AlwaysOnTop = true

    local box = Instance.new("Frame")
    box.Parent = billboard
    box.Size = UDim2.new(1, 0, 1, 0)
    box.BackgroundTransparency = 1
    box.BorderSizePixel = 0

    local stroke = Instance.new("UIStroke")
    stroke.Color = Color3.fromRGB(0, 170, 255)
    stroke.Thickness = 1
    stroke.Parent = box

    local name = Instance.new("TextLabel")
    name.Parent = billboard
    name.Size = UDim2.new(1, 0, 0, 14)
    name.Position = UDim2.new(0, 0, -0.2, 0)
    name.BackgroundTransparency = 1
    name.Text = plr.Name
    name.TextColor3 = Color3.fromRGB(255,255,255)
    name.TextSize = 12
    name.Font = Enum.Font.Gotham
end

task.spawn(function()
    RunService.RenderStepped:Connect(function()
        if not state.esp then
            clearESP()
            return
        end
        for _, plr in ipairs(Players:GetPlayers()) do
            if plr ~= LocalPlayer then
                if not boxFolder:FindFirstChild(plr.Name .. "_BB") then
                    createBox(plr)
                end
            end
        end
    end)
end)

return function(Tab)
    Tab:Section("ESP")
    Tab:Toggle({
        Name = "Enable ESP",
        CurrentValue = false,
        Callback = function(v) state.esp = v; if not v then clearESP() end end
    })
    Tab:Section("Chams")
    Tab:Toggle({
        Name = "Enable Chams",
        CurrentValue = false,
        Callback = function(v) state.chams = v end
    })
end
