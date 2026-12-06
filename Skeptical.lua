--[[
	Skeptical  ·  v2.0.0
	A Roblox UI library shaped like a real application:
	a category rail, top tabs per category, collapsible cards in two columns.

	No logo. No asset IDs. No dependencies. Every pixel is a Frame, a Corner,
	a Stroke or a Gradient.

	Quick start:

		local Skeptical = loadstring(game:HttpGet(".../Skeptical.lua"))()
		local Window = Skeptical:CreateWindow({ Title = "skeptical", Subtitle = "v2.0.0" })
		local Tab = Window:Tab({ Title = "aim", Icon = "◆" })
		local Sub = Tab:Sub({ Title = "silent aim" })
		Sub:Section({ Title = "silent aim" }):Toggle({ Title = "Enable", Flag = "Enabled" })

	All element methods accept both `Element:Set(true)` and `Element.Set(true)`.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local unpack = table.unpack
local LocalPlayer = Players.LocalPlayer

local WIDTH = 900
local HEIGHT = 604
local HEADER = 80
local RAIL = 196

local Skeptical = {
	Version = "2.0.0",
	Flags = {},
	Windows = {},
	Extras = {},
	globalThemeFns = {},
	ThemeName = "Dark",
	ParticleStyle = "burst",
	ParticleColor = nil,
	ParticleCount = 10,
}

--=============================================================================
-- Palette
--=============================================================================

local Themes = {
	Dark = {
		Name = "Dark",
		Window = Color3.fromRGB(9, 9, 11),
		Panel = Color3.fromRGB(17, 17, 20),
		Surface = Color3.fromRGB(23, 23, 27),
		Elevated = Color3.fromRGB(30, 30, 35),
		Field = Color3.fromRGB(12, 12, 15),
		Stroke = Color3.fromRGB(38, 38, 44),
		StrokeSoft = Color3.fromRGB(27, 27, 32),
		Accent = Color3.fromRGB(201, 143, 219),
		AccentEnd = Color3.fromRGB(151, 122, 216),
		AccentSoft = Color3.fromRGB(109, 82, 118),
		AccentText = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(228, 228, 234),
		SubText = Color3.fromRGB(150, 150, 160),
		Muted = Color3.fromRGB(104, 104, 114),
		Success = Color3.fromRGB(120, 214, 160),
		Warning = Color3.fromRGB(230, 190, 120),
		Danger = Color3.fromRGB(235, 110, 130),
		Shadow = Color3.fromRGB(0, 0, 0),
	},
	Midnight = {
		Name = "Midnight",
		Window = Color3.fromRGB(7, 10, 16),
		Panel = Color3.fromRGB(13, 18, 26),
		Surface = Color3.fromRGB(19, 25, 35),
		Elevated = Color3.fromRGB(26, 33, 45),
		Field = Color3.fromRGB(9, 13, 19),
		Stroke = Color3.fromRGB(33, 42, 56),
		StrokeSoft = Color3.fromRGB(22, 29, 40),
		Accent = Color3.fromRGB(96, 205, 235),
		AccentEnd = Color3.fromRGB(90, 150, 240),
		AccentSoft = Color3.fromRGB(48, 86, 104),
		AccentText = Color3.fromRGB(5, 12, 20),
		Text = Color3.fromRGB(232, 241, 252),
		SubText = Color3.fromRGB(129, 147, 172),
		Muted = Color3.fromRGB(85, 100, 122),
		Success = Color3.fromRGB(69, 224, 180),
		Warning = Color3.fromRGB(255, 196, 110),
		Danger = Color3.fromRGB(255, 106, 130),
		Shadow = Color3.fromRGB(0, 0, 0),
	},
	Carbon = {
		Name = "Carbon",
		Window = Color3.fromRGB(15, 15, 16),
		Panel = Color3.fromRGB(21, 21, 23),
		Surface = Color3.fromRGB(28, 28, 31),
		Elevated = Color3.fromRGB(36, 36, 40),
		Field = Color3.fromRGB(17, 17, 19),
		Stroke = Color3.fromRGB(46, 46, 51),
		StrokeSoft = Color3.fromRGB(32, 32, 36),
		Accent = Color3.fromRGB(236, 238, 242),
		AccentEnd = Color3.fromRGB(178, 183, 196),
		AccentSoft = Color3.fromRGB(96, 99, 108),
		AccentText = Color3.fromRGB(16, 16, 18),
		Text = Color3.fromRGB(240, 241, 244),
		SubText = Color3.fromRGB(150, 153, 163),
		Muted = Color3.fromRGB(104, 107, 117),
		Success = Color3.fromRGB(90, 214, 158),
		Warning = Color3.fromRGB(242, 190, 110),
		Danger = Color3.fromRGB(247, 110, 122),
		Shadow = Color3.fromRGB(0, 0, 0),
	},
	Light = {
		Name = "Light",
		Window = Color3.fromRGB(246, 247, 251),
		Panel = Color3.fromRGB(255, 255, 255),
		Surface = Color3.fromRGB(243, 245, 250),
		Elevated = Color3.fromRGB(233, 236, 245),
		Field = Color3.fromRGB(248, 249, 253),
		Stroke = Color3.fromRGB(221, 225, 237),
		StrokeSoft = Color3.fromRGB(233, 236, 244),
		Accent = Color3.fromRGB(164, 96, 194),
		AccentEnd = Color3.fromRGB(109, 79, 235),
		AccentSoft = Color3.fromRGB(205, 175, 220),
		AccentText = Color3.fromRGB(255, 255, 255),
		Text = Color3.fromRGB(23, 26, 35),
		SubText = Color3.fromRGB(94, 102, 122),
		Muted = Color3.fromRGB(138, 146, 166),
		Success = Color3.fromRGB(21, 158, 106),
		Warning = Color3.fromRGB(194, 124, 24),
		Danger = Color3.fromRGB(214, 55, 74),
		Shadow = Color3.fromRGB(120, 130, 160),
	},
}

Skeptical.Themes = Themes
Skeptical.Theme = Themes.Dark

--=============================================================================
-- Utilities
--=============================================================================

local function New(class, props, children)
	local instance = Instance.new(class)
	local parent
	if props then
		for key, value in pairs(props) do
			if key == "Parent" then
				parent = value
			else
				instance[key] = value
			end
		end
	end
	if children then
		for _, child in ipairs(children) do
			child.Parent = instance
		end
	end
	if parent then
		instance.Parent = parent
	end
	return instance
end

local function Label(props)
	props = props or {}
	if props.BackgroundTransparency == nil then props.BackgroundTransparency = 1 end
	if props.BorderSizePixel == nil then props.BorderSizePixel = 0 end
	if props.Font == nil then props.Font = Enum.Font.GothamMedium end
	if props.TextSize == nil then props.TextSize = 12 end
	return New("TextLabel", props)
end

local function Roundify(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius or 8)
	corner.Parent = instance
	return corner
end

local function Outline(instance, color, thickness, transparency)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color
	stroke.Thickness = thickness or 1
	stroke.Transparency = transparency or 0
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = instance
	return stroke
end

local function Tween(instance, props, duration, style)
	return TweenService:Create(
		instance,
		TweenInfo.new(duration or 0.18, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
		props
	)
end

local function Gradient(instance, from, to, rotation)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(from, to)
	gradient.Rotation = rotation or 0
	gradient.Parent = instance
	return gradient
end

local function Stack(parent, padding, align)
	local layout = Instance.new("UIListLayout")
	layout.FillDirection = Enum.FillDirection.Vertical
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.HorizontalAlignment = align or Enum.HorizontalAlignment.Left
	layout.Padding = UDim.new(0, padding or 0)
	layout.Parent = parent
	return layout
end

local function Pad(parent, top, right, bottom, left)
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, top or 0)
	padding.PaddingRight = UDim.new(0, right or 0)
	padding.PaddingBottom = UDim.new(0, bottom or 0)
	padding.PaddingLeft = UDim.new(0, left or 0)
	padding.Parent = parent
	return padding
end

local function isPrimary(input)
	return input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch
end

local function Round(number, decimals)
	local mult = 10 ^ (decimals or 0)
	return math.floor(number * mult + 0.5) / mult
end

local function FormatValue(value, decimals)
	decimals = decimals or 0
	if decimals <= 0 then
		return tostring(math.floor(value + 0.5))
	end
	return string.format("%." .. decimals .. "f", value)
end

local function Hex(color)
	return "#" .. string.upper(color:ToHex())
end

local function FadeOut(instance, duration, done)
	local function add(target, props)
		local tween = Tween(target, props, duration)
		tween:Play()
	end
	for _, descendant in ipairs(instance:GetDescendants()) do
		if descendant:IsA("TextLabel") or descendant:IsA("TextButton") or descendant:IsA("TextBox") then
			add(descendant, { TextTransparency = 1 })
		elseif descendant:IsA("UIStroke") then
			add(descendant, { Transparency = 1 })
		elseif descendant:IsA("Frame") or descendant:IsA("ScrollingFrame") then
			add(descendant, { BackgroundTransparency = 1 })
		end
	end
	if instance:IsA("Frame") or instance:IsA("TextButton") then
		add(instance, { BackgroundTransparency = 1 })
	end
	task.delay(duration + 0.05, function()
		if done then done() end
	end)
end

-- Serves both `Element:Set(true)` and `Element.Set(true)`.
local function Method(element, fn)
	return function(a, ...)
		if a == element then
			return fn(...)
		end
		return fn(a, ...)
	end
end

local function GetGui()
	if type(gethui) == "function" then
		local ok, gui = pcall(gethui)
		if ok and gui then return gui end
	end
	local ok, coreGui = pcall(function() return game:GetService("CoreGui") end)
	if ok and coreGui then return coreGui end
	return LocalPlayer:WaitForChild("PlayerGui")
end

--=============================================================================
-- Window context
--=============================================================================

local Ctx = {}
Ctx.__index = Ctx

local Section
local NewSection
local CreateSub

function Ctx.new(library, config)
	config = config or {}
	local self = setmetatable({}, Ctx)

	self.library = library
	self.theme = library.Theme
	self.bindings = {}
	self.themeFns = {}
	self.categories = {}
	self.activeCategory = nil
	self.activeSub = nil
	self.currentPopupClose = nil
	self.alive = true
	self.minimized = false

	local gui = New("ScreenGui", {
		Name = "Skeptical",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 999,
		Parent = GetGui(),
	})
	self.gui = gui

	local holder = New("Frame", {
		Name = "Window",
		Size = UDim2.fromOffset(config.Width or WIDTH, config.Height or HEIGHT),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	self.holder = holder
	self.baseSize = holder.Size

	local scale = New("UIScale", { Scale = 1, Parent = holder })
	self.scale = scale

	local function updateScale()
		local camera = workspace.CurrentCamera
		local viewport = camera and camera.ViewportSize or Vector2.new(1280, 720)
		local factor = math.min(viewport.X / 1000, viewport.Y / 700)
		scale.Scale = math.clamp(factor, 0.5, 1)
	end
	updateScale()
	local camera = workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
	end

	for index = 1, 2 do
		local shadow = New("Frame", {
			Size = UDim2.new(1, 2 * index, 1, 4 + 6 * index),
			Position = UDim2.new(0, 0, 0, 3 * index),
			BackgroundColor3 = self.theme.Shadow,
			BackgroundTransparency = 1 - (0.2 / index),
			ZIndex = 0,
			Parent = holder,
		})
		Roundify(shadow, 14)
		self:Bind(shadow, "BackgroundColor3", "Shadow")
	end

	local main = New("Frame", {
		Name = "Main",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = self.theme.Window,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = holder,
	})
	Roundify(main, 10)
	self.main = main
	self:Bind(main, "BackgroundColor3", "Window")
	self.stroke = Outline(main, self.theme.Stroke, 1, 0.2)
	self:Bind(self.stroke, "Color", "Stroke")

	-- Header -----------------------------------------------------------------
	local header = New("Frame", {
		Name = "Header",
		Size = UDim2.new(1, 0, 0, HEADER),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = main,
	})
	self.header = header

	local title = Label({
		Size = UDim2.new(0, RAIL - 40, 0, 22),
		Position = UDim2.new(0, 26, 0, 20),
		Text = config.Title or "skeptical",
		TextSize = 17,
		Font = Enum.Font.GothamBold,
		TextColor3 = self.theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = header,
	})
	self:Bind(title, "TextColor3", "Text")
	self.titleLabel = title

	local subtitle = Label({
		Size = UDim2.new(0, RAIL - 40, 0, 14),
		Position = UDim2.new(0, 26, 0, 44),
		Text = config.Subtitle or ("v" .. library.Version),
		TextSize = 11,
		TextColor3 = self.theme.Muted,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = header,
	})
	self:Bind(subtitle, "TextColor3", "Muted")
	self.subtitleLabel = subtitle

	local tabStrip = New("Frame", {
		Name = "TopTabs",
		Size = UDim2.new(1, -(RAIL + 24), 0, 44),
		Position = UDim2.new(0, RAIL + 20, 0, 20),
		BackgroundTransparency = 1,
		ZIndex = 4,
		Parent = header,
	})
	local stripLayout = Instance.new("UIListLayout")
	stripLayout.FillDirection = Enum.FillDirection.Horizontal
	stripLayout.SortOrder = Enum.SortOrder.LayoutOrder
	stripLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	stripLayout.Padding = UDim.new(0, 26)
	stripLayout.Parent = tabStrip
	self.tabStrip = tabStrip

	-- Chrome (optional; off unless config.Chrome is true) ----------------------
	if config.Chrome == true then
		local function chromeButton(glyph, xOffset, danger)
			local button = New("TextButton", {
				Size = UDim2.fromOffset(22, 22),
				Position = UDim2.new(1, xOffset, 0, 22),
				AnchorPoint = Vector2.new(1, 0),
				BackgroundColor3 = self.theme.Elevated,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = glyph,
				Font = Enum.Font.GothamBold,
				TextSize = 13,
				TextColor3 = self.theme.SubText,
				ZIndex = 5,
				Parent = header,
			})
			Roundify(button, 6)
			local buttonStroke = Outline(button, self.theme.Stroke, 1, 1)
			button.MouseEnter:Connect(function()
				button.BackgroundTransparency = 0.2
				buttonStroke.Transparency = 0.4
				button.TextColor3 = danger and self.theme.Danger or self.theme.Text
			end)
			button.MouseLeave:Connect(function()
				button.BackgroundTransparency = 1
				buttonStroke.Transparency = 1
				button.TextColor3 = self.theme.SubText
			end)
			self:OnTheme(function(theme)
				button.BackgroundColor3 = theme.Elevated
				buttonStroke.Color = theme.Stroke
				if not danger then
					button.TextColor3 = theme.SubText
				end
			end)
			return button
		end

		local close = chromeButton("×", -18, true)
		local minimize = chromeButton("–", -46, false)
		self.closeButton = close
		self.minimizeButton = minimize
		close.MouseButton1Click:Connect(function() self:Close() end)
		minimize.MouseButton1Click:Connect(function() self:SetMinimized(not self.minimized) end)

		tabStrip.Size = UDim2.new(1, -(RAIL + 90), 0, 44)
	end

	local divider = New("Frame", {
		Size = UDim2.new(0, 1, 1, 0),
		Position = UDim2.new(0, RAIL, 0, 0),
		BackgroundColor3 = self.theme.StrokeSoft,
		ZIndex = 3,
		Parent = main,
	})
	self:Bind(divider, "BackgroundColor3", "StrokeSoft")

	-- Category rail ----------------------------------------------------------
	local rail = New("Frame", {
		Name = "Rail",
		Size = UDim2.new(0, RAIL, 1, -HEADER),
		Position = UDim2.new(0, 0, 0, HEADER),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = main,
	})
	self.rail = rail

	local railList = New("Frame", {
		Name = "Categories",
		Size = UDim2.new(1, -24, 0, 0),
		Position = UDim2.new(0, 12, 0, 12),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = rail,
	})
	Stack(railList, 2)
	self.railList = railList

	local footer = New("Frame", {
		Size = UDim2.new(1, -24, 0, 44),
		Position = UDim2.new(0, 12, 1, -52),
		BackgroundTransparency = 1,
		ZIndex = 3,
		Parent = rail,
	})
	self.footer = footer

	local themeButton = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = self.theme.Surface,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 3,
		Parent = footer,
	})
	Roundify(themeButton, 6)
	self:Bind(themeButton, "BackgroundColor3", "Surface")

	local swatch = New("Frame", {
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.new(0, 8, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = self.theme.Accent,
		ZIndex = 3,
		Parent = themeButton,
	})
	Roundify(swatch, 4)
	self:Bind(swatch, "BackgroundColor3", "Accent")

	local themeLabel = Label({
		Size = UDim2.new(1, -26, 1, 0),
		Position = UDim2.new(0, 22, 0, 0),
		Text = library.ThemeName .. " theme",
		TextSize = 10,
		TextColor3 = self.theme.Muted,
		ZIndex = 3,
		Parent = themeButton,
	})
	self:Bind(themeLabel, "TextColor3", "Muted")
	self.themeLabel = themeLabel

	local version = Label({
		Size = UDim2.new(1, 0, 0, 14),
		Position = UDim2.new(0, 8, 1, -16),
		Text = "skeptical · " .. library.Version,
		TextSize = 9,
		TextColor3 = self.theme.Muted,
		ZIndex = 3,
		Parent = footer,
	})
	self:Bind(version, "TextColor3", "Muted")

	themeButton.MouseEnter:Connect(function() themeButton.BackgroundTransparency = 0.55 end)
	themeButton.MouseLeave:Connect(function() themeButton.BackgroundTransparency = 1 end)
	themeButton.MouseButton1Click:Connect(function()
		local order = { "Dark", "Midnight", "Carbon", "Light" }
		local index = 1
		for i, name in ipairs(order) do
			if name == library.ThemeName then index = i end
		end
		library:SetTheme(order[index % #order + 1])
	end)

	-- Overlay layers ---------------------------------------------------------
	local particles = New("Frame", {
		Name = "Particles",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 55,
		Parent = main,
	})
	self.particleLayer = particles
	self.particlesEnabled = true
	self.particles = {
		burst = function(position, color, count)
			if not self.particlesEnabled then return end
			library:Burst({
				Parent = particles,
				X = position.X - particles.AbsolutePosition.X,
				Y = position.Y - particles.AbsolutePosition.Y,
				Color = color or library.ParticleColor or self.theme.Accent,
				Count = count,
			})
		end,
		ripple = function(position, color)
			if not self.particlesEnabled then return end
			library:Ripple(
				particles,
				Vector2.new(
					position.X - particles.AbsolutePosition.X,
					position.Y - particles.AbsolutePosition.Y
				),
				color or library.ParticleColor or self.theme.Accent
			)
		end,
	}
	self:RefreshParticles()

	local overlay = New("Frame", {
		Name = "Overlay",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		Visible = false,
		ClipsDescendants = false,
		ZIndex = 60,
		Parent = main,
	})
	self.overlay = overlay

	local scrim = New("TextButton", {
		Name = "Scrim",
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		Visible = false,
		ZIndex = 59,
		Parent = main,
	})
	self.scrim = scrim
	scrim.MouseButton1Click:Connect(function()
		if self.currentPopupClose then
			self.currentPopupClose()
		end
	end)

	-- Drag -------------------------------------------------------------------
	local dragging = false
	local dragStart = Vector2.new()
	local dragOrigin = UDim2.new()

	header.InputBegan:Connect(function(input)
		if isPrimary(input) then
			dragging = true
			dragStart = UserInputService:GetMouseLocation()
			dragOrigin = holder.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = UserInputService:GetMouseLocation() - dragStart
			holder.Position = UDim2.new(
				dragOrigin.X.Scale,
				dragOrigin.X.Offset + delta.X,
				dragOrigin.Y.Scale,
				dragOrigin.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if isPrimary(input) then
			dragging = false
		end
	end)

	if config.ToggleKey then
		UserInputService.InputBegan:Connect(function(input, processed)
			if processed then return end
			if input.KeyCode == config.ToggleKey then
				self:SetVisible(not holder.Visible)
			end
		end)
	end

	-- Entrance ---------------------------------------------------------------
	local target = self.baseSize
	holder.Size = UDim2.fromOffset(0, 0)
	Tween(holder, { Size = UDim2.new(target.X.Scale, target.X.Offset - 16, target.Y.Scale, target.Y.Offset - 10) }, 0.2):Play()
	task.delay(0.04, function()
		Tween(holder, { Size = target }, 0.26, Enum.EasingStyle.Quart):Play()
	end)

	return self
end

function Ctx:Bind(instance, property, key)
	table.insert(self.bindings, { instance = instance, property = property, key = key })
	instance[property] = self.theme[key]
end

function Ctx:OnTheme(fn)
	table.insert(self.themeFns, fn)
	fn(self.theme)
end

function Ctx:ApplyTheme(theme)
	self.theme = theme
	for _, binding in ipairs(self.bindings) do
		binding.instance[binding.property] = theme[binding.key]
	end
	for _, fn in ipairs(self.themeFns) do
		pcall(fn, theme)
	end
end

function Ctx:Flag(name, element)
	if not name then return end
	self.library.Flags[name] = element
end

function Ctx:OpenPopup(closeFn)
	if self.currentPopupClose and self.currentPopupClose ~= closeFn then
		self.currentPopupClose()
	end
	self.currentPopupClose = closeFn
	self.overlay.Visible = true
	self.scrim.Visible = true
end

function Ctx:ClosePopup()
	local closeFn = self.currentPopupClose
	self.currentPopupClose = nil
	self.overlay.Visible = false
	self.scrim.Visible = false
	if closeFn then closeFn() end
end

--=============================================================================
-- Top tabs (sub pages) and category rail
--=============================================================================

CreateSub = function(ctx, category, title)
	local sub = {
		title = tostring(title or category.title),
		sections = {},
		ctx = ctx,
		category = category,
	}
	sub.title = string.lower(sub.title)

	local scroller = New("ScrollingFrame", {
		Size = UDim2.new(1, -RAIL, 1, -HEADER),
		Position = UDim2.new(0, RAIL, 0, HEADER),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 2,
		ScrollBarImageColor3 = ctx.theme.Stroke,
		ScrollBarImageTransparency = 0.15,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		Visible = false,
		ZIndex = 3,
		Parent = ctx.main,
	})
	Pad(scroller, 14, 8, 18, 20)
	ctx:Bind(scroller, "ScrollBarImageColor3", "Stroke")

	local columns = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = scroller,
	})
	local left = New("Frame", {
		Size = UDim2.new(0.5, -9, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = columns,
	})
	Stack(left, 10)
	local right = New("Frame", {
		Size = UDim2.new(0.5, -9, 0, 0),
		Position = UDim2.new(0.5, 9, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		Parent = columns,
	})
	Stack(right, 10)

	sub.scroller = scroller
	sub.columns = columns
	sub.left = left
	sub.right = right

	table.insert(category.subs, sub)
	return sub
end

function Ctx:RenderSubTabs(category)
	for _, child in ipairs(self.tabStrip:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end

	category.buttons = {}
	for index, sub in ipairs(category.subs) do
		local button = New("TextButton", {
			Name = "Tab" .. index,
			Size = UDim2.new(0, 0, 0, 34),
			AutomaticSize = Enum.AutomaticSize.X,
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = sub.title,
			Font = Enum.Font.GothamMedium,
			TextSize = 13,
			TextColor3 = self.theme.SubText,
			TextXAlignment = Enum.TextXAlignment.Center,
			LayoutOrder = index,
			ZIndex = 5,
			Parent = self.tabStrip,
		})
		Pad(button, 0, 1, 0, 1)

		local underline = New("Frame", {
			Size = UDim2.new(1, -2, 0, 1),
			Position = UDim2.new(0, 1, 1, -3),
			BackgroundColor3 = self.theme.Accent,
			BackgroundTransparency = 1,
			ZIndex = 5,
			Parent = button,
		})
		self:Bind(underline, "BackgroundColor3", "Accent")

		local entry = { sub = sub, button = button, underline = underline }
		entry.render = function()
			local active = self.activeSub == sub
			button.TextColor3 = active and self.theme.Text or self.theme.SubText
			underline.BackgroundTransparency = active and 0.05 or 1
		end

		button.MouseEnter:Connect(function()
			if self.activeSub ~= sub then
				button.TextColor3 = self.theme.Text
			end
		end)
		button.MouseLeave:Connect(function()
			if self.activeSub ~= sub then
				button.TextColor3 = self.theme.SubText
			end
		end)
		button.MouseButton1Click:Connect(function()
			self:SelectSub(sub)
		end)

		table.insert(category.buttons, entry)
		entry.render()
	end
end

function Ctx:SelectSub(sub)
	if self.activeSub == sub then
		if self.activeCategory and self.activeCategory.buttons then
			for _, entry in ipairs(self.activeCategory.buttons) do
				entry.render()
			end
		end
		return
	end
	if self.activeSub then
		self.activeSub.scroller.Visible = false
	end
	self.activeSub = sub
	self.activeCategory.activeSub = sub
	sub.scroller.Visible = true
	sub.scroller.Position = UDim2.new(0, RAIL, 0, HEADER + 4)
	Tween(sub.scroller, { Position = UDim2.new(0, RAIL, 0, HEADER) }, 0.22, Enum.EasingStyle.Quart):Play()
	if self.activeCategory and self.activeCategory.buttons then
		for _, entry in ipairs(self.activeCategory.buttons) do
			entry.render()
		end
	end
	if self.currentPopupClose then
		self:ClosePopup()
	end
end

function Ctx:SelectCategory(category)
	if #category.subs == 0 then
		local placeholder = CreateSub(self, category, category.title)
		placeholder.placeholder = true
	end
	local changed = self.activeCategory ~= category
	self.activeCategory = category
	for _, cat in ipairs(self.categories) do
		cat.render()
	end
	self:RenderSubTabs(category)
	if changed or not self.activeSub or self.activeSub.category ~= category then
		self:SelectSub(category.activeSub or category.subs[1])
	else
		self:SelectSub(category.activeSub or category.subs[1])
	end
end

local function CreateCategory(ctx, config)
	local category = {
		title = string.lower(tostring(config.Title or "tab")),
		icon = config.Icon or "◆",
		subs = {},
		ctx = ctx,
	}

	local button = New("TextButton", {
		Name = category.title,
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = ctx.theme.Surface,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 3,
		Parent = ctx.railList,
	})
	Roundify(button, 7)

	local icon = Label({
		Size = UDim2.fromOffset(16, 16),
		Position = UDim2.new(0, 12, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = category.icon,
		TextSize = 12,
		TextColor3 = ctx.theme.Muted,
		ZIndex = 3,
		Parent = button,
	})

	local text = Label({
		Size = UDim2.new(1, -46, 1, 0),
		Position = UDim2.new(0, 36, 0, 0),
		Text = category.title,
		TextSize = 12,
		Font = Enum.Font.GothamMedium,
		TextColor3 = ctx.theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
		Parent = button,
	})
	ctx:Bind(text, "TextColor3", "SubText")

	local function paint(animated)
		local active = ctx.activeCategory == category
		icon.TextColor3 = active and ctx.theme.Accent or ctx.theme.Muted
		text.TextColor3 = active and ctx.theme.Text or ctx.theme.SubText
		if animated then
			Tween(button, { BackgroundTransparency = active and 0.7 or 1 }, 0.15):Play()
		else
			button.BackgroundTransparency = active and 0.7 or 1
		end
	end

	category.render = function()
		paint(true)
	end

	button.MouseEnter:Connect(function()
		if ctx.activeCategory ~= category then
			Tween(button, { BackgroundTransparency = 0.82 }, 0.12):Play()
			text.TextColor3 = ctx.theme.Text
		end
	end)
	button.MouseLeave:Connect(function()
		if ctx.activeCategory ~= category then
			Tween(button, { BackgroundTransparency = 1 }, 0.15):Play()
			text.TextColor3 = ctx.theme.SubText
		end
	end)
	button.MouseButton1Click:Connect(function()
		ctx:SelectCategory(category)
	end)

	ctx:OnTheme(function(theme)
		icon.TextColor3 = ctx.activeCategory == category and theme.Accent or theme.Muted
		text.TextColor3 = ctx.activeCategory == category and theme.Text or theme.SubText
		button.BackgroundColor3 = theme.Surface
	end)

	button.BackgroundColor3 = ctx.theme.Surface
	category.button = button
	table.insert(ctx.categories, category)
	ctx.activeCategory = ctx.activeCategory or category
	return category
end

--=============================================================================
-- Window
--=============================================================================

local Window = {}
Window.__index = Window

function Window:Tab(config)
	if type(config) == "string" then config = { Title = config } end
	config = config or {}
	local ctx = self.ctx
	local category = CreateCategory(ctx, config)

	local object = { Name = category.title, category = category, ctx = ctx }

	function object:Sub(subConfig)
		if type(subConfig) == "string" then subConfig = { Title = subConfig } end
		subConfig = subConfig or {}
		if #category.subs == 1 and category.subs[1].placeholder then
			local placeholder = category.subs[1]
			if ctx.activeSub == placeholder then
				ctx.activeSub = nil
			end
			placeholder.scroller:Destroy()
			category.subs = {}
		end
		local sub = CreateSub(ctx, category, subConfig.Title or category.title)
		if ctx.activeCategory == category then
			ctx:RenderSubTabs(category)
		end
		local subObject = { Name = sub.title, sub = sub, ctx = ctx }
		function subObject:Section(sectionConfig)
			return NewSection(ctx, sub, sectionConfig)
		end
		function subObject:Select()
			ctx:SelectCategory(category)
			ctx:SelectSub(sub)
		end
		subObject.Activate = subObject.Select
		return subObject
	end

	object.Page = object.Sub

	function object:Section(sectionConfig)
		local sub = category.defaultSub
		if not sub then
			if #category.subs == 1 and #category.subs[1].sections == 0 then
				sub = category.subs[1]
			else
				sub = CreateSub(ctx, category, category.title)
			end
			category.defaultSub = sub
		end
		return NewSection(ctx, sub, sectionConfig)
	end

	function object:Select()
		ctx:SelectCategory(category)
	end
	object.Activate = object.Select

	task.defer(function()
		if ctx.activeCategory == category and not ctx.activeSub then
			ctx:SelectCategory(category)
		end
	end)

	return object
end

function Window:SetVisible(visible)
	self.ctx:SetVisible(visible)
end

function Window:Toggle()
	self.ctx:SetVisible(not self.ctx.holder.Visible)
end

function Window:Minimize(minimized)
	if minimized == nil then minimized = not self.ctx.minimized end
	self.ctx:SetMinimized(minimized)
end

function Window:Close()
	self.ctx:Close()
end

function Window:SelectTab(name)
	name = string.lower(tostring(name))
	for _, category in ipairs(self.ctx.categories) do
		if category.title == name then
			self.ctx:SelectCategory(category)
			return true
		end
	end
	return false
end

function Window:GetConfig()
	return self.ctx.library:GetFlags()
end

function Window:LoadConfig(config)
	self.ctx.library:LoadFlags(config)
end

function Window:SetTitle(text)
	self.ctx.titleLabel.Text = string.lower(tostring(text))
end

function Window:SetSubtitle(text)
	self.ctx.subtitleLabel.Text = tostring(text)
end

function Window:SetTheme(name)
	self.ctx.library:SetTheme(name)
end

function Window:GetContext()
	return self.ctx
end

function Ctx:SetMinimized(minimized)
	if self.minimized == minimized then return end
	self.minimized = minimized
	self.rail.Visible = not minimized
	if self.activeCategory then
		for _, category in ipairs(self.categories) do
			for _, sub in ipairs(category.subs) do
				sub.scroller.Visible = (not minimized) and sub == self.activeSub
			end
		end
	end
	local target
	if minimized then
		target = UDim2.new(self.baseSize.X.Scale, self.baseSize.X.Offset - 10, 0, HEADER)
	else
		target = self.baseSize
		if self.activeSub then self.activeSub.scroller.Visible = true end
	end
	Tween(self.holder, { Size = target }, 0.24, Enum.EasingStyle.Quart):Play()
end

function Ctx:SetVisible(visible)
	self.holder.Visible = visible
	if visible then
		local target = self.baseSize
		if self.minimized then
			target = UDim2.new(target.X.Scale, target.X.Offset - 10, 0, HEADER)
		end
		self.holder.Size = UDim2.new(target.X.Scale, target.X.Offset - 10, target.Y.Scale, target.Y.Offset - 6)
		Tween(self.holder, { Size = target }, 0.24, Enum.EasingStyle.Quart):Play()
	end
end

function Ctx:Close()
	self.alive = false
	self.ambient = false
	FadeOut(self.main, 0.14, function()
		self.gui:Destroy()
		for index, window in ipairs(self.library.Windows) do
			if window.ctx == self then
				table.remove(self.library.Windows, index)
				break
			end
		end
		if #self.library.Windows == 0 then
			self.library.Gui = nil
		end
	end)
end

Skeptical.CreateWindow = function(self, config)
	config = config or {}
	local ctx = Ctx.new(self, config)
	local window = setmetatable({ ctx = ctx }, Window)
	table.insert(self.Windows, window)
	self.Gui = self.Gui or ctx.gui

	if not self.NotificationHost or not self.NotificationHost.Parent then
		self.NotificationHost = New("Frame", {
			Name = "Notifications",
			Size = UDim2.fromOffset(300, 0),
			Position = UDim2.new(1, -18, 0, 18),
			AnchorPoint = Vector2.new(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 500,
			Parent = ctx.gui,
		})
		Stack(self.NotificationHost, 8, Enum.HorizontalAlignment.Right)
	end

	if ctx.activeCategory then
		ctx:SelectCategory(ctx.activeCategory)
	end

	return window
end

function Skeptical:SetTheme(name)
	local theme = Themes[name]
	if not theme then
		return false, "Unknown theme: " .. tostring(name)
	end
	self.ThemeName = name
	self.Theme = theme
	for _, window in ipairs(self.Windows) do
		window.ctx:ApplyTheme(theme)
		if window.ctx.themeLabel then
			window.ctx.themeLabel.Text = name .. " theme"
		end
	end
	for _, fn in ipairs(self.globalThemeFns) do
		pcall(fn, theme)
	end
	return true
end

function Skeptical:GetTheme()
	return self.Theme
end
--=============================================================================
-- Cards and rows
--=============================================================================

Section = {}
Section.__index = Section

local NEW_SECTION
NEW_SECTION = function(ctx, sub, config)
	if type(config) == "string" then config = { Title = config } end
	config = config or {}
	local theme = ctx.theme
	local titleText = string.lower(tostring(config.Title or ""))
	local column = (#sub.sections % 2 == 0) and sub.left or sub.right
	local index = #sub.sections + 1

	local card = New("Frame", {
		Name = "Card" .. index,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = theme.Panel,
		ClipsDescendants = true,
		LayoutOrder = index,
		ZIndex = 3,
		Parent = column,
	})
	Roundify(card, 10)
	local stroke = Outline(card, theme.StrokeSoft, 1, 0.25)
	ctx:Bind(card, "BackgroundColor3", "Panel")
	ctx:Bind(stroke, "Color", "StrokeSoft")
	Pad(card, 6, 8, 9, 8)
	Stack(card, 0)

	local header = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = 0,
		ZIndex = 4,
		Parent = card,
	})

	local chevron = Label({
		Size = UDim2.fromOffset(10, 10),
		Position = UDim2.new(0, 2, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		Text = "▾",
		TextSize = 8,
		TextColor3 = theme.Muted,
		ZIndex = 5,
		Parent = header,
	})
	ctx:Bind(chevron, "TextColor3", "Muted")

	local titleWidth = math.min(#titleText, 30) * 6.0 + 12
	local lineStart = 18 + titleWidth + 8
	local line = New("Frame", {
		Size = UDim2.new(1, -(lineStart + 4), 0, 1),
		Position = UDim2.new(0, lineStart, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = theme.StrokeSoft,
		BackgroundTransparency = 0.2,
		ZIndex = 4,
		Parent = header,
	})
	ctx:Bind(line, "BackgroundColor3", "StrokeSoft")

	local title = Label({
		Size = UDim2.new(0, titleWidth, 1, 0),
		Position = UDim2.new(0, 18, 0, 0),
		Text = titleText,
		TextSize = 11,
		TextColor3 = theme.SubText,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = header,
	})
	ctx:Bind(title, "TextColor3", "SubText")

	local body = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		ZIndex = 4,
		Parent = card,
	})
	Stack(body, 0)

	local section = setmetatable({
		ctx = ctx,
		sub = sub,
		card = card,
		body = body,
		order = 0,
	}, Section)

	local open = true
	local storedHeight = 0
	local function setOpen(value)
		open = value
		Tween(chevron, { Rotation = value and 0 or -90 }, 0.18):Play()
		if value then
			body.Visible = true
			body.AutomaticSize = Enum.AutomaticSize.None
			body.Size = UDim2.new(1, 0, 0, 0)
			Tween(body, { Size = UDim2.new(1, 0, 0, storedHeight) }, 0.2):Play()
			task.delay(0.22, function()
				if open then
					body.AutomaticSize = Enum.AutomaticSize.Y
					body.Size = UDim2.new(1, 0, 0, 0)
				end
			end)
		else
			storedHeight = body.AbsoluteSize.Y
			body.AutomaticSize = Enum.AutomaticSize.None
			body.Size = UDim2.new(1, 0, 0, storedHeight)
			Tween(body, { Size = UDim2.new(1, 0, 0, 0) }, 0.18):Play()
			task.delay(0.2, function()
				if not open then body.Visible = false end
			end)
		end
	end

	header.MouseButton1Click:Connect(function()
		setOpen(not open)
	end)
	header.MouseEnter:Connect(function()
		chevron.TextColor3 = ctx.theme.Text
	end)
	header.MouseLeave:Connect(function()
		chevron.TextColor3 = ctx.theme.Muted
	end)

	section.SetOpen = function(_, value)
		setOpen(value ~= false)
	end

	table.insert(sub.sections, section)
	return section
end

NewSection = NEW_SECTION
setmetatable(Section, {
	__call = function(_, ctx, sub, config)
		return NEW_SECTION(ctx, sub, config)
	end,
})

local function AddRow(section, element, height)
	section.order = section.order + 1
	element.LayoutOrder = section.order
	element.Parent = section.body
	if height then
		element.Size = UDim2.new(1, 0, 0, height)
	end
	return element
end

local function Row(section, height)
	local ctx = section.ctx
	local row = New("TextButton", {
		Size = UDim2.new(1, 0, 0, height or 28),
		BackgroundColor3 = ctx.theme.Surface,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 4,
	})
	Roundify(row, 6)
	AddRow(section, row)
	row.MouseEnter:Connect(function()
		Tween(row, { BackgroundTransparency = 0.55 }, 0.12):Play()
	end)
	row.MouseLeave:Connect(function()
		Tween(row, { BackgroundTransparency = 1 }, 0.15):Play()
	end)
	return row
end

local function Chip(parent, text, ctx)
	local width = math.max(26, #tostring(text) * 5.6 + 14)
	local chip = New("Frame", {
		Size = UDim2.fromOffset(width, 16),
		Position = UDim2.new(1, -4, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = ctx.theme.Surface,
		BackgroundTransparency = 0.35,
		ZIndex = 5,
		Parent = parent,
	})
	Roundify(chip, 4)
	Outline(chip, ctx.theme.Stroke, 1, 0.35)
	Label({
		Size = UDim2.new(1, 0, 1, 0),
		Text = tostring(text),
		TextSize = 9,
		TextColor3 = ctx.theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 5,
		Parent = chip,
	})
	return chip
end

--=============================================================================
-- Elements
--=============================================================================

function Section:Label(config)
	if type(config) == "string" then config = { Text = config } end
	config = config or {}
	local ctx = self.ctx
	local row = New("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	AddRow(self, row)
	local text = Label({
		Size = UDim2.new(1, -20, 1, 0),
		Position = UDim2.new(0, 6, 0, 0),
		Text = config.Text or "",
		TextSize = 11,
		TextColor3 = ctx.theme.SubText,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 4,
		Parent = row,
	})
	ctx:Bind(text, "TextColor3", "SubText")
	if config.Value ~= nil then
		Label({
			Size = UDim2.new(1, -20, 1, 0),
			Position = UDim2.new(0, 6, 0, 0),
			Text = tostring(config.Value),
			TextSize = 11,
			TextColor3 = ctx.theme.Muted,
			TextXAlignment = Enum.TextXAlignment.Right,
			ZIndex = 4,
			Parent = row,
		})
	end
	local element = { Frame = row }
	element.SetText = Method(element, function(value)
		text.Text = tostring(value)
	end)
	return element
end

function Section:Paragraph(config)
	if type(config) == "string" then config = { Text = config } end
	config = config or {}
	local ctx = self.ctx
	local row = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	AddRow(self, row)
	Pad(row, 3, 6, 7, 6)
	local text = Label({
		Size = UDim2.new(1, 0, 0, 0),
		Text = config.Text or "",
		TextSize = 11,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextColor3 = ctx.theme.SubText,
		AutomaticSize = Enum.AutomaticSize.Y,
		ZIndex = 4,
		Parent = row,
	})
	ctx:Bind(text, "TextColor3", "SubText")
	local element = { Frame = row }
	element.SetText = Method(element, function(value)
		text.Text = tostring(value)
	end)
	return element
end

function Section:Divider()
	local ctx = self.ctx
	local row = New("Frame", {
		Size = UDim2.new(1, 0, 0, 9),
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	AddRow(self, row)
	local line = New("Frame", {
		Size = UDim2.new(1, -12, 0, 1),
		Position = UDim2.new(0, 6, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = ctx.theme.StrokeSoft,
		BackgroundTransparency = 0.3,
		ZIndex = 4,
		Parent = row,
	})
	ctx:Bind(line, "BackgroundColor3", "StrokeSoft")
	return { Frame = row }
end

function Section:Button(config)
	if type(config) == "string" then config = { Title = config } end
	config = config or {}
	local ctx = self.ctx
	local primary = config.Primary == true

	local button = New("TextButton", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundColor3 = primary and ctx.theme.Accent or ctx.theme.Surface,
		BackgroundTransparency = primary and 0 or 0.35,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 4,
	})
	Roundify(button, 7)
	local stroke = Outline(button, primary and ctx.theme.Accent or ctx.theme.Stroke, 1, primary and 1 or 0.35)
	local label = Label({
		Size = UDim2.new(1, -12, 1, 0),
		Position = UDim2.new(0, 6, 0, 0),
		Text = config.Title or "button",
		TextSize = 11,
		Font = Enum.Font.GothamMedium,
		TextColor3 = primary and ctx.theme.AccentText or ctx.theme.Text,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 4,
		Parent = button,
	})
	AddRow(self, button)

	local element = { locked = false }
	local clicked = config.Callback
	local pressPosition

	button.InputBegan:Connect(function(input)
		if isPrimary(input) then
			pressPosition = input.Position
		end
	end)
	button.MouseEnter:Connect(function()
		Tween(button, { BackgroundTransparency = primary and 0 or 0.15 }, 0.12):Play()
	end)
	button.MouseLeave:Connect(function()
		Tween(button, { BackgroundTransparency = primary and 0 or 0.35 }, 0.15):Play()
	end)
	button.MouseButton1Click:Connect(function()
		if element.locked then return end
		if pressPosition and ctx.particles then
			ctx.particles.burst(pressPosition, nil, 8)
			ctx.particles.ripple(pressPosition)
		end
		if clicked then
			task.spawn(function() pcall(clicked) end)
		end
	end)

	ctx:OnTheme(function(theme)
		button.BackgroundColor3 = primary and theme.Accent or theme.Surface
		stroke.Color = primary and theme.Accent or theme.Stroke
		label.TextColor3 = primary and theme.AccentText or theme.Text
	end)

	element.Frame = button
	element.SetText = Method(element, function(value)
		label.Text = tostring(value)
	end)
	element.Lock = Method(element, function()
		element.locked = true
		button.BackgroundTransparency = 0.6
	end)
	element.Unlock = Method(element, function()
		element.locked = false
		button.BackgroundTransparency = primary and 0 or 0.35
	end)
	element.OnClicked = Method(element, function(fn)
		clicked = fn
	end)
	return element
end

-- Checkbox toggle ------------------------------------------------------------
function Section:Toggle(config)
	config = config or {}
	local ctx = self.ctx
	local theme = ctx.theme
	local row = Row(self, 28)

	local box = New("Frame", {
		Size = UDim2.fromOffset(14, 14),
		Position = UDim2.new(0, 6, 0.5, 0),
		AnchorPoint = Vector2.new(0, 0.5),
		BackgroundColor3 = theme.Field,
		ZIndex = 5,
		Parent = row,
	})
	Roundify(box, 4)
	local stroke = Outline(box, theme.Stroke, 1, 0.1)
	local check = Label({
		Size = UDim2.new(1, 0, 1, 0),
		Text = "✓",
		TextSize = 9,
		Font = Enum.Font.GothamBold,
		TextColor3 = theme.AccentText,
		TextTransparency = 1,
		ZIndex = 5,
		Parent = box,
	})

	local titleLabel = Label({
		Size = UDim2.new(1, -40, 1, 0),
		Position = UDim2.new(0, 28, 0, 0),
		Text = config.Title or "toggle",
		TextSize = 12,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = row,
	})
	ctx:Bind(titleLabel, "TextColor3", "Text")

	if config.Tag then
		Chip(row, config.Tag, ctx)
	end

	local element = { Value = config.Value == true, locked = false }
	local state = { value = config.Value == true }
	local changed = config.Callback

	local function render()
		local now = ctx.theme
		local on = state.value
		box.BackgroundColor3 = on and now.Accent or now.Field
		box.BackgroundTransparency = 0
		stroke.Color = on and now.Accent or now.Stroke
		check.TextColor3 = now.AccentText
		check.TextTransparency = on and 0 or 1
	end

	local function set(value, silent)
		value = value and true or false
		if state.value == value then
			render()
			return
		end
		state.value = value
		element.Value = value
		render()
		if not silent and changed then
			task.spawn(function()
				local ok, err = pcall(changed, value)
				if not ok then warn("[Skeptical] Toggle callback error: " .. tostring(err)) end
			end)
		end
	end

	row.MouseButton1Click:Connect(function()
		if element.locked then return end
		set(not state.value)
	end)

	ctx:OnTheme(render)
	render()

	element.Frame = row
	element.Set = Method(element, function(value) set(value) end)
	element.Get = Method(element, function() return state.value end)
	element.Toggle = Method(element, function() set(not state.value) end)
	element.Lock = Method(element, function() element.locked = true end)
	element.Unlock = Method(element, function() element.locked = false end)
	element.OnChanged = Method(element, function(fn) changed = fn end)
	element.SetTitle = Method(element, function(value) titleLabel.Text = tostring(value) end)
	ctx:Flag(config.Flag, element)
	return element
end

-- Slider ---------------------------------------------------------------------
function Section:Slider(config)
	config = config or {}
	local ctx = self.ctx
	local theme = ctx.theme
	local row = Row(self, 40)

	local min = config.Min or 0
	local max = config.Max or 100
	local step = config.Step
	local decimals = config.Decimals or ((step and step < 1) and 2 or 0)
	local value = math.clamp(config.Value or min, min, max)

	local label = Label({
		Size = UDim2.new(1, -90, 0, 14),
		Position = UDim2.new(0, 6, 0, 5),
		Text = config.Title or "slider",
		TextSize = 12,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = row,
	})
	ctx:Bind(label, "TextColor3", "Text")

	local valueLabel = Label({
		Size = UDim2.new(0, 80, 0, 14),
		Position = UDim2.new(1, -84, 0, 5),
		Text = FormatValue(value, decimals) .. (config.Suffix or ""),
		TextSize = 11,
		TextColor3 = theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 5,
		Parent = row,
	})
	ctx:Bind(valueLabel, "TextColor3", "Muted")

	local track = New("Frame", {
		Size = UDim2.new(1, -12, 0, 5),
		Position = UDim2.new(0, 6, 0, 27),
		BackgroundColor3 = theme.Elevated,
		ZIndex = 5,
		Parent = row,
	})
	Roundify(track, 3)
	ctx:Bind(track, "BackgroundColor3", "Elevated")

	local fill = New("Frame", {
		Size = UDim2.new(0, 0, 1, 0),
		BackgroundColor3 = theme.AccentSoft,
		ZIndex = 5,
		Parent = track,
	})
	Roundify(fill, 3)
	ctx:Bind(fill, "BackgroundColor3", "AccentSoft")

	local knob = New("Frame", {
		Size = UDim2.fromOffset(9, 9),
		Position = UDim2.new(0, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = theme.Accent,
		ZIndex = 6,
		Parent = track,
	})
	Roundify(knob, 5)
	ctx:Bind(knob, "BackgroundColor3", "Accent")

	local changed = config.Callback
	local element = { locked = false, Value = value }
	local dragging = false

	local function quantize(raw)
		raw = math.clamp(raw, min, max)
		if step and step > 0 then
			raw = min + math.floor((raw - min) / step + 0.5) * step
			raw = math.clamp(raw, min, max)
		end
		return Round(raw, math.max(decimals, 3))
	end

	local function render()
		local ratio = (max - min) == 0 and 0 or (value - min) / (max - min)
		Tween(fill, { Size = UDim2.new(ratio, 0, 1, 0) }, 0.1, Enum.EasingStyle.Quart):Play()
		Tween(knob, { Position = UDim2.new(ratio, 0, 0.5, 0) }, 0.1, Enum.EasingStyle.Quart):Play()
		valueLabel.Text = FormatValue(value, decimals) .. (config.Suffix or "")
	end

	local function set(raw, silent)
		local nextValue = quantize(raw)
		if nextValue == value then return end
		value = nextValue
		element.Value = value
		render()
		if not silent and changed then
			task.spawn(function()
				local ok, err = pcall(changed, value)
				if not ok then warn("[Skeptical] Slider callback error: " .. tostring(err)) end
			end)
		end
	end

	local function ratioFromX(x)
		local width = track.AbsoluteSize.X
		if width <= 0 then return 0 end
		return math.clamp((x - track.AbsolutePosition.X) / width, 0, 1)
	end

	for _, target in ipairs({ track, fill, knob }) do
		target.InputBegan:Connect(function(input)
			if element.locked then return end
			if isPrimary(input) then
				dragging = true
				set(min + (max - min) * ratioFromX(input.Position.X))
			end
		end)
	end

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			set(min + (max - min) * ratioFromX(input.Position.X))
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if isPrimary(input) then dragging = false end
	end)

	render()

	element.Frame = row
	element.Set = Method(element, function(raw) set(raw, true) end)
	element.Get = Method(element, function() return value end)
	element.Lock = Method(element, function() element.locked = true end)
	element.Unlock = Method(element, function() element.locked = false end)
	element.OnChanged = Method(element, function(fn) changed = fn end)
	element.SetTitle = Method(element, function(text) label.Text = tostring(text) end)
	ctx:Flag(config.Flag, element)
	return element
end

-- Dropdown -------------------------------------------------------------------
function Section:Dropdown(config)
	config = config or {}
	local ctx = self.ctx
	local theme = ctx.theme
	local multi = config.Multi == true
	local row = Row(self, 54)

	local label = Label({
		Size = UDim2.new(1, -12, 0, 14),
		Position = UDim2.new(0, 6, 0, 4),
		Text = config.Title or "dropdown",
		TextSize = 12,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = row,
	})
	ctx:Bind(label, "TextColor3", "Text")

	local field = New("Frame", {
		Size = UDim2.new(1, -12, 0, 28),
		Position = UDim2.new(0, 6, 0, 22),
		BackgroundColor3 = theme.Field,
		ZIndex = 5,
		Parent = row,
	})
	Roundify(field, 7)
	local fieldStroke = Outline(field, theme.Stroke, 1, 0.15)
	ctx:Bind(field, "BackgroundColor3", "Field")
	ctx:Bind(fieldStroke, "Color", "Stroke")

	local display = Label({
		Size = UDim2.new(1, -34, 1, 0),
		Position = UDim2.new(0, 10, 0, 0),
		Text = "select",
		TextSize = 11,
		TextColor3 = theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = field,
	})
	ctx:Bind(display, "TextColor3", "SubText")

	local chevron = Label({
		Size = UDim2.new(0, 14, 1, 0),
		Position = UDim2.new(1, -20, 0, 0),
		Text = "▾",
		TextSize = 9,
		TextColor3 = theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		ZIndex = 5,
		Parent = field,
	})
	ctx:Bind(chevron, "TextColor3", "Muted")

	local options = {}
	local function normalize(list)
		local out = {}
		for _, option in ipairs(list or {}) do
			if type(option) == "table" then
				local optionTitle = option.Title
				if optionTitle == nil then optionTitle = option[1] end
				local optionValue = option.Value
				if optionValue == nil then optionValue = optionTitle end
				table.insert(out, { title = tostring(optionTitle or ""), value = optionValue })
			else
				table.insert(out, { title = tostring(option), value = option })
			end
		end
		return out
	end
	options = normalize(config.Options or config.Items)

	local selected = {}
	if multi then
		for _, option in ipairs(options) do selected[option.value] = false end
		if type(config.Value) == "table" then
			for _, value in ipairs(config.Value) do selected[value] = true end
		end
	elseif config.Value ~= nil then
		selected[config.Value] = true
	end

	local element = { locked = false }
	local changed = config.Callback
	local popup
	local open = false
	local close
	local renderers = {}

	local function selectedTitles()
		local titles = {}
		for _, option in ipairs(options) do
			if selected[option.value] then table.insert(titles, option.title) end
		end
		return titles
	end

	local function refreshDisplay()
		local titles = selectedTitles()
		if #titles == 0 then
			display.Text = "select"
			display.TextColor3 = ctx.theme.Muted
		elseif multi then
			display.Text = #titles == 1 and titles[1] or (#titles .. " selected")
			display.TextColor3 = ctx.theme.Text
		else
			display.Text = titles[1]
			display.TextColor3 = ctx.theme.Text
		end
	end

	local function buildList()
		if popup then popup:Destroy() end
		renderers = {}
		local now = ctx.theme
		local width = math.max(180, row.AbsoluteSize.X)
		local height = math.min(#options * 28 + 10, 196)

		popup = New("Frame", {
			Size = UDim2.new(0, width, 0, 0),
			BackgroundColor3 = now.Panel,
			ClipsDescendants = true,
			Visible = true,
			ZIndex = 62,
			Parent = ctx.overlay,
		})
		Roundify(popup, 8)
		Outline(popup, now.Stroke, 1, 0.1)

		local list = New("ScrollingFrame", {
			Size = UDim2.new(1, -10, 1, -10),
			Position = UDim2.new(0, 5, 0, 5),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = now.Stroke,
			CanvasSize = UDim2.new(0, 0, 0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			ZIndex = 62,
			Parent = popup,
		})
		Stack(list, 1)

		for index, option in ipairs(options) do
			local optionRow = New("TextButton", {
				Size = UDim2.new(1, 0, 0, 27),
				BackgroundColor3 = now.Surface,
				BackgroundTransparency = 1,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = index,
				ZIndex = 62,
				Parent = list,
			})
			Roundify(optionRow, 5)

			local optionText = Label({
				Size = UDim2.new(1, -30, 1, 0),
				Position = UDim2.new(0, 10, 0, 0),
				Text = option.title,
				TextSize = 11,
				TextColor3 = now.SubText,
				TextTruncate = Enum.TextTruncate.AtEnd,
				ZIndex = 62,
				Parent = optionRow,
			})

			local mark = Label({
				Size = UDim2.new(0, 16, 1, 0),
				Position = UDim2.new(1, -20, 0, 0),
				Text = "✓",
				TextSize = 10,
				Font = Enum.Font.GothamBold,
				TextColor3 = now.Accent,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTransparency = 1,
				ZIndex = 62,
				Parent = optionRow,
			})

			local function renderOption()
				local isSelected = selected[option.value] == true
				optionText.TextColor3 = isSelected and ctx.theme.Text or ctx.theme.SubText
				mark.TextColor3 = ctx.theme.Accent
				mark.TextTransparency = isSelected and 0 or 1
			end

			optionRow.MouseEnter:Connect(function()
				Tween(optionRow, { BackgroundTransparency = 0.5 }, 0.12):Play()
			end)
			optionRow.MouseLeave:Connect(function()
				Tween(optionRow, { BackgroundTransparency = 1 }, 0.15):Play()
			end)
			optionRow.MouseButton1Click:Connect(function()
				if element.locked then return end
				if multi then
					selected[option.value] = not selected[option.value]
					refreshDisplay()
					for _, render in ipairs(renderers) do render() end
					if changed then
						local values = {}
						for _, candidate in ipairs(options) do
							if selected[candidate.value] then table.insert(values, candidate.value) end
						end
						task.spawn(function() pcall(changed, values) end)
					end
				else
					for _, candidate in ipairs(options) do selected[candidate.value] = false end
					selected[option.value] = true
					refreshDisplay()
					for _, render in ipairs(renderers) do render() end
					close()
					if changed then
						task.spawn(function() pcall(changed, option.value) end)
					end
				end
			end)

			table.insert(renderers, renderOption)
			renderOption()
		end
	end

	local function position()
		local mainAbs = ctx.main.AbsolutePosition
		local mainSize = ctx.main.AbsoluteSize
		local fieldAbs = field.AbsolutePosition
		local popupWidth = math.max(180, row.AbsoluteSize.X)
		local popupHeight = math.min(#options * 28 + 10, 196)
		local x = math.clamp(fieldAbs.X - mainAbs.X, 6, math.max(6, mainSize.X - popupWidth - 6))
		local below = (fieldAbs.Y - mainAbs.Y) + field.AbsoluteSize.Y + 4
		local y = below
		if below + popupHeight > mainSize.Y - 6 then
			y = math.max(6, (fieldAbs.Y - mainAbs.Y) - popupHeight - 4)
		end
		popup.Position = UDim2.fromOffset(x, y)
		Tween(popup, { Size = UDim2.new(0, popupWidth, 0, popupHeight) }, 0.16, Enum.EasingStyle.Quart):Play()
	end

	close = function()
		if not open then return end
		open = false
		Tween(chevron, { Rotation = 0 }, 0.16):Play()
		if popup then
			local dying = popup
			popup = nil
			Tween(dying, { Size = UDim2.new(0, dying.AbsoluteSize.X, 0, 0) }, 0.13, Enum.EasingStyle.Quart):Play()
			task.delay(0.15, function()
				if dying then dying:Destroy() end
			end)
		end
		ctx.currentPopupClose = nil
		ctx.overlay.Visible = false
		ctx.scrim.Visible = false
	end

	local function togglePopup()
		if element.locked then return end
		if open then
			close()
			return
		end
		buildList()
		open = true
		position()
		Tween(chevron, { Rotation = 180 }, 0.16):Play()
		ctx:OpenPopup(close)
	end

	row.MouseButton1Click:Connect(togglePopup)

	ctx:OnTheme(function()
		refreshDisplay()
	end)
	refreshDisplay()

	element.setter = function(value)
		if multi then
			for _, option in ipairs(options) do selected[option.value] = false end
			if type(value) == "table" then
				for _, item in ipairs(value) do selected[item] = true end
			end
		else
			for _, option in ipairs(options) do selected[option.value] = false end
			if value ~= nil then selected[value] = true end
		end
		refreshDisplay()
		for _, render in ipairs(renderers) do render() end
	end

	element.Frame = row
	element.Set = Method(element, function(value) element.setter(value) end)
	element.Get = Method(element, function()
		if not multi then
			for _, option in ipairs(options) do
				if selected[option.value] then return option.value end
			end
			return nil
		end
		local values = {}
		for _, option in ipairs(options) do
			if selected[option.value] then table.insert(values, option.value) end
		end
		return values
	end)
	element.Lock = Method(element, function() element.locked = true end)
	element.Unlock = Method(element, function() element.locked = false end)
	element.OnChanged = Method(element, function(fn) changed = fn end)
	element.SetOptions = Method(element, function(newOptions)
		options = normalize(newOptions)
		if open then
			close()
			togglePopup()
		end
		refreshDisplay()
	end)
	ctx:Flag(config.Flag, element)
	return element
end

-- Input ----------------------------------------------------------------------
function Section:Input(config)
	config = config or {}
	local ctx = self.ctx
	local theme = ctx.theme
	local row = Row(self, 54)

	local label = Label({
		Size = UDim2.new(1, -12, 0, 14),
		Position = UDim2.new(0, 6, 0, 4),
		Text = config.Title or "input",
		TextSize = 12,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = row,
	})
	ctx:Bind(label, "TextColor3", "Text")

	local box = New("TextBox", {
		Size = UDim2.new(1, -12, 0, 28),
		Position = UDim2.new(0, 6, 0, 22),
		BackgroundColor3 = theme.Field,
		BorderSizePixel = 0,
		Font = Enum.Font.Gotham,
		TextSize = 11,
		TextColor3 = theme.Text,
		TextXAlignment = Enum.TextXAlignment.Left,
		PlaceholderText = config.Placeholder or "type here",
		PlaceholderColor3 = theme.Muted,
		ClearTextOnFocus = false,
		Text = config.Value or "",
		ZIndex = 5,
		Parent = row,
	})
	Roundify(box, 7)
	Pad(box, 0, 10, 0, 10)
	local boxStroke = Outline(box, theme.Stroke, 1, 0.15)
	ctx:Bind(box, "BackgroundColor3", "Field")
	ctx:Bind(boxStroke, "Color", "Stroke")

	local element = { locked = false }
	local changed = config.Callback

	box.Focused:Connect(function()
		Tween(boxStroke, { Color = theme.Accent, Transparency = 0 }, 0.14):Play()
	end)
	box.FocusLost:Connect(function(enterPressed)
		Tween(boxStroke, { Color = ctx.theme.Stroke, Transparency = 0.15 }, 0.14):Play()
		if not enterPressed and config.CommitOnBlur ~= true then return end
		if changed then
			task.spawn(function() pcall(changed, box.Text, enterPressed) end)
		end
	end)

	ctx:OnTheme(function(theme)
		box.TextColor3 = theme.Text
		box.PlaceholderColor3 = theme.Muted
		box.BackgroundColor3 = theme.Field
		boxStroke.Color = theme.Stroke
		label.TextColor3 = theme.Text
	end)

	element.Frame = row
	element.Set = Method(element, function(value)
		box.Text = tostring(value)
	end)
	element.Get = Method(element, function() return box.Text end)
	element.SetPlaceholder = Method(element, function(value)
		box.PlaceholderText = tostring(value)
	end)
	element.Lock = Method(element, function()
		element.locked = true
		box.TextEditable = false
		box.TextTransparency = 0.4
	end)
	element.Unlock = Method(element, function()
		element.locked = false
		box.TextEditable = true
		box.TextTransparency = 0
	end)
	element.OnChanged = Method(element, function(fn) changed = fn end)
	ctx:Flag(config.Flag, element)
	return element
end

-- Keybind --------------------------------------------------------------------
function Section:Keybind(config)
	config = config or {}
	local ctx = self.ctx
	local theme = ctx.theme
	local row = Row(self, 32)

	local label = Label({
		Size = UDim2.new(1, -110, 1, 0),
		Position = UDim2.new(0, 6, 0, 0),
		Text = config.Title or "keybind",
		TextSize = 12,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = row,
	})
	ctx:Bind(label, "TextColor3", "Text")

	local field = New("TextButton", {
		Size = UDim2.fromOffset(92, 22),
		Position = UDim2.new(1, -6, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = theme.Field,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 5,
		Parent = row,
	})
	Roundify(field, 6)
	local fieldStroke = Outline(field, theme.Stroke, 1, 0.15)
	ctx:Bind(field, "BackgroundColor3", "Field")
	ctx:Bind(fieldStroke, "Color", "Stroke")

	local keyText = Label({
		Size = UDim2.new(1, -8, 1, 0),
		Position = UDim2.new(0, 4, 0, 0),
		Text = "none",
		TextSize = 10,
		Font = Enum.Font.GothamMedium,
		TextColor3 = theme.SubText,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 5,
		Parent = field,
	})

	local element = { locked = false }
	local listening = false
	local justCaptured = false
	local bind = config.Value
	local changed = config.Callback

	local function render()
		if listening then
			keyText.Text = "…"
			keyText.TextColor3 = ctx.theme.Accent
			fieldStroke.Color = ctx.theme.Accent
			fieldStroke.Transparency = 0
			return
		end
		keyText.TextColor3 = bind and ctx.theme.Text or ctx.theme.Muted
		keyText.Text = bind and bind.Name or "none"
		fieldStroke.Color = ctx.theme.Stroke
		fieldStroke.Transparency = 0.15
	end

	local function set(value, silent)
		if value == Enum.KeyCode.Backspace or value == Enum.KeyCode.Delete then
			value = nil
		end
		bind = value
		render()
		if not silent and changed then
			task.spawn(function() pcall(changed, value) end)
		end
	end

	field.MouseButton1Click:Connect(function()
		if element.locked then return end
		if justCaptured then return end
		listening = not listening
		render()
	end)

	UserInputService.InputBegan:Connect(function(input, processed)
		if not listening then return end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Escape then
				listening = false
				render()
				return
			end
			if processed then return end
			listening = false
			set(input.KeyCode)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.MouseButton3 then
			listening = false
			set(input.UserInputType)
		elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
			if processed then return end
			justCaptured = true
			listening = false
			set(input.UserInputType)
			task.delay(0.25, function() justCaptured = false end)
		end
	end)

	render()

	element.Frame = row
	element.Set = Method(element, function(value) set(value) end)
	element.Get = Method(element, function() return bind end)
	element.Lock = Method(element, function() element.locked = true end)
	element.Unlock = Method(element, function() element.locked = false end)
	element.OnChanged = Method(element, function(fn) changed = fn end)
	ctx:Flag(config.Flag, element)
	return element
end

-- Color picker ---------------------------------------------------------------
function Section:ColorPicker(config)
	config = config or {}
	local ctx = self.ctx
	local theme = ctx.theme
	local row = Row(self, 30)

	local label = Label({
		Size = UDim2.new(1, -40, 1, 0),
		Position = UDim2.new(0, 6, 0, 0),
		Text = config.Title or "color",
		TextSize = 12,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 5,
		Parent = row,
	})
	ctx:Bind(label, "TextColor3", "Text")

	local swatch = New("Frame", {
		Size = UDim2.fromOffset(20, 20),
		Position = UDim2.new(1, -6, 0.5, 0),
		AnchorPoint = Vector2.new(1, 0.5),
		BackgroundColor3 = config.Value or theme.Accent,
		ZIndex = 5,
		Parent = row,
	})
	Roundify(swatch, 4)
	Outline(swatch, theme.Stroke, 1, 0.15)

	local h, s, v = Color3.toHSV(config.Value or theme.Accent)
	local element = { locked = false }
	local changed = config.Callback

	local popup, sv, svWhite, svBlack, svCursor, hueStrip, hueCursor, hexBox
	local open, dragSV, dragHue = false, false, false
	local updateSV, updateHue

	local function attachInput(targets, onDrag)
		for _, target in ipairs(targets) do
			target.InputBegan:Connect(function(input)
				if not isPrimary(input) then return end
				onDrag(input.Position.X, input.Position.Y)
			end)
		end
	end

	local function color()
		return Color3.fromHSV(h, s, v)
	end

	local function render()
		swatch.BackgroundColor3 = color()
		if not popup then return end
		sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
		svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
		hueCursor.Position = UDim2.new(h, 0, 0.5, 0)
		if not hexBox:IsFocused() then
			hexBox.Text = Hex(color())
		end
	end

	local function setColor(nextColor, silent)
		h, s, v = Color3.toHSV(nextColor)
		render()
		if not silent and changed then
			task.spawn(function()
				local ok, err = pcall(changed, color())
				if not ok then warn("[Skeptical] ColorPicker callback error: " .. tostring(err)) end
			end)
		end
	end

	updateSV = function(x, y)
		local size = sv.AbsoluteSize
		local pos = sv.AbsolutePosition
		if size.X <= 0 or size.Y <= 0 then return end
		s = math.clamp((x - pos.X) / size.X, 0, 1)
		v = 1 - math.clamp((y - pos.Y) / size.Y, 0, 1)
		render()
		if changed then
			task.spawn(function() pcall(changed, color()) end)
		end
	end

	updateHue = function(x)
		local size = hueStrip.AbsoluteSize
		if size.X <= 0 then return end
		h = math.clamp((x - hueStrip.AbsolutePosition.X) / size.X, 0, 1)
		render()
		if changed then
			task.spawn(function() pcall(changed, color()) end)
		end
	end

	local function buildPopup()
		if popup then popup:Destroy() end
		local now = ctx.theme
		local width = 232
		popup = New("Frame", {
			Size = UDim2.new(0, width, 0, 0),
			BackgroundColor3 = now.Panel,
			ClipsDescendants = true,
			ZIndex = 62,
			Parent = ctx.overlay,
		})
		Roundify(popup, 9)
		Outline(popup, now.Stroke, 1, 0.1)

		sv = New("Frame", {
			Size = UDim2.new(1, -20, 0, 104),
			Position = UDim2.new(0, 10, 0, 10),
			BackgroundColor3 = Color3.fromHSV(h, 1, 1),
			ClipsDescendants = true,
			ZIndex = 62,
			Parent = popup,
		})
		Roundify(sv, 6)

		svWhite = New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			BackgroundTransparency = 0.02,
			ZIndex = 62,
			Parent = sv,
		})
		local whiteGradient = Instance.new("UIGradient")
		whiteGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0),
			NumberSequenceKeypoint.new(1, 1),
		})
		whiteGradient.Parent = svWhite

		svBlack = New("Frame", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundColor3 = Color3.fromRGB(0, 0, 0),
			ZIndex = 62,
			Parent = sv,
		})
		local blackGradient = Instance.new("UIGradient")
		blackGradient.Rotation = 90
		blackGradient.Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(1, 0),
		})
		blackGradient.Parent = svBlack

		svCursor = New("Frame", {
			Size = UDim2.fromOffset(12, 12),
			Position = UDim2.new(s, 0, 1 - v, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			ZIndex = 63,
			Parent = sv,
		})
		Roundify(svCursor, 6)
		Outline(svCursor, Color3.new(1, 1, 1), 2, 0.05)

		hueStrip = New("Frame", {
			Size = UDim2.new(1, -20, 0, 10),
			Position = UDim2.new(0, 10, 0, 122),
			BackgroundColor3 = Color3.fromRGB(255, 0, 0),
			ZIndex = 62,
			Parent = popup,
		})
		Roundify(hueStrip, 5)
		local hueGradient = Instance.new("UIGradient")
		hueGradient.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0 / 6, Color3.fromRGB(255, 0, 0)),
			ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
			ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
			ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
			ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
			ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0)),
		})
		hueGradient.Parent = hueStrip

		hueCursor = New("Frame", {
			Size = UDim2.fromOffset(4, 14),
			Position = UDim2.new(h, 0, 0.5, 0),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = Color3.fromRGB(255, 255, 255),
			ZIndex = 63,
			Parent = popup,
		})
		Roundify(hueCursor, 2)
		Outline(hueCursor, Color3.fromRGB(0, 0, 0), 1, 0.6)

		attachInput({ sv, svWhite, svBlack, svCursor }, function(x, y)
			dragSV = true
			updateSV(x, y)
		end)
		attachInput({ hueStrip, hueCursor }, function(x)
			dragHue = true
			updateHue(x)
		end)

		hexBox = New("TextBox", {
			Size = UDim2.new(1, -20, 0, 26),
			Position = UDim2.new(0, 10, 0, 140),
			BackgroundColor3 = now.Field,
			BorderSizePixel = 0,
			Font = Enum.Font.GothamMedium,
			TextSize = 10,
			TextColor3 = now.Text,
			Text = Hex(color()),
			TextXAlignment = Enum.TextXAlignment.Center,
			ClearTextOnFocus = false,
			ZIndex = 62,
			Parent = popup,
		})
		Roundify(hexBox, 6)
		Outline(hexBox, now.Stroke, 1, 0.15)

		hexBox.FocusLost:Connect(function()
			local ok, parsed = pcall(Color3.fromHex, hexBox.Text)
			if ok and parsed then
				setColor(parsed)
			else
				hexBox.Text = Hex(color())
			end
		end)

		render()
		return 176
	end

	local function position(popupHeight)
		local mainAbs = ctx.main.AbsolutePosition
		local mainSize = ctx.main.AbsoluteSize
		local rowAbs = row.AbsolutePosition
		local popupWidth = 232
		local x = math.clamp(rowAbs.X - mainAbs.X + row.AbsoluteSize.X - popupWidth, 6, math.max(6, mainSize.X - popupWidth - 6))
		local below = (rowAbs.Y - mainAbs.Y) + row.AbsoluteSize.Y + 4
		local y = below
		if below + popupHeight > mainSize.Y - 6 then
			y = math.max(6, (rowAbs.Y - mainAbs.Y) - popupHeight - 4)
		end
		popup.Position = UDim2.fromOffset(x, y)
		Tween(popup, { Size = UDim2.new(0, popupWidth, 0, popupHeight) }, 0.16, Enum.EasingStyle.Quart):Play()
	end

	local function close()
		if not open then return end
		open = false
		dragSV = false
		dragHue = false
		if popup then
			local dying = popup
			popup = nil
			Tween(dying, { Size = UDim2.new(0, dying.AbsoluteSize.X, 0, 0) }, 0.13, Enum.EasingStyle.Quart):Play()
			task.delay(0.15, function()
				if dying then dying:Destroy() end
			end)
		end
		ctx.currentPopupClose = nil
		ctx.overlay.Visible = false
		ctx.scrim.Visible = false
	end

	local function togglePopup()
		if element.locked then return end
		if open then
			close()
			return
		end
		open = true
		position(buildPopup())
		ctx:OpenPopup(close)
	end

	row.MouseButton1Click:Connect(togglePopup)

	UserInputService.InputChanged:Connect(function(input)
		if not popup then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
		if dragSV then
			updateSV(input.Position.X, input.Position.Y)
		elseif dragHue then
			updateHue(input.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if isPrimary(input) then
			dragSV = false
			dragHue = false
		end
	end)

	ctx:OnTheme(render)
	render()

	element.Frame = row
	element.Set = Method(element, function(value) setColor(value, true) end)
	element.Get = Method(element, function() return color() end)
	element.GetHex = Method(element, function() return Hex(color()) end)
	element.Lock = Method(element, function() element.locked = true end)
	element.Unlock = Method(element, function() element.locked = false end)
	element.OnChanged = Method(element, function(fn) changed = fn end)
	ctx:Flag(config.Flag, element)
	return element
end

-- Custom surfaces ------------------------------------------------------------
function Section:Container(config)
	config = config or {}
	local ctx = self.ctx
	local frame = New("Frame", {
		Size = UDim2.new(1, 0, 0, config.Height or 64),
		BackgroundColor3 = config.Background or ctx.theme.Field,
		BackgroundTransparency = config.Transparency or 0.35,
		ClipsDescendants = config.Clip ~= false,
		ZIndex = 4,
	})
	Roundify(frame, config.Radius or 8)
	if config.Stroke ~= false then
		local stroke = Outline(frame, ctx.theme.StrokeSoft, 1, 0.2)
		ctx:Bind(stroke, "Color", "StrokeSoft")
	end
	ctx:Bind(frame, "BackgroundColor3", "Field")
	AddRow(self, frame)
	return frame
end

function Section:Grid(config)
	config = config or {}
	local grid = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	local layout = Instance.new("UIGridLayout")
	layout.CellSize = config.CellSize or UDim2.fromOffset(44, 44)
	layout.CellPadding = config.Gap or UDim2.fromOffset(5, 5)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.FillDirectionMaxCells = config.Columns or 6
	layout.Parent = grid
	AddRow(self, grid)
	return grid
end

function Section:Custom(config, build)
	if type(config) == "function" then
		build = config
		config = {}
	end
	config = config or {}
	local ctx = self.ctx
	local frame = New("Frame", {
		Size = UDim2.new(1, 0, 0, config.Height or 0),
		AutomaticSize = config.Height and Enum.AutomaticSize.None or Enum.AutomaticSize.Y,
		BackgroundTransparency = config.Transparency or 1,
		ClipsDescendants = config.Clip == true,
		ZIndex = 4,
	})
	if config.Background ~= nil then
		if type(config.Background) == "string" then
			frame.BackgroundColor3 = ctx.theme[config.Background] or ctx.theme.Surface
			ctx:Bind(frame, "BackgroundColor3", config.Background)
		else
			frame.BackgroundColor3 = config.Background
		end
		Roundify(frame, config.Radius or 8)
	end
	AddRow(self, frame)
	if build then build(frame, ctx) end
	return frame
end

function Section:Space(height)
	local spacer = New("Frame", {
		Size = UDim2.new(1, 0, 0, height or 6),
		BackgroundTransparency = 1,
		ZIndex = 4,
	})
	AddRow(self, spacer)
	return spacer
end

function Section:Row(height)
	local row = Row(self, height)
	return row
end
--=============================================================================
-- Notifications
--=============================================================================

function Skeptical:Notify(config)
	config = config or {}
	if type(config) == "string" then
		config = { Title = "notice", Content = config }
	end

	local ctx = self.Windows[1] and self.Windows[1].ctx
	if not ctx then return nil end
	if not self.NotificationHost or not self.NotificationHost.Parent then
		self.NotificationHost = New("Frame", {
			Name = "Notifications",
			Size = UDim2.fromOffset(300, 0),
			Position = UDim2.new(1, -18, 0, 18),
			AnchorPoint = Vector2.new(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ZIndex = 500,
			Parent = ctx.gui,
		})
		Stack(self.NotificationHost, 8, Enum.HorizontalAlignment.Right)
	end

	local theme = ctx.theme
	local kinds = {
		info = theme.Accent,
		success = theme.Success,
		warning = theme.Warning,
		error = theme.Danger,
	}
	local kind = config.Type or "info"
	local accent = kinds[kind] or theme.Accent
	local content = config.Content or config.Text or ""
	local height = (#content > 58) and 74 or 58

	local card = New("Frame", {
		Size = UDim2.new(1, 0, 0, height),
		BackgroundColor3 = theme.Panel,
		BackgroundTransparency = 0.02,
		ClipsDescendants = true,
		Parent = self.NotificationHost,
	})
	Roundify(card, 9)
	Outline(card, theme.Stroke, 1, 0.2)

	local bar = New("Frame", {
		Size = UDim2.new(0, 2, 1, 0),
		BackgroundColor3 = accent,
		Parent = card,
	})
	Roundify(bar, 2)

	local dot = New("Frame", {
		Size = UDim2.fromOffset(6, 6),
		Position = UDim2.new(0, 15, 0, 18),
		BackgroundColor3 = accent,
		Parent = card,
	})
	Roundify(dot, 3)

	Label({
		Size = UDim2.new(1, -34, 0, 14),
		Position = UDim2.new(0, 28, 0, 12),
		Text = string.lower(tostring(config.Title or "notice")),
		TextSize = 12,
		Font = Enum.Font.GothamBold,
		TextColor3 = theme.Text,
		TextTruncate = Enum.TextTruncate.AtEnd,
		Parent = card,
	})

	Label({
		Size = UDim2.new(1, -34, 0, height - 32),
		Position = UDim2.new(0, 28, 0, 28),
		Text = content,
		TextSize = 10,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextColor3 = theme.SubText,
		Parent = card,
	})

	local progress = New("Frame", {
		Size = UDim2.new(1, 0, 0, 1),
		Position = UDim2.new(0, 0, 1, -1),
		BackgroundColor3 = accent,
		BackgroundTransparency = 0.4,
		Parent = card,
	})

	local duration = config.Duration or 4
	Tween(progress, { Size = UDim2.new(0, 0, 0, 1) }, duration, Enum.EasingStyle.Linear):Play()

	card.Position = UDim2.new(0, 24, 0, 0)
	Tween(card, { Position = UDim2.new(0, 0, 0, 0) }, 0.26, Enum.EasingStyle.Quart):Play()

	local closed = false
	local function dismiss()
		if closed then return end
		closed = true
		FadeOut(card, 0.16, function()
			if card then card:Destroy() end
		end)
	end

	if config.Dismissable ~= false then
		local hit = New("TextButton", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Text = "",
			AutoButtonColor = false,
			Parent = card,
		})
		hit.MouseButton1Click:Connect(dismiss)
	end

	task.delay(duration, dismiss)
	return { Dismiss = dismiss }
end

--=============================================================================
-- Particles
--=============================================================================

function Skeptical:Burst(config)
	config = config or {}
	local parent = config.Parent
	if not parent then return end
	local count = config.Count or self.ParticleCount or 10
	local color = config.Color or self.ParticleColor or self.Theme.Accent
	local x = config.X or 0
	local y = config.Y or 0
	local spread = config.Spread or 42

	for index = 1, count do
		local size = math.random(3, 5)
		local dot = New("Frame", {
			Size = UDim2.fromOffset(size, size),
			Position = UDim2.fromOffset(x, y),
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundColor3 = color,
			BackgroundTransparency = 0.05,
			ZIndex = config.ZIndex or 56,
			Parent = parent,
		})
		Roundify(dot, size)
		local angle = (index / count) * math.pi * 2 + math.random() * 0.4
		local distance = math.random(math.floor(spread * 0.4), spread)
		local life = 0.3 + math.random() * 0.3
		Tween(dot, {
			Position = UDim2.fromOffset(x + math.cos(angle) * distance, y + math.sin(angle) * distance),
			Size = UDim2.fromOffset(1, 1),
			BackgroundTransparency = 1,
		}, life, Enum.EasingStyle.Quad):Play()
		task.delay(life + 0.05, function()
			if dot then dot:Destroy() end
		end)
	end
end

function Skeptical:Ripple(parent, position, color)
	if not parent or not position then return end
	local ring = New("Frame", {
		Size = UDim2.fromOffset(8, 8),
		Position = UDim2.fromOffset(position.X, position.Y),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		ZIndex = 56,
		Parent = parent,
	})
	Roundify(ring, 4)
	local stroke = Outline(ring, color or self.ParticleColor or self.Theme.Accent, 2, 0.1)
	Tween(ring, { Size = UDim2.fromOffset(58, 58) }, 0.45, Enum.EasingStyle.Quart):Play()
	Tween(stroke, { Transparency = 1 }, 0.45, Enum.EasingStyle.Quart):Play()
	task.delay(0.5, function()
		if ring then ring:Destroy() end
	end)
end

function Skeptical:SetParticles(config)
	config = config or {}
	if type(config) == "string" then
		config = { Style = config }
	end
	if config.Style ~= nil then
		self.ParticleStyle = string.lower(tostring(config.Style))
	end
	if config.Color ~= nil then
		self.ParticleColor = config.Color
	end
	if config.Count ~= nil then
		self.ParticleCount = math.clamp(config.Count, 0, 40)
	end
	for _, window in ipairs(self.Windows) do
		window.ctx:RefreshParticles()
	end
	return self.ParticleStyle
end

function Skeptical:GetParticles()
	return {
		Style = self.ParticleStyle,
		Color = self.ParticleColor,
		Count = self.ParticleCount,
	}
end

function Ctx:RefreshParticles()
	local style = string.lower(tostring(self.library.ParticleStyle or "burst"))
	self.particlesEnabled = style == "burst" or style == "both"
	local ambient = style == "ambient" or style == "both"
	if ambient and not self.ambient then
		self.ambient = true
		task.spawn(function() self:AmbientLoop() end)
	elseif not ambient then
		self.ambient = false
	end
end

function Ctx:AmbientLoop()
	while self.ambient and self.alive do
		local layer = self.particleLayer
		local size = layer and layer.AbsoluteSize or Vector2.new()
		if size.X > 40 and size.Y > 40 then
			local dotSize = math.random(2, 3)
			local x = math.random(12, math.floor(size.X - 12))
			local dot = New("Frame", {
				Size = UDim2.fromOffset(dotSize, dotSize),
				Position = UDim2.fromOffset(x, size.Y - 6),
				BackgroundColor3 = self.library.ParticleColor or self.theme.Accent,
				BackgroundTransparency = 0.55,
				ZIndex = 55,
				Parent = layer,
			})
			Roundify(dot, dotSize)
			local life = 2.8 + math.random() * 1.6
			Tween(dot, {
				Position = UDim2.fromOffset(x + math.random(-18, 18), 6),
				BackgroundTransparency = 1,
			}, life, Enum.EasingStyle.Linear):Play()
			task.delay(life + 0.05, function()
				if dot then dot:Destroy() end
			end)
		end
		task.wait(0.4)
	end
	self.ambient = false
end

--=============================================================================
-- Modal popup
--=============================================================================

function Window:Popup(config)
	config = config or {}
	local ctx = self.ctx
	local theme = ctx.theme

	local scrim = New("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = theme.Shadow,
		BackgroundTransparency = 1,
		AutoButtonColor = false,
		Text = "",
		ZIndex = 80,
		Parent = ctx.main,
	})

	local card = New("Frame", {
		Size = UDim2.new(0, config.Width or 360, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = theme.Panel,
		ClipsDescendants = true,
		ZIndex = 81,
		Parent = ctx.main,
	})
	Roundify(card, 10)
	Outline(card, theme.Stroke, 1, 0.1)
	Pad(card, 18, 18, 16, 18)
	Stack(card, 10)
	local scale = New("UIScale", { Scale = 0.95, Parent = card })

	local header = New("Frame", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		LayoutOrder = 1,
		Parent = card,
	})
	Label({
		Size = UDim2.new(1, 0, 1, 0),
		Text = string.lower(tostring(config.Title or "confirm")),
		TextSize = 13,
		Font = Enum.Font.GothamBold,
		TextColor3 = theme.Text,
		Parent = header,
	})

	local bodyFrame = New("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = 2,
		Parent = card,
	})
	Label({
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		Text = config.Content or "",
		TextSize = 11,
		TextWrapped = true,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextColor3 = theme.SubText,
		Parent = bodyFrame,
	})

	local actions = New("Frame", {
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
		Parent = card,
	})
	local actionLayout = Instance.new("UIListLayout")
	actionLayout.FillDirection = Enum.FillDirection.Horizontal
	actionLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	actionLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	actionLayout.Padding = UDim.new(0, 8)
	actionLayout.SortOrder = Enum.SortOrder.LayoutOrder
	actionLayout.Parent = actions

	local closed = false
	local connection
	local function close()
		if closed then return end
		closed = true
		if connection then connection:Disconnect() end
		Tween(scrim, { BackgroundTransparency = 1 }, 0.16):Play()
		Tween(scale, { Scale = 0.95 }, 0.16):Play()
		task.delay(0.18, function()
			if scrim then scrim:Destroy() end
			if card then card:Destroy() end
		end)
	end

	local buttons = config.Buttons or {
		{ Title = "cancel" },
		{ Title = "confirm", Primary = true },
	}
	for index, buttonConfig in ipairs(buttons) do
		local primary = buttonConfig.Primary == true
		local button = New("TextButton", {
			Size = UDim2.fromOffset(buttonConfig.Width or 96, 30),
			BackgroundColor3 = primary and theme.Accent or theme.Surface,
			BackgroundTransparency = primary and 0 or 0.35,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = index,
			ZIndex = 82,
			Parent = actions,
		})
		Roundify(button, 7)
		Outline(button, primary and theme.Accent or theme.Stroke, 1, primary and 1 or 0.35)
		Label({
			Size = UDim2.new(1, 0, 1, 0),
			Text = string.lower(tostring(buttonConfig.Title or "ok")),
			TextSize = 11,
			Font = Enum.Font.GothamMedium,
			TextColor3 = primary and theme.AccentText or theme.Text,
			TextXAlignment = Enum.TextXAlignment.Center,
			ZIndex = 82,
			Parent = button,
		})
		button.MouseEnter:Connect(function()
			Tween(button, { BackgroundTransparency = primary and 0 or 0.15 }, 0.12):Play()
		end)
		button.MouseLeave:Connect(function()
			Tween(button, { BackgroundTransparency = primary and 0 or 0.35 }, 0.15):Play()
		end)
		button.MouseButton1Click:Connect(function()
			if buttonConfig.Callback then
				task.spawn(function() pcall(buttonConfig.Callback) end)
			end
			close()
		end)
	end

	scrim.MouseButton1Click:Connect(close)
	connection = UserInputService.InputBegan:Connect(function(input)
		if input.KeyCode == Enum.KeyCode.Escape then
			close()
		end
	end)

	Tween(scrim, { BackgroundTransparency = 0.45 }, 0.2):Play()
	Tween(scale, { Scale = 1 }, 0.26, Enum.EasingStyle.Back):Play()

	return { Close = close, Card = card }
end

--=============================================================================
-- Floating launcher
--=============================================================================

function Skeptical:CreateButton(config)
	config = config or {}
	local gui = New("ScreenGui", {
		Name = "SkepticalLauncher",
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 998,
		Parent = GetGui(),
	})
	table.insert(self.Extras, gui)

	local holder = New("Frame", {
		Name = "Launcher",
		Size = UDim2.fromOffset(config.Size or 44, config.Size or 44),
		Position = config.Position or UDim2.new(0, 24, 1, -80),
		BackgroundTransparency = 1,
		Parent = gui,
	})
	local scale = New("UIScale", { Scale = 1, Parent = holder })

	local glow = New("Frame", {
		Size = UDim2.new(1, 10, 1, 10),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundColor3 = self.Theme.Accent,
		BackgroundTransparency = 0.85,
		Parent = holder,
	})
	Roundify(glow, (config.Size or 44) / 2 + 5)

	local button = New("TextButton", {
		Size = UDim2.new(1, 0, 1, 0),
		BackgroundColor3 = self.Theme.Accent,
		AutoButtonColor = false,
		Text = "",
		Parent = holder,
	})
	Roundify(button, 14)
	local gradient = Gradient(button, self.Theme.Accent, self.Theme.AccentEnd, 45)
	Outline(button, self.Theme.Stroke, 1, 0.5)

	local glyph = Label({
		Size = UDim2.new(1, 0, 1, 0),
		Text = config.Icon or "◈",
		TextSize = 18,
		Font = Enum.Font.GothamBold,
		TextColor3 = self.Theme.AccentText,
		TextXAlignment = Enum.TextXAlignment.Center,
		Parent = button,
	})

	local hint = Label({
		Size = UDim2.new(1, 20, 0, 12),
		Position = UDim2.new(0, -10, 1, 3),
		Text = config.Key and config.Key.Name or "",
		TextSize = 9,
		TextColor3 = self.Theme.Muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextTransparency = 1,
		Parent = holder,
	})

	local function setHint(on)
		Tween(hint, { TextTransparency = on and 0 or 1 }, 0.16):Play()
		Tween(glow, { BackgroundTransparency = on and 0.72 or 0.85 }, 0.2):Play()
	end

	button.MouseEnter:Connect(function()
		Tween(scale, { Scale = 1.06 }, 0.2, Enum.EasingStyle.Back):Play()
		setHint(true)
	end)
	button.MouseLeave:Connect(function()
		Tween(scale, { Scale = 1 }, 0.18):Play()
		setHint(false)
	end)

	local function activate()
		if config.Window then
			config.Window:Toggle()
		end
		if config.Callback then
			task.spawn(function() pcall(config.Callback) end)
		end
		Tween(scale, { Scale = 0.9 }, 0.08):Play()
		task.delay(0.1, function()
			Tween(scale, { Scale = 1 }, 0.22, Enum.EasingStyle.Back):Play()
		end)
	end

	local dragging = false
	local moved = false
	local dragStart = Vector2.new()
	local dragOrigin = UDim2.new()

	button.InputBegan:Connect(function(input)
		if isPrimary(input) then
			dragging = true
			moved = false
			dragStart = UserInputService:GetMouseLocation()
			dragOrigin = holder.Position
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if not dragging then return end
		if input.UserInputType ~= Enum.UserInputType.MouseMovement and input.UserInputType ~= Enum.UserInputType.Touch then return end
		local delta = UserInputService:GetMouseLocation() - dragStart
		if not moved and delta.Magnitude > 4 then moved = true end
		if moved then
			holder.Position = UDim2.new(
				dragOrigin.X.Scale,
				dragOrigin.X.Offset + delta.X,
				dragOrigin.Y.Scale,
				dragOrigin.Y.Offset + delta.Y
			)
		end
	end)

	UserInputService.InputEnded:Connect(function(input)
		if not isPrimary(input) then return end
		if dragging and not moved then activate() end
		dragging = false
	end)

	if config.Key then
		UserInputService.InputBegan:Connect(function(input, processed)
			if processed then return end
			if input.KeyCode == config.Key then activate() end
		end)
	end

	table.insert(self.globalThemeFns, function(theme)
		gradient.Color = ColorSequence.new(theme.Accent, theme.AccentEnd)
		glow.BackgroundColor3 = theme.Accent
		button.BackgroundColor3 = theme.Accent
		glyph.TextColor3 = theme.AccentText
		hint.TextColor3 = theme.Muted
	end)

	local element = { Frame = holder, Button = button }
	element.SetVisible = Method(element, function(visible)
		gui.Enabled = visible ~= false
	end)
	element.SetKey = Method(element, function(key)
		config.Key = key
		hint.Text = key and key.Name or ""
	end)
	element.SetIcon = Method(element, function(icon)
		glyph.Text = tostring(icon)
	end)
	element.Destroy = Method(element, function()
		if gui then gui:Destroy() end
	end)
	return element
end

--=============================================================================
-- Config
--=============================================================================

local function serializeValue(value)
	if typeof(value) == "Color3" then
		return { __type = "Color3", value = value:ToHex() }
	elseif typeof(value) == "EnumItem" then
		return { __type = "EnumItem", enum = tostring(value.EnumType), name = value.Name }
	end
	return value
end

local function deserializeValue(value)
	if type(value) == "table" and value.__type == "Color3" then
		local ok, parsed = pcall(Color3.fromHex, value.value)
		if ok then return parsed end
		return nil
	elseif type(value) == "table" and value.__type == "EnumItem" then
		local enumName = string.gsub(tostring(value.enum), "^Enum%.", "")
		local ok, enum = pcall(function() return Enum[enumName] end)
		if ok and enum then
			local item = enum[value.name]
			if item then return item end
		end
		return nil
	end
	return value
end

function Skeptical:GetFlags()
	local out = {}
	for flag, element in pairs(self.Flags) do
		if element.Get then
			local ok, value = pcall(element.Get, element)
			if ok then out[flag] = value end
		end
	end
	return out
end

function Skeptical:LoadFlags(config)
	if type(config) ~= "table" then return end
	for flag, value in pairs(config) do
		local element = self.Flags[flag]
		if element and element.Set then
			local decoded = deserializeValue(value)
			if decoded ~= nil then
				pcall(element.Set, element, decoded)
			end
		end
	end
end

local function configFolder()
	if type(isfolder) ~= "function" then return nil end
	if not isfolder("Skeptical") then
		if type(makefolder) == "function" then
			pcall(makefolder, "Skeptical")
		end
	end
	return "Skeptical"
end

function Skeptical:SaveConfig(name)
	name = tostring(name or "default")
	local payload = {}
	for flag, value in pairs(self:GetFlags()) do
		payload[flag] = serializeValue(value)
	end
	local ok, encoded = pcall(function() return HttpService:JSONEncode(payload) end)
	if not ok then return false, "Could not encode config: " .. tostring(encoded) end
	local folder = configFolder()
	if folder and type(writefile) == "function" then
		local wrote = pcall(writefile, folder .. "/" .. name .. ".json", encoded)
		if wrote then return true, encoded end
		return false, "Could not write config file"
	end
	return true, encoded
end

function Skeptical:LoadConfig(name)
	name = tostring(name or "default")
	if type(readfile) ~= "function" then return false, "readfile is not available" end
	local ok, contents = pcall(readfile, "Skeptical/" .. name .. ".json")
	if not ok or not contents then return false, "Config not found: " .. name end
	local decoded, data = pcall(function() return HttpService:JSONDecode(contents) end)
	if not decoded or type(data) ~= "table" then return false, "Config is not valid JSON" end
	self:LoadFlags(data)
	return true
end

function Skeptical:ListConfigs()
	if type(listfiles) ~= "function" then return {} end
	local ok, files = pcall(listfiles, "Skeptical")
	if not ok or not files then return {} end
	local names = {}
	for _, path in ipairs(files) do
		local name = string.match(path, "([^/\\]+)%.json$")
		if name then table.insert(names, name) end
	end
	return names
end

function Skeptical:AddTheme(name, palette)
	local theme = {}
	for key, value in pairs(Themes.Dark) do theme[key] = value end
	for key, value in pairs(palette or {}) do theme[key] = value end
	theme.Name = name
	Themes[name] = theme
	return theme
end

Skeptical.Util = {
	New = New,
	Label = Label,
	Round = Roundify,
	Stroke = Outline,
	Tween = Tween,
	Gradient = Gradient,
	Stack = Stack,
	Pad = Pad,
	Hex = Hex,
	Format = FormatValue,
}

function Skeptical:Unload()
	for _, window in ipairs(self.Windows) do
		window.ctx.alive = false
		window.ctx.ambient = false
		pcall(function() window.ctx.gui:Destroy() end)
	end
	self.Windows = {}
	for _, gui in ipairs(self.Extras or {}) do
		pcall(function() gui:Destroy() end)
	end
	self.Extras = {}
	if self.NotificationHost then
		pcall(function() self.NotificationHost:Destroy() end)
		self.NotificationHost = nil
	end
	self.Flags = {}
	self.Gui = nil
end

Skeptical.Destroy = Skeptical.Unload

return Skeptical
