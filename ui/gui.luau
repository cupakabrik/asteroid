-- Asteroid Custom GUI (Black theme, subtle snow, resizable, RightCtrl)
local Gui = {}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Theme = {
    Background = Color3.fromRGB(10, 10, 12),
    Sidebar = Color3.fromRGB(15, 15, 18),
    Accent = Color3.fromRGB(90, 160, 255),
    Text = Color3.fromRGB(235, 235, 240),
    SubText = Color3.fromRGB(140, 140, 150),
    Line = Color3.fromRGB(32, 32, 38),
    ToggleOff = Color3.fromRGB(40, 40, 50),
    ToggleOn = Color3.fromRGB(90, 160, 255),
}

local function new(cls, props, parent)
    local o = Instance.new(cls)
    for k, v in pairs(props or {}) do o[k] = v end
    if parent then o.Parent = parent end
    return o
end

local function corner(p, r)
    return new("UICorner", {CornerRadius = UDim.new(0, r or 6)}, p)
end

local function stroke(p, col, th)
    return new("UIStroke", {Color = col or Theme.Line, Thickness = th or 1}, p)
end

local function padding(p, n)
    return new("UIPadding", {
        PaddingTop = UDim.new(0, n), PaddingBottom = UDim.new(0, n),
        PaddingLeft = UDim.new(0, n), PaddingRight = UDim.new(0, n)
    }, p)
end

local function createSnow(screenGui)
    local SnowLayer = new("Frame", {
        Parent = screenGui,
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        ZIndex = 0,
        ClipsDescendants = true
    })
    local snowVisible = true
    for i = 1, 40 do
        local size = math.random(2, 4)
        local flake = new("Frame", {
            Parent = SnowLayer,
            Size = UDim2.new(0, size, 0, size),
            Position = UDim2.new(math.random(), 0, math.random(), 0),
            BackgroundColor3 = Color3.fromRGB(200, 210, 230),
            BackgroundTransparency = math.random(88, 95) / 100,
            BorderSizePixel = 0,
            ZIndex = 0
        })
        corner(flake, size)
        local speed = math.random(15, 35) / 1000
        local drift = math.random(-10, 10) / 1000
        task.spawn(function()
            while flake.Parent do
                if snowVisible then
                    local pos = flake.Position
                    local newY = pos.Y.Scale + speed
                    local newX = pos.X.Scale + drift
                    if newY > 1 then
                        newY = -0.05
                        newX = math.random()
                    end
                    flake.Position = UDim2.new(newX, 0, newY, 0)
                end
                task.wait(1/60)
            end
        end)
    end
    return function(vis) snowVisible = vis; SnowLayer.Visible = vis end
end

function Gui.newWindow(cfg)
    local ScreenGui = new("ScreenGui", {
        Name = cfg.Name or "Asteroid",
        Parent = game:GetService("CoreGui"),
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })

    local setSnow = createSnow(ScreenGui)

    local Main = new("Frame", {
        Parent = ScreenGui,
        Size = UDim2.new(0, 640, 0, 480),
        Position = UDim2.new(0.5, -320, 0.5, -240),
        BackgroundColor3 = Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 2,
    })
    corner(Main, 12)
    stroke(Main, Theme.Line, 1)

    -- Gradient accent line
    local AccentLine = new("Frame", {
        Parent = Main,
        Size = UDim2.new(1, -20, 0, 2),
        Position = UDim2.new(0, 10, 0, 35),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        ZIndex = 4
    })

    local TitleBar = new("Frame", {
        Parent = Main,
        Size = UDim2.new(1, 0, 0, 36),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        ZIndex = 3
    })
    new("TextLabel", {
        Parent = TitleBar,
        Size = UDim2.new(1, -40, 1, 0),
        Position = UDim2.new(0, 14, 0, 0),
        BackgroundTransparency = 1,
        Text = cfg.Name or "Asteroid",
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        TextColor3 = Theme.Text,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 4
    })
    local CloseBtn = new("TextButton", {
        Parent = TitleBar,
        Size = UDim2.new(0, 36, 1, 0),
        Position = UDim2.new(1, -36, 0, 0),
        BackgroundTransparency = 1,
        Text = "✕",
        TextColor3 = Theme.SubText,
        Font = Enum.Font.GothamBold,
        TextSize = 14,
        ZIndex = 4
    })
    CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

    local dragging, dragInput, dragStart, startPos
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = Main.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    TitleBar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then dragInput = input end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                      startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Resize handle
    local resizeHandle = new("TextButton", {
        Parent = Main,
        Size = UDim2.new(0, 18, 0, 18),
        Position = UDim2.new(1, -18, 1, -18),
        BackgroundTransparency = 0.7,
        BackgroundColor3 = Theme.Accent,
        Text = "",
        ZIndex = 10
    })
    corner(resizeHandle, 4)
    local resizing, resizeStart, startSize
    resizeHandle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            resizing = true
            resizeStart = input.Position
            startSize = Main.Size
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then resizing = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - resizeStart
            local newW = math.clamp(startSize.X.Offset + delta.X, 520, 1100)
            local newH = math.clamp(startSize.Y.Offset + delta.Y, 360, 760)
            Main.Size = UDim2.new(0, newW, 0, newH)
        end
    end)

    local Sidebar = new("Frame", {
        Parent = Main,
        Size = UDim2.new(0, 150, 1, -36),
        Position = UDim2.new(0, 0, 0, 36),
        BackgroundColor3 = Theme.Sidebar,
        BorderSizePixel = 0,
        ZIndex = 3
    })
    new("UIListLayout", {Parent = Sidebar, Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder})
    padding(Sidebar, 8)

    local Content = new("Frame", {
        Parent = Main,
        Size = UDim2.new(1, -150, 1, -36),
        Position = UDim2.new(0, 150, 0, 36),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 3
    })

    local Pages = {}
    local activeBtn

    local Win = { ScreenGui = ScreenGui, SetSnow = setSnow }

    function Win:SetSize(w, h)
        Main.Size = UDim2.new(0, w, 0, h)
    end

    function Win:Tab(name)
        local btn = new("TextButton", {
            Parent = Sidebar,
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundColor3 = Theme.Background,
            BackgroundTransparency = 1,
            Text = name,
            Font = Enum.Font.Gotham,
            TextSize = 13,
            TextColor3 = Theme.SubText,
            TextXAlignment = Enum.TextXAlignment.Left,
            BorderSizePixel = 0,
            AutoButtonColor = false,
            ZIndex = 4
        })
        corner(btn, 6)
        new("UIPadding", {PaddingLeft = UDim.new(0, 10)}, btn)

        local page = new("ScrollingFrame", {
            Parent = Content,
            Size = UDim2.new(1, -20, 1, -20),
            Position = UDim2.new(0, 10, 0, 10),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            ScrollBarThickness = 3,
            Visible = false,
            ZIndex = 4
        })
        new("UIListLayout", {Parent = page, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder})
        Pages[btn] = page

        btn.MouseButton1Click:Connect(function()
            for b, p in pairs(Pages) do
                p.Visible = (b == btn)
                TweenService:Create(b, TweenInfo.new(0.15), {
                    TextColor3 = (b == btn) and Theme.Text or Theme.SubText,
                    BackgroundTransparency = (b == btn) and 0 or 1
                }):Play()
            end
            activeBtn = btn
        end)

        local TabObj = {}
        function TabObj:Section(text)
            return new("TextLabel", {
                Parent = page,
                Size = UDim2.new(1, 0, 0, 22),
                BackgroundTransparency = 1,
                Text = text,
                Font = Enum.Font.GothamBold,
                TextSize = 12,
                TextColor3 = Theme.Accent,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 5
            })
        end

        function TabObj:Toggle(cfg)
            local holder = new("Frame", {
                Parent = page,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = Theme.Sidebar,
                BorderSizePixel = 0,
                ZIndex = 5
            })
            corner(holder, 6)
            new("TextLabel", {
                Parent = holder,
                Size = UDim2.new(1, -50, 1, 0),
                Position = UDim2.new(0, 10, 0, 0),
                BackgroundTransparency = 1,
                Text = cfg.Name,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = Theme.Text,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 6
            })
            local sw = new("Frame", {
                Parent = holder,
                Size = UDim2.new(0, 34, 0, 18),
                Position = UDim2.new(1, -42, 0.5, -9),
                BackgroundColor3 = cfg.CurrentValue and Theme.ToggleOn or Theme.ToggleOff,
                BorderSizePixel = 0,
                ZIndex = 6
            })
            corner(sw, 9)
            local knob = new("Frame", {
                Parent = sw,
                Size = UDim2.new(0, 14, 0, 14),
                Position = cfg.CurrentValue and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BorderSizePixel = 0,
                ZIndex = 7
            })
            corner(knob, 7)

            local state = cfg.CurrentValue or false
            local btn = new("TextButton", {
                Parent = holder,
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                Text = "",
                ZIndex = 8
            })
            btn.MouseButton1Click:Connect(function()
                state = not state
                if cfg.Callback then cfg.Callback(state) end
                TweenService:Create(sw, TweenInfo.new(0.15), {BackgroundColor3 = state and Theme.ToggleOn or Theme.ToggleOff}):Play()
                TweenService:Create(knob, TweenInfo.new(0.15), {
                    Position = state and UDim2.new(1, -16, 0.5, -7) or UDim2.new(0, 2, 0.5, -7)
                }):Play()
            end)
            return holder
        end

        function TabObj:Button(cfg)
            local b = new("TextButton", {
                Parent = page,
                Size = UDim2.new(1, 0, 0, 28),
                BackgroundColor3 = Theme.Sidebar,
                Text = cfg.Name,
                Font = Enum.Font.Gotham,
                TextSize = 12,
                TextColor3 = Theme.Text,
                BorderSizePixel = 0,
                AutoButtonColor = false,
                ZIndex = 5
            })
            corner(b, 6)
            b.MouseButton1Click:Connect(function()
                if cfg.Callback then cfg.Callback() end
            end)
            return b
        end

        return TabObj
    end

    function Win:SelectFirst()
        if activeBtn then activeBtn.MouseButton1Click:Fire() end
    end

    -- RightCtrl toggle (только окно, HUD остаётся)
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode.RightControl then
            Main.Visible = not Main.Visible
        end
    end)

    return Win
end

return Gui
