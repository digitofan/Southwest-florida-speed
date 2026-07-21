-- Services
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

-- Create ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SWFL_Gui"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

--------------------------------------------------------------------------------
-- Theme Colors (Blue Palette)
--------------------------------------------------------------------------------
local COLOR_BG = Color3.fromRGB(25, 30, 45)
local COLOR_HEADER = Color3.fromRGB(15, 20, 35)
local COLOR_ACCENT = Color3.fromRGB(0, 122, 255)
local COLOR_BTN = Color3.fromRGB(35, 45, 65)
local COLOR_TEXT = Color3.fromRGB(255, 255, 255)

--------------------------------------------------------------------------------
-- Dragging Logic Utility
--------------------------------------------------------------------------------
local function makeDraggable(frame, dragHandle)
	dragHandle = dragHandle or frame
	local dragging, dragInput, dragStart, startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position
			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if input == dragInput and dragging then
			local delta = input.Position - dragStart
			frame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

--------------------------------------------------------------------------------
-- Main Frame Setup
--------------------------------------------------------------------------------
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 450, 0, 280)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -140)
MainFrame.BackgroundColor3 = COLOR_BG
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local MainUICorner = Instance.new("UICorner")
MainUICorner.CornerRadius = UDim.new(0, 8)
MainUICorner.Parent = MainFrame

-- Top Bar (Header)
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.BackgroundColor3 = COLOR_HEADER
TopBar.BorderSizePixel = 0
TopBar.Parent = MainFrame

local TopBarCorner = Instance.new("UICorner")
TopBarCorner.CornerRadius = UDim.new(0, 8)
TopBarCorner.Parent = TopBar

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -40, 1, 0)
Title.Position = UDim2.new(0, 10, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "Southwest Florida"
Title.TextColor3 = COLOR_ACCENT
Title.TextSize = 18
Title.Font = Enum.Font.SourceSansBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TopBar

-- Close Button
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 25, 0, 25)
CloseBtn.Position = UDim2.new(1, -30, 0, 5)
CloseBtn.BackgroundColor3 = Color3.fromRGB(220, 50, 50)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = COLOR_TEXT
CloseBtn.Font = Enum.Font.SourceSansBold
CloseBtn.TextSize = 14
CloseBtn.Parent = TopBar

local CloseBtnCorner = Instance.new("UICorner")
CloseBtnCorner.CornerRadius = UDim.new(0, 6)
CloseBtnCorner.Parent = CloseBtn

makeDraggable(MainFrame, TopBar)

--------------------------------------------------------------------------------
-- Minimized Rectangle ("Open" Button)
--------------------------------------------------------------------------------
local OpenBtn = Instance.new("TextButton")
OpenBtn.Name = "OpenButton"
OpenBtn.Size = UDim2.new(0, 100, 0, 35)
OpenBtn.Position = UDim2.new(0, 20, 0.5, -17)
OpenBtn.BackgroundColor3 = COLOR_ACCENT
OpenBtn.Text = "Open"
OpenBtn.TextColor3 = COLOR_TEXT
OpenBtn.Font = Enum.Font.SourceSansBold
OpenBtn.TextSize = 16
OpenBtn.Visible = false
OpenBtn.Parent = ScreenGui

local OpenBtnCorner = Instance.new("UICorner")
OpenBtnCorner.CornerRadius = UDim.new(0, 6)
OpenBtnCorner.Parent = OpenBtn

makeDraggable(OpenBtn)

--------------------------------------------------------------------------------
-- Navigation Sidebar (Tabs)
--------------------------------------------------------------------------------
local NavContainer = Instance.new("Frame")
NavContainer.Size = UDim2.new(0, 110, 1, -45)
NavContainer.Position = UDim2.new(0, 5, 0, 40)
NavContainer.BackgroundTransparency = 1
NavContainer.Parent = MainFrame

local UIListNav = Instance.new("UIListLayout")
UIListNav.Padding = UDim.new(0, 5)
UIListNav.Parent = NavContainer

-- Pages Container
local PagesContainer = Instance.new("Frame")
PagesContainer.Size = UDim2.new(1, -125, 1, -45)
PagesContainer.Position = UDim2.new(0, 120, 0, 40)
PagesContainer.BackgroundTransparency = 1
PagesContainer.Parent = MainFrame

local pages = {}

local function createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.BorderSizePixel = 0
	page.ScrollBarThickness = 4
	page.ScrollBarImageColor3 = COLOR_ACCENT
	page.Visible = false
	page.Parent = PagesContainer

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.Parent = page

	pages[name] = page
	return page
end

local function addTab(name)
	local tabBtn = Instance.new("TextButton")
	tabBtn.Size = UDim2.new(1, 0, 0, 30)
	tabBtn.BackgroundColor3 = COLOR_BTN
	tabBtn.Text = name
	tabBtn.TextColor3 = COLOR_TEXT
	tabBtn.Font = Enum.Font.SourceSansSemibold
	tabBtn.TextSize = 15
	tabBtn.Parent = NavContainer

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 5)
	corner.Parent = tabBtn

	createPage(name)

	tabBtn.MouseButton1Click:Connect(function()
		for pageName, pageFrame in pairs(pages) do
			pageFrame.Visible = (pageName == name)
		end
	end)
end

-- Build Tabs
addTab("Main")
addTab("Misc")
addTab("ESP")

-- Show default tab
pages["Main"].Visible = true

--------------------------------------------------------------------------------
-- Helper to create interactive elements inside pages
--------------------------------------------------------------------------------
local function createButton(parent, text, onClick)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -10, 0, 35)
	btn.BackgroundColor3 = COLOR_BTN
	btn.Text = text
	btn.TextColor3 = COLOR_TEXT
	btn.Font = Enum.Font.SourceSans
	btn.TextSize = 14
	btn.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 5)
	corner.Parent = btn

	btn.MouseButton1Click:Connect(onClick)
	return btn
end

--------------------------------------------------------------------------------
-- Main Section Contents
--------------------------------------------------------------------------------
-- Main Tab (Car Mods)
createButton(pages["Main"], "Car Mods: Max Acceleration", function()
	print("Executed: Max Acceleration")
end)

createButton(pages["Main"], "Car Mods: Infinite Fuel", function()
	print("Executed: Infinite Fuel")
end)

createButton(pages["Main"], "Car Mods: No Vehicle Damage", function()
	print("Executed: No Vehicle Damage")
end)

-- Misc Tab (TP to Car)
createButton(pages["Misc"], "TP to Car", function()
	local char = LocalPlayer.Character
	if char and char:FindFirstChild("HumanoidRootPart") then
		-- Search for player's vehicle in workspace
		for _, vehicle in pairs(workspace:GetChildren()) do
			if vehicle:FindFirstChild("Owner") and vehicle.Owner.Value == LocalPlayer then
				char.HumanoidRootPart.CFrame = vehicle:GetPrimaryPartCFrame() * CFrame.new(0, 4, 0)
				print("Teleported to your car!")
				return
			end
		end
		print("No vehicle owned by you was found.")
	end
end)

-- ESP Tab
createButton(pages["ESP"], "Toggle Vehicle ESP", function()
	print("Toggled Vehicle ESP")
end)

createButton(pages["ESP"], "Toggle Player ESP", function()
	print("Toggled Player ESP")
end)

--------------------------------------------------------------------------------
-- Close & Open Toggle Behavior
--------------------------------------------------------------------------------
CloseBtn.MouseButton1Click:Connect(function()
	MainFrame.Visible = false
	OpenBtn.Visible = true
end)

OpenBtn.MouseButton1Click:Connect(function()
	OpenBtn.Visible = false
	MainFrame.Visible = true
end)
