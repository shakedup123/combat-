local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ShapecastHitbox = require(script:WaitForChild("ShapecastHitbox"))

local PunchRemote = ReplicatedStorage:WaitForChild("Punch")

local Character = script.Parent
local Humanoid = Character:WaitForChild("Humanoid")
local Animator: Animator = Humanoid:WaitForChild("Animator")
local LeftArm = Character:WaitForChild("Left Arm")
local RightArm = Character:WaitForChild("Right Arm")

local Animations = script:WaitForChild("PunchAnimations")
local LaunchPunchSound = script:WaitForChild("LaunchPunch")
local LandPunchSound = script:WaitForChild("LandPunch")

local Punches = {
	Animations:WaitForChild("Punch1"),
	Animations:WaitForChild("Punch2"),
	Animations:WaitForChild("Punch3"),
	Animations:WaitForChild("Punch4")
}

local debounce = false

for i, v in Punches do
	local track = Animator:LoadAnimation(v)

	if not track then
		error("Animation not found: " .. v.Name)
	end

	print("loaded track")

	Punches[i] = track
end

local CurrentIndex = 1

-- setup attachments for raycast
local LeftArmAttachments = script["Left Arm"]:GetChildren()
local RightArmAttachments = script["Right Arm"]:GetChildren()

for _, v in (LeftArmAttachments) do
	v.Parent = LeftArm
end

for _, v in (RightArmAttachments) do
	v.Parent = RightArm
end

ShapecastHitbox.Settings.Debug_Visible = true -- testing

local rayCastParams = RaycastParams.new()-- make sure we dont hit our character
rayCastParams.FilterType = Enum.RaycastFilterType.Exclude
rayCastParams.FilterDescendantsInstances = {Character}

-- setup hitboxes
local LeftArmHitBox = ShapecastHitbox.new(LeftArm, rayCastParams)
local RightArmHitBox = ShapecastHitbox.new(RightArm, rayCastParams)


local function ReverseIndex()
	return (CurrentIndex - 2) % 4 + 1
end

-- setup hitbox hit detection
LeftArmHitBox:HitStart():OnUpdate(function()
	if not LeftArmHitBox.RaycastResult then return end
	if not LeftArmHitBox.RaycastResult["Instance"] then return end
	if not LeftArmHitBox.RaycastResult["Instance"].Parent then return end
	if not debounce then return end -- so if someone is not punching they dont do damage

	print("hit")

	if not LeftArmHitBox.RaycastResult["Instance"].Parent:FindFirstChild("Humanoid") then
		print("not character")
		LeftArmHitBox.RaycastResult = nil
		return
	end
	
	local ReverseIndex = ReverseIndex()

	PunchRemote:FireServer(LeftArmHitBox.RaycastResult["Instance"].Parent, ReverseIndex) -- reverse index
	LandPunchSound:Play()


	LeftArmHitBox:HitStop() -- make sure both arms dont do damage and stop the hitbox detecting hundreds of times
	RightArmHitBox:HitStop()
	if Punches[ReverseIndex].IsPlaying then Punches[ReverseIndex].Ended:Wait() end
	RightArmHitBox:HitStart()
	LeftArmHitBox:HitStart()
end)

RightArmHitBox:HitStart():OnUpdate(function()
	if not RightArmHitBox.RaycastResult then return end
	if not RightArmHitBox.RaycastResult["Instance"] then return end
	if not RightArmHitBox.RaycastResult["Instance"].Parent then return end
	if not debounce then return end -- so if someone is not punching they dont do damage

	print("hit")
	
	if not RightArmHitBox.RaycastResult["Instance"].Parent:FindFirstChild("Humanoid") then
		print("not character")
		RightArmHitBox.RaycastResult = nil
		return
	end
	
	local ReverseIndex = ReverseIndex()

	
	PunchRemote:FireServer(RightArmHitBox.RaycastResult["Instance"].Parent, ReverseIndex) -- reverse index
	LandPunchSound:Play()

	LeftArmHitBox:HitStop() -- make sure both arms dont do damage and stop the hitbox detecting hundreds of times
	RightArmHitBox:HitStop()
	if Punches[ReverseIndex].IsPlaying then Punches[ReverseIndex].Ended:Wait() end
	RightArmHitBox:HitStart()
	LeftArmHitBox:HitStart()
end)




-- setup punches
UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
	if debounce then return end
	debounce = true

	print("punching " .. CurrentIndex)

	local track: AnimationTrack = Punches[CurrentIndex]
	track:Play()
	LaunchPunchSound:Play()

	track.Ended:Connect(function() -- make sure they cant spam punches
		debounce = false
	end)

	CurrentIndex = CurrentIndex % 4 + 1  -- if current index is 4, then it will be 1 otherwise it adds by 1
end)
