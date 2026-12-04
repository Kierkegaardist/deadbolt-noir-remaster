// DEADBOLT: Noir Remaster - Chapter atmospheres: room-start reset (oGfxEnv Create_0).
global.gfx_atmo_biome = 0;
global.gfx_atmo_k = 0;
global.gfx_atmo_water_y = -1;
global.gfx_atmo_siren_t = 0;
global.gfx_atmo_siren_cd = irandom_range(600, 1800);
for (var ei = 0; ei < global.gfx_atmo_emb_max; ei++)
    global.gfx_atmo_emb_t[ei] = 0;
