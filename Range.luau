--!strict
--08/07/26
--@tinywingedangel

-- Loaded services
local Players = game:GetService("Players")

-- Module table
local Range = {}

-- Global methods
function Range.ArePlayersWithinRange(
	players: { Player },
	position: Vector3,
	range: number		
): boolean
	for _, player in players do
		local withinRange = Range.IsPlayerWithinRange(
			player, 
			position, 
			range
		)
		
		if withinRange == false then
			return false
		end
	end
	
	return true
end

function Range.IsPlayerWithinRange(
	player: Player,
	position: Vector3,
	range: number	
): boolean
	local nearestPlayers = Range.FindNearestPlayersWithinRange(
		position,
		range
	)
	
	if table.find(nearestPlayers, player) == nil then
		return false
	end
	
	return true
end

function Range.FindNearestPlayersWithinRange(position: Vector3, range: number): { Player }
	local nearestPlayers: { Player } = {}
	local nearestTorsos = Range.FindNearestTorsoWitinRange(
		position,
		range
	)
	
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

function Range.FindNearestTorsoWitinRange(position: Vector3, range: number): { BasePart }
	local pos = vector.create(
		position.X,
		0,
		position.Z
	)
	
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

		if vector.magnitude(pivotPosition - pos) < range then
			table.insert(torsos, root)
		end
	end
	
	return torsos
end

return Range