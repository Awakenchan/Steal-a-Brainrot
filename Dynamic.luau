local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local NetFolder = ReplicatedStorage:WaitForChild("Packages"):WaitForChild("Net")
local IsNetChild = {}
for _, Child in NetFolder:GetChildren() do
	IsNetChild[Child] = true
end

local Remotes = {}
local Signatures = {}
local Entries = {}
local Sources = {}
local SeenRemote = {}

for _, Value in getgc(true) do
	if typeof(Value) == "function" then
		local Ok, Source = pcall(debug.info, Value, "s")
		if Ok and type(Source) == "string" and Source ~= "" and not Source:find("Packages.Net.Net", 1, true) then
			local Fine, Upvalues = pcall(getupvalues or debug.getupvalues, Value)
			if Fine and type(Upvalues) == "table" then
				local _, Line = pcall(debug.info, Value, "l")

				for Slot, Upvalue in Upvalues do
					if typeof(Upvalue) == "Instance" and IsNetChild[Upvalue] then
						Signatures[`{Source}|{Line}|{Slot}`] = Upvalue
						Sources[Source] = true

						if not SeenRemote[Upvalue] then
							SeenRemote[Upvalue] = true
							Entries[#Entries + 1] = { Remote = Upvalue, Source = Source, Line = Line, Slot = Slot }
						end
					end
				end
			end
		end
	end
end

local function ResolveScript(Path)
	local Current = game
	for Segment in Path:gmatch("[^%.]+") do
		local Next = Current:FindFirstChild(Segment)
		if not Next then
			return nil
		end
		Current = Next
	end
	return Current
end

local function ParseSource(Text, Path)
	local Variables = {}

	for Variable, Method, Name in Text:gmatch('local%s+([%w_]+)%s*=%s*[%w_]+:([%w]+)%s*%(%s*"([^"]+)"%s*%)') do
		if Method:find("Remote", 1, true) then
			Variables[Variable] = Name
		end
	end

	if not next(Variables) then
		return
	end

	for Block in Text:gmatch("%-%-%[%[(.-)%]%]") do
		local Line = Block:match("line:%s*(%d+)")
		if Line then
			for Variable, Slot in Block:gmatch("([%w_]+)%s*%([^%)]*index:%s*(%d+)%)") do
				local Name = Variables[Variable]
				if Name and Remotes[Name] == nil then
					local Remote = Signatures[`{Path}|{Line}|{Slot}`]
					if Remote then
						Remotes[Name] = Remote
					end
				end
			end
		end
	end
end

local Decompiled = 0

if typeof(decompile) == "function" then
	for Path in Sources do
		local Script = ResolveScript(Path)
		if Script then
			local Ok, Text = pcall(decompile, Script)
			if Ok and type(Text) == "string" then
				Decompiled += 1
				ParseSource(Text, Path)
			end
		end
	end
end

local Cloned = {}

local function GetRemoteEvent(Name)
	local Remote = Remotes[Name]
	if not Remote then
		return nil, nil
	end

	local Reference = Cloned[Remote]
	if not Reference then
		Reference = cloneref(Remote)
		Cloned[Remote] = Reference
	end

	return Reference, Remote.Name
end

local function FireRemote(Name, ...)
	local Remote = GetRemoteEvent(Name)
	if not Remote then
		return false
	end

	if Remote:IsA("RemoteFunction") then
		return true, Remote:InvokeServer(...)
	end

	Remote:FireServer(...)
	return true
end

local function ListRemotes(Pattern)
	local Result = {}
	local Needle = Pattern and string.lower(Pattern) or nil

	for Name, Remote in Remotes do
		if not Needle or string.find(string.lower(Name), Needle, 1, true) then
			Result[#Result + 1] = { Name = Name, Hash = Remote.Name, Class = Remote.ClassName }
		end
	end

	table.sort(Result, function(Left, Right)
		return Left.Name < Right.Name
	end)

	return Result
end

local function ListUnnamed(Pattern)
	local Result = {}
	local Needle = Pattern and string.lower(Pattern) or nil
	local Named = {}

	for _, Remote in Remotes do
		Named[Remote] = true
	end

	for _, Entry in Entries do
		if not Named[Entry.Remote] and (not Needle or string.find(string.lower(Entry.Source), Needle, 1, true)) then
			Result[#Result + 1] = {
				Source = Entry.Source,
				Line = Entry.Line,
				Slot = Entry.Slot,
				Hash = Entry.Remote.Name,
				Class = Entry.Remote.ClassName,
			}
		end
	end

	return Result
end

local function DumpRemotes()
	local Lines = {}

	for _, Item in ListRemotes() do
		Lines[#Lines + 1] = `{Item.Name} = {Item.Hash} ({Item.Class})`
	end

	local Text = table.concat(Lines, "\n")

	if typeof(writefile) == "function" then
		writefile("net_remotes.txt", Text)
	end

	if typeof(setclipboard) == "function" then
		setclipboard(Text)
	end

	return Text
end

getgenv().GetRemoteEvent = GetRemoteEvent
getgenv().FireRemote = FireRemote
getgenv().ListRemotes = ListRemotes
getgenv().ListUnnamed = ListUnnamed
getgenv().DumpRemotes = DumpRemotes
getgenv().NetRemotes = Remotes
getgenv().NetEntries = Entries
getgenv().NetStats = { LiveRemotes = #Entries, Scripts = Decompiled, Named = #ListRemotes() }

return {
	`FireRemote("PlotService/ClaimCoins", 1)`,
	`FireRemote("PlotService/ClaimCoins", 2)`,
	`FireRemote("PlotService/Sell", 1)`,
	`FireRemote("PlotService/Open", 1)`,
	`FireRemote("StealService/Grab", "Grab", 1)`,
	`FireRemote("StealService/Grab", "Place", 1)`,
	`FireRemote("PlotService/ToggleFriends")`,
	`FireRemote("ShopService/Purchase", ProductId, OwnerUserId)`,
	`FireRemote("StealService/Steal", workspace:GetServerTimeNow() + 31, Token, PlotName, 1)`,
	`FireRemote("StealService/Check", Token)`,
}
