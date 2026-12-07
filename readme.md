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
