-- =========================
-- DETECTOR DE ITEMS CAROS
-- =========================
local EXPENSIVE_ON = false
local EXPENSIVE_CACHE = {}
local expensiveConn
local MIN_PRICE = 1000 -- AJUSTA AQUÍ

local function getItemValue(obj)
    local v = obj:GetAttribute("Value")
        or obj:GetAttribute("Price")
        or tonumber(string.match(obj.Name, "(%d+)"))

    return tonumber(v)
end

local function createExpensiveESP(obj)
    if EXPENSIVE_CACHE[obj] then return end
    if not obj:FindFirstChildWhichIsA("ProximityPrompt", true) then return end

    local value = getItemValue(obj)
    if not value or value < MIN_PRICE then return end

    local part = obj:IsA("BasePart") and obj
        or obj:FindFirstChildWhichIsA("BasePart")

    if not part then return end

    local gui = Instance.new("BillboardGui")
    gui.Adornee = part
    gui.Size = UDim2.new(0,180,0,36)
    gui.StudsOffset = Vector3.new(0,3.2,0)
    gui.AlwaysOnTop = true
    gui.Parent = part

    local txt = Instance.new("TextLabel", gui)
    txt.Size = UDim2.new(1,0,1,0)
    txt.BackgroundTransparency = 1
    txt.TextStrokeTransparency = 0
    txt.TextStrokeColor3 = Color3.new(0,0,0)
    txt.Font = Enum.Font.GothamBold
    txt.TextSize = 13
    txt.TextColor3 = Color3.fromRGB(255,80,80)

    txt.Text = "💰 ITEM CARO\n" .. obj.Name .. " ($" .. value .. ")"

    EXPENSIVE_CACHE[obj] = gui
end

local function toggleExpensiveDetector()
    EXPENSIVE_ON = not EXPENSIVE_ON

    if EXPENSIVE_ON then
        for _,v in ipairs(workspace:GetDescendants()) do
            createExpensiveESP(v)
        end

        expensiveConn = workspace.DescendantAdded:Connect(function(v)
            task.wait()
            createExpensiveESP(v)
        end)
    else
        if expensiveConn then expensiveConn:Disconnect() end
        for _,g in pairs(EXPENSIVE_CACHE) do
            if g then g:Destroy() end
        end
        EXPENSIVE_CACHE = {}
    end
end
