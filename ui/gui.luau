-- Asteroid Glass GUI (reference style)
local Gui = {}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = {
    Bg = Color3.fromRGB(12, 14, 18),
    Panel = Color3.fromRGB(18, 21, 26),
    Panel2 = Color3.fromRGB(22, 26, 32),
    Accent = Color3.fromRGB(0, 170, 255),
    Accent2 = Color3.fromRGB(0, 220, 255),
    Text = Color3.fromRGB(230, 235, 240),
    Sub = Color3.fromRGB(130, 140, 150),
    Line = Color3.fromRGB(35, 40, 48),
    ToggleOn = Color3.fromRGB(0, 170, 255),
    ToggleOff = Color3.fromRGB(45, 50, 60),
}

local function new(c, p, par)
    local o = Instance.new(c)
    for k, v in pairs(p or {}) do o[k] = v end
    if par then o.Parent = par end
    return o
end

local function corner(p, r) return new("UICorner", {CornerRadius = UDim.new(0, r or 6)}, p) end
local function stroke(p, c, t) return new("UIStroke", {Color = c or Theme.Line, Thickness = t or 1}, p) end

local function createSnow(screen)
    local layer = new("Frame", {Parent = screen, Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, ZIndex = 0})
    local visible = true
    for i = 1, 40 do
        local size = math.random(2, 4)
        local f = new("Frame", {
            Parent = layer, Size = UDim2.new(0, size, 0, size),
            Position = UDim2.new(math.random(), 0, math.random(), 0),
            BackgroundColor3 = Color3.fromRGB(200, 210, 230),
            BackgroundTransparency = math.random(90, 96)/100,
            BorderSizePixel = 0, ZIndex = 0
        })
        corner(f, size)
        local spd, drift = math.random(15,35)/1000, math.random(-8,8)/1000
        task.spawn(function()
            while f.Parent do
                if visible then
                    local y = f.Position.Y.Scale + spd
                    local x = f.Position.X.Scale + drift
                    if y > 1 then y = -0.05; x = math.random() end
                    f.Position = UDim2.new(x, 0, y, 0)
                end
                task.wait(1/60)
            end
        end)
    end
    return function(v) visible = v; layer.Visible = v end
end

function Gui.newWindow(cfg)
    local ScreenGui = new("ScreenGui", {
        Name = cfg.Name or "Asteroid",
        Parent = game:GetService("CoreGui"),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })

    local setSnow = createSnow(ScreenGui)

    -- MAIN PANEL (3 columns)
    local Main = new("Frame", {
        Parent = ScreenGui,
        Size = UDim2.new(0, 1080, 0, 680),
        Position = UDim2.new(0.5, -540, 0.5, -340),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2
    })
    corner(Main, 12)
    stroke(Main, Theme.Line, 1)

    -- Left Sidebar
    local Sidebar = new("Frame", {
        Parent = Main, Size = UDim2.new(0, 210, 1, 0),
        BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, ZIndex = 3
    })
    local SideTitle = new("TextLabel", {
        Parent = Sidebar, Size = UDim2.new(1, -20, 0, 48), Position = UDim2.new(0, 12, 0, 12),
        BackgroundTransparency = 1, Text = "ASTEROID", Font = Enum.Font.GothamBold,
        TextSize = 18, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4
    })

    local NavList = new("ScrollingFrame", {
        Parent = Sidebar, Size = UDim2.new(1, -10, 1, -140), Position = UDim2.new(0, 5, 0, 70),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0)
    })
    new("UIListLayout", {Parent = NavList, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})

    -- Middle Content (2 subcolumns)
    local Mid = new("Frame", {
        Parent = Main, Size = UDim2.new(1, -210 - 320, 1, 0),
        Position = UDim2.new(0, 210, 0, 0), BackgroundColor3 = Theme.Panel2, BorderSizePixel = 0, ZIndex = 3
    })
    local MidHeader = new("Frame", {
        Parent = Mid, Size = UDim2.new(1, 0, 0, 48), BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, ZIndex = 4
    })
    new("TextLabel", {
        Parent = MidHeader, Size = UDim2.new(0, 200, 1, 0), Position = UDim2.new(0, 16, 0, 0),
        BackgroundTransparency = 1, Text = "ESP", Font = Enum.Font.GothamBold, TextSize = 15,
        TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 5
    })

    local ContentScroll = new("ScrollingFrame", {
        Parent = Mid, Size = UDim2.new(1, -20, 1, -60), Position = UDim2.new(0, 10, 0, 52),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0)
    })
    new("UIListLayout", {Parent = ContentScroll, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder})

    -- Right Preview
    local Preview = new("Frame", {
        Parent = Main, Size = UDim2.new(0, 320, 1, 0), Position = UDim2.new(1, -320, 0, 0),
        BackgroundColor3 = Theme.Panel, BorderSizePixel = 0, ZIndex = 3
    })
    local PrevTitle = new("TextLabel", {
        Parent = Preview, Size = UDim2.new(1, -20, 0, 40), Position = UDim2.new(0, 12, 0, 10),
        BackgroundTransparency = 1, Text = "Interactive ESP Preview", Font = Enum.Font.GothamBold,
        TextSize = 14, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 4
    })

    local Pages = {}
    local activeBtn

    local Win = { ScreenGui = ScreenGui, SetSnow = setSnow, Main = Main }

    function Win:SetSize(w, h) Main.Size = UDim2.new(0, w, 0, h) end

    function Win:Tab(name)
        local btn = new("TextButton", {
            Parent = NavList, Size = UDim2.new(1, 0, 0, 38),
            BackgroundColor3 = Theme.Panel, BackgroundTransparency = 1,
            Text = "  " .. name, Font = Enum.Font.Gotham, TextSize = 13,
            TextColor3 = Theme.Sub, TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0, AutoButtonColor = false, ZIndex = 4
        })
        corner(btn, 8)

        local page = new("ScrollingFrame", {
            Parent = ContentScroll, Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, CanvasSize = UDim2.new(0,0,0,0),
            ScrollBarThickness = 2, Visible = false
        })
        new("UIListLayout", {Parent = page, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
        Pages[btn] = page

        btn.MouseButton1Click:Connect(function()
            for b, p in pairs(Pages) do
                p.Visible = (b == btn)
                TweenService:Create(b, TweenInfo.new(0.15), {
                    TextColor3 = (b == btn) and Theme.Text or Theme.Sub,
                    BackgroundTransparency = (b == btn) and 0 or 1
                }):Play()
            end
            activeBtn = btn
        end)

        local Tab = {}
        function Tab:Section(text)
            return new("TextLabel", {
                Parent = page, Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1,
                Text = text, Font = Enum.Font.GothamBold, TextSize = 12,
                TextColor3 = Theme.Accent, TextXAlignment = Enum.TextXAlignment.Left
            })
        end

        function Tab:Toggle(cfg)
            local holder = new("Frame", {
                Parent = page, Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.Panel,
                BorderSizePixel = 0
            })
            corner(holder, 6)
            new("TextLabel", {
                Parent = holder, Size = UDim2.new(1, -60, 1, 0), Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1, Text = cfg.Name, Font = Enum.Font.Gotham,
                TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left
            })
            local sw = new("Frame", {
                Parent = holder, Size = UDim2.new(0, 38, 0, 20), Position = UDim2.new(1, -48, 0.5, -10),
                BackgroundColor3 = cfg.CurrentValue and Theme.ToggleOn or Theme.ToggleOff, BorderSizePixel = 0
            })
            corner(sw, 10)
            local knob = new("Frame", {
                Parent = sw, Size = UDim2.new(0, 16, 0, 16),
                Position = cfg.CurrentValue and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
                BackgroundColor3 = Color3.fromRGB(255,255,255), BorderSizePixel = 0
            })
            corner(knob, 8)
            local state = cfg.CurrentValue or false
            local btn = new("TextButton", {Parent = holder, Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = ""})
            btn.MouseButton1Click:Connect(function()
                state = not state
                if cfg.Callback then cfg.Callback(state) end
                TweenService:Create(sw, TweenInfo.new(0.15), {BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff}):Play()
                TweenService:Create(knob, TweenInfo.new(0.15), {
                    Position = state and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
                }):Play()
            end)
            return holder
        end

        function Tab:Button(cfg)
            local b = new("TextButton", {
                Parent = page, Size = UDim2.new(1, 0, 0, 32), BackgroundColor3 = Theme.Panel,
                Text = cfg.Name, Font = Enum.Font.Gotham, TextSize = 12,
                TextColor3 = Theme.Text, BorderSizePixel = 0, AutoButtonColor = false
            })
            corner(b, 6)
            b.MouseButton1Click:Connect(function()
                if cfg.Callback then cfg.Callback() end
            end)
            return b
        end

        return Tab
    end

    -- RightCtrl toggle
    UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == Enum.KeyCode.RightControl then
            Main.Visible = not Main.Visible
        end
    end)

    return Win
end

return Gui
