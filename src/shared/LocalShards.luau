-- One client-local pool for the short-lived facets in combat and gathering.
-- Motion is sampled analytically. No physics bodies, per-chip connections or delayed tasks.
local Run = game:GetService("RunService")
local Gui = game:GetService("GuiService")
local touch = game:GetService("UserInputService").TouchEnabled
local limit = if touch then 40 else 72
local rng = Random.new()
local active, spare, parts, frames = {}, {}, {}, {}
local folder = Instance.new("Folder")
folder.Name = "LocalShards"
folder.Parent = workspace

local function make()
 local p = Instance.new("WedgePart")
 p.Name = "Shard"
 p.Anchored = true
 p.CanCollide = false
 p.CanQuery = false
 p.CanTouch = false
 p.CastShadow = false
 p.Transparency = 1
 p.Parent = folder
 return {part = p}
end

export type Style = {
 colors: {Color3}, size: Vector3, speed: number, life: number,
 gravity: number?, neon: boolean?, rays: boolean?,
}
local Shards = {}

-- Rays radiate in the camera plane for a legible, brief hit accent. Loose
-- material tumbles in world space, with bias in studs/s toward the contact.
function Shards.emit(at: Vector3, style: Style, count: number, bias: Vector3?, scale: number?)
 local camera = workspace.CurrentCamera
 if not camera or #active >= limit or Gui.ReducedMotionEnabled then return end
 local relative = camera.CFrame:PointToObjectSpace(at)
 local distance = relative.Magnitude
 if distance < 1.2 or distance > 95 or relative.Z > 3 then return end
 local density = (if distance > 50 then .4 else 1) * (if touch then .72 else 1)
 count = math.min(limit - #active, math.max(1, math.round(count * density)))
 local start = os.clock()
 local offset = rng:NextNumber(0, math.pi * 2)
 for i = 1, count do
  local e = table.remove(spare) or make()
  local angle = offset + math.pi * 2 * (i + rng:NextNumber(-.17, .17)) / count
  local direction
  if style.rays then
   direction = camera.CFrame.RightVector * math.cos(angle) + camera.CFrame.UpVector * math.sin(angle)
   e.rotation = CFrame.lookAt(Vector3.zero, direction, direction:Cross(camera.CFrame.LookVector))
   e.spin = 0
  else
   direction = Vector3.new(math.cos(angle), rng:NextNumber(.18, 1.25), math.sin(angle))
   e.rotation = CFrame.Angles(angle, rng:NextNumber(0, 6.28), angle * .5)
   e.spin = rng:NextNumber(5, 15)
  end
  e.at = at
  e.velocity = direction * style.speed * rng:NextNumber(.65, 1.18) + (bias or Vector3.zero)
  e.gravity = style.gravity or 0
  e.start = start
  e.life = style.life * rng:NextNumber(.78, 1.12)
  e.size = style.size * rng:NextNumber(.72, 1.25) * (scale or 1)
  local part = e.part
  part.Material = if style.neon then Enum.Material.Neon else Enum.Material.SmoothPlastic
  part.Color = style.colors[(i-1) % #style.colors + 1]
  table.insert(active, e)
 end
end

Run.RenderStepped:Connect(function()
 if #active == 0 then return end
 local now = os.clock()
 table.clear(parts)
 table.clear(frames)
 for i = #active, 1, -1 do
  local e = active[i]
  local age = now - e.start
  local t = age / e.life
  local p = e.part
  if t >= 1 then
   p.Transparency = 1
   table.insert(spare, e)
   active[i] = active[#active]
   active[#active] = nil
   continue
  end
  local position = e.at + e.velocity * (age * (1 - .36*t)) - Vector3.yAxis * (.5 * e.gravity * age * age)
  local spin = age * e.spin
  local rotation = if spin == 0 then e.rotation else e.rotation * CFrame.Angles(spin, spin*.7, 0)
  p.Size = e.size * (1 - .85*t*t)
  p.Transparency = math.max(0, (t-.52)/.48)
  table.insert(parts, p)
  table.insert(frames, CFrame.new(position) * rotation)
 end
 if #parts > 0 then workspace:BulkMoveTo(parts, frames, Enum.BulkMoveMode.FireCFrameChanged) end
end)
return Shards
