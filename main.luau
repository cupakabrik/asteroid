local Gui = loadstring(game:HttpGet("https://raw.githubusercontent.com/cupakabrik/asteroid/main/ui/gui.luau"))()
local Window = Gui.newWindow({ Name = "Asteroid" })

local Tabs = {
    Rage = Window:Tab("Aimbot"),
    Visuals = Window:Tab("Visuals"),
    Misc = Window:Tab("Miscellaneous"),
    Settings = Window:Tab("Settings")
}

Visuals:Section("ESP")
Visuals:Toggle({ Name = "Enable ESP", CurrentValue = true, Callback = function(v) print("ESP", v) end })
Visuals:Toggle({ Name = "Through Walls", CurrentValue = true, Callback = function(v) end })
Visuals:Toggle({ Name = "In-Game Radar", CurrentValue = true, Callback = function(v) end })
Visuals:Toggle({ Name = "Dormant", CurrentValue = true, Callback = function(v) end })
Visuals:Toggle({ Name = "Shared ESP", CurrentValue = true, Callback = function(v) end })
Visuals:Toggle({ Name = "Sound ESP", CurrentValue = true, Callback = function(v) end })

Visuals:SectionRight("Chams")
Visuals:ToggleRight({ Name = "Enable Chams", CurrentValue = true, Callback = function(v) end })
Visuals:ToggleRight({ Name = "Through Walls", CurrentValue = true, Callback = function(v) end })
Visuals:ToggleRight({ Name = "Backtrack", CurrentValue = true, Callback = function(v) end })
Visuals:ToggleRight({ Name = "On Shot", CurrentValue = false, Callback = function(v) end })
Visuals:ToggleRight({ Name = "Ragdolls", CurrentValue = true, Callback = function(v) end })
