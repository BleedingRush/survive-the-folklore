--!strict
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Constants = require(script.Parent.Constants)

local remotes: Folder? = nil
local cache: { [string]: Instance } = {}

local function getFolder(): Folder
	if remotes and remotes.Parent == ReplicatedStorage then
		return remotes
	end

	local name = Constants.RemotesFolderName
	local folder = ReplicatedStorage:FindFirstChild(name)
	if not folder then
		if RunService:IsServer() then
			folder = Instance.new("Folder")
			folder.Name = name
			folder.Parent = ReplicatedStorage
		else
			folder = ReplicatedStorage:WaitForChild(name, Constants.RemoteWaitSeconds)
		end
	end
	assert(folder and folder:IsA("Folder"), "Net expected ReplicatedStorage." .. name .. " to be a Folder")
	remotes = folder
	return folder
end

local function getRemote(name: string, prefix: string, className: "RemoteEvent" | "RemoteFunction"): Instance
	assert(type(name) == "string" and name:match("^[A-Za-z][A-Za-z0-9_]*$"), "Net expected a bare remote name")
	assert(not name:match("^R[EF]_"), "Net adds the remote prefix automatically")
	local fullName = prefix .. name
	local folder = getFolder()
	local cached = cache[fullName]
	if cached and cached.Parent == folder and cached.Name == fullName then
		return cached
	end

	local remote = folder:FindFirstChild(fullName)
	if not remote then
		if RunService:IsServer() then
			remote = Instance.new(className)
			remote.Name = fullName
			remote.Parent = folder
		else
			remote = folder:WaitForChild(fullName, Constants.RemoteWaitSeconds)
		end
	end
	assert(remote and remote.ClassName == className, ("Net expected %s (%s). Register it on the server first."):format(fullName, className))
	cache[fullName] = remote
	return remote
end

local Net = {}

function Net.Event(name: string): RemoteEvent
	return getRemote(name, "RE_", "RemoteEvent") :: RemoteEvent
end

function Net.Function(name: string): RemoteFunction
	return getRemote(name, "RF_", "RemoteFunction") :: RemoteFunction
end

return table.freeze(Net)
