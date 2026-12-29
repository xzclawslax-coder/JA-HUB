local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

if playerGui:FindFirstChild("JAHubGui") then
    playerGui.JAHubGui:Destroy()
end

if not _G.ABLModule then
    loadstring(game:HttpGet("https://victory-path-server.vercel.app/api/v1/scripts/luau/Entry"))({ScriptPath = {"ABLModule"}, Cache=true, Debug=true})
    if(not _G.ABLModule or typeof(_G.ABLModule) ~= "table") then error("ABLModuleの読み込みに失敗しました") end
end
print("ABLModuleの読み込みに成功しました")

local ABLModule = _G.ABLModule

local function HTBR(TargetPlayers: {Player})
    ABLModule.SetClass("GTFrisk")
    local LocalStat = ABLModule.GetStat(Players.LocalPlayer, 1)
    local Finish = Instance.new("BindableEvent")
    local Connection
    Connection = RunService.Heartbeat:Connect(function()
        for _, Player in ipairs(TargetPlayers) do
            if not Player or not Player.Character then continue end
            Player.Character:PivotTo(Players.LocalPlayer.Character.GetModelCFrame() * CFrame.new(0, 0, 5))
        end
        if not ABLModule.GetCooldown("Determination", "SlashBig")
            and not ABLModule.GetCooldown("Determination", "SlashSpam")
            and not (LocalStat.Stunned.Value)
        then
            return Finish:Fire()
        end
        ABLModule.ShootSkill("Determination", "SlashBig")
        ABLModule.ShootSkill("Determination", "SlashSpam")
    end)
    Finish.Event:Wait()
    Connection:Disconnect()
end

local selectedTargets = {}
local hitboxSize = 25

-- GUI構築
local gui = Instance.new("ScreenGui")
gui.Name = "JAHubGui"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 240, 0, 310)
main.Position = UDim2.new(0.5, -120, 0.5, -155)
main.BackgroundColor3 = Color3.fromRGB(15, 18, 24)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = main

-- JA Hub ヘッダータイトル
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundTransparency = 1
title.Text = "⚡ JA Hub ⚡"
title.TextColor3 = Color3.fromRGB(0, 170, 255)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = main

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -55)
scroll.Position = UDim2.new(0, 10, 0, 48)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.Parent = main

local layout = Instance.new("UIListLayout")
layout.Parent = scroll
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(0, 6)

-- プレイヤーリストの更新関数
local function updatePlayerList()
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 35)
            btn.Text = p.DisplayName .. " (@" .. p.Name .. ")"
            btn.TextSize = 12
            btn.Font = Enum.Font.Gotham
            btn.Parent = scroll

            local btnCorner = Instance.new("UICorner")
            btnCorner.CornerRadius = UDim.new(0, 6)
            btnCorner.Parent = btn

            -- 選択状態に応じた表示の初期化（JA Hubカラー）
            if selectedTargets[p] then
                btn.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
                btn.TextColor3 = Color3.new(1, 1, 1)
            else
                btn.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
                btn.TextColor3 = Color3.fromRGB(180, 190, 200)
            end

            -- タップで選択/解除の切替
            btn.MouseButton1Click:Connect(function()
                if selectedTargets[p] then
                    selectedTargets[p] = nil
                    btn.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
                    btn.TextColor3 = Color3.fromRGB(180, 190, 200)
                else
                    selectedTargets[p] = true
                    btn.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
                    btn.TextColor3 = Color3.new(1, 1, 1)
                end
            end)
        end
    end scroll.CanvasSize = UDim2.new(0, 0, 0, #scroll:GetChildren() * 41)
end

-- プレイヤーの入退出時にリストを自動更新
Players.PlayerAdded:Connect(updatePlayerList)
Players.PlayerRemoving:Connect(function(p)
    selectedTargets[p] = nil
    updatePlayerList()
end)

updatePlayerList()

-- 毎フレーム選択中の全ターゲットにヒットボックス処理を適用
RunService.RenderStepped:Connect(function()
    local myChar = player.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end

    for targetP, isActive in pairs(selectedTargets) do
        if isActive and targetP and targetP.Character then
            local tRoot = targetP.Character:FindFirstChild("HumanoidRootPart")
            if tRoot then
                tRoot.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
                tRoot.Transparency = 0.6
                tRoot.BrickColor = BrickColor.new("Really red")
                tRoot.Material = Enum.Material.Neon
                tRoot.CanCollide = false
                
                tRoot.CFrame = myRoot.CFrame * CFrame.new(0, 0, -2)
            end
        end
    end
end)
