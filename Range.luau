--!strict
--08/07/26
--@tinywingedangel

-- Loaded services
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

-- Constant variables
const IS_SERVER = (RunService:IsServer() == true)
const IS_CLIENT = not IS_SERVER

const DEFAULT_RANGE = 32
const LOCAL_PLAYER = Players.LocalPlayer

-- Module table
local Range = {}

-- Global methods
function Range.IsPlayerWithinRangeOfPart(
	targetPlayer: Player,
	part: BasePart,
	range: number?
)
	return Range.IsPlayerWithinRange(
		targetPlayer,
		part.Position,
		range
	)
end

function Range.IsPlayerWithinRange(
	targetPlayer: Player,
	position: Vector3,
	range: number?
)
	local nearestPlayers = Range.FindNearestPlayersWithinRange(
		position,
		range
	)
	
	if table.find(nearestPlayers, targetPlayer) == nil then
		return false
	end
	
	return true
end

function Range.FindNearestPlayersOfPart(part: BasePart, range: number?)
	return Range.FindNearestPlayersWithinRange(
		part.Position,
		range
	)
end

function Range.IsLocalPlayerWithinRangeOfPart(part: BasePart, range: number?)
	return Range.IsLocalPlayerWithinRange(part.Position, range) == true
end

function Range.IsLocalPlayerWithinRange(position: Vector3, range: number?)
	return Range.FindNearestLocalPlayerWithinRange(position, range) ~= nil
end

function Range.FindNearestLocalPlayerWithinRangeOfPart(part: BasePart, range: number?)
	assert(
		IS_CLIENT, 
		`'FindNearestLocalPlayerWithinRangeOfPart()' could only be used on the client!`
	)
	
	return Range.FindNearestLocalPlayerWithinRange(
		part.Position,
		range
	)
end

function Range.FindNearestLocalPlayerWithinRange(position: Vector3, range: number?): Player?
	assert(
		IS_CLIENT, 
		`'FindNearestLocalPlayerWithinRange()' could only be used on the client!`
	)
	
	if Range.IsPlayerWithinRange(LOCAL_PLAYER, position, range) then
		return LOCAL_PLAYER
	end

	return nil
end

function Range.FindNearestPlayersWithinRange(position: Vector3, range: number?): { Player }
	local nearestTorsos = Range.FindNearestTorsoWitinRange(
		position,
		range
	)
	
	local nearestPlayers: { Player } = {}
	for _, torso in nearestTorsos do
		local character = torso:FindFirstAncestorWhichIsA("Model")
		if character == nil then
			continue
		end

		local player = Players:GetPlayerFromCharacter(character)
		if player ~= nil then
			table.insert(nearestPlayers, player)
		end
	end
	
	return nearestPlayers
end

function Range.FindNearestTorsoWitinRange(position: Vector3, range: number?): { BasePart }
	local pos = vector.create(position.X, 0, position.Z)
	
	local torsos: { BasePart } = {}
	for _, player in Players:GetPlayers() do
		local character = player.Character
		if character == nil then
			continue
		end
		
		local humanoid = character:FindFirstChildWhichIsA("Humanoid")
		if humanoid == nil or humanoid.Health <= 0 then
			continue
		end

		local root = character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if root == nil then
			continue
		end
		
		local characterPivot = character:GetPivot()
		local pivotPosition = vector.create(
			characterPivot.Position.X,
			0,
			characterPivot.Position.Z
		)

		if vector.magnitude(pivotPosition - pos) < (range or DEFAULT_RANGE) then
			table.insert(torsos, root)
		end
	end
	
	return torsos
end

return Range
