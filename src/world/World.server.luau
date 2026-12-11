local Players=game:GetService("Players")
local RS=game:GetService("ReplicatedStorage")
local TeleportService=game:GetService("TeleportService")
local RunService=game:GetService("RunService")
local Chunk=require(script.Parent:WaitForChild("Chunks"))
local LOBBY=106517157314333
local Scale=require(RS:WaitForChild("WorldScale"))
local sizes=Scale.WidthStuds
local CHUNK=Scale.ChunkStuds
local GENERATE_RADIUS=6
local RETAIN_RADIUS=9
local INITIAL_RADIUS=3
Players.CharacterAutoLoads=false
workspace:SetAttribute("WorldReady",false)
workspace:SetAttribute("GenerationStatus","Preparando servidor...")
workspace:SetAttribute("GenerationProgress",0)
local event=Instance.new("RemoteEvent")
event.Name="WorldEvent"; event.Parent=RS
local config
local generating=false
local spawn
local readyPlayers={}
local busy={}
local function returnLobby(player)
	if busy[player] then return end
	busy[player]=true
	local ok=pcall(function() TeleportService:TeleportAsync(LOBBY,{player}) end)
	if not ok then busy[player]=nil; event:FireClient(player,"Não foi possível retornar.") end
	task.delay(10,function() busy[player]=nil end)
end
event.OnServerEvent:Connect(function(player,action)
	if action=="return" then returnLobby(player) end
end)
TeleportService.TeleportInitFailed:Connect(function(player)
	busy[player]=nil; event:FireClient(player,"Não foi possível retornar.")
end)
local function readConfig(player)
	local join=player:GetJoinData()
	local d=join.TeleportData
	if join.SourcePlaceId==LOBBY and type(d)=="table" and d.version==1 and d.owner==player.UserId
		and type(d.name)=="string" and #d.name<=120 and sizes[d.size] and type(d.seed)=="number"
		and d.seed>=1 and d.seed<=1000000000 and d.seed%1==0 and type(d.worldId)=="string" and #d.worldId<=40 then
		return d
	end
	if RunService:IsStudio() then return {name="Mundo de teste",size="Small",seed=12345,worldId="studio",owner=player.UserId} end
	return nil
end
local function loadPlayer(player)
	if not player.Parent or readyPlayers[player] then return end
	readyPlayers[player]=true
	player.RespawnLocation=spawn
	local function respawn()
		if player.Parent and readyPlayers[player] then player:LoadCharacter() end
	end
	player.CharacterAdded:Connect(function(character)
		local hum=character:WaitForChild("Humanoid",10)
		if hum then hum.Died:Connect(function() task.delay(3,respawn) end) end
	end)
	respawn()
end
local function start(d)
	config=d; generating=true
	workspace:SetAttribute("WorldName",d.name)
	workspace:SetAttribute("WorldSize",d.size)
	workspace:SetAttribute("WorldSeed",d.seed)
	workspace:SetAttribute("WorldId",d.worldId)
	local size=sizes[d.size]
	workspace:SetAttribute("WorldWidthStuds",size)
	workspace:SetAttribute("WorldWidthChunks",Scale.WidthChunks[d.size])
	workspace:SetAttribute("ChunkSizeStuds",CHUNK)
	Chunk.init(d.seed,size)
	local lighting=game:GetService("Lighting")
	local atmosphere=Instance.new("Atmosphere")
	atmosphere.Name="ForestAtmosphere"; atmosphere.Density=.22; atmosphere.Offset=.1; atmosphere.Haze=1.15; atmosphere.Glare=0
	atmosphere.Color=Color3.fromRGB(224,231,219); atmosphere.Decay=Color3.fromRGB(133,151,129); atmosphere.Parent=lighting
	-- Build the central 7x7 before allowing characters to spawn.
	local count=0
	local total=(INITIAL_RADIUS*2+1)^2
	for dx=-INITIAL_RADIUS,INITIAL_RADIUS do
		for dz=-INITIAL_RADIUS,INITIAL_RADIUS do
			workspace:SetAttribute("GenerationStatus",string.format("Gerando chunk %d de %d...",count+1,total))
			Chunk.generate(dx,dz)
			count+=1
			workspace:SetAttribute("GenerationProgress",count/total)
			task.wait()
		end
	end
	workspace:SetAttribute("GenerationStatus","Preparando nascimento...")
	local pos=Vector3.new(0,0,0)
	local hit=workspace:Raycast(Vector3.new(pos.X,110,pos.Z),Vector3.new(0,-140,0))
	local y=if hit then hit.Position.Y else Chunk.height(pos.X,pos.Z)
	spawn=Instance.new("SpawnLocation"); spawn.Name="WorldSpawn"; spawn.Size=Vector3.new(6,1,6)
	spawn.Position=Vector3.new(pos.X,y+1,pos.Z); spawn.Anchored=true; spawn.Neutral=true; spawn.Duration=0
	spawn.Transparency=1; spawn.CanCollide=false; spawn.Parent=workspace
	workspace:SetAttribute("WorldReady",true)
	for _,player in ipairs(Players:GetPlayers()) do if player.UserId==config.owner then task.spawn(loadPlayer,player) end end
	generating=false
	-- Keep a union of all active players' neighborhoods. One worker prevents duplicate writes.
	task.spawn(function()
		while true do
			local wanted,retain={},{}
			for _,player in ipairs(Players:GetPlayers()) do
				local root=player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				if root and readyPlayers[player] then
					local p=root.Position
					local cx,cz=math.floor(p.X/CHUNK),math.floor(p.Z/CHUNK)
					local half=size/2
					if math.abs(p.X)>half-3 or math.abs(p.Z)>half-3 or p.Y<-25 then
						player.Character:PivotTo(spawn.CFrame+Vector3.new(0,5,0))
						cx,cz=0,0
					end
					for dx=-RETAIN_RADIUS,RETAIN_RADIUS do for dz=-RETAIN_RADIUS,RETAIN_RADIUS do
						local x,z=cx+dx,cz+dz
						if Chunk.valid(x,z) then
							local k=x..":"..z
							retain[k]=true
							local dist=math.max(math.abs(dx),math.abs(dz))
							if dist<=GENERATE_RADIUS and not Chunk.has(x,z) then
								if not wanted[k] or wanted[k].dist>dist then wanted[k]={x=x,z=z,dist=dist} end
							end
						end
					end end
				end
			end
			local queue={}
			for _,v in pairs(wanted) do table.insert(queue,v) end
			table.sort(queue,function(a,b) return a.dist<b.dist end)
			for i=1,math.min(8,#queue) do
				local q=queue[i]
				local ok,err=pcall(Chunk.generate,q.x,q.z)
				if not ok then warn("Chunk generation:",q.x,q.z,err); task.wait(1) end
				task.wait()
			end
			-- Terrain is pristine in this version. When edits exist, save deltas before eviction.
			local evict={}
			for k,v in pairs(Chunk.entries()) do
				if not retain[k] and (math.abs(v.x)>1 or math.abs(v.z)>1) then table.insert(evict,v) end
			end
			for i=1,math.min(8,#evict) do local v=evict[i]; Chunk.remove(v.x,v.z); task.wait() end
			task.wait(.18)
		end
	end)
end
local function added(player)
	local d=readConfig(player)
	if not d then
		event:FireClient(player,"Entre pelo lobby para criar um mundo.")
		task.delay(1,function() if player.Parent then returnLobby(player) end end)
		return
	end
	if config then
		if config.worldId==d.worldId and player.UserId==config.owner then
			if workspace:GetAttribute("WorldReady") then loadPlayer(player) end
		else returnLobby(player) end
		return
	end
	-- Lock configuration before any yielding operation.
	config=d
	local ok,err=xpcall(function() start(d) end,debug.traceback)
	if not ok then
		warn("World generation failed:",err)
		generating=false
		workspace:SetAttribute("GenerationStatus","Falha ao gerar terreno. Volte ao lobby e tente novamente.")
		workspace:SetAttribute("GenerationError",string.sub(tostring(err),1,450))
	end
end
Players.PlayerAdded:Connect(added)
Players.PlayerRemoving:Connect(function(p) readyPlayers[p]=nil; busy[p]=nil end)
for _,p in ipairs(Players:GetPlayers()) do task.spawn(added,p) end
