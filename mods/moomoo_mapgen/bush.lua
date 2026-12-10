-- Fruit bush uses existing food and textures, no extra external assets.
local ripe="moomoo_mapgen:fruit_bush"
local bare="moomoo_mapgen:empty_bush"
local leaves="default_leaves.png^[multiply:#65B83C"
local function base()
    return {description="Arbusto de frutas",drawtype="allfaces_optional",
        paramtype="light",sunlight_propagates=true,walkable=false,
        groups={handy=1,hoey=1,flammable=2,plant=1},
        _mcl_hardness=0.2,_mcl_blast_resistance=0.2,
        tiles={leaves},drop=""}
end
local full=base()
full.tiles={leaves.."^default_apple.png"}
full.drop="mcl_core:apple 2"
full.on_rightclick=function(pos,node,player,itemstack)
    if not player or not player:is_player() or minetest.is_protected(pos,player:get_player_name()) then return itemstack end
    local inv=player:get_inventory()
    if not inv or not inv:room_for_item("main","mcl_core:apple 2") then return itemstack end
    inv:add_item("main","mcl_core:apple 2")
    minetest.swap_node(pos,{name=bare,param2=node.param2})
    minetest.get_node_timer(pos):start(60)
    return itemstack
end
minetest.register_node(ripe,full)
local empty=base()
empty.description="Arbusto sem frutas"
empty.groups.not_in_creative_inventory=1
empty.on_timer=function(pos)
    minetest.swap_node(pos,{name=ripe})
    return false
end
minetest.register_node(bare,empty)
