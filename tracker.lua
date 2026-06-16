local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

-- ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ScreenGui"
ScreenGui.ResetOnSpawn = false -- changed to false so tracker persists across respawns
ScreenGui.IgnoreGuiInset = false
ScreenGui.DisplayOrder = 0
ScreenGui.Parent = PlayerGui

-- Main Frame (TDS)
local TDS = Instance.new("Frame")
TDS.Name = "TDS"
TDS.ZIndex = 1
TDS.Position = UDim2.new(0.49959448, 0, 0.467324287, 0)
TDS.Size = UDim2.new(0, 300, 0, 250)
TDS.BackgroundColor3 = Color3.fromRGB(59, 59, 59)
TDS.BackgroundTransparency = 0
TDS.Visible = true
TDS.AnchorPoint = Vector2.new(0.5, 0.5)
TDS.ClipsDescendants = false
TDS.BorderSizePixel = 0
TDS.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.Name = "UICorner"
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = TDS

local UIStroke = Instance.new("UIStroke")
UIStroke.Name = "UIStroke"
UIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual
UIStroke.Color = Color3.fromRGB(0, 0, 0)
UIStroke.LineJoinMode = Enum.LineJoinMode.Round
UIStroke.Thickness = 2
UIStroke.Transparency = 0.800000011920929
UIStroke.Enabled = true
UIStroke.Parent = TDS

-- Header (drag handle, sits above TDS frame via negative Y offset)
local Header = Instance.new("TextLabel")
Header.Name = "Header"
Header.ZIndex = 2
Header.Size = UDim2.new(0, 200, 0, 32)
Header.Position = UDim2.new(0.5, -100, 0, -38) -- centered, floats above TDS
Header.BackgroundColor3 = Color3.fromRGB(74, 74, 74)
Header.BackgroundTransparency = 0
Header.Text = "TRACKER"
Header.TextScaled = false
Header.TextSize = 20
Header.Font = Enum.Font.PatrickHand
Header.TextColor3 = Color3.fromRGB(193, 193, 193)
Header.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
Header.TextStrokeTransparency = 1
Header.TextWrapped = true
Header.TextXAlignment = Enum.TextXAlignment.Center
Header.TextYAlignment = Enum.TextYAlignment.Center
Header.TextTransparency = 0
Header.Visible = true
Header.AnchorPoint = Vector2.new(0, 0)
Header.ClipsDescendants = false
Header.Parent = TDS -- parented to TDS so it moves with the frame when dragged

local UICorner_2 = Instance.new("UICorner")
UICorner_2.Name = "UICorner"
UICorner_2.CornerRadius = UDim.new(0, 8)
UICorner_2.Parent = Header

local UIStroke_2 = Instance.new("UIStroke")
UIStroke_2.Name = "UIStroke"
UIStroke_2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
UIStroke_2.Color = Color3.fromRGB(0, 0, 0)
UIStroke_2.LineJoinMode = Enum.LineJoinMode.Round
UIStroke_2.Thickness = 2
UIStroke_2.Transparency = 0.800000011920929
UIStroke_2.Enabled = true
UIStroke_2.Parent = Header

-- Data labels (all parented to TDS so they move with the frame when dragged)
local function CreateLabel(name, text, yOffset)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.ZIndex = 1
    label.Size = UDim2.new(0, 200, 0, 32)
    label.Position = UDim2.new(0, 20, 0, yOffset)
    label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextScaled = false
    label.TextSize = 20
    label.Font = Enum.Font.PatrickHand
    label.TextColor3 = Color3.fromRGB(193, 193, 193)
    label.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    label.TextStrokeTransparency = 1
    label.TextWrapped = true
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.TextYAlignment = Enum.TextYAlignment.Center
    label.TextTransparency = 0
    label.RichText = true
    label.Visible = true
    label.AnchorPoint = Vector2.new(0, 0)
    label.ClipsDescendants = false
    label.Parent = TDS
    return label
end

local RewardLabel  = CreateLabel("Reward",   "Reward: <font color='#C1C1C1'>0 Gems</font>",       30)
local PlaytimeLabel = CreateLabel("Playtime", "Playtime: <font color='#C1C1C1'>0:00</font>",      90)
local TotalLabel   = CreateLabel("Total",    "Total Earned: <font color='#C1C1C1'>0 Gems</font>", 150)

-- Credits
local Credits = Instance.new("TextLabel")
Credits.Name = "Credits"
Credits.ZIndex = 1
Credits.Size = UDim2.new(0, 200, 0, 32)
Credits.Position = UDim2.new(0.5, -100, 1, -38)
Credits.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Credits.BackgroundTransparency = 1
Credits.Text = "@BRENNEN"
Credits.TextScaled = false
Credits.TextSize = 17
Credits.Font = Enum.Font.Unknown
Credits.TextColor3 = Color3.fromRGB(67, 67, 67)
Credits.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
Credits.TextStrokeTransparency = 1
Credits.TextWrapped = false
Credits.TextXAlignment = Enum.TextXAlignment.Center
Credits.TextYAlignment = Enum.TextYAlignment.Center
Credits.TextTransparency = 0
Credits.Visible = true
Credits.AnchorPoint = Vector2.new(0, 0)
Credits.ClipsDescendants = false
Credits.Parent = TDS

------------------------------------------------------------------------
-- Dragging (Header is the drag handle)
------------------------------------------------------------------------
local dragging, dragInput, dragStart, startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = TDS.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Header.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        TDS.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

------------------------------------------------------------------------
-- Session state
------------------------------------------------------------------------
local SessionGems = 0
local TotalSeconds = 0
local LastMatchState = false

------------------------------------------------------------------------
-- Playtime timer
------------------------------------------------------------------------
task.spawn(function()
    while true do
        task.wait(1)
        TotalSeconds += 1
        PlaytimeLabel.Text = string.format(
            "Playtime: <font color='#C1C1C1'>%d:%02d</font>",
            math.floor(TotalSeconds / 60),
            TotalSeconds % 60
        )
    end
end)

------------------------------------------------------------------------
-- Helper: strip commas and parse first integer from a string
------------------------------------------------------------------------
local function ExtractNumber(text)
    if not text then return 0 end
    local n = text:gsub(",", ""):match("%d+")
    return n and tonumber(n) or 0
end

------------------------------------------------------------------------
-- Helper: check if the reward screen is currently visible
------------------------------------------------------------------------
local function GetMatchStatus()
    local uiRoot = PlayerGui:FindFirstChild("ReactGameNewRewards")
    if not uiRoot then return nil end

    local mainFrame = uiRoot:FindFirstChild("Frame")
    if not mainFrame or not mainFrame.Visible then return nil end

    local gameOver = mainFrame:FindFirstChild("gameOver")
    if not gameOver or not gameOver.Visible then return nil end

    local rewardsScreen = gameOver:FindFirstChild("RewardsScreen")
    if not rewardsScreen or not rewardsScreen.Visible then return nil end

    local topBanner = rewardsScreen:FindFirstChild("RewardBanner")
    if not topBanner then return nil end

    local label = topBanner:FindFirstChild("textLabel")
        or topBanner:FindFirstChildOfClass("TextLabel")
    if not label then return nil end

    local txt = label.Text:upper()
    if txt == "" then return nil end

    if txt:find("TRIUMPH") or txt:find("VICTORY") or txt:find("WIN") then
        return "WIN"
    elseif txt:find("LOST") or txt:find("DEFEAT") or txt:find("FAIL") then
        return "LOSS"
    end
    return nil
end

------------------------------------------------------------------------
-- Main loop: detect match end and update labels
------------------------------------------------------------------------
RunService.Heartbeat:Connect(function()
    local matchStatus = GetMatchStatus()

    if matchStatus then
        if not LastMatchState then
            LastMatchState = true

            -- Walk the UI tree to find gem label
            local reactGame     = PlayerGui:FindFirstChild("ReactGameNewRewards")
            local mainFrame     = reactGame and reactGame:FindFirstChild("Frame")
            local gameOver      = mainFrame and mainFrame:FindFirstChild("gameOver")
            local rewardsScreen = gameOver and gameOver:FindFirstChild("RewardsScreen")
            local RewardsSection = rewardsScreen and rewardsScreen:FindFirstChild("RewardsSection")

            if not RewardsSection then return end

            local containerGems = RewardsSection:FindFirstChild("2")
            local gemLabelObj = containerGems
                and containerGems:FindFirstChild("icon")
                and containerGems.icon:FindFirstChild("icon")
                and containerGems.icon.icon:FindFirstChild("textLabel")

            local parsedGems = 0
            if gemLabelObj then
                local t = gemLabelObj.Text:lower()
                if t:find("gem") then
                    parsedGems = ExtractNumber(gemLabelObj.Text)
                end
            end

            SessionGems += parsedGems

            -- Update labels
            RewardLabel.Text = string.format(
                "Reward: <font color='#C1C1C1'>%d Gems</font>", parsedGems)
            TotalLabel.Text = string.format(
                "Total Earned: <font color='#C1C1C1'>%d Gems</font>", SessionGems)

            -- Flash the frame border green, then fade back
            TweenService:Create(UIStroke, TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                Color = Color3.fromRGB(46, 204, 113),
                Transparency = 0,
            }):Play()
            task.delay(0.6, function()
                TweenService:Create(UIStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                    Color = Color3.fromRGB(0, 0, 0),
                    Transparency = 0.800000011920929,
                }):Play()
            end)
        end
    else
        LastMatchState = false
    end
end)
