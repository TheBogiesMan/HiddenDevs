local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Debounces = require(ReplicatedStorage.Packages.Debounces)
local ToolData = require(ReplicatedStorage.Data.ToolData)

local AttemptSwing = ReplicatedStorage.Remotes.AttemptSwing
local HitEntity = ReplicatedStorage.Remotes.HitEntity

local SwingAnim = Instance.new("Animation")
SwingAnim.AnimationId = "rbxassetid://116257497476485"

local CachedHits = {}

local Sword = {}
Sword.__index = Sword

local function ShowHitbox(HumanoidRootPart)
	local Hitbox = Instance.new("Part")
	Hitbox.Size = Vector3.new(3.5,3.5,4)
	Hitbox.Anchored = true
	Hitbox.BrickColor = BrickColor.Red()
	Hitbox.CanCollide = false
	Hitbox.Transparency = .5
	Hitbox.Parent = game.Workspace
	Hitbox.CFrame = HumanoidRootPart.CFrame + HumanoidRootPart.CFrame.LookVector * 3
	game.Debris:AddItem(Hitbox, .2)
end

function Sword.new(Tool)
	local sword = setmetatable({
		Name = Tool.Name,
		Damage = ToolData.Sword[Tool.Name].Damage,
		Cooldown = ToolData.Sword[Tool.Name].Cooldown
	}, Sword)
	
	return sword
end

function Sword:OnActivated(Player: Player, Tool: Tool)
	if Debounces(`{self.Name}{Player.UserId}`, self.Cooldown) then return end
	local Character = Player.Character or Player.CharacterAdded:Wait()
	local HumanoidRootPart = Character.HumanoidRootPart
	local Animator: Animator = Character.Humanoid.Animator
	local LoadedAnim = Animator:LoadAnimation(SwingAnim)
	
	--AttemptSwing:FireServer(self)
	
	LoadedAnim:Play()
	
	task.wait(.2)
	ShowHitbox(HumanoidRootPart)
	
	local Hitbox = game.Workspace:GetPartBoundsInBox(HumanoidRootPart.CFrame + HumanoidRootPart.CFrame.LookVector * 3, Vector3.new(3.5,3.5,4))
	for _, Hit in Hitbox do
		if Hit.Parent:FindFirstChildOfClass("Humanoid") then
			local Target = Players:GetPlayerFromCharacter(Hit.Parent)
			
			if not Target then continue end
			if Target == Player then continue end
			if table.find(CachedHits, Target) then continue end
			table.insert(CachedHits, Target)
			
			HitEntity:FireServer(Tool, Target)
		end
	end
	CachedHits = {}
end

return Sword
