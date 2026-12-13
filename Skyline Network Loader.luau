local INVITE = "https://discord.gg/ZkPbACFDQF"
local LOADER = "https://flowauth.net/v1/loaders/SkylineNetwork.lua"
local LOGO = "rbxthumb://type=Asset&id=88243270032961&w=150&h=150"
local WAIT_SECONDS = 10

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

local function guiParent()
	if gethui then return gethui() end
	local ok, core = pcall(function() return game:GetService("CoreGui") end)
	if ok and pcall(function() local t = Instance.new("Folder", core) t:Destroy() end) then return core end
	return player:WaitForChild("PlayerGui")
end

local parent = guiParent()
local old = parent:FindFirstChild("SkylineNetworkPopup")
if old then old:Destroy() end

local function make(class, props, children)
	local obj = Instance.new(class)
	for key, value in pairs(props) do obj[key] = value end
	for _, child in ipairs(children or {}) do child.Parent = obj end
	return obj
end
local function corner(radius) return make("UICorner", { CornerRadius = UDim.new(0, radius) }) end

local gui = make("ScreenGui", {
	Name = "SkylineNetworkPopup",
	ResetOnSpawn = false,
	IgnoreGuiInset = true,
	DisplayOrder = 999,
	ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})

local shade = make("Frame", {
	Size = UDim2.fromScale(1, 1),
	BackgroundColor3 = Color3.fromRGB(4, 8, 18),
	BackgroundTransparency = 0.45,
	BorderSizePixel = 0,
	Active = true,
	Parent = gui,
})

local scale = make("UIScale", { Scale = 0.85 })
local card = make("Frame", {
	AnchorPoint = Vector2.new(0.5, 0.5),
	Position = UDim2.fromScale(0.5, 0.5),
	Size = UDim2.fromOffset(340, 210),
	BackgroundColor3 = Color3.fromRGB(12, 20, 38),
	BorderSizePixel = 0,
	Parent = shade,
}, {
	corner(14),
	make("UIStroke", { Color = Color3.fromRGB(56, 139, 253), Thickness = 1.5, Transparency = 0.3 }),
	scale,
})

local header = make("Frame", {
	Size = UDim2.new(1, -32, 0, 44),
	Position = UDim2.fromOffset(16, 16),
	BackgroundTransparency = 1,
	Parent = card,
}, {
	make("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		Padding = UDim.new(0, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}),
})

make("ImageLabel", {
	LayoutOrder = 1,
	Size = UDim2.fromOffset(40, 40),
	BackgroundColor3 = Color3.fromRGB(24, 40, 72),
	Image = LOGO,
	ScaleType = Enum.ScaleType.Fit,
	Parent = header,
}, { corner(10) })

make("TextLabel", {
	LayoutOrder = 2,
	AutomaticSize = Enum.AutomaticSize.X,
	Size = UDim2.fromOffset(0, 40),
	BackgroundTransparency = 1,
	Font = Enum.Font.GothamBold,
	Text = "Skyline Network",
	TextSize = 22,
	TextColor3 = Color3.fromRGB(232, 240, 255),
	Parent = header,
})

local description = make("TextLabel", {
	Position = UDim2.fromOffset(20, 70),
	Size = UDim2.new(1, -40, 0, 48),
	BackgroundTransparency = 1,
	Font = Enum.Font.Gotham,
	Text = "Please join the discord server to load the script",
	TextSize = 15,
	TextWrapped = true,
	TextColor3 = Color3.fromRGB(150, 176, 216),
	Parent = card,
})

local button = make("TextButton", {
	Position = UDim2.fromOffset(20, 132),
	Size = UDim2.new(1, -40, 0, 42),
	BackgroundColor3 = Color3.fromRGB(56, 139, 253),
	BorderSizePixel = 0,
	AutoButtonColor = true,
	Font = Enum.Font.GothamBold,
	Text = "Copy invite",
	TextSize = 16,
	TextColor3 = Color3.new(1, 1, 1),
	Parent = card,
}, { corner(10) })

-- shown only if the executor can't copy, so the link can be copied by hand
local linkBox = make("TextBox", {
	Position = UDim2.fromOffset(20, 180),
	Size = UDim2.new(1, -40, 0, 20),
	BackgroundTransparency = 1,
	Font = Enum.Font.Code,
	Text = INVITE,
	TextSize = 13,
	TextEditable = false,
	ClearTextOnFocus = false,
	TextColor3 = Color3.fromRGB(120, 180, 255),
	Visible = false,
	Parent = card,
})

gui.Parent = parent
TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()

local clicked = false
button.Activated:Connect(function()
	if clicked then return end
	clicked = true

	local copy = setclipboard or toclipboard
	local copied = copy ~= nil and pcall(copy, INVITE)
	if not copied then
		description.Text = "Couldn't copy automatically. Copy the link below."
		linkBox.Visible = true
	end

	button.AutoButtonColor = false
	button.BackgroundColor3 = Color3.fromRGB(32, 53, 94)
	for left = WAIT_SECONDS, 1, -1 do
		if not gui.Parent then return end
		button.Text = "Waiting for you to join... " .. left .. "s"
		task.wait(1)
	end

	button.Text = "Loading..."
	local ok, err = pcall(function()
		local source = game:HttpGet(LOADER)
		local run = assert(loadstring(source))
		gui:Destroy()
		run()
	end)
	if not ok then
		warn("[Skyline Network] failed to load: " .. tostring(err))
		if gui.Parent then
			description.Text = "The script failed to load. Please try again."
			button.Text = "Copy invite"
			button.BackgroundColor3 = Color3.fromRGB(56, 139, 253)
			button.AutoButtonColor = true
			clicked = false
		end
	end
end)
