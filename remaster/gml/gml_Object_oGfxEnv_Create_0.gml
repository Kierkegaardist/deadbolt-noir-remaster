// oGfxEnv Create_0: Vanilla/Standalone atmospheric backdrop & viewport lamp-list owner (depth 900).
sprite_index = -1;
lamp_n = 0;
cone_n = 0;
cone_door_n = -1;
cone_b_n = -1;
win_n = 0;
win_door_n = -1;
bolt_n = 0;
bolt_t = 0;
storm_cd = irandom_range(260, 620);
gfx_decal_clear();
gfx_atmo_clear();
gfx_dest_clear();
gfx_comb_clear();
gfx_trac_clear();
gfx_life_clear();
if (!instance_exists(oGfxMid))
    instance_create(0, 0, oGfxMid);
if (!instance_exists(oGfxEnvFx))
    instance_create(0, 0, oGfxEnvFx);
