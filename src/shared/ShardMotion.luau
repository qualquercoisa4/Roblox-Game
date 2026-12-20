return function(e,age,t)
  local p=e.part
  local position = e.at + e.velocity * (age * (1 - .36*t)) - Vector3.yAxis * (.5 * e.gravity * age * age)
  local spin = age * e.spin
  local rotation = if spin == 0 then e.rotation else e.rotation * CFrame.Angles(spin, spin*.7, 0)
  p.Size = e.size * (1 - .85*t*t)
  p.Transparency = math.max(0, (t-.52)/.48)
  return CFrame.new(position) * rotation
end
