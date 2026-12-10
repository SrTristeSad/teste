local function check()
    assert(minetest.get_mapgen_setting("mg_name")=="singlenode")
    minetest.emerge_area({x=-2,y=-65,z=-2},{x=2,y=5,z=42},function(_,action,remaining)
        assert(action~=minetest.EMERGE_CANCELLED and action~=minetest.EMERGE_ERRORED)
        if remaining~=0 then return end
        minetest.after(0,function()
            local function node(x,y,z) return minetest.get_node({x=x,y=y,z=z}).name end
            assert(node(0,-64,0)=="mcl_core:bedrock","floor")
            assert(minetest.registered_nodes["mcl_core:bedrock"].diggable==false,"bedrock must be unbreakable")
            assert(node(0,0,0)=="mcl_core:water_source","river")
            assert(node(0,-16,0)=="air","cave chamber")
            assert(node(0,3,40)=="mcl_core:dirt_with_grass","spawn ground")
            assert(node(0,4,40)=="air","spawn air")
            for _,name in ipairs({"pig","cow","bull","wolf","fox","cod","salmon","tropical_fish"}) do
                assert(minetest.registered_entities["mobs_mc:"..name],name)
            end
            minetest.log("action","MOOMOO_SMOKE_PASS")
            minetest.request_shutdown("MooMoo smoke passed",false,0)
        end)
    end)
end
minetest.after(0,check)
