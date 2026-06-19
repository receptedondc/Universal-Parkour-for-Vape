l
local loadstring = function(...)
	local res, err = loadstring(...)
	if err and vape then
		vape:CreateNotification('Vape', 'Failed to load : '..err, 30, 'alert')
	end
	return res
end
local isfile = isfile or function(file)
	local suc, res = pcall(function()
		return readfile(file)
	end)
	return suc and res ~= nil and res ~= ''
end
local function downloadFile(path, func)
	if not isfile(path) then
		local suc, res = pcall(function()
			return game:HttpGet('https://raw.githubusercontent.com/7GrandDadPGN/VapeV4ForRoblox/'..readfile('newvape/profiles/commit.txt')..'/'..select(1, path:gsub('newvape/', '')), true)
		end)
		if not suc or res == '404: Not Found' then
			error(res)
		end
		if path:find('.lua') then
			res = '--This watermark is used to delete the file if its cached, remove it to make the file persist after vape updates.\n'..res
		end
		writefile(path, res)
	end
	return (func or readfile)(path)
end
local run = function(func)
	func()
end
local queue_on_teleport = queue_on_teleport or function() end
local cloneref = cloneref or function(obj)
	return obj
end

local playersService = cloneref(game:GetService('Players'))
local replicatedStorage = cloneref(game:GetService('ReplicatedStorage'))
local runService = cloneref(game:GetService('RunService'))
local inputService = cloneref(game:GetService('UserInputService'))
local tweenService = cloneref(game:GetService('TweenService'))
local lightingService = cloneref(game:GetService('Lighting'))
local marketplaceService = cloneref(game:GetService('MarketplaceService'))
local teleportService = cloneref(game:GetService('TeleportService'))
local httpService = cloneref(game:GetService('HttpService'))
local guiService = cloneref(game:GetService('GuiService'))
local groupService = cloneref(game:GetService('GroupService'))
local textChatService = cloneref(game:GetService('TextChatService'))
local contextService = cloneref(game:GetService('ContextActionService'))
local coreGui = cloneref(game:GetService('CoreGui'))

local isnetworkowner = identifyexecutor and table.find({'AWP', 'Nihon'}, ({identifyexecutor()})[1]) and isnetworkowner or function()
	return true
end
local gameCamera = workspace.CurrentCamera or workspace:FindFirstChildWhichIsA('Camera')
local lplr = playersService.LocalPlayer
local assetfunction = getcustomasset

local vape = shared.vape
local tween = vape.Libraries.tween
local targetinfo = vape.Libraries.targetinfo
local getfontsize = vape.Libraries.getfontsize
local getcustomasset = vape.Libraries.getcustomasset

local TargetStrafeVector, SpiderShift, WaypointFolder
local Spider = {Enabled = false}
local Phase = {Enabled = false}

local function addBlur(parent)
	local blur = Instance.new('ImageLabel')
	blur.Name = 'Blur'
	blur.Size = UDim2.new(1, 89, 1, 52)
	blur.Position = UDim2.fromOffset(-48, -31)
	blur.BackgroundTransparency = 1
	blur.Image = getcustomasset('newvape/assets/new/blur.png')
	blur.ScaleType = Enum.ScaleType.Slice
	blur.SliceCenter = Rect.new(52, 31, 261, 502)
	blur.Parent = parent
	return blur
end

local function calculateMoveVector(vec)
	local c, s
	local _, _, _, R00, R01, R02, _, _, R12, _, _, R22 = gameCamera.CFrame:GetComponents()
	if R12 < 1 and R12 > -1 then
		c = R22
		s = R02
	else
		c = R00
		s = -R01 * math.sign(R12)
	end
	vec = Vector3.new((c * vec.X + s * vec.Z), 0, (c * vec.Z - s * vec.X)) / math.sqrt(c * c + s * s)
	return vec.Unit == vec.Unit and vec.Unit or Vector3.zero
end

local function isFriend(plr, recolor)
	if vape.Categories.Friends.Options['Use friends'].Enabled then
		local friend = table.find(vape.Categories.Friends.ListEnabled, plr.Name) and true
		if recolor then
			friend = friend and vape.Categories.Friends.Options['Recolor visuals'].Enabled
		end
		return friend
	end
	return nil
end

local function isTarget(plr)
	return table.find(vape.Categories.Targets.ListEnabled, plr.Name) and true
end

local function canClick()
	local mousepos = (inputService:GetMouseLocation() - guiService:GetGuiInset())
	for _, v in lplr.PlayerGui:GetGuiObjectsAtPosition(mousepos.X, mousepos.Y) do
		local obj = v:FindFirstAncestorOfClass('ScreenGui')
		if v.Active and v.Visible and obj and obj.Enabled then
			return false
		end
	end
	for _, v in coreGui:GetGuiObjectsAtPosition(mousepos.X, mousepos.Y) do
		local obj = v:FindFirstAncestorOfClass('ScreenGui')
		if v.Active and v.Visible and obj and obj.Enabled then
			return false
		end
	end
	return (not vape.gui.ScaledGui.ClickGui.Visible) and (not inputService:GetFocusedTextBox())
end

local function getTableSize(tab)
	local ind = 0
	for _ in tab do ind += 1 end
	return ind
end

local function getTool()
	return lplr.Character and lplr.Character:FindFirstChildWhichIsA('Tool', true) or nil
end

local function notif(...)
	return vape:CreateNotification(...)
end

local function removeTags(str)
	str = str:gsub('<br%s*/>', '\n')
	return (str:gsub('<[^<>]->', ''))
end

local function rakNetCheck(module)
	if not (raknet and raknet.add_send_hook and pcall(raknet.add_send_hook, function() end)) then
		notif(module, 'This feature requires raknet! (risky feature, please do not use on mains.)', 10, 'warning')
		return false
	end

	return true
end

vape:Remove("Parkour")
	
run(function()
	local ParkourCategory

	ParkourCategory = vape:CreateCategory({
		Name = "Parkour",
		Icon = "rbxassetid://0",
		Size = UDim2.fromOffset(200, 300)
	})
end)

run(function()
	local EdgeJump
	local oldfloor

	EdgeJump = vape.Categories.Parkour:CreateModule({
		Name = "EdgeJump",
		Function = function(callback)
			if callback then
				EdgeJump:Clean(game:GetService("RunService").RenderStepped:Connect(function()
					if entitylib.isAlive then
						local humanoid = entitylib.character.Humanoid
						local material = humanoid.FloorMaterial

						if material == Enum.Material.Air and oldfloor ~= Enum.Material.Air then
							humanoid.Jump = true
						end

						oldfloor = material
					end
				end))
			end
		end,
		Tooltip = "Automatically jumps when stepping off edges"
	})
end)

run(function()
	local Adrenaline

	local mult = 1
	local step = 1

	local connection

	local defaultY = nil
	local lastGround = nil

	local function getChar()
		if entitylib and entitylib.character then
			return entitylib.character.Character
		end
	end

	local function getGround(char, hrp)
		local params = RaycastParams.new()
		params.FilterDescendantsInstances = {char}
		params.FilterType = Enum.RaycastFilterType.Exclude

		return workspace:Raycast(hrp.Position, Vector3.new(0, -5, 0), params)
	end

	local function reset()
		if connection then
			connection:Disconnect()
			connection = nil
		end

		defaultY = nil
		lastGround = nil

		local char = getChar()
		if char then
			local hum = char:FindFirstChild("Humanoid")
			if hum then
				hum.WalkSpeed = 16
			end
		end
	end

	Adrenaline = vape.Categories.Parkour:CreateModule({
		Name = "Adrenaline",
		Function = function(callback)

			if callback then
				connection = game:GetService("RunService").RenderStepped:Connect(function()
					local char = getChar()
					if not char then return end

					local hrp = char:FindFirstChild("HumanoidRootPart")
					local humanoid = char:FindFirstChild("Humanoid")
					if not hrp or not humanoid then return end

					local ground = getGround(char, hrp)

					-- ONLY update baseline when landing on a NEW part
					if ground and ground.Instance then
						if ground.Instance ~= lastGround then
							lastGround = ground.Instance
							defaultY = hrp.Position.Y
						end
					end

					if not defaultY then return end

					-- pure height above ground
					local height = math.max(0, hrp.Position.Y - defaultY)

					-- linear scaling (NO steps, NO clamps beyond sanity)
					local speed = 16 + (height * mult)

					humanoid.WalkSpeed = speed
				end)
			else
				reset()
			end
		end,
		Tooltip = "Walk speed increases linearly with height above ground"
	})

	-- SLIDERS

	Adrenaline:CreateSlider({
		Name = "Multiplier",
		Min = 0.2,
		Max = 3,
		Default = 1,
		Function = function(val)
			mult = val
		end
	})

	Adrenaline:CreateSlider({
		Name = "Step Height (unused)",
		Min = 0.1,
		Max = 2,
		Default = 1,
		Function = function(val)
			step = val
		end
	})
end)
