--// ADMIN PANEL SINGLE SCRIPT SYSTEM
--// Put in ServerScriptService

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

---------------------------------------------------
-- CONFIG
---------------------------------------------------

local ADMINS = {
	123456789 -- 🔒 CHANGE THIS TO YOUR USERID
}

local function isAdmin(player)
	for _, id in ipairs(ADMINS) do
		if player.UserId == id then
			return true
		end
	end
	return false
end

---------------------------------------------------
-- REMOTE SETUP (auto creates)
---------------------------------------------------

local remote = Instance.new("RemoteEvent")
remote.Name = "AdminRemote"
remote.Parent = ReplicatedStorage

---------------------------------------------------
-- LEADERSTATS (currency system)
---------------------------------------------------

Players.PlayerAdded:Connect(function(player)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = 0
	coins.Parent = leaderstats
end)

---------------------------------------------------
-- SERVER HANDLER
---------------------------------------------------

remote.OnServerEvent:Connect(function(player, action, targetName, amount)
	if not isAdmin(player) then return end

	local target = Players:FindFirstChild(targetName)
	if not target then return end

	if action == "GiveCoins" then
		local stats = target:FindFirstChild("leaderstats")
		local coins = stats and stats:FindFirstChild("Coins")

		if coins and typeof(amount) == "number" then
			coins.Value += amount
		end
	end
end)

---------------------------------------------------
-- CLIENT GUI (created automatically)
---------------------------------------------------

Players.PlayerAdded:Connect(function(player)
	if not isAdmin(player) then return end

	player.CharacterAdded:Wait()

	local gui = Instance.new("ScreenGui")
	gui.Name = "AdminPanel"
	gui.ResetOnSpawn = false
	gui.Parent = player:WaitForChild("PlayerGui")

	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0, 260, 0, 220)
	frame.Position = UDim2.new(0.5, -130, 0.5, -110)
	frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	frame.Visible = false
	frame.Parent = gui

	local title = Instance.new("TextLabel")
	title.Size = UDim2.new(1, 0, 0, 30)
	title.Text = "ADMIN PANEL"
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.BackgroundTransparency = 1
	title.Parent = frame

	local nameBox = Instance.new("TextBox")
	nameBox.PlaceholderText = "Player Name"
	nameBox.Size = UDim2.new(1, -20, 0, 30)
	nameBox.Position = UDim2.new(0, 10, 0, 50)
	nameBox.Parent = frame

	local amountBox = Instance.new("TextBox")
	amountBox.PlaceholderText = "Coins Amount"
	amountBox.Size = UDim2.new(1, -20, 0, 30)
	amountBox.Position = UDim2.new(0, 10, 0, 90)
	amountBox.Parent = frame

	local button = Instance.new("TextButton")
	button.Text = "Give Coins"
	button.Size = UDim2.new(1, -20, 0, 40)
	button.Position = UDim2.new(0, 10, 0, 140)
	button.Parent = frame

	button.MouseButton1Click:Connect(function()
		local target = nameBox.Text
		local amount = tonumber(amountBox.Text)

		if target ~= "" and amount then
			remote:FireServer("GiveCoins", target, amount)
		end
	end)

	-- Toggle with P
	local UIS = game:GetService("UserInputService")

	UIS.InputBegan:Connect(function(input, processed)
		if processed then return end
		if input.KeyCode == Enum.KeyCode.P then
			frame.Visible = not frame.Visible
		end
	end)
end)
