-- Deterministic cave network and ore veins for the bounded arena.
-- Only the existing VoxeLibre stone/ore nodes are used.
local U={floor=-64}
local levels={-16,-34,-52}
local spacing=56
local function corridor(M,along,lane,level,salt)
    return lane + 6*(M.noise(along,lane,48,salt+level)-0.5)
end
local function nearest(n) return math.floor(n/spacing+0.5)*spacing end
local function interval(out,center,radius)
    if radius>=0 then out[#out+1]={math.ceil(center-radius),math.floor(center+radius)} end
end
function U.column(M,x,z,h,w)
    local result={}
    if not M.inside(x,z) then return result end
    local gx,gz=nearest(x),nearest(z)
    for i,level in ipairs(levels) do
        local dz=z-corridor(M,x,gz,i,71)
        local dx=x-corridor(M,z,gx,i,81)
        local cy=level+2*(M.noise(x,z,32,90+i)-0.5)
        local width=2.4+M.noise(x,z,24,100+i)
        local lateral=math.min(math.abs(dx),math.abs(dz))
        if lateral<width then
            interval(result,cy,2.5*math.sqrt(1-(lateral/width)^2))
        end
        local d=((x-gx)/8)^2+((z-gz)/7)^2
        if d<1 then interval(result,level,4*math.sqrt(1-d)) end
    end
    -- Natural vertical connections between the three galleries.
    local shaft=((x-gx)/2.5)^2+((z-gz)/2.5)^2
    if shaft<1 and M.hash(gx,gz,114)<0.40 then
        result[#result+1]={-52,-16}
    end
    -- Four open, gently descending entrances, away from river, lakes and spawn.
    for _,e in ipairs({{-208,-112},{120,-112},{-208,112},{120,112}}) do
        local t=x-e[1]
        if t>=0 and t<=40 then
            local dz=z-corridor(M,x,e[2],1,71)
            if math.abs(dz)<2.5 and not w then
                local cy=(h+1)*(1-t/40)+levels[1]*(t/40)
                interval(result,cy,2.4*math.sqrt(1-(dz/2.5)^2))
            end
        end
    end
    return result
end
function U.is_cave(intervals,y,h,w)
    if y<=U.floor or y>h then return false end
    -- Keep a solid cap below the river/lakes, even above deep galleries.
    if w and y>h-5 then return false end
    for _,v in ipairs(intervals) do
        if y>=v[1] and y<=v[2] then return true end
    end
    return false
end

function U.ore(M,x,y,z)
    if y<=U.floor or y>=0 then return "stone" end
    -- Clusters inside 6x6x6 cells avoid isolated single ore blocks.
    local gx,gy,gz=math.floor(x/6),math.floor(y/6),math.floor(z/6)
    local a,b=gx+gy*43,gz-gy*29
    local chance=M.hash(a,b,131)
    local kind
    if y<=-44 and chance<0.055 then kind="diamond"
    elseif y<=-24 and chance<0.15 then kind="gold"
    elseif chance<0.38 then kind="iron"
    elseif y>=-48 and chance<0.70 then kind="coal"
    else return "stone" end
    local cx=2+M.hash(a,b,132)*2
    local cy=2+M.hash(a,b,133)*2
    local cz=2+M.hash(a,b,134)*2
    local dx,dy,dz=x-gx*6-cx,y-gy*6-cy,z-gz*6-cz
    local radius=kind=="diamond" and 1.3 or kind=="gold" and 1.6 or 2.0
    if dx*dx+dy*dy+dz*dz<=radius*radius then return kind end
    return "stone"
end
return U
