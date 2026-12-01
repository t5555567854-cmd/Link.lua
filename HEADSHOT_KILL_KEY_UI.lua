-- HEADSHOT_KILL_KEY_UI.lua
-- Runs before any script. Destroys any key/login UI created later by script's ScreenGui.
-- Save next to script and execute THIS first, then execute HEADSHOT_MM2_NOKEY.lua.
local g = type(getgenv) == "function" and getgenv() or _G
if g.__HS_KEY_KILL then return end
g.__HS_KEY_KILL = true

local KEY_WORDS = {"key", "ключ", "license", "invalid", "activate", "unlock", "verify", "access", "auth"}
local SKIP_WORDS = {"Keybind", "Keybinds", "ShowKeybinds", "ColorKey", "DrawKey", "LockKey"}

local function hasKeyWord(s)
    if type(s) ~= "string" then return false end
    local low = s:lower()
    for _, w in ipairs(SKIP_WORDS) do
        if low:find(w:lower(), 1, true) then return false end
    end
    for _, w in ipairs(KEY_WORDS) do
        if low:find(w, 1, true) then return true end
    end
    return false
end

local function looksKeyed(o)
    if not o or not o.Parent then return false end
    if hasKeyWord(o.Name) then return true end
    if o:IsA("TextBox") and hasKeyWord(o.PlaceholderText) then return true end
    if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
        if hasKeyWord(o.Text) then return true end
    end
    return false
end

local function killGui(gui)
    if gui and gui.Parent then
        pcall(function() gui:Destroy() end)
    end
end

local function scanRoot(root)
    if not root then return end
    local function walk(o)
        for _, ch in ipairs(o:GetChildren()) do
            if looksKeyed(ch) then
                killGui(ch:IsA("ScreenGui") and ch or ch:FindFirstAncestorOfClass("ScreenGui"))
            else
                walk(ch)
            end
        end
    end
    walk(root)
end

local function hookAdd(childAdded)
    local con = game.ChildAdded:Connect(function(o)
        if o:IsA("ScreenGui") then scanRoot(o) end
        if looksKeyed(o) then
            local gui = o:IsA("ScreenGui") and o or o:FindFirstAncestorOfClass("ScreenGui")
            killGui(gui)
        end
    end)
    table.insert(g.__HS_KEY_CONNS or {}, con)
    return con
end

local function hookPlayerGui(player)
    if not player or not player:FindFirstChild("PlayerGui") then return end
    local pg = player.PlayerGui
    local con = pg.ChildAdded:Connect(function(o)
        if o:IsA("ScreenGui") then scanRoot(o) end
    end)
    table.insert(g.__HS_KEY_CONNS or {}, con)
    for _, gui in ipairs(pg:GetChildren()) do
        if gui:IsA("ScreenGui") then scanRoot(gui) end
    end
end

g.__HS_KEY_CONNS = {}
hookAdd()
game.Players.PlayerAdded:Connect(hookPlayerGui)
for _, p in ipairs(game.Players:GetPlayers()) do hookPlayerGui(p) end

print("[HS] key-UI killer armed")
