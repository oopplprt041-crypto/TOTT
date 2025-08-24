-- LocalScript (StarterGui)

local Players = game:GetService("Players")
local localPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")

-- GUI หลัก
local screenGui = Instance.new("ScreenGui")
screenGui.ResetOnSpawn = false -- ❌ ป้องกันไม่ให้หายตอนตาย
screenGui.Parent = localPlayer:WaitForChild("PlayerGui")

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 280, 0, 280)
frame.Position = UDim2.new(0.5, -140, 0.5, -140)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.BackgroundTransparency = 0.2
frame.BorderSizePixel = 0
frame.Active = true
frame.Draggable = true -- ✅ ทำให้ลากได้
frame.Parent = screenGui

-- ปุ่มกาลบ (ซ่อน/แสดง GUI)
local toggleBtn = Instance.new("TextButton")
toggleBtn.Size = UDim2.new(0, 30, 0, 30)
toggleBtn.Position = UDim2.new(1, -35, 0, 5)
toggleBtn.Text = "-"
toggleBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
toggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
toggleBtn.Parent = frame

-- Container สำหรับเก็บ GUI ที่จะกาลบได้
local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -10, 1, -45)
contentFrame.Position = UDim2.new(0, 5, 0, 40)
contentFrame.BackgroundTransparency = 1
contentFrame.Parent = frame

--------------------------------------------------------
-- ปุ่ม Dropdown
local dropdownBtn = Instance.new("TextButton")
dropdownBtn.Size = UDim2.new(0.9, 0, 0.12, 0)
dropdownBtn.Position = UDim2.new(0.05, 0, 0.05, 0)
dropdownBtn.Text = "เลือกผู้เล่น"
dropdownBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
dropdownBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
dropdownBtn.Parent = contentFrame

-- ScrollingFrame สำหรับรายชื่อผู้เล่น
local playerListFrame = Instance.new("ScrollingFrame")
playerListFrame.Size = UDim2.new(0.9, 0, 0.55, 0)
playerListFrame.Position = UDim2.new(0.05, 0, 0.2, 0)
playerListFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
playerListFrame.Visible = false
playerListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
playerListFrame.ScrollBarThickness = 6
playerListFrame.Parent = contentFrame

local uiList = Instance.new("UIListLayout")
uiList.Parent = playerListFrame
uiList.SortOrder = Enum.SortOrder.LayoutOrder

-- ปุ่มติดตัว
local followBtn = Instance.new("TextButton")
followBtn.Size = UDim2.new(0.9, 0, 0.12, 0)
followBtn.Position = UDim2.new(0.05, 0, 0.78, 0)
followBtn.Text = "ติดตัว"
followBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 0)
followBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
followBtn.Parent = contentFrame

-- ปุ่มยกเลิก
local cancelBtn = Instance.new("TextButton")
cancelBtn.Size = UDim2.new(0.9, 0, 0.12, 0)
cancelBtn.Position = UDim2.new(0.05, 0, 0.92, 0)
cancelBtn.Text = "ยกเลิกติดตัว"
cancelBtn.BackgroundColor3 = Color3.fromRGB(100, 0, 0)
cancelBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
cancelBtn.Parent = contentFrame
--------------------------------------------------------

-- ตัวแปรติดตัว
local following = false
local followTarget = nil
local heartbeatConn
local selectedPlayer = nil
local isCollapsed = false

-- ฟังก์ชันติดตัว
local function startFollow(player)
    followTarget = player
    following = true
    if heartbeatConn then heartbeatConn:Disconnect() end

    heartbeatConn = RunService.Heartbeat:Connect(function()
        if following and followTarget and followTarget.Character and followTarget.Character:FindFirstChild("HumanoidRootPart") then
            local targetHRP = followTarget.Character.HumanoidRootPart
            local myChar = localPlayer.Character or localPlayer.CharacterAdded:Wait()
            local myHRP = myChar:FindFirstChild("HumanoidRootPart")
            if myHRP then
                -- ติดตัวห่าง 2 เมตร
                myHRP.CFrame = targetHRP.CFrame * CFrame.new(0, 0, 2)
            end
        end
    end)
end

-- ฟังก์ชันยกเลิก
local function stopFollow()
    following = false
    followTarget = nil
    if heartbeatConn then heartbeatConn:Disconnect() end
end

-- อัปเดตรายชื่อผู้เล่น
local function updatePlayerList()
    -- ลบปุ่มเก่า
    for _, child in pairs(playerListFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end

    -- สร้างปุ่มใหม่ตามรายชื่อผู้เล่น
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= localPlayer then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 35)
            btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            btn.TextWrapped = true
            btn.Text = player.DisplayName .. " (@" .. player.Name .. ")"
            btn.Parent = playerListFrame

            btn.MouseButton1Click:Connect(function()
                selectedPlayer = player
                dropdownBtn.Text = "เลือก: " .. player.DisplayName
                playerListFrame.Visible = false
            end)
        end
    end

    -- ปรับขนาด Canvas ของ ScrollingFrame ตามจำนวนปุ่ม
    playerListFrame.CanvasSize = UDim2.new(0, 0, 0, #Players:GetPlayers() * 35)
end

-- กดปุ่ม Dropdown เปิด/ปิด
dropdownBtn.MouseButton1Click:Connect(function()
    playerListFrame.Visible = not playerListFrame.Visible
    if playerListFrame.Visible then
        updatePlayerList()
    end
end)

-- ปุ่มติดตัว
followBtn.MouseButton1Click:Connect(function()
    if selectedPlayer then
        startFollow(selectedPlayer)
    end
end)

-- ปุ่มยกเลิก
cancelBtn.MouseButton1Click:Connect(function()
    stopFollow()
end)

-- ปุ่มกาลบ GUI ทั้งหมด (พับทั้งกล่อง)
toggleBtn.MouseButton1Click:Connect(function()
    isCollapsed = not isCollapsed

    if isCollapsed then
        -- พับลง เหลือแต่หัวกล่อง
        contentFrame.Visible = false
        frame.Size = UDim2.new(0, 280, 0, 40)
        toggleBtn.Text = "+"
    else
        -- กางออก
        contentFrame.Visible = true
        frame.Size = UDim2.new(0, 280, 0, 280)
        toggleBtn.Text = "-"
    end
end)

-- อัปเดตรายชื่อเมื่อมีผู้เล่นเข้า/ออก
Players.PlayerAdded:Connect(updatePlayerList)
Players.PlayerRemoving:Connect(updatePlayerList)

-- โหลดตอนแรก
updatePlayerList()
