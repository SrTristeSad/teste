-- Deterministic horizontal world layout, independent of chunk order.
local M = {}
M.min, M.max = -256, 255
M.water = 0
local seed = 0
for c in tostring(minetest.get_mapgen_setting("seed") or "0"):gmatch(".") do
    seed = (seed * 31 + c:byte()) % 2147483647
end
function M.hash(x,z,salt)
    local n = (x*73856093 + z*19349663 + seed + salt*83492791) % 2147483647
    n = (n*48271) % 2147483647
    return n / 2147483647
end
local function blend(a,b,t) return a + (b-a)*t*t*(3-2*t) end
function M.noise(x,z,scale,salt)
    local a,b = math.floor(x/scale),math.floor(z/scale)
    local u,v = x/scale-a,z/scale-b
    return blend(blend(M.hash(a,b,salt),M.hash(a+1,b,salt),u),
        blend(M.hash(a,b+1,salt),M.hash(a+1,b+1,salt),u),v)
end
function M.inside(x,z)
    return x>=M.min and x<=M.max and z>=M.min and z<=M.max
end
local lakes = {
    {x=-100+math.floor(M.hash(1,1,7)*40),z=-75,rx=13,rz=9},
    {x=95+math.floor(M.hash(2,1,7)*35),z=75,rx=16,rz=11},
}
function M.column(x,z)
    if not M.inside(x,z) then return "outside", -5, 0 end
    if z>=-8 and z<=7 then return "river", -4, 0 end
    for _,l in ipairs(lakes) do
        local d=((x-l.x)/l.rx)^2+((z-l.z)/l.rz)^2
        if d<1 then return "lake", -1-math.floor((1-d)*4),0 end
    end
    local edge=M.noise(x,z,36,2)*16-8
    local biome
    if z>170+edge then biome="snow"
    elseif z< -170+edge then biome="desert"
    elseif M.noise(x,z,52,3)>0.57 then biome="forest"
    else biome="plains" end
    local height=2+math.floor(M.noise(x,z,40,4)*3)
    if biome=="snow" then height=height+math.floor(M.noise(x,z,30,5)*8) end
    if x*x+(z-40)^2<100 then biome="plains"; height=3 end
    -- Riverbank height has priority over the edge of the spawn plateau.
    if z>=-32 and z<=31 then height=1 end
    return biome,height,nil
end
return M
