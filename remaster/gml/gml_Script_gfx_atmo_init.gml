// DEADBOLT: Noir Remaster - Chapter atmospheres. Called once from gfx_init().
// Biomes: 0 none, 1 Ch1 urban night, 2 Ch2 neon clubs, 3 Ch3 harbor docks, 4 Astral finale, 5 the Apartment.
global.gfx_atmo_biome = 0;
global.gfx_atmo_k = 0;              // 0..1 fade-in after a room start / biome change (nothing pops in)
global.gfx_atmo_water_y = -1;       // oWater surface line this frame (-1 = no water)
// Ch1 distant emergency siren wash (rare, low on the horizon)
global.gfx_atmo_siren_cd = 900;
global.gfx_atmo_siren_t = 0;
global.gfx_atmo_siren_tm = 1;
global.gfx_atmo_siren_x = 0.5;      // view fraction
global.gfx_atmo_siren_d = 1;        // drift direction
// Apartment fireplace embers (ring pool)
global.gfx_atmo_emb_max = 40;
global.gfx_atmo_emb_i = 0;
for (var ei = 0; ei < global.gfx_atmo_emb_max; ei++)
{
    global.gfx_atmo_emb_x[ei] = 0;
    global.gfx_atmo_emb_y[ei] = 0;
    global.gfx_atmo_emb_vx[ei] = 0;
    global.gfx_atmo_emb_vy[ei] = 0;
    global.gfx_atmo_emb_t[ei] = 0;
    global.gfx_atmo_emb_tm[ei] = 1;
}
